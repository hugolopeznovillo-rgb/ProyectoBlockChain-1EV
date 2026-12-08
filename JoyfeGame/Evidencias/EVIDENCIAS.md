# Evidencias — JoyfeGame

Documento de evidencias. Cada `[F-n]` de la rúbrica tiene aquí su captura incrustada y su fila de TX.
Las imágenes se suben a esta misma carpeta `Evidencias/` con el nombre indicado; el markdown las muestra automáticamente.

> **Estado:** los tres contratos compilan limpio (0 errores / 0 warnings) y el flujo completo está validado en Remix VM
> (ver §11). Falta sustituir cada imagen por la captura real en **Sepolia/Amoy** con la cuenta del alumno.

---

## Índice

| Código | Requisito | Captura | TX |
|---|---|---|---|
| F-1 | Solo JoyfeGame puede mintear | `F-01_mint_no_autorizado.png` | N/A (revert) |
| F-1 | Mint correcto desde JoyfeGame | `F-01b_mint_autorizado.png` | pendiente |
| F-2 | Permitir / banear en la whitelist | `F-02_whitelist_permitir_banear.png` | pendiente |
| F-3 | Alta y baneo desde JoyfeGame | `F-03_game_alta_ban.png` | pendiente |
| F-4 | Registro con alias (y rechazo) | `F-04_registro_jugador.png` | pendiente |
| F-5 | Swap ETH→JOY | `F-05_swap.png` | pendiente |
| F-6 | Catálogo de ítems | `F-06_catalogo.png` | pendiente |
| F-7 | Comprar ítem con JOY | `F-07_comprar_item.png` | pendiente |
| F-8 | Perfil e inventario | `F-08_perfil_inventario.png` | N/A (view) |
| F-9 | Retirada automática de ETH | `F-09_retirada_automatica.png` | pendiente |
| F-10 | Funcionalidad libre: regalar ítem | `F-10_funcionalidad_libre.png` | pendiente |

---

## F-1 · Solo JoyfeGame puede mintear JOY

**Qué demuestra:** `JoyfeToken.mint` está protegido por el modificador `onlyMinter`; cualquier otra cuenta revierte con `NotMinter(address)`.

**Cómo hacer la captura:** con la cuenta `NO_AUTORIZADA` (no la del owner ni el contrato) ejecutar en Remix
`JoyfeToken.mint(<su propia address>, 1000000000000000000)`. Debe aparecer en rojo el revert.
Capturar el terminal de Remix con la cuenta activa visible y el panel *Error provided by the contract: NotMinter*.

![F-01 mint no autorizado](F-01_mint_no_autorizado.png)

**Segunda captura (mint autorizado):** el mint correcto lo ejecuta el contrato JoyfeGame dentro de `comprarJoy()`.
Capturar el `decoded output` del swap y `totalSupply` del token antes/después.

![F-01b mint autorizado](F-01b_mint_autorizado.png)

---

## F-2 · Whitelist: permitir, banear y consultar

**Qué demuestra:** `JoyfeWhitelist.permitir` y `banear` (modificador `onlyOwnerOrJuego`), el enum `Estado`
(`SinRegistrar` / `Permitida` / `Baneada`) y las consultas `isAllowed` / `isBanned` / `estadoDe`.

**Cómo hacer la captura:** con `OWNER`, en este orden, en el terminal de Remix:
1. `permitir(0xJUGADOR1)` → evento `DireccionPermitida`
2. `isAllowed(0xJUGADOR1)` → `true`
3. `banear(0xJUGADOR1)` → evento `DireccionBaneada`
4. `isAllowed(0xJUGADOR1)` → `false` y `isBanned(0xJUGADOR1)` → `true`
5. `permitir(0xJUGADOR1)` → **revierte** con `CuentaBaneada(address)` (una baneada no se permite sin desbanear)

![F-02 whitelist permitir y banear](F-02_whitelist_permitir_banear.png)

---

## F-3 · Alta y baneo de jugadores desde JoyfeGame

**Qué demuestra:** `JoyfeGame` es el punto de entrada: `permitirJugador` / `banearJugador` (solo owner)
llaman internamente a `JoyfeWhitelist.permitir` / `banear`. Se ve la llamada cruzada entre contratos.

**Cómo hacer la captura:** `OWNER` ejecuta `JoyfeGame.permitirJugador(0xJUGADOR1)` y luego consulta
`JoyfeWhitelist.isAllowed(0xJUGADOR1)` → `true`. Después `JoyfeGame.banearJugador(0xJUGADOR1)` y
`isBanned` → `true`. Capturar ambas TX y los eventos `JugadorPermitido` / `JugadorBaneadoEvent`.

