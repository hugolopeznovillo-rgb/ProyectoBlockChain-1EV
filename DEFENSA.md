# Defensa de JoyfeGame

## Coloca VS Code antes de empezar

1. Pulsa **Ctrl+P**, abre `JoyfeGame.sol` y déjalo en la pestaña principal. Abre también `JoyfeToken.sol` y `JoyfeWhitelist.sol`.
2. Usa **Ctrl+G** para saltar a una línea de la tabla. Para encontrar una función por nombre, usa **Ctrl+F**, busca `function nombre(` y pulsa **Esc**. Después de un salto, **Alt+←** vuelve al punto anterior.
3. Ten a mano [DATOS.md](DATOS.md) para mostrar contratos y transacciones y el [Word de capturas](Evidencias/JoyfeGame_Capturas_Definitivo.docx) para mostrar resultados.

## Recorrido oral de cuatro minutos

| Tiempo | Abre | Sigue el flujo |
|---|---|---|
| 0:00–0:45 | [Game, línea 158](Contracts/JoyfeGame.sol#L158) | Empieza por el constructor. Game guarda las referencias a Token y Whitelist y la dirección que lo desplegó como `owner`. Ese owner autoriza a Game con `setMinter` y `setJuego` en los otros contratos. |
| 0:45–1:30 | [Game, línea 173](Contracts/JoyfeGame.sol#L173), [Whitelist, línea 99](Contracts/JoyfeWhitelist.sol#L99) y [Game, línea 229](Contracts/JoyfeGame.sol#L229) | El owner permite una dirección desde Game. Cuando Game llama a Whitelist, Whitelist recibe a **Game** como `msg.sender`. Después el jugador firma su propio registro y Game guarda el alias. |
| 1:30–2:30 | [Game, línea 242](Contracts/JoyfeGame.sol#L242), [Token, línea 134](Contracts/JoyfeToken.sol#L134) y [Game, línea 295](Contracts/JoyfeGame.sol#L295) | Sigue el primer swap. `msg.value` llega en wei, Game calcula JOY y Token emite al jugador. Game ya tiene el ETH en su saldo cuando compara con el umbral. El segundo swap completa el umbral y envía el saldo acumulado al owner en esa transacción. |
| 2:30–3:20 | [Token, línea 103](Contracts/JoyfeToken.sol#L103) y [Game, línea 253](Contracts/JoyfeGame.sol#L253) | El jugador aprueba el precio en Token y después compra en Game. Game comprueba el catálogo, actualiza stock y perfil y llama a `transferFrom`. El owner recibe los JOY. Si el cobro revierte, también revierten los cambios de Game. |
| 3:20–4:00 | [Game, línea 272](Contracts/JoyfeGame.sol#L272) y [Game, línea 331](Contracts/JoyfeGame.sol#L331) | El regalo mueve una unidad entre inventarios. Enseña ambos inventarios antes y después y el evento `ItemRegalado`. El contador de compras mide compras y el stock mide unidades disponibles en la tienda. |

## Mapa de preguntas por requisito

| Requisito | Contrato y línea | Dónde mirar después |
|---|---|---|
| F-1 · ¿Quién puede emitir JOY? | [Token 134 · mint](Contracts/JoyfeToken.sol#L134) | [Token 70 · onlyMinter](Contracts/JoyfeToken.sol#L70). `owner` asigna la dirección autorizada con [setMinter](Contracts/JoyfeToken.sol#L146). Mint aumenta saldo y suministro y emite `Transfer` desde la dirección cero. |
| F-2 · ¿Cómo funciona el baneo? | [Whitelist 14 · Estado](Contracts/JoyfeWhitelist.sol#L14) | [Whitelist 99 · permitir](Contracts/JoyfeWhitelist.sol#L99) rechaza `Baneada`. [Whitelist 119 · desbanear](Contracts/JoyfeWhitelist.sol#L119) devuelve a `SinRegistrar`. `isAllowed` e `isBanned` consultan el enum. |
| F-3 · ¿Cómo se comunican? | [Game 173 · permitirJugador](Contracts/JoyfeGame.sol#L173) | [Whitelist 71 · onlyOwnerOrJuego](Contracts/JoyfeWhitelist.sol#L71). Game administra el acceso de cara al owner y Whitelist guarda el estado. |
| F-4 · ¿Qué se guarda al registrar? | [Game 229 · registrar](Contracts/JoyfeGame.sol#L229) | [Game 30 · Jugador](Contracts/JoyfeGame.sol#L30). Alias, alta, compras y nivel. Un alias vacío revierte con `AliasVacio`. Una cuenta baneada llega a `NoPermitido` porque la comprobación `isAllowed` va primero. |
| F-5 · ¿Cómo se calcula el swap? | [Game 242 · comprarJoy](Contracts/JoyfeGame.sol#L242) | La tasa es JOY en unidades base por ETH. `joy = msg.value * tipoCambio / 1 ether`. Con tasa `10²¹`, `6 × 10¹⁴` wei producen `6 × 10¹⁷` unidades base, es decir, 0,6 JOY. |
| F-6 · ¿Cómo se crea un ítem? | [Game 190 · crearItem](Contracts/JoyfeGame.sol#L190) | Usa `totalItems` para el ID, escribe el `struct Item` y emite `ItemCreado`. [Game 204 · setItemActivo](Contracts/JoyfeGame.sol#L204) cambia la disponibilidad. |
| F-7 · ¿Por qué hay un approve separado? | [Game 253 · comprarItem](Contracts/JoyfeGame.sol#L253) | [Token 115 · transferFrom](Contracts/JoyfeToken.sol#L115). El titular es quien concede el permiso en Token. Cuando Game cobra, Token usa a Game como gastador y descuenta el importe del allowance. |
| F-8 · ¿Cómo se consulta el perfil? | [Game 318 · getPerfil](Contracts/JoyfeGame.sol#L318) | [Game 331 · getInventario](Contracts/JoyfeGame.sol#L331). Se usa una lista de IDs para recorrer el inventario porque un mapping permite buscar por clave, pero carece de enumeración. Las llamadas `view` desde Remix son lecturas. |
| F-9 · ¿Qué provoca la retirada? | [Game 295 · _retirarSiAlcanzaUmbral](Contracts/JoyfeGame.sol#L295) | Game comprueba el saldo en [comprarJoy](Contracts/JoyfeGame.sol#L242) y en [receive](Contracts/JoyfeGame.sol#L288). Si llega al umbral, `call` envía el saldo entero al owner y `FondosRetirados` registra el importe. |
| F-10 · ¿Qué cambia en un regalo? | [Game 272 · regalarItem](Contracts/JoyfeGame.sol#L272) | Game comprueba que el emisor tiene una unidad y que el destinatario está registrado y sin baneo. Transfiere una unidad y emite `ItemRegalado`. Stock, JOY y número de compras conservan su valor. |

## Orden de la demostración en Sepolia

La sesión registrada en [DATOS.md](DATOS.md) hizo ambos swaps antes de comprar. B recibió 0,6 JOY y luego 0,4 JOY. Al pagar 0,2 JOY por la Espada quedó con 0,8 JOY. Durante la defensa puedes abrir los recibos de esa sesión y las capturas del Word para mostrar la secuencia completa.

En Remix, conecta MetaMask a Sepolia y recupera las instancias con las direcciones de [DATOS.md](DATOS.md). **A** es el owner y está registrado como `trinity`. **B** está registrado como `neo` y su dirección es `0x9987dA95967543cE0838F9E91C93eFd3f4ca1bB9`. **C** es la dirección baneada de pruebas `0x000000000000000000000000000000000000c01d`. La **Espada** ya existe con ID **0**, precio **0,2 JOY** y stock inicial **3**.

| Paso | Cuenta | En Remix | Captura o consulta |
|---|---|---|---|
| 1 | A | Consulta `tipoCambio()` y `umbralRetirada()`. Si B tiene menos de 0,001 ETH más gas, envíale 0,001 ETH de prueba desde A. | En el despliegue actual ya se confirmó `tipoCambio() = 1000000000000000000000` y `umbralRetirada() = 1000000000000000`. Los hashes están en DATOS. |
| 2 | B | Con saldo inicial de Game en cero, Value **600000000000000 Wei** y `comprarJoy()`. Pon Value de nuevo a **0** tras el swap. | F-5 · `SwapRealizado`, mint `Transfer`, saldo de B **0,6 JOY** y saldo de Game **0,0006 ETH**. Guarda el saldo de Game como prueba previa de F-9. |
| 3 | B | En Token, `approve(dirección de Game, 200000000000000000)`. Verifica `allowance(B, Game)`. En Game, `comprarItem(0)`. | F-7 · Los dos hashes, `ItemComprado` y `getItem(0)` con stock **2**. El saldo de B disminuye en 0,2 JOY. |
| 4 | Cualquiera | `getPerfil(B)` y `getInventario(B)`. | F-8 · `neo`, una compra e inventario con ID **0**, cantidad **1**. Registra como origen los hashes del registro y de la compra. |
| 5 | B | Con Game en **0,0006 ETH**, Value **400000000000000 Wei** y `comprarJoy()`. Pon Value de nuevo a **0**. | F-9 · El segundo swap emite `FondosRetirados` por **0,001 ETH**. Enseña la transferencia interna al owner dentro del mismo hash y el saldo final de Game **0**. |
| 6 | B | `regalarItem(0, dirección de A)`. Consulta ambos inventarios. | F-10 · `ItemRegalado`. B queda con 0 Espadas y A con 1. `cantidadDeItem(dirección, 0)` permite comprobar cada valor por separado. |

Los importes del recorrido parten de un saldo ETH de Game de cero y de una única compra. Si estás retomando una sesión, comprueba los recibos y los saldos antes de repetir una escritura. Las capturas deben identificar cuenta o dirección, función o evento, resultado y hash cuando exista.

## Preguntas para ensayar sin mirar

- **¿En qué momento se mueve el ETH?** Al ejecutar una entrada pagadera el valor ya forma parte del saldo. Sigue `msg.value`, `address(this).balance`, la comparación con el umbral y `call{value: saldo}`. En producción el umbral previsto es **10 ETH** y en este despliegue de prueba es **0,001 ETH**.
- **¿Qué protege la variable `_retirando`?** Se pone a `true` antes de la llamada externa y bloquea volver a entrar en la ruta de retirada mientras está en curso. Si falla el envío, `RetiradaFallida` revierte la operación.
- **¿Qué puede hacer un jugador baneado?** Puede consultar los datos públicos. Las acciones de Game protegidas por `onlyAllowedPlayer` exigen registro y ausencia de baneo. [Game 143](Contracts/JoyfeGame.sol#L143) y [Game 229](Contracts/JoyfeGame.sol#L229) comprueban condiciones distintas.
- **¿Qué significa `storage` en `comprarItem`?** La variable `item` referencia el ítem de `_items`, así que al restarle stock se actualiza el estado del contrato.
- **¿Qué limitación tiene el inventario actual?** Si un jugador se queda con cero unidades y vuelve a adquirir el mismo ID, [`_anadirAlInventario`](Contracts/JoyfeGame.sol#L376) vuelve a añadir el ID a la lista. `cantidadDeItem` sigue mostrando la cantidad real. `getInventario` puede listar el ID dos veces. Una futura versión puede recordar qué IDs ya están en la lista con un mapping de booleanos.

Para redactar tu README, explica tú el recorrido de una compra desde que A permite a B hasta que B regala el ítem. Incluye la función de cada contrato, quién autoriza a Game, qué desencadena la retirada, el umbral previsto de 10 ETH en producción y por qué el regalo tiene sentido en el juego. El enunciado exige que el texto sea tuyo.
