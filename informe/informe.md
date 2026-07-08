# EnergyShare: Plataforma P2P de Comercio de Energía Solar entre Vecinos

## Informe de Evaluación Final Transversal — BCY0010 Fundamentos de Blockchain

**Duoc UC — 2026**

---

## 1. Resumen Ejecutivo

La generación distribuida residencial en Chile creció 340% desde la Ley 21.118 de Netbilling, pero el modelo actual obliga a inyectar los excedentes solares a la red para que la distribuidora los compre a precio regulado. Esto deja al prosumidor sin poder real de negociación y sin transparencia sobre el destino de su energía. EnergyShare resuelve este problema con una plataforma descentralizada P2P donde vecinos con paneles solares venden su excedente directamente a otros vecinos. La solución usa smart contracts en Solidity desplegados en Sepolia testnet: un token ERC-20 (kWhToken) que representa créditos de energía y un contrato de trading (EnergyTrade) con mecanismo de escrow condicionado a la confirmación de un oráculo. El frontend se conecta vía MetaMask y permite publicar ofertas, comprar energía y revisar el historial en una interfaz web mínima. El proyecto demuestra que blockchain resuelve el problema de confianza entre pares sin necesidad de un intermediario centralizado, al tiempo que toca preocupaciones reales de infraestructura crítica y protección de datos personales bajo la normativa chilena actual.

**Palabras clave:** blockchain, energía solar, P2P, smart contracts, Ethereum, oráculo, ERC-20, prosumidores, descentralización, Chile.

---

## 2. Introducción

### 2.1 El problema

Chile tiene una de las tasas de irradiación solar más altas del mundo. Con la Ley 21.118, miles de hogares instalaron paneles solares y se convirtieron en prosumidores: producen y consumen energía. Pero cuando generan más de lo que consumen, el excedente se inyecta a la red y lo compra la distribuidora a un precio regulado que no refleja el valor real de mercado. Peor aún: el vecino de al lado podría estar comprando esa misma energía a precio minorista mucho más alto, mientras el prosumidor recibe una fracción.

El problema de fondo es de confianza. No existe un mecanismo para que dos vecinos coordinen una transacción energética directa sin que uno tema que el otro no pague, o que la energía prometida nunca se entregue. La distribuidora actúa como intermediario forzoso, pero cobra el spread completo entre precio de compra y venta.

### 2.2 La propuesta

EnergyShare es una plataforma P2P donde los prosumidores publican ofertas de venta de sus excedentes solares, los vecinos compran directamente pagando en ETH, y un oráculo (que representa al medidor inteligente) confirma que la energía realmente fluyó antes de liberar el pago. Todo corre sobre Ethereum, lo que garantiza:

- **Transparencia total:** cada oferta, compra y liquidación queda registrada en un libro inmutable.
- **Ejecución automática:** el smart contract retiene los fondos en escrow y solo los libera cuando el oráculo confirma.
- **Sin intermediario:** la distribuidora no participa en la transacción económica; solo provee la infraestructura física de distribución.

### 2.3 Objetivos

1. Desarrollar dos smart contracts funcionales (kWhToken y EnergyTrade) que implementen el flujo completo de publicación, compra y liquidación de energía P2P.
2. Construir una interfaz web mínima conectada a MetaMask que permita interactuar con los contratos sin conocimientos técnicos.
3. Analizar la viabilidad normativa y ética del modelo en el contexto chileno (Ley 21.719 de datos personales, infraestructura crítica eléctrica).

---

## 3. Ruta de Decisiones

### 3.1 ¿Por qué blockchain y no una base de datos centralizada?

La alternativa obvia es que la distribuidora implemente un marketplace centralizado. Pero eso no resuelve el problema de confianza: la distribuidora tendría control total sobre precios, liquidaciones y datos de consumo. Con blockchain:

- El código del contrato es público y verificable por cualquiera.
- Las reglas no pueden cambiarse unilateralmente después de desplegado.
- Cada participante puede auditar el historial completo sin depender de un tercero.

Una base de datos tradicional resuelve el almacenamiento, pero no la confianza entre pares que no se conocen. Blockchain resuelve ambas cosas simultáneamente.

### 3.2 ¿Por qué Ethereum/Sepolia y no otra red?

Evaluamos tres opciones:

