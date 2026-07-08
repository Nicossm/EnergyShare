# ☀️ EnergyShare — Plataforma P2P de Comercio de Energía Solar

**EnergyShare** permite que vecinos con paneles solares (prosumidores) vendan su excedente de energía a otros vecinos mediante smart contracts en Ethereum.

> Proyecto para Evaluación Final Transversal (EFT) — BCY0010 Fundamentos de Blockchain, Duoc UC.

## 🧱 Stack

| Capa | Tecnología |
|------|-----------|
| Smart Contracts | Solidity ^0.8.20 (ERC-20 + lógica de trading) |
| Red | Sepolia Testnet |
| Wallet | MetaMask |
| Oráculo | Simulado (dirección autorizada `onlyOracle`) |
| Frontend | HTML/CSS/JS + ethers.js v5 |
| Dependencias | OpenZeppelin Contracts |

## 📁 Estructura

```
EnergyShare/
├── contracts/
│   ├── kWhToken.sol       ← ERC-20 que representa créditos de energía (1 kWhT = 1 kWh)
│   └── EnergyTrade.sol    ← Lógica P2P: publicar, comprar, escrow, oráculo
├── frontend/
│   └── index.html         ← DApp conectada a MetaMask (publicar/comprar/historial)
├── informe/
│   └── informe.md         ← Informe académico 7 apartados
└── README.md
```

## 🔄 Flujo de una transacción

```
1. Prosumidor genera energía solar → recibe kWhToken (vía mint por el oráculo/admin)
2. Prosumidor publica oferta en EnergyTrade (kWhToken va a escrow)
3. Vecino comprador acepta oferta pagando ETH (queda en escrow)
4. Oráculo confirma la entrega de energía
5. ETH se libera al vendedor + kWhToken se transfiere al comprador
```

## 🚀 Deploy (Sepolia)

1. Abrí [Remix IDE](https://remix.ethereum.org)
2. Compilá `kWhToken.sol` con Solidity ^0.8.20
3. Deploy `kWhToken` en Sepolia (vía MetaMask)
4. Copiá la dirección del token
5. Deploy `EnergyTrade` pasando `(direccionToken, direccionOracle)`
6. Llamá `setEnergyTradeContract(direccionEnergyTrade)` desde el owner del token
7. Actualizá `CONFIG` en `frontend/index.html` con las direcciones reales
8. Abrí `frontend/index.html` en el navegador

## 🧪 Pruebas manuales recomendadas

- Publicar oferta con Cuenta A (prosumidor)
- Aceptar oferta con Cuenta B (vecino) enviando ETH exacto
- Confirmar entrega con Cuenta Oracle
- Verificar que el ETH llega a Cuenta A y los kWhToken a Cuenta B
- Cancelar una oferta no aceptada → kWhToken vuelven al vendedor

## 📝 Informe

El informe académico está en `informe/informe.md`. Cubre los 7 apartados exigidos por la pauta:
1. Resumen Ejecutivo
2. Introducción
3. Ruta de decisiones
4. Desarrollo (A/B/C)
5. Conclusión
6. Bibliografía APA 7
7. Declaración 80% humano

## 👥 Autores

- Nicolás y equipo — BCY0010, Duoc UC, 2026
