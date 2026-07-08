// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// ── EnergyTrade — Plataforma P2P de compraventa de energía solar entre vecinos ──
// Flujo: prosumidor publica oferta (kWhToken en escrow) → comprador paga ETH →
//        oráculo confirma entrega → ETH liberado al vendedor, kWhToken al comprador.

import "./kWhToken.sol";

contract EnergyTrade {
    kWhToken public token;
    address public oracle;

    // ── Estructura de una oferta ──
    struct Offer {
        address payable seller;
        uint256 kWhAmount;        // Cantidad de energía ofrecida (en kWh, 18 decimales)
        uint256 pricePerKWh;      // Precio por kWh en wei
        uint256 totalPrice;       // kWhAmount * pricePerKWh (calculado al publicar)
        address buyer;            // address(0) si no hay comprador aún
        bool active;
        uint256 createdAt;        // timestamp Unix
        uint256 expiresAt;        // timestamp de expiración
    }

    Offer[] public offers;           // Array público de todas las ofertas
    uint256 public offerCount;       // Contador (por si se borran ofertas)
    uint256 public constant OFFER_DURATION = 7 days; // Plazo máximo por defecto

    // ── Eventos ──
    event OfferPublished(uint256 indexed offerId, address indexed seller, uint256 kWhAmount, uint256 pricePerKWh);
    event OfferAccepted(uint256 indexed offerId, address indexed buyer);
    event DeliveryConfirmed(uint256 indexed offerId, uint256 actualKWh);
    event OfferCancelled(uint256 indexed offerId);
    event OracleUpdated(address indexed newOracle);

    modifier onlyOracle() {
        require(msg.sender == oracle, "EnergyTrade: solo el oraculo");
        _;
    }

    modifier offerExists(uint256 _offerId) {
        require(_offerId < offers.length, "EnergyTrade: oferta no existe");
        _;
    }

    modifier onlyActive(uint256 _offerId) {
        require(offers[_offerId].active, "EnergyTrade: oferta no activa");
        require(block.timestamp <= offers[_offerId].expiresAt, "EnergyTrade: oferta expirada");
        _;
    }

    constructor(address _tokenAddress, address _oracle) {
        require(_tokenAddress != address(0), "EnergyTrade: token cero");
        require(_oracle != address(0), "EnergyTrade: oraculo cero");
        token = kWhToken(_tokenAddress);
        oracle = _oracle;
    }

    // ── Cambiar el oráculo (solo oráculo actual puede transferir el rol) ──
    function setOracle(address _newOracle) external onlyOracle {
        require(_newOracle != address(0), "EnergyTrade: oraculo cero");
        oracle = _newOracle;
        emit OracleUpdated(_newOracle);
    }

    // ── Publicar oferta de venta ──
    // El vendedor debe haber hecho approve() de kWhToken a este contrato primero.
    function publishOffer(uint256 _kWhAmount, uint256 _pricePerKWh) external returns (uint256) {
        require(_kWhAmount > 0, "EnergyTrade: cantidad debe ser > 0");
        require(_pricePerKWh > 0, "EnergyTrade: precio debe ser > 0");

        uint256 total = _kWhAmount * _pricePerKWh;
        require(total / _kWhAmount == _pricePerKWh, "EnergyTrade: overflow en multiplicacion");

        // Transferir kWhToken del vendedor al escrow del contrato
        token.burn(msg.sender, _kWhAmount);

        offers.push(Offer({
            seller: payable(msg.sender),
            kWhAmount: _kWhAmount,
            pricePerKWh: _pricePerKWh,
            totalPrice: total,
            buyer: address(0),
            active: true,
            createdAt: block.timestamp,
            expiresAt: block.timestamp + OFFER_DURATION
        }));

        uint256 offerId = offers.length - 1;
        offerCount++;

        emit OfferPublished(offerId, msg.sender, _kWhAmount, _pricePerKWh);
        return offerId;
    }

    // ── Aceptar oferta (comprador envía ETH exacto) ──
    function acceptOffer(uint256 _offerId)
        external
        payable
        offerExists(_offerId)
        onlyActive(_offerId)
    {
        Offer storage offer = offers[_offerId];
        require(offer.buyer == address(0), "EnergyTrade: oferta ya aceptada");
        require(msg.value == offer.totalPrice, "EnergyTrade: monto ETH incorrecto");
        require(msg.sender != offer.seller, "EnergyTrade: no puedes comprar tu propia oferta");

        offer.buyer = msg.sender;

        emit OfferAccepted(_offerId, msg.sender);
    }

    // ── Oráculo confirma entrega: libera ETH al vendedor y mintea kWhToken al comprador ──
    function confirmDelivery(uint256 _offerId)
        external
        onlyOracle
        offerExists(_offerId)
    {
        Offer storage offer = offers[_offerId];
        require(offer.active, "EnergyTrade: oferta ya liquidada");
        require(offer.buyer != address(0), "EnergyTrade: oferta sin comprador");

        offer.active = false;

        // Mintear kWhToken al comprador (recibe los créditos de energía)
        token.mint(offer.buyer, offer.kWhAmount);

        // Transferir ETH del escrow al vendedor
        (bool sent, ) = offer.seller.call{value: offer.totalPrice}("");
        require(sent, "EnergyTrade: fallo al enviar ETH al vendedor");

        emit DeliveryConfirmed(_offerId, offer.kWhAmount);
    }

    // ── Vendedor cancela oferta no aceptada (recupera sus kWhToken) ──
    function cancelOffer(uint256 _offerId)
        external
        offerExists(_offerId)
        onlyActive(_offerId)
    {
        Offer storage offer = offers[_offerId];
        require(msg.sender == offer.seller, "EnergyTrade: solo el vendedor puede cancelar");
        require(offer.buyer == address(0), "EnergyTrade: oferta ya aceptada, no se puede cancelar");

        offer.active = false;

        // Devolver kWhToken al vendedor
        token.mint(offer.seller, offer.kWhAmount);

        emit OfferCancelled(_offerId);
    }

    // ── Obtener todas las ofertas activas ──
    function getActiveOffers() external view returns (Offer[] memory) {
        uint256 count = 0;
        for (uint256 i = 0; i < offers.length; i++) {
            if (offers[i].active && block.timestamp <= offers[i].expiresAt) {
                count++;
            }
        }
        Offer[] memory active = new Offer[](count);
        uint256 idx = 0;
        for (uint256 i = 0; i < offers.length; i++) {
            if (offers[i].active && block.timestamp <= offers[i].expiresAt) {
                active[idx] = offers[i];
                idx++;
            }
        }
        return active;
    }

    // ── Obtener historial de transacciones de una dirección ──
    function getHistory(address _user) external view returns (Offer[] memory) {
        uint256 count = 0;
        for (uint256 i = 0; i < offers.length; i++) {
            if (offers[i].seller == _user || offers[i].buyer == _user) {
                count++;
            }
        }
        Offer[] memory history = new Offer[](count);
        uint256 idx = 0;
        for (uint256 i = 0; i < offers.length; i++) {
            if (offers[i].seller == _user || offers[i].buyer == _user) {
                history[idx] = offers[i];
                idx++;
            }
        }
        return history;
    }
}