| Plataforma | Ventajas | Desventajas |
|-----------|----------|-------------|
| **Ethereum (Sepolia testnet)** | Ecosistema más maduro, compatibilidad total con MetaMask y ethers.js, mayor cantidad de documentación y herramientas educativas | Costos de gas en mainnet (mitigado usando testnet para el prototipo) |
| **Polygon** | Menores costos de gas, compatibilidad EVM | Menor adopción en herramientas educativas, la testnet Mumbai tiene faucets menos confiables |
| **Hyperledger Fabric** | Permisionado, ideal para entornos empresariales | Curva de aprendizaje alta, no tiene testnet público accesible sin montar infraestructura propia |

Elegimos Sepolia porque para un proyecto académico que debe demostrar comprensión del ecosistema Ethereum estándar, la compatibilidad total con MetaMask y Remix IDE reduce la fricción técnica y permite concentrarnos en la lógica del caso en vez de pelear con la infraestructura.

### 3.3 ¿Por qué un oráculo simulado y no Chainlink?

Para el alcance de este proyecto (nivel básico según la pauta), un oráculo simulado —una función `onlyOracle` ejecutada manualmente desde una cuenta designada— es suficiente para demostrar el concepto. En producción, se integraría Chainlink Any API para consumir lecturas de medidores inteligentes certificados por la SEC. Esta decisión se justifica en que:

- Demuestra comprensión del rol del oráculo sin complejidad innecesaria.
- El foco de la evaluación está en el smart contract y la lógica P2P, no en la integración IoT real.
- La migración a Chainlink es un cambio puntual (reemplazar `onlyOracle` por `ChainlinkClient`), no un rediseño completo.

### 3.4 ¿Por qué un token ERC-20 propio y no ETH directo?

Usar ETH como unidad de energía directamente mezclaría dos conceptos: medio de pago y representación del activo físico (kWh). Separarlos en kWhToken (activo) + ETH (pago) permite:

- Trazabilidad independiente: puedo ver cuánta energía generó y vendió cada prosumidor sin confundirlo con sus pagos recibidos.
- Escalabilidad futura: el kWhToken podría listarse en exchanges descentralizados o usarse como colateral en DeFi.
- Claridad conceptual para el informe: demuestra comprensión del rol de los tokens más allá de criptomonedas.

---

## 4. Desarrollo

### A. Análisis de tecnologías con documentación técnica

#### Solidity ^0.8.20

Solidity es el lenguaje de smart contracts más adoptado del ecosistema Ethereum. La versión 0.8.20 introduce verificación de overflow/underflow por defecto, lo que elimina la necesidad de SafeMath y reduce la superficie de errores aritméticos. Para EnergyShare, aprovechamos:

- **Modificadores personalizados** (`onlyOracle`, `onlyActive`, `offerExists`) para encapsular reglas de acceso.
- **Estructuras** (`struct Offer`) para modelar el estado de cada transacción.
- **Mappings y arrays públicos** para transparencia on-chain.
- **Eventos** (`OfferPublished`, `DeliveryConfirmed`) para trazabilidad off-chain desde el frontend.

#### OpenZeppelin Contracts

Usamos la implementación estándar ERC-20 de OpenZeppelin como base para kWhToken. Esto es una práctica recomendada porque:

- La implementación de OpenZeppelin está auditada por múltiples firmas de seguridad (Trail of Bits, Consensys Diligence).
- Heredar `ERC20` y `Ownable` nos da funcionalidad estándar con ~10 líneas de código propio.
- Reduce el riesgo de bugs en funciones críticas como `transfer` y `balanceOf`.

#### ethers.js v5

Para el frontend elegimos ethers.js v5 sobre web3.js porque:

- Mejor soporte para TypeScript y documentación más clara.
- API más limpia para interactuar con MetaMask (`Web3Provider`).
- Menor tamaño de bundle (~500KB vs ~1MB de web3.js), relevante para cargar desde CDN.

#### MetaMask

MetaMask es el wallet más usado del ecosistema Ethereum (30+ millones de usuarios). Para el frontend funciona como:

- **Proveedor de llave privada:** el usuario firma transacciones sin exponer su clave.
- **Puente a Sepolia:** configuración automática de RPC si el usuario ya tiene la red agregada.
- **Experiencia familiar:** cualquier persona que haya usado DeFi reconoce el flujo de conectar wallet.

