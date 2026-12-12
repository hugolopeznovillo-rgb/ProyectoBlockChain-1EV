# JoyfeGame

Proyecto fin de trimestre - Blockchain y Web3.

## Qué hace JoyfeGame

JoyfeGame es un juego con cuentas habilitadas y un alias personalizado. En las pruebas tengo la Cuenta A y la Cuenta B. La Cuenta B puede intercambiar ETH por JOY, que es el propio token que he creado, y comprar la Espada con esos JOY.

## Los tres contratos

El proyecto tiene tres contratos. JoyfeToken es el token JOY y controla los saldos y los permisos para gastarlo. JoyfeWhitelist sirve para permitir o banear cuentas. JoyfeGame conecta los dos contratos y guarda el registro de los jugadores, los intercambios, la tienda y los inventarios. Para que funcione, configuré Game como minter de JoyfeToken y como contrato de juego en JoyfeWhitelist.

## Retirada automática

El ETH que se envía al hacer un swap se queda un tiempo en el contrato Game. En las pruebas hice un swap de 0,0006 ETH y otro de 0,0004 ETH. Al llegar al umbral de 0,001 ETH, Game envía automáticamente todo al owner en la misma transacción. Para la versión de producción, el umbral previsto es 10 ETH.

## Regalar una Espada

También añadí una opción para regalar ítems a otro jugador. Elegí probarlo con la Espada porque así se puede compartir lo que se consigue en el juego. En Sepolia, neo regaló una Espada a trinity: neo pasó de tener 1 a 0 y trinity de 0 a 1.

## Pruebas en Sepolia

Hice las pruebas de los contratos en Sepolia. También transferí ETH de la Cuenta A a la Cuenta B para que B pudiera realizar los swaps y la compra. Los tres contratos ya están verificados en Etherscan.

[Datos del despliegue y transacciones](DATOS.md) · [Capturas](Evidencias/JoyfeGame_Capturas_Definitivo.docx)
