// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// ── kWhToken — ERC-20 que representa créditos de energía solar (1 token = 1 kWh) ──
// Solo el contrato EnergyTrade puede mintear/quemar (el usuario no puede crearse tokens solo).

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract kWhToken is ERC20, Ownable {
    // Dirección del contrato EnergyTrade autorizado a mintear/quemar
    address public energyTradeContract;

    event EnergyTradeContractSet(address indexed tradeContract);

    constructor() ERC20("kWh Solar Token", "kWhT") Ownable(msg.sender) {}

    modifier onlyEnergyTrade() {
        require(msg.sender == energyTradeContract, "kWhToken: solo EnergyTrade autorizado");
        _;
    }

    // ── El owner (desplegador) asigna el contrato EnergyTrade ──
    function setEnergyTradeContract(address _tradeContract) external onlyOwner {
        require(_tradeContract != address(0), "kWhToken: direccion cero");
        energyTradeContract = _tradeContract;
        emit EnergyTradeContractSet(_tradeContract);
    }

    // ── Minteo: solo EnergyTrade, cuando un prosumidor acredita generación solar ──
    function mint(address to, uint256 amount) external onlyEnergyTrade {
        _mint(to, amount);
    }

    // ── Quema: solo EnergyTrade, cuando los tokens se usan en una compra/consumo ──
    function burn(address from, uint256 amount) external onlyEnergyTrade {
        _spendAllowance(from, msg.sender, amount);
        _burn(from, amount);
    }
}