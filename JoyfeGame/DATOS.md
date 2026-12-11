# Datos del despliegue

Red testnet: Sepolia (chain ID 11155111)

EOA del despliegue (owner): [`0xDce377cc6083A1A8DC5F6632113D48E415649A13`](https://sepolia.etherscan.io/address/0xDce377cc6083A1A8DC5F6632113D48E415649A13)

| Contrato | Address | Verificado (enlace) |
|---|---|---|
| JoyfeToken | `0xCf97FaE869a442c7c3B108e91a897f9888E13775` | [Sourcify](https://repo.sourcify.dev/11155111/0xCf97FaE869a442c7c3B108e91a897f9888E13775) · [Blockscout](https://eth-sepolia.blockscout.com/address/0xCf97FaE869a442c7c3B108e91a897f9888E13775?tab=contract) · [Etherscan](https://sepolia.etherscan.io/address/0xCf97FaE869a442c7c3B108e91a897f9888E13775#code) |
| JoyfeWhitelist | `0xccDA342588294B7C57005b34c188CcE644f1CEf8` | [Sourcify](https://repo.sourcify.dev/11155111/0xccDA342588294B7C57005b34c188CcE644f1CEf8) · [Blockscout](https://eth-sepolia.blockscout.com/address/0xccDA342588294B7C57005b34c188CcE644f1CEf8?tab=contract) · [Etherscan](https://sepolia.etherscan.io/address/0xccDA342588294B7C57005b34c188CcE644f1CEf8#code) |
| JoyfeGame | `0xe48cABe286a587ceC587D7a14A429a9256d1dDb3` | [Sourcify](https://repo.sourcify.dev/11155111/0xe48cabe286a587cec587d7a14a429a9256d1ddb3) · [Blockscout](https://eth-sepolia.blockscout.com/address/0xe48cABe286a587ceC587D7a14A429a9256d1dDb3?tab=contract) · [Etherscan](https://sepolia.etherscan.io/address/0xe48cABe286a587ceC587D7a14A429a9256d1dDb3#code) |

Solidity `0.8.34+commit.80d5c536`, optimizador activado con 200 ejecuciones y versión EVM predeterminada del compilador (`osaka`). Sourcify confirma coincidencia exacta del bytecode de creación y de ejecución de los tres contratos y Blockscout muestra el código verificado. La verificación solicitada por la rúbrica en Etherscan sigue pendiente.

| Creación | TX en Sepolia |
|---|---|
| JoyfeToken | [`0x042a5f6f147e594605b992c82f8683f013a14a8aac21e93b42049cfe75fbeb90`](https://sepolia.etherscan.io/tx/0x042a5f6f147e594605b992c82f8683f013a14a8aac21e93b42049cfe75fbeb90) |
| JoyfeWhitelist | [`0x66708971468141271a97a03e416e645d9a5e1b2d0812bc62fa488fb4e9a373c3`](https://sepolia.etherscan.io/tx/0x66708971468141271a97a03e416e645d9a5e1b2d0812bc62fa488fb4e9a373c3) |
| JoyfeGame | [`0x430e8f1a6be9c406e9c7261da3c2dcb2e2d34c4d997ff21fa90a0c5a24165554`](https://sepolia.etherscan.io/tx/0x430e8f1a6be9c406e9c7261da3c2dcb2e2d34c4d997ff21fa90a0c5a24165554) |

El constructor de Game recibió `100` wei de umbral y `1000` unidades base de JOY por ETH. En Sepolia ya están confirmadas las dos autorizaciones y el umbral de 0,001 ETH. Para que el swap de la demo emita 1.000 JOY por ETH, el owner debe cambiar la tasa a `1000000000000000000000` unidades base de JOY por ETH.

| Configuración | TX en Sepolia |
|---|---|
| `Token.setMinter(Game)` | [`0x23fdb369672d5949fbfcfd1e464b9f875daac3c9c6077385277731559a815b11`](https://sepolia.etherscan.io/tx/0x23fdb369672d5949fbfcfd1e464b9f875daac3c9c6077385277731559a815b11) · [Captura](Evidencias/TEC-01_setMinter_sepolia.png) |
| `Whitelist.setJuego(Game)` | [`0x17640ac51bcb45ebe6a138a81261fff2ca2137d0646046f537cb1ffab88ab0e9`](https://sepolia.etherscan.io/tx/0x17640ac51bcb45ebe6a138a81261fff2ca2137d0646046f537cb1ffab88ab0e9) · [Captura](Evidencias/TEC-02_setJuego_sepolia.png) |
| `Game.setUmbralRetirada(1000000000000000)` | [`0x87752232586fd26aaffb411994618c9ab8ac6097b2e64b31ad5a77f9703643a1`](https://sepolia.etherscan.io/tx/0x87752232586fd26aaffb411994618c9ab8ac6097b2e64b31ad5a77f9703643a1) · [Captura](Evidencias/TEC-03_setUmbralRetirada_sepolia.png) |
| `Game.setTipoCambio(1000000000000000000000)` | Pendiente |

## Operaciones de preparación

| Paso | Operación | TX en Sepolia |
|---|---|---|
| PRE-FONDOS | Transferencia de 0,001 ETH de A a B | [`0xda118d8a51297b1a63eaad71ba2cca91a9e56e6091694eca668b580893752940`](https://sepolia.etherscan.io/tx/0xda118d8a51297b1a63eaad71ba2cca91a9e56e6091694eca668b580893752940) |
| PRE-1 | Permitir a A desde Game como destinatario del regalo | [`0x14d9b469f327abce284073bbf7921acd74e699614fe329ff9d95e910607d3881`](https://sepolia.etherscan.io/tx/0x14d9b469f327abce284073bbf7921acd74e699614fe329ff9d95e910607d3881) |
| PRE-2 | Registrar a A con el alias `trinity` para el regalo | [`0x732c74c4bfe2e1c9207764b988d95e94d0a4df37c35128a674e39310d087818c`](https://sepolia.etherscan.io/tx/0x732c74c4bfe2e1c9207764b988d95e94d0a4df37c35128a674e39310d087818c) |

## Pruebas funcionales

El [cuaderno de capturas](Evidencias/JoyfeGame_Capturas_Definitivo.docx) reúne las imágenes y el estado de cada prueba. Para F-8, el registro y la compra son los antecedentes del estado mostrado por las consultas `view`.

| Requisito | Prueba realizada | TX hash |
|---|---|---|
| F-1 | Llamada directa a `mint(Game, 1e18)` desde la EOA del despliegue. Etherscan muestra `Fail`. Una simulación por RPC en Sepolia devuelve `NotMinter(address)` (`0x361c31f2`). [Recibo](Evidencias/F-01_revert_sepolia.png). Un segundo intento se canceló en [Remix y MetaMask](Evidencias/F-01_mint_no_autorizado.png) antes del envío | [`0x1f7b20c33dde6ab2dde4996f568630264571310a84d96ab8d20a09b330706c56`](https://sepolia.etherscan.io/tx/0x1f7b20c33dde6ab2dde4996f568630264571310a84d96ab8d20a09b330706c56) |
| F-2 | Permitir, banear y desbanear en Whitelist. Estados 1, 2 y 0. Intento de reautorizar durante el baneo revertido en una simulación sin TX propia. [Captura](Evidencias/F-02_ciclo_estados_whitelist_sepolia.png) | [`0x87d5c7c8c2a2450efea1f3ef0e9466f641074fb0db6e75d8e62cb15bdb458f96`](https://sepolia.etherscan.io/tx/0x87d5c7c8c2a2450efea1f3ef0e9466f641074fb0db6e75d8e62cb15bdb458f96)<br>[`0x135e5c7f29c60bb61e559cc6ccc2bdf0f97ed31035792750388438b11ef9650b`](https://sepolia.etherscan.io/tx/0x135e5c7f29c60bb61e559cc6ccc2bdf0f97ed31035792750388438b11ef9650b)<br>[`0x108003e34dcbcb750304e72a4b2062b451a29c2f62fb0c771101c08478e89d8d`](https://sepolia.etherscan.io/tx/0x108003e34dcbcb750304e72a4b2062b451a29c2f62fb0c771101c08478e89d8d) |
| F-3 | Alta y baneo desde Game con cambio comprobado en Whitelist [Captura](Evidencias/F-03_permisos_desde_game_sepolia.png) | [`0xc32456523e052f4fa12a0a4121915ff2be64385f680061ad38f09219bab97b37`](https://sepolia.etherscan.io/tx/0xc32456523e052f4fa12a0a4121915ff2be64385f680061ad38f09219bab97b37)<br>[`0x455479526a4f85e2897fb8f8d6168800159dbd9555d1c97c9a89774bd4777bc0`](https://sepolia.etherscan.io/tx/0x455479526a4f85e2897fb8f8d6168800159dbd9555d1c97c9a89774bd4777bc0) |
| F-4 | Registro `neo` confirmado desde B; rechazo de C baneada simulado con `NoPermitido(address)`, sin TX propia. [Captura](Evidencias/F-04_registro_control_acceso_sepolia.png) | [`0xe3908ad9746876a5556753fb15dd82332aa3731d18089ec0b79abeed6fc5aa1e`](https://sepolia.etherscan.io/tx/0xe3908ad9746876a5556753fb15dd82332aa3731d18089ec0b79abeed6fc5aa1e)<br>Rechazo simulado |
| F-5 | Swap de 0,0006 ETH y emisión de 0,6 JOY | Pendiente |
| F-6 | Crear, desactivar y reactivar un ítem [Captura](Evidencias/F-06_resultado_sepolia.png) | [`0x32ce739bebaaa70f674984a048dcde94a82d38c9e1e76d26a75d71b1fbd6bb4d`](https://sepolia.etherscan.io/tx/0x32ce739bebaaa70f674984a048dcde94a82d38c9e1e76d26a75d71b1fbd6bb4d)<br>[`0xffac17b112913f9a786a7a8689716116f9cbc44f574650b34c7e9139d1bc3656`](https://sepolia.etherscan.io/tx/0xffac17b112913f9a786a7a8689716116f9cbc44f574650b34c7e9139d1bc3656)<br>[`0x68156105f1464ad1b109b4aed4fd4a438dd1d13034fb8351741e244c5c2a71c7`](https://sepolia.etherscan.io/tx/0x68156105f1464ad1b109b4aed4fd4a438dd1d13034fb8351741e244c5c2a71c7) |
| F-7 | Aprobar 0,2 JOY, comprar y comprobar que el stock baja de 3 a 2 | Pendiente |
| F-8 | Consultas en Sepolia de `getPerfil(B)` (`neo`, 0 compras, nivel 1, registrado) y `getInventario(B)` (vacío antes de comprar). [Perfil](Evidencias/F-08_perfil_neo_sepolia.png) · [Inventario](Evidencias/F-08_inventario_neo_sepolia.png) | Lecturas sin TX propia. [Registro de origen](https://sepolia.etherscan.io/tx/0xe3908ad9746876a5556753fb15dd82332aa3731d18089ec0b79abeed6fc5aa1e). Falta ampliar con el inventario tras F-7 |
| F-9 | Segundo swap de 0,0004 ETH y retirada en esa misma TX de 0,001 ETH | Pendiente |
| F-10 | Regalar una unidad y comprobar ambos inventarios | Pendiente |