![F-03 alta y baneo desde JoyfeGame](F-03_game_alta_ban.png)

---

## F-4 · Registro de jugador con alias

**Qué demuestra:** `registrar(string nick)` guarda un `struct Jugador { nick, fechaAlta, itemsComprados, nivel }`,
exige `whitelist.isAllowed` y `!isBanned`, y no admite datos personales.

**Cómo hacer la captura:** con `JUGADOR1` (previamente permitido) ejecutar `JoyfeGame.registrar("neo")`.
Capturar el evento `JugadorRegistrado(address indexed jugador, string nick, uint64 fechaAlta)` y
`getPerfil(0xJUGADOR1)` → `("neo", <timestamp>, 0, 1, true)`.

**Rechazo:** con `NO_AUTORIZADA` ejecutar `registrar("trinity")` → revierte con `NoPermitido(address)`.
Y con un jugador baneado → `JugadorBaneado(address)`.

![F-04 registro de jugador](F-04_registro_jugador.png)

![F-04b registro rechazado](F-04b_registro_rechazado.png)

---

## F-5 · Swap ETH→JOY

**Qué demuestra:** `comprarJoy()` es `payable`; el tipo de cambio fijo `tipoCambio` (1000 JOY por 1 ETH)
está definido en el contrato. El contrato mintea los JOY al jugador llamando a `JoyfeToken.mint`.

**Cómo hacer la captura:** con `JUGADOR1` registrado, en Remix rellenar el campo **Value** con `0.005 ether`
y ejecutar `comprarJoy()`. Capturar: el campo Value visible, el evento
`SwapRealizado(jugador, 5000000000000000, 5000000000000000000)` y el balance JOY del jugador antes/después.

![F-05 swap ETH a JOY](F-05_swap.png)

---

## F-6 · Catálogo de ítems

**Qué demuestra:** `crearItem(nombre, precio, stock)` (solo owner) crea un `struct Item` y `setItemActivo`
lo activa o desactiva. Los intentos desde una cuenta que no es owner revierten con `NotOwner(address)`.

**Cómo hacer la captura:** con `OWNER`:
1. `crearItem("Espada", 100000000000000000000, 10)` → evento `ItemCreado(0, "Espada", 100e18, 10)`
2. `setItemActivo(0, false)` → evento `ItemEstadoCambiado(0, false)`
3. `setItemActivo(0, true)` → evento `ItemEstadoCambiado(0, true)`
4. `getItem(0)` → `("Espada", 100e18, 10, true)`

**Extra:** con `JUGADOR1` ejecutar `crearItem(...)` → revierte con `NotOwner(address)`.

![F-06 catálogo de ítems](F-06_catalogo.png)

---

## F-7 · Comprar un ítem con JOY

**Qué demuestra:** `comprarItem(itemId)` descuenta stock, incrementa `itemsComprados`, añade el ítem al
inventario y cobra con `transferFrom` (por eso hace falta `approve` previo a JoyfeGame). El JOY va al owner.

**Cómo hacer la captura (tres TX en la misma imagen):**
0. Con `JUGADOR1`: swap de `0.1 ether` → **100 JOY** (los 15 JOY de F-5/F-9 no llegan para la Espada de 100 JOY;
   este swap supera el umbral y retira el ETH al owner, es el comportamiento esperado)
1. Con `JUGADOR1`: `JoyfeToken.approve(0xJoyfeGame, 100000000000000000000)` → evento `Approval`
2. Con `JUGADOR1`: `JoyfeGame.comprarItem(0)` → evento `ItemComprado(jugador, 0, 100e18, 9)`
3. `getItem(0)` → stock `9`; balance JOY del jugador reducido en 100 (quedan 15 JOY).

**Extra:** comprar sin `approve` revierte con `AllowanceInsuficiente(...)`; comprar un ítem desactivado
revierte con `ItemNoActivo(0)`; sin stock, `SinStock(0)`.

![F-07 comprar ítem](F-07_comprar_item.png)

---

## F-8 · Consultar perfil e inventario

**Qué demuestra:** `getPerfil(address)` y `getInventario(address)` (y `cantidadDeItem`) son `view` y
devuelven los datos del jugador y su inventario a partir de su address.

**Cómo hacer la captura:** llamar `getPerfil(0xJUGADOR1)` y `getInventario(0xJUGADOR1)`.
Debe verse el `decoded output` desplegado: `"neo"`, fecha, `itemsComprados`, `nivel`, `registrado = true`
y los arrays `itemIds = [0]`, `cantidades = [1]`.

![F-08 perfil e inventario](F-08_perfil_inventario.png)

---

## F-9 · Retirada automática de ETH (sin herramientas externas)

