# Guía de capturas (Evidencias) — JoyfeGame

> **Importante:** las capturas no se pueden generar automáticamente. Deben hacerse sobre **tu despliegue real** en Sepolia/Amoy. Este documento es el protocolo exacto para que cada `[F-n]` puntúe (un requisito sin captura = 0 puntos).
>
> **Antes de empezar:** los tres `.sol` de `Contracts/` están todavía vacíos (esqueletos). Implementa y despliega primero; sin contratos funcionando no hay nada que capturar.

---

## 0. Preparación (una sola vez)

1. **Cuentas en MetaMask** (red Sepolia o Amoy). Renómbralas para que se vean claras en las capturas:
   - `OWNER` → despliega todo. Es el owner y quien recibe el ETH.
   - `GAME` → **no** es una cuenta de MetaMask: es la dirección del contrato JoyfeGame.
   - `JUGADOR1` (`neo`) → jugador de pruebas.
   - `NO_AUTORIZADA` → cuenta que nunca se autoriza (para F-1 y F-4).
2. **Fondos**: pide ETH de faucet a `OWNER` y `JUGADOR1` (0.05–0.1 ETH es suficiente).
3. **Despliegue** en el orden: JoyfeToken → JoyfeWhitelist → JoyfeGame(token, whitelist, umbral) → `setMinter(JoyfeGame)` en el token y `setGame(JoyfeGame)` en la whitelist.
4. **Verifica los 3 contratos** en Etherscan/Polygonscan (Remix: plugin *Contract Verification* o pestaña *Verify* del explorador). Guarda los 3 enlaces.
5. **Regla de oro de las capturas:** cada PNG debe mostrar **a la vez** (a) el selector de cuenta de MetaMask con el nombre/address, (b) la función de Remix con sus parámetros, (c) el resultado (`decoded output`, `transact to ...`, o el revert en rojo), y (d) el hash de la TX si es una escritura. No recortes la address ni el mensaje de error.

---

## 1. Lista de capturas obligatorias

> **Nota de coherencia (tipo de cambio y JOY necesarios):** `tipoCambio = 1000 JOY/ETH`, así que los swaps
> de F-5 (`0.005 ETH` → **5 JOY**) y F-9b (`0.005 ETH` → 5 JOY) y F-9 (`0.01 ETH` → 10 JOY) suman solo
> **15 JOY**, insuficientes para la Espada de **100 JOY**. Antes de F-7 haz **un swap extra de `0.1 ETH`
> → 100 JOY** (ese swap también dispara la retirada automática, es correcto: el ETH va al `OWNER` y los JOY
> se mintean igual). Total: `0.115 ETH` aportados → `115 JOY` → pagas 100 y te quedan **15 JOY**.
> Por eso `JUGADOR1` necesita ~**0.12 ETH** (más gas). Alternativa: crear la Espada con precio `10e18`.

Guarda cada archivo en `Evidencias/` **con este nombre exacto**.

