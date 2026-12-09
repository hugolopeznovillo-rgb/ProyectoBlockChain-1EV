# Defensa de JoyfeGame

## Regla para encontrar cualquier función

En VS Code, pulsa **Ctrl+P** para abrir uno de los tres contratos. Ya dentro, pulsa **Ctrl+Shift+O** y escribe el nombre de la función. Cada fila enlaza directamente al lugar que puedes mostrar.

| Si te preguntan por… | Empieza aquí | Qué debes poder localizar |
|---|---|---|
| F-1 · Quién emite JOY | [`JoyfeToken.mint`](Contracts/JoyfeToken.sol#L134) | `onlyMinter`, la dirección `minter`, el evento `Transfer` desde cero y `setMinter`. |
| F-2 · Qué significa estar baneado | [`JoyfeWhitelist.permitir`](Contracts/JoyfeWhitelist.sol#L99) | El enum y el recorrido `SinRegistrar → Permitida → Baneada`. `desbanear` vuelve a `SinRegistrar`. |
| F-3 · Cómo se llaman dos contratos | [`JoyfeGame.permitirJugador`](Contracts/JoyfeGame.sol#L173) | El owner llama a Game. Whitelist ve a Game como `msg.sender`, por eso necesita `setJuego`. |
| F-4 · Qué se guarda en el registro | [`JoyfeGame.registrar`](Contracts/JoyfeGame.sol#L229) | Validaciones de alias y whitelist, escritura en `_jugadores` y evento. Un baneado encuentra primero `NoPermitido`. |
| F-5 · De dónde salen los JOY | [`JoyfeGame.comprarJoy`](Contracts/JoyfeGame.sol#L242) | `msg.value` en wei, multiplicación por la tasa, división por `1 ether` y `token.mint`. |
| F-6 · Quién administra el catálogo | [`JoyfeGame.crearItem`](Contracts/JoyfeGame.sol#L190) | `onlyOwner`, el ID asignado por `totalItems`, el `struct Item` y `setItemActivo`. |
| F-7 · Para qué sirve `approve` | [`JoyfeGame.comprarItem`](Contracts/JoyfeGame.sol#L253) | El jugador autoriza un importe. Game gasta ese importe con `transferFrom` y el owner recibe los JOY. Un revert revierte también el stock. |
| F-8 · Cómo se consulta un inventario | [`JoyfeGame.getInventario`](Contracts/JoyfeGame.sol#L331) | La lista de IDs y el mapping de cantidades. El perfil se obtiene con `getPerfil`. |
| F-9 · Cuándo sale el ETH | [`JoyfeGame._retirarSiAlcanzaUmbral`](Contracts/JoyfeGame.sol#L295) | `address(this).balance`, comparación, llamada al owner, comprobación de éxito y evento. Se ejecuta desde `comprarJoy` o `receive`. |
| F-10 · Qué cambia al regalar | [`JoyfeGame.regalarItem`](Contracts/JoyfeGame.sol#L272) | Se resta una unidad al emisor y se añade al destinatario. El stock del catálogo y los saldos JOY se mantienen. |

## Orden para la demo

1. Abre [DATOS.md](DATOS.md) y muestra las tres direcciones. En Remix, abre cada instancia compilada con **At Address** y confirma que la red es Sepolia.
2. Usa el owner **A**, el comprador **B** y una cuenta **C** para los rechazos. Añade un segundo jugador **D** para el regalo. Configura los cuatro parámetros indicados en DATOS y consulta `minter()`, `juego()`, `umbralRetirada()` y `tipoCambio()`.
3. Prueba los estados de C directamente en Whitelist. Si la dejas baneada, desbanéala antes de reutilizarla para aislar el baneo de Game. Desde Game, permite a B y D y banea a C. Registra a B y D con alias ficticios y comprueba el rechazo de C.
4. Con B, intercambia **0,0006 ETH** por **0,6 JOY** partiendo de saldo ETH cero en Game. Reutiliza el swap como F-5 y como primer estado de F-9. El segundo swap, de **0,0004 ETH**, alcanza exactamente **0,001 ETH** y envía el acumulado al owner. Si ya hay ETH, consulta primero el saldo y ajusta los importes.
5. Con A, crea un ítem con precio **200000000000000000** (0,2 JOY) y stock **3**. Desactívalo y actívalo. Con B, aprueba ese importe a Game, compra por el ID que emitió `ItemCreado` y comprueba el stock **2**. Deja **Value** en 0 para las llamadas no pagaderas.
6. Consulta perfil e inventario de B. Regala el ítem de B a D, vuelve a consultar ambos inventarios y guarda capturas con la cuenta, la función y el resultado. Copia los hashes completos a DATOS.

## Preguntas para practicar sin leer

- ¿Por qué 0,0006 ETH producen 0,6 JOY? Señala dónde están los 18 decimales y haz la cuenta.
- ¿Por qué un mint directo falla aunque lo haga el owner? Abre `onlyMinter` y distingue owner de minter.
- ¿Qué sucede si falla `transferFrom`? Sigue desde `comprarItem` hasta el token y explica la atomicidad.
- ¿Por qué el segundo swap retira los dos ingresos? Señala cuándo `msg.value` ya forma parte del saldo.
- ¿Qué cambió en cada inventario tras el regalo? Explica por qué el contador de compras no se incrementa.
- ¿Qué limitación tiene la versión desplegada? Si se agota y se vuelve a adquirir el mismo ítem, `_anadirAlInventario` vuelve a guardar su ID. La cantidad del mapping sigue siendo correcta, pero `getInventario` puede mostrarlo repetido. Una corrección requiere desplegar una nueva versión de Game.

Para tu README, redacta con tus palabras qué hace cada contrato, cómo se autorizan sus llamadas, en qué punto se ejecuta la retirada (umbral de producción de 10 ETH) y por qué añadiste el regalo de ítems.
