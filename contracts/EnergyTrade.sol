// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// ── EnergyTrade — P2P compraventa energía solar entre vecinos ──

import "./kWhToken.sol";

contract EnergyTrade {
    kWhToken public token;
    address public oracle;

    struct Offer {
        address payable seller;
        uint256 kWhAmount;
        uint256 pricePerKWh;
        uint256 totalPrice;
        address buyer;
        bool active;
        uint256 createdAt;
        uint256 expiresAt;
    }

    Offer[] public offers;
    uint256 public offerCount;
    uint256 public constant OFFER_DURATION = 7 days;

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

    function setOracle(address _newOracle) external onlyOracle {
        require(_newOracle != address(0), "EnergyTrade: oraculo cero");
        oracle = _newOracle;
        emit OracleUpdated(_newOracle);
    }

    // ── Publicar oferta (requiere approve previo del token) ──
    function publishOffer(uint256 _kWhAmount, uint256 _pricePerKWh) external returns (uint256) {
        require(_kWhAmount > 0, "EnergyTrade: cantidad debe ser > 0");
        require(_pricePerKWh > 0, "EnergyTrade: precio debe ser > 0");

        uint256 total = _kWhAmount * _pricePerKWh;
        require(total / _kWhAmount == _pricePerKWh, "EnergyTrade: overflow en multiplicacion");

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

    // ── Aceptar oferta: comprador envía ETH exacto ──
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

    // ── Oráculo confirma: libera ETH al vendedor, mintea kWhToken al comprador ──
    function confirmDelivery(uint256 _offerId)
        external
        onlyOracle
        offerExists(_offerId)
    {
        Offer storage offer = offers[_offerId];
        require(offer.active, "EnergyTrade: oferta ya liquidada");
        require(offer.buyer != address(0), "EnergyTrade: oferta sin comprador");

        offer.active = false;

        token.mint(offer.buyer, offer.kWhAmount);

        (bool sent, ) = offer.seller.call{value: offer.totalPrice}("");
        require(sent, "EnergyTrade: fallo al enviar ETH al vendedor");

        emit DeliveryConfirmed(_offerId, offer.kWhAmount);
    }

    // ── Vendedor cancela: recupera kWhToken ──
    function cancelOffer(uint256 _offerId)
        external
        offerExists(_offerId)
        onlyActive(_offerId)
    {
        Offer storage offer = offers[_offerId];
        require(msg.sender == offer.seller, "EnergyTrade: solo el vendedor puede cancelar");
        require(offer.buyer == address(0), "EnergyTrade: oferta ya aceptada, no se puede cancelar");

        offer.active = false;

        token.mint(offer.seller, offer.kWhAmount);

        emit OfferCancelled(_offerId);
    }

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