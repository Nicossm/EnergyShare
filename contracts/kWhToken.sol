// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// ── kWhToken — ERC-20 créditos energía solar (1 token = 1 kWh) ──

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract kWhToken is ERC20, Ownable {
    address public energyTradeContract;

    event EnergyTradeContractSet(address indexed tradeContract);

    constructor() ERC20("kWh Solar Token", "kWhT") Ownable(msg.sender) {}

    modifier onlyEnergyTrade() {
        require(msg.sender == energyTradeContract, "kWhToken: solo EnergyTrade autorizado");
        _;
    }

    // ── Vincula con EnergyTrade ──
    function setEnergyTradeContract(address _tradeContract) external onlyOwner {
        require(_tradeContract != address(0), "kWhToken: direccion cero");
        energyTradeContract = _tradeContract;
        emit EnergyTradeContractSet(_tradeContract);
    }

    function mint(address to, uint256 amount) external onlyEnergyTrade {
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external onlyEnergyTrade {
        _spendAllowance(from, msg.sender, amount);
        _burn(from, amount);
    }
}