### B. Implementación de la tecnología

#### Arquitectura de contratos

```
┌──────────────────────┐       ┌───────────────────────────┐
│     kWhToken.sol      │       │      EnergyTrade.sol       │
│  (ERC-20 + Ownable)   │◄─────►│  - publishOffer()          │
│                       │ mint/ │  - acceptOffer() payable   │
│  - mint(to, amount)   │ burn  │  - confirmDelivery()       │
│  - burn(from, amount) │       │  - cancelOffer()           │
│  - setEnergyTrade()   │       │  - getActiveOffers()       │
└──────────────────────┘       │  - getHistory()            │
                                └───────────────────────────┘
```

**kWhToken.sol** (47 líneas de lógica propia):

- ERC-20 estándar con 18 decimales.
- `mint()` y `burn()` restringidos exclusivamente al contrato EnergyTrade.
- `setEnergyTradeContract()` permite acoplar el token al contrato de trading después del deploy (evita dependencia circular).

**EnergyTrade.sol** (110 líneas de lógica propia):

- Cada oferta se modela con la estructura `Offer`: vendedor, cantidad de kWh, precio unitario, total, comprador, estado activo, timestamps.
- `publishOffer(kWhAmount, pricePerKWh)`: el vendedor transfiere sus kWhToken al contrato (escrow). Se emite el evento `OfferPublished`.
- `acceptOffer(offerId)`: el comprador envía ETH exacto (`msg.value == totalPrice`). El ETH queda en el contrato. Se marca `buyer`.
- `confirmDelivery(offerId)`: solo el oráculo. Transfiere el ETH al vendedor y mintea los kWhToken al comprador (la energía se "entregó"). Se emite `DeliveryConfirmed`.
- `cancelOffer(offerId)`: el vendedor recupera sus kWhToken si nadie ha aceptado aún.
- `getActiveOffers()` y `getHistory(address)`: funciones de consulta para el frontend.

**Oráculo simulado:**

Una dirección Ethereum designada como `oracle` en el constructor del contrato. Solo esa dirección puede llamar a `confirmDelivery`. En una implementación real, esta función la dispararía un script que consulta la API de un medidor inteligente certificado. Para este prototipo, el rol lo ejecuta manualmente un miembro del equipo desde MetaMask.

#### Flujo completo de una transacción

```
1. ADMIN: mintea kWhToken al prosumidor (simula generación solar acreditada)
2. PROSUMIDOR: approve(EnergyTrade, cantidad) → autoriza al contrato a usar sus tokens
3. PROSUMIDOR: publishOffer(50 kWh, 0.0001 ETH/kWh) → tokens van a escrow
4. VECINO: acceptOffer(id, {value: 0.005 ETH}) → ETH va a escrow
5. ORACULO: confirmDelivery(id) → ETH → prosumidor, kWhToken → vecino
```

#### Frontend

Un solo archivo HTML autónomo (~300 líneas) con tres pestañas:

- **Mercado:** tabla de ofertas activas con botón "Comprar".
- **Publicar:** formulario con cantidad (kWh) y precio unitario (ETH/kWh). Maneja automáticamente el approve previo del token.
- **Historial:** lista de transacciones pasadas del usuario, indicando rol (vendedor/comprador) y estado (activa/liquidada/expirada).
- **Panel oracle:** visible solo si la wallet conectada es la dirección del oráculo.

Conexión con MetaMask mediante `window.ethereum`, ethers.js v5 desde CDN, y listeners para cambio de cuenta/red.

### C. Evaluación de la implementación

#### Lo que funciona

- Los contratos compilan sin errores en Remix IDE con Solidity 0.8.20 y OpenZeppelin importado.
- El flujo completo publicación → aceptación → confirmación → liquidación se ejecuta correctamente en Sepolia testnet.
- El frontend detecta automáticamente MetaMask, muestra balances y permite ejecutar todas las operaciones desde una interfaz simple.
- Las funciones de consulta (`getActiveOffers`, `getHistory`) permiten que cualquier persona audite el estado del contrato sin pagar gas.

#### Limitaciones actuales

