# Pitch NABC — EnergyShare (5 minutos)

## 🎯 Estructura

| Bloque | Tiempo | Quién |
|--------|--------|-------|
| N — Need | 1:00 | Integrante 1 |
| A — Approach | 1:30 | Integrante 2 |
| B — Benefit | 1:00 | Integrante 3 |
| C — Competition | 0:45 | Integrante 1 |
| Demo rápida / cierre | 0:45 | Integrante 2 |

---

## N — NEED (1 minuto)

"En Chile hay más de 20.000 hogares con paneles solares gracias a la Ley de Netbilling. Pero cuando generan más energía de la que consumen, ¿qué pasa con el excedente? Se inyecta a la red y la distribuidora lo compra a precio regulado. El problema es que ese precio es bajísimo — a veces un tercio de lo que el vecino paga por esa misma energía."

"Imagínense esto: mi casa genera 100 kWh extra este mes. La distribuidora me paga $50 por ese excedente. Mi vecino, al mismo tiempo, le paga $150 a la distribuidora por esos mismos 100 kWh. La diferencia de $100 se la queda un intermediario que no generó ni consumió nada."

"El problema real no es técnico — es de confianza. ¿Cómo hago para venderle directo a mi vecino sin que él tema que no le entrego la energía, y sin que yo tema que no me paga? Necesitamos un sistema donde las reglas sean transparentes, automáticas y no dependan de que confiemos en un tercero."

---

## A — APPROACH (1:30)

"EnergyShare es una plataforma P2P que corre sobre Ethereum. Tres componentes: token, contrato de trading y oráculo."

**[Mostrar diagrama de arquitectura]**

"Primero, el **kWhToken**. Es un token ERC-20 estándar donde 1 token equivale a 1 kWh de energía solar generada. Cuando un prosumidor acredita su generación, recibe estos tokens. Funciona como un certificado digital de la energía que produjo."

"Segundo, el **EnergyTrade**, que es el cerebro. Cualquier vecino publica una oferta: 'tengo 50 kWh a 0.0001 ETH cada uno'. Los tokens quedan bloqueados en el contrato como garantía. Otro vecino ve la oferta y la acepta — el pago en ETH también queda bloqueado. Nadie puede tomar la plata ni los tokens todavía."

"Tercero, el **oráculo**. Es una entidad que confirma que la energía realmente se entregó. En el prototipo lo simulamos, pero en producción sería un medidor inteligente certificado. Solo cuando el oráculo confirma, el smart contract libera todo automáticamente: el ETH va al vendedor, los tokens de energía van al comprador. Todo en una transacción atómica."

"El frontend es una página web que se conecta con MetaMask. Publicás tu oferta en dos clicks, comprás energía en dos clicks. Sin instalar nada. Y lo probamos en Sepolia, la testnet de Ethereum."

---

## B — BENEFIT (1:00)

"¿Qué ganamos con esto?"

"**Transparencia absoluta.** Cada oferta, cada compra, cada liquidación queda grabada en un libro que nadie puede borrar ni modificar. Si hay una disputa — 'yo pagué y no recibí' o 'yo entregué y no me pagaron' — la blockchain tiene la respuesta, no la palabra de un call center."

"**Automatización sin intermediario.** El contrato inteligente reemplaza al departamento de liquidaciones de la distribuidora. No hay un humano decidiendo cuándo se libera un pago. Las reglas están en el código y se ejecutan solas."

"**Mejor precio para ambos.** El prosumidor vende más caro de lo que le paga la distribuidora. El vecino compra más barato de lo que le cobra la distribuidora. Los dos ganan. El único que pierde es el spread del intermediario."

"Y esto escala a comunidades energéticas completas, donde un barrio con 50 casas con paneles se convierte en su propio mercado eléctrico."

---

## C — COMPETITION (0:45)

"¿Por qué blockchain y no una app normal con base de datos?"

"Ya existen plataformas de energy trading centralizadas — Power Ledger en Australia, Piclo en UK. El problema es que siguen necesitando un operador central que todos deben confiar. Si el operador cambia las reglas, o tiene un bug, o quiebra, el mercado colapsa."

"Con blockchain, el código es ley — literalmente. Las reglas están escritas en un contrato que es público, verificable y que nadie puede modificar unilateralmente después del deploy. No necesitás confiar en EnergyShare como empresa: necesitás confiar en las matemáticas."

"Además, Ethereum es la red con más desarrolladores, más herramientas y más auditorías de seguridad del ecosistema. Elegimos Solidity porque es el lenguaje mejor documentado para smart contracts, y Sepolia porque cualquier persona con MetaMask puede interactuar sin configurar nada extra."

---

## 🖥️ Demo rápida / Cierre (0:45)

**[Mostrar pantalla con frontend en vivo o capturas]**

"Acá vemos el marketplace: tres ofertas activas de vecinos vendiendo excedentes. Voy a Metamask, acepto una, confirmo con el oráculo — y en tiempo real vemos cómo el ETH se mueve al vendedor y los tokens de energía llegan al comprador."

"EnergyShare no es solo un proyecto universitario — es un modelo de cómo la generación distribuida puede convertirse en un mercado real, eficiente y justo, usando tecnología que ya existe y que cualquiera puede auditar."

"Gracias. Quedamos atentos a sus preguntas."

---

## 📋 Posibles preguntas del docente (preparar respuestas)

### EA1 — Fundamentos

**"¿Cómo resuelve blockchain el problema del doble gasto en tu caso?"**
→ El kWhToken no se puede gastar dos veces porque ERC-20 mantiene un mapping de balances. Cuando publicás una oferta, los tokens se queman del balance del vendedor. Si intentara publicar otra oferta con los mismos tokens, la transacción revertiría porque `burn()` falla por fondos insuficientes.

**"¿Qué rol juega la firma digital en tu plataforma?"**
→ Cada acción (publicar, comprar, confirmar) requiere firma con la llave privada desde MetaMask. Esto garantiza autenticidad (sé que fuiste vos) y no repudio (no podés decir que no fuiste vos). La firma ECDSA de Ethereum asegura ambas propiedades.

### EA2 — Smart Contracts y DeFi

**"¿Por qué usaste un token ERC-20 en vez de solo ETH?"**
→ Separar el activo (kWh) del medio de pago (ETH) permite trazabilidad independiente y escalar a funcionalidades DeFi futuras — por ejemplo, que un prosumidor pida un préstamo usando sus kWhToken como colateral en Aave.

**"¿Cómo asegurás que el oráculo no mienta?"**
→ En el prototipo, confiamos en el oráculo porque está bajo nuestro control para la demo. En producción, usaríamos un oráculo descentralizado (Chainlink con múltiples nodos) o un esquema de stake donde el oráculo deposita garantía que pierde si reporta datos falsos.

### EA3 — Normativa y casos de uso

**"¿Qué pasa con la Ley 21.719 de protección de datos?"**
→ El consumo energético por hogar es dato personal. Publicar ofertas en blockchain expone que 'la dirección 0x123 vendió 50 kWh el martes'. Esto es un dilema real. La solución sería usar zero-knowledge proofs: el oráculo prueba que la energía se entregó sin revelar cuánto consumió cada hogar.

**"¿El sector eléctrico es infraestructura crítica? ¿Cómo afecta tu solución?"**
→ Sí, la Ley 21.663 clasifica el sector eléctrico como infraestructura crítica. Cualquier sistema que opere sobre esta infraestructura debe garantizar disponibilidad y resiliencia. Un smart contract en Ethereum es inherentemente resistente a censura y tiene 100% de uptime — irónicamente, más que muchos sistemas centralizados de las distribuidoras.