**Qué demuestra:** `JoyfeGame` acumula el ETH de los swaps y, **en el mismo instante en que lo recibe**
(dentro de `comprarJoy()` y en el `receive()`), comprueba `address(this).balance >= umbralRetirada` y envía
**todo** el saldo al `owner` con `call`. No hay función de retiro, ni oráculo, ni script, ni keeper.

**Cómo hacer la captura (lo más importante del proyecto):**
1. Anotar el balance ETH del contrato y del `OWNER` **antes**.
2. Con `JUGADOR1`: swap de `0.005 ether` (por debajo del umbral de 0.01) → el ETH **se queda** en el contrato.
   Captura `F-09b`: contrato con 0.005 ETH, owner sin cambios, **ningún** evento de retirada.
3. Con `JUGADOR1`: swap de `0.01 ether` → el saldo alcanza el umbral y se dispara la retirada.
   Capturar: balance del contrato = **0**, balance del owner **+0.015 ETH**, evento
   `FondosRetirados(owner, 15000000000000000)` y el hash de la TX.
4. Que se vea claramente que **nadie llamó a ninguna función de retiro**: solo el swap.

![F-09 retirada automática](F-09_retirada_automatica.png)

![F-09b umbral no alcanzado](F-09b_umbral_no_alcanzado.png)

---

## F-10 · Funcionalidad libre: regalar ítems entre jugadores

**Qué demuestra:** `regalarItem(itemId, destinatario)` permite a un jugador registrado y no baneado
transferir una unidad de su inventario a otro jugador registrado, actualizando ambos inventarios y
emitiendo `ItemRegalado(de, para, itemId)`. Refuerza el carácter social del juego sin tocar el ERC-20.

**Cómo hacer la captura:** con `JUGADOR1` (dueño de la Espada) y `JUGADOR2` registrado:
1. `JoyfeGame.regalarItem(0, 0xJUGADOR2)` → evento `ItemRegalado`
2. `getInventario(0xJUGADOR2)` → `itemIds = [0]`, `cantidades = [1]`
3. `getInventario(0xJUGADOR1)` → sin la Espada

**Extra:** regalar un ítem que no se tiene revierte con `ItemNoEnInventario(0)`.

![F-10 funcionalidad libre](F-10_funcionalidad_libre.png)

---

## 11. Validación técnica del flujo (previa al despliegue en testnet)

Ejecución completa en Remix VM con los tres contratos compilados sin errores ni warnings:

| # | Paso | Resultado |
|---|---|---|
| 1 | Desplegar `JoyfeToken` | OK |
| 2 | Desplegar `JoyfeWhitelist` | OK |
| 3 | Desplegar `JoyfeGame(token, whitelist, 1e16, 1e21)` | OK — `umbralRetirada = 0.01 ETH`, `tipoCambio = 1000 JOY/ETH` |
| 4 | `JoyfeToken.setMinter(JoyfeGame)` | OK |
| 5 | `JoyfeWhitelist.setJuego(JoyfeGame)` | OK |
| 6 | `permitirJugador` + `registrar("neo")` | OK — perfil `neo`, nivel 1 |
| 7 | `crearItem("Espada", 100e18, 10)` | OK — item 0 |
| 8 | Swap 0.005 ETH | OK — **sin** retirada, contrato retiene 0.005 ETH |
| 9 | Swap 0.01 ETH | OK — **retirada automática**: contrato a 0, owner +0.015 ETH |
| 10 | `approve` + `comprarItem(0)` | OK — stock 10 → 9, inventario `[0] → [1]` |
| 11 | `getPerfil` / `getInventario` | OK |

Balances finales: contrato `0.0 ETH` (no queda ETH), owner `+0.115 ETH`, jugador `15 JOY`
(115 minteados − 100 pagados por la Espada), stock de la Espada `9`.

Casos negativos verificados como revert: mint desde cuenta no autorizada (`NotMinter`),
registro desde address no permitida (`NoPermitido`), compra sin allowance (`AllowanceInsuficiente`),
ítem inexistente (`ItemNoExiste`).

---

## 12. Checklist antes de entregar

- [ ] Sustituir cada imagen de este documento por la captura real en Sepolia/Amoy.
- [ ] Rellenar `DATOS.md` con red, EOA del owner, 3 addresses, 3 enlaces de verificación y los TX hashes.
- [ ] Verificar los 3 contratos en Etherscan/Polygonscan.
- [ ] Borrar los archivos temporales `Contracts/_probe_*.sol`, `Contracts/FlujoHarness.sol` y `scripts/probe_reverts.js`.
- [ ] `README.md` redactado con palabras propias (explicando la retirada automática y F-10).
- [ ] Repositorio accesible para el usuario `jps80`.