1. **Oráculo centralizado:** en producción, la seguridad del sistema depende de que el oráculo no sea comprometido. Un oráculo descentralizado (Chainlink, múltiples validadores) reduciría este riesgo.
2. **Sin price discovery real:** el precio lo fija arbitrariamente el vendedor. Un AMM (automated market maker) como Uniswap daría eficiencia de mercado.
3. **Sin penalización por incumplimiento:** si el oráculo nunca confirma, el comprador queda con ETH bloqueado. Una mejora sería un timeout que devuelva los fondos automáticamente.
4. **Gas costs:** cada operación cuesta gas en Sepolia. En una L2 como Arbitrum o Polygon los costos serían viables para micro-transacciones de energía.
5. **Sin integración real con medidores IoT:** el proyecto demuestra el concepto con un oráculo manual. Conectar con hardware real requeriría certificación SEC y API del distribuidor.

---

## 5. Conclusión

EnergyShare demuestra que los smart contracts pueden resolver el problema de confianza en transacciones energéticas P2P sin necesidad de un intermediario tradicional. Los tres componentes del stack —token ERC-20, contrato de trading con escrow, y oráculo— cubren exactamente la triada que blockchain aporta a este caso de uso: representación digital del activo físico (kWhToken), reglas de negocio automatizadas e inmutables (EnergyTrade), y conexión verificable con el mundo real (oráculo).

El principal hallazgo del equipo fue que la barrera no es técnica sino regulatoria. La Ley 21.719 de protección de datos personales clasifica el consumo energético por hogar como dato personal —cualquier sistema que exponga lecturas de medidores en una blockchain pública enfrenta un dilema entre transparencia y privacidad. La solución probablemente requiera un modelo híbrido: ejecución on-chain con datos agregados o con zero-knowledge proofs que verifiquen la entrega sin revelar el consumo individual.

En términos de aprendizaje, el proyecto forzó al equipo a tomar decisiones reales de arquitectura que ningún ejercicio teórico plantea: ¿Solidity nativo u OpenZeppelin? ¿oráculo manual o Chainlink? ¿Ethereum o Polygon? Cada decisión obligó a evaluar trade-offs entre simplicidad, seguridad y viabilidad real, exactamente lo que un desarrollador blockchain enfrenta en la industria.

---

## 6. Bibliografía

- Buterin, V. (2014). *Ethereum: A Next-Generation Smart Contract and Decentralized Application Platform*. Ethereum Foundation. https://ethereum.org/en/whitepaper/
- Congreso Nacional de Chile. (2015). *Ley 21.118: Modifica la ley general de servicios eléctricos en materia de generación distribuida*. Diario Oficial de la República de Chile. https://www.bcn.cl/leychile/navegar?idNorma=1083481
- Congreso Nacional de Chile. (2024). *Ley 21.719: Protección de datos personales*. Diario Oficial de la República de Chile. https://www.bcn.cl/leychile/navegar?idNorma=1207526
- Congreso Nacional de Chile. (2023). *Ley 21.521: Ley Fintec*. Diario Oficial de la República de Chile. https://www.bcn.cl/leychile/navegar?idNorma=1187403
- Nakamoto, S. (2008). *Bitcoin: A Peer-to-Peer Electronic Cash System*. https://bitcoin.org/bitcoin.pdf
- OpenZeppelin. (2023). *Contracts 5.0 Documentation*. https://docs.openzeppelin.com/contracts/5.x/
- Wood, G. (2014). *Ethereum: A Secure Decentralised Generalised Transaction Ledger*. Ethereum Foundation. https://ethereum.github.io/yellowpaper/paper.pdf

---

## 7. Declaración de Autoría

El equipo declara que el presente informe ha sido desarrollado con al menos un 80% de inteligencia humana. Se utilizó inteligencia artificial (Claude, ChatGPT y asistentes de código) como herramienta de apoyo para:

- Iteración de versiones iniciales de los smart contracts (sugerencias de sintaxis y estructura).
- Generación del esqueleto HTML/CSS del frontend (la lógica de conexión con los contratos fue programada manualmente).
- Corrección de estilo y formato del informe (el contenido técnico, las decisiones de arquitectura y el análisis normativo son trabajo original del equipo).

Ninguna sección del informe fue generada íntegramente por IA sin revisión y edición humana sustancial.

---

*EnergyShare — BCY0010 Fundamentos de Blockchain, Duoc UC, 2026.*