| Archivo | Qué hacer (cuenta) | Qué debe verse en la captura | TX para DATOS.md |
|---|---|---|---|
| `F-01_mint_no_autorizado.png` | `NO_AUTORIZADA` llama `JoyfeToken.mint(NO_AUTORIZADA, 1e18)` | Revert en rojo en Remix: `OnlyMinter` / "caller is not the minter". Muestra también la cuenta activa. | El intento fallido **no genera TX**: pon `N/A (revert)` y adjunta además `F-01b_mint_autorizado.png` (mint desde JoyfeGame vía swap) cuyo hash sí va en DATOS.md |
| `F-01b_mint_autorizado.png` | Mint correcto (lo hace JoyfeGame al hacer swap, o `setMinter` + mint) | `decoded output` OK y `totalSupply` de JOY aumentando | hash del swap/mint |
| `F-02_whitelist_permitir_banear.png` | `OWNER`: `permitir(JUGADOR1)` → luego `banear(JUGADOR1)` → luego `isAllowed` / `isBanned` | Las 3 llamadas seguidas en el terminal de Remix + el valor devuelto (`true`/`false`). Añade `F-02b` con el intento de `permitir` sobre una dirección baneada revertido. | hash de `permitir` y de `banear` |
| `F-03_game_alta_ban.png` | `OWNER`: `JoyfeGame.altaJugador(JUGADOR1)` y `JoyfeGame.banearJugador(JUGADOR1)` | Revert/OK + comprobar en el JoyfeWhitelist (`isAllowed(JUGADOR1)`) que el cambio se propagó | hash de cada llamada |
| `F-04_registro_jugador.png` | `JUGADOR1` (permitido): `registrar("neo")` | `ItemRegistrado`/`JugadorRegistrado` en el log + `decoded output`. **Segunda captura `F-04b_registro_rechazado.png`**: `NO_AUTORIZADA` intenta `registrar("trinity")` y revierte. | hash del registro OK |
| `F-05_swap.png` | `JUGADOR1`: `comprarJoy()` enviando **value** `0.005 ETH` | El campo *Value* de Remix visible + JOY recibidos (balance antes/después) + evento `SwapRealizado` con el tipo de cambio | hash del swap |
| `F-06_catalogo.png` | `OWNER`: `crearItem("Espada", 100e18, 10)` → `setItemActivo(0, false)` → `setItemActivo(0, true)` | Los 3 pasos + `getItem(0)` mostrando nombre/precio/stock/activo. Añade el intento de crear ítem desde `JUGADOR1` revertido (`F-06b`). | hash de crear y de cada activación |
| `F-07_comprar_item.png` | `JUGADOR1`: primero un swap de `0.1 ETH` → 100 JOY, luego `JoyfeToken.approve(JoyfeGame, 100e18)` y `JoyfeGame.comprarItem(0)` | **Las TX juntas** (swap + approve + compra) + `getItem(0)` con el stock bajado + balance JOY descontado + evento `ItemComprado` | hash del swap, de approve y de compra |
| `F-08_perfil_inventario.png` | Cualquiera (solo lectura): `getPerfil(JUGADOR1)` y `getInventario(JUGADOR1)` | `decoded output` desplegado con alias, fecha, nº de ítems e inventario | No genera TX → `N/A (view)` |
| `F-09_retirada_automatica.png` | `JUGADOR1` hace un swap que **supere el umbral** | **(a)** balance ETH del contrato = 0 **antes y después**, **(b)** balance ETH del `OWNER` aumentando, **(c)** el evento `FondosRetirados`/`EthEnviadoAlOwner` en el log, **(d)** hash de la TX. **Nadie llama a ninguna función de retiro.** | hash del swap que dispara la retirada |
| `F-09b_umbral_no_alcanzado.png` (recomendada) | Un swap **por debajo** del umbral | El ETH se queda en el contrato (balance > 0), demostrando que la retirada depende del umbral | hash del swap |
| `F-10_funcionalidad_libre.png` | La función que hayas añadido (p. ej. `subirNivel` gastando JOY) | Llamada OK + efecto visible en `getPerfil` + evento | hash |

Capturas **extra que suben nota** (calidad/despliegue, 63 pts):

| Archivo | Contenido |
|---|---|
| `D-01_despliegue_token.png` | Remix con el constructor del token y la TX de despliegue |
| `D-02_despliegue_whitelist.png` | Ídem whitelist |
| `D-03_despliegue_game.png` | Constructor de JoyfeGame con las 3 direcciones (token, whitelist, umbral) visibles |
| `D-04_setminter_setgame.png` | Las TX de autorización cruzada |
| `D-05_verificacion_token.png` | Etherscan: pestaña *Contract* con el código verificado + address |
| `D-06_verificacion_whitelist.png` | Ídem |
| `D-07_verificacion_game.png` | Ídem |
| `D-08_owner_y_balances.png` | `owner()` de los tres contratos + balances finales |

---

## 2. Cómo obtener los TX hashes

- **Remix**: al enviar una TX, el terminal muestra `[blocknumber] transaction hash: 0x...`. Copia el hash completo.
- **Explorador**: `https://sepolia.etherscan.io/tx/0x...` o `https://amoy.polygonscan.com/tx/0x...`.
- Los `revert` **no** producen hash: en DATOS.md escribe `N/A (revert)` y referencia la captura; para cumplir la plantilla usa el hash de la TX correcta relacionada.

## 3. Consejos para que no te pongan 0

1. Nombra el archivo **empezando por el código** (`F-05_swap.png`). Un requisito sin captura puntúa 0.
2. Que se lea la **address** en cada captura (cuenta activa de MetaMask o `msg.sender` en el evento). Sin address no se demuestra nada.
3. Usa el **terminal de Remix entero**, no solo el popup de MetaMask: el popup no prueba la llamada.
4. Antes de la captura, haz la operación dos veces si hace falta (la primera puede fallar por gas o por approve).
5. Cada captura debe tener **su fila en DATOS.md** con el hash. Si falta la TX, ese `F-n` = 0.
6. No borres `Evidencias/` del repo: las imágenes tienen que subirse a GitHub (`.png`, no capturas pegadas en el README).
