// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title JoyfeToken
/// @notice Moneda JOY del juego JoyfeGame (ERC-20, 18 decimales).
/// @dev Implementación propia de ERC-20 (sin dependencias externas para facilitar
///      la verificación en el explorador). La emisión está restringida: solo la
///      dirección autorizada (`minter`, que será el contrato JoyfeGame) puede mintear.
contract JoyfeToken {
    // ---------------------------------------------------------------------
    // Errores personalizados
    // ---------------------------------------------------------------------

    /// @notice El llamante no es el owner del token.
    error NotOwner(address caller);
    /// @notice El llamante no es la dirección autorizada para mintear.
    error NotMinter(address caller);
    /// @notice La dirección indicada es la dirección cero.
    error ZeroAddress();
    /// @notice Saldo insuficiente para realizar la transferencia.
    error SaldoInsuficiente(address cuenta, uint256 saldo, uint256 necesario);
    /// @notice Allowance insuficiente para que el spender gaste tokens.
    error AllowanceInsuficiente(address propietario, address gastador, uint256 disponible, uint256 necesario);

    // ---------------------------------------------------------------------
    // Eventos
    // ---------------------------------------------------------------------

    /// @notice Se emite en cada transferencia de tokens.
    event Transfer(address indexed from, address indexed to, uint256 value);
    /// @notice Se emite en cada approve.
    event Approval(address indexed owner, address indexed spender, uint256 value);
    /// @notice Se emite cuando el owner cambia la dirección autorizada para mintear.
    event MinterChanged(address indexed anterior, address indexed nuevo);

    // ---------------------------------------------------------------------
    // Metadatos ERC-20
    // ---------------------------------------------------------------------

    /// @notice Nombre del token.
    string public constant name = "JoyfeGame Token";
    /// @notice Símbolo del token.
    string public constant symbol = "JOY";
    /// @notice Decimales del token.
    uint8 public constant decimals = 18;

    /// @notice Suministro total de JOY en circulación.
    uint256 public totalSupply;
    /// @notice Saldo de JOY de cada cuenta.
    mapping(address cuenta => uint256 saldo) public balanceOf;
    /// @notice Allowances: propietario => gastador => cantidad.
    mapping(address propietario => mapping(address gastador => uint256 cantidad)) public allowance;

    /// @notice Owner del token (puede cambiar el minter).
    address public owner;
    /// @notice Única dirección autorizada para mintear (JoyfeGame).
    address public minter;

    // ---------------------------------------------------------------------
    // Modificadores
    // ---------------------------------------------------------------------

    /// @dev Restringe la función al owner del token.
    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        _;
    }

    /// @dev Restringe la función a la dirección autorizada para mintear.
    modifier onlyMinter() {
        if (msg.sender != minter) revert NotMinter(msg.sender);
        _;
    }

    // ---------------------------------------------------------------------
    // Constructor
    // ---------------------------------------------------------------------

    /// @notice Despliega el token JOY y fija al desplegador como owner.
    /// @dev El minter se asigna después con {setMinter}, cuando JoyfeGame ya existe.
    constructor() {
        owner = msg.sender;
        emit MinterChanged(address(0), address(0));
    }

    // ---------------------------------------------------------------------
    // Funciones ERC-20
    // ---------------------------------------------------------------------

    /// @notice Transfiere `cantidad` JOY desde el llamante a `destino`.
    /// @param destino Dirección que recibe los tokens.
    /// @param cantidad Cantidad de JOY (18 decimales).
    /// @return ok true si la transferencia se ha realizado.
    function transfer(address destino, uint256 cantidad) external returns (bool ok) {
        _transfer(msg.sender, destino, cantidad);
        return true;
    }

    /// @notice Autoriza a `gastador` a gastar hasta `cantidad` JOY del llamante.
    /// @param gastador Dirección autorizada (JoyfeGame en el flujo de compra).
    /// @param cantidad Cantidad máxima autorizada.
    /// @return ok true si la autorización se ha registrado.
    function approve(address gastador, uint256 cantidad) external returns (bool ok) {
        if (gastador == address(0)) revert ZeroAddress();
        allowance[msg.sender][gastador] = cantidad;
        emit Approval(msg.sender, gastador, cantidad);
        return true;
    }

    /// @notice Transfiere `cantidad` JOY de `origen` a `destino` usando el allowance.
    /// @param origen Cuenta de la que se descuentan los tokens.
    /// @param destino Cuenta que recibe los tokens.
    /// @param cantidad Cantidad de JOY a transferir.
    /// @return ok true si la transferencia se ha realizado.
    function transferFrom(address origen, address destino, uint256 cantidad) external returns (bool ok) {
        uint256 disponible = allowance[origen][msg.sender];
        if (disponible != type(uint256).max) {
            if (disponible < cantidad) revert AllowanceInsuficiente(origen, msg.sender, disponible, cantidad);
            allowance[origen][msg.sender] = disponible - cantidad;
            emit Approval(origen, msg.sender, disponible - cantidad);
        }
        _transfer(origen, destino, cantidad);
        return true;
    }

    // ---------------------------------------------------------------------
    // Emisión
    // ---------------------------------------------------------------------

    /// @notice Emite `cantidad` nuevos JOY a favor de `destino`.
    /// @dev Solo puede llamarla la dirección autorizada (JoyfeGame).
    /// @param destino Cuenta que recibe los tokens recién minteados.
    /// @param cantidad Cantidad de JOY a emitir.
    function mint(address destino, uint256 cantidad) external onlyMinter {
        if (destino == address(0)) revert ZeroAddress();
        totalSupply += cantidad;
        unchecked {
            balanceOf[destino] += cantidad;
        }
        emit Transfer(address(0), destino, cantidad);
    }

    /// @notice Cambia la dirección autorizada para mintear.
    /// @dev Solo el owner del token puede llamarla.
    /// @param nuevoMinter Nueva dirección autorizada (JoyfeGame).
    function setMinter(address nuevoMinter) external onlyOwner {
        if (nuevoMinter == address(0)) revert ZeroAddress();
        emit MinterChanged(minter, nuevoMinter);
        minter = nuevoMinter;
    }

    // ---------------------------------------------------------------------
    // Funciones internas
    // ---------------------------------------------------------------------

    /// @dev Lógica común de transferencia con comprobación de saldo.
    function _transfer(address origen, address destino, uint256 cantidad) private {
        if (destino == address(0)) revert ZeroAddress();
        uint256 saldo = balanceOf[origen];
        if (saldo < cantidad) revert SaldoInsuficiente(origen, saldo, cantidad);
        unchecked {
            balanceOf[origen] = saldo - cantidad;
            balanceOf[destino] += cantidad;
        }
        emit Transfer(origen, destino, cantidad);
    }
}
