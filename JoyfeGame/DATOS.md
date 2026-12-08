# Datos del despliegue

Red testnet: Sepolia | Amoy  → **(elige una y borra la otra)**

EOA del despliegue (owner): `0x...`

## Contratos

| Contrato | Address | Verificado (enlace) |
|----------|---------|---------------------|
| JoyfeToken | `0x...` | https://sepolia.etherscan.io/address/0x...#code |
| JoyfeWhitelist | `0x...` | https://sepolia.etherscan.io/address/0x...#code |
| JoyfeGame | `0x...` | https://sepolia.etherscan.io/address/0x...#code |

Umbral de retirada configurado: `0.01 ETH` (en producción: `10 ETH`).

## Requisitos y pruebas

> Los `revert` no generan TX: se indica `N/A (revert)` y se referencia la captura. Para la rúbrica, cada fila necesita su captura en `Evidencias/`.

| Requisito | Prueba realizada | TX hash | Captura |
|-----------|------------------|---------|---------|
| F-1 | Mint desde cuenta no autorizada (revert) | N/A (revert) | F-01_mint_no_autorizado.png |
| F-1 | Mint correcto solo desde JoyfeGame | `0x...` | F-01b_mint_autorizado.png |
| F-2 | `permitir(jugador)` en JoyfeWhitelist | `0x...` | F-02_whitelist_permitir_banear.png |
| F-2 | `banear(jugador)` en JoyfeWhitelist | `0x...` | F-02_whitelist_permitir_banear.png |
| F-3 | Alta de jugador desde JoyfeGame | `0x...` | F-03_game_alta_ban.png |
| F-3 | Baneo de jugador desde JoyfeGame | `0x...` | F-03_game_alta_ban.png |
| F-4 | Registro del jugador "neo" | `0x...` | F-04_registro_jugador.png |
| F-4 | Registro rechazado (no permitida/baneada) | N/A (revert) | F-04b_registro_rechazado.png |
| F-5 | Swap ETH→JOY | `0x...` | F-05_swap.png |
| F-6 | Crear ítem en el catálogo | `0x...` | F-06_catalogo.png |
| F-6 | Activar / desactivar ítem | `0x...` | F-06_catalogo.png |
| F-7 | Swap extra de 0.1 ETH para reunir los 100 JOY del ítem | `0x...` | F-07_comprar_item.png |
| F-7 | `approve` de JOY a JoyfeGame | `0x...` | F-07_comprar_item.png |
| F-7 | Compra de ítem (baja de stock) | `0x...` | F-07_comprar_item.png |
| F-8 | `getPerfil` / `getInventario` | N/A (view) | F-08_perfil_inventario.png |
| F-9 | Swap que supera el umbral y retira ETH al owner | `0x...` | F-09_retirada_automatica.png |
| F-9 | Swap por debajo del umbral (no retira) | `0x...` | F-09b_umbral_no_alcanzado.png |
| F-10 | Funcionalidad libre | `0x...` | F-10_funcionalidad_libre.png |
