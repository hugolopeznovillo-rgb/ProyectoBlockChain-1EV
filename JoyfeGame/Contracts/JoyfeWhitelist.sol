// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title JoyfeWhitelist
/// @notice Registro de direcciones permitidas y baneadas de JoyfeGame.
/// @dev Cada dirección tiene un estado (enum). El owner y el contrato JoyfeGame
///      pueden permitir y banear; solo el owner puede desbanear.
contract JoyfeWhitelist {
    // ---------------------------------------------------------------------
    // Tipos de datos
    // ---------------------------------------------------------------------

    /// @notice Estado de una dirección dentro de la whitelist.
    enum Estado {
        SinRegistrar,
        Permitida,
        Baneada
    }

    // ---------------------------------------------------------------------
    // Errores personalizados
    // ---------------------------------------------------------------------

    /// @notice El llamante no está autorizado (ni owner ni JoyfeGame).
    error NoAutorizado(address caller);
    /// @notice La dirección indicada es la dirección cero.
    error DireccionCero();
    /// @notice La dirección ya estaba permitida.
    error YaPermitida(address cuenta);
    /// @notice Una dirección baneada no puede volver a permitirse sin desbanear.
    error CuentaBaneada(address cuenta);
    /// @notice La dirección no estaba baneada.
    error NoEstaBaneada(address cuenta);

    // ---------------------------------------------------------------------
    // Eventos
    // ---------------------------------------------------------------------

    /// @notice Se emite al permitir una dirección.
    event DireccionPermitida(address indexed cuenta, address indexed operador);
    /// @notice Se emite al banear una dirección.
    event DireccionBaneada(address indexed cuenta, address indexed operador);
    /// @notice Se emite al desbanear una dirección.
    event DireccionDesbaneada(address indexed cuenta, address indexed operador);
    /// @notice Se emite al cambiar la dirección del contrato de juego.
    event JuegoActualizado(address indexed anterior, address indexed nuevo);

    // ---------------------------------------------------------------------
    // Estado
    // ---------------------------------------------------------------------

    /// @notice Owner de la whitelist.
    address public owner;
    /// @notice Contrato JoyfeGame autorizado para dar de alta y banear.
    address public juego;

    /// @dev Estado de cada dirección.
    mapping(address cuenta => Estado estado) private _estados;

    // ---------------------------------------------------------------------
    // Modificadores
    // ---------------------------------------------------------------------

    /// @dev Restringe la función al owner.
    modifier onlyOwner() {
        if (msg.sender != owner) revert NoAutorizado(msg.sender);
        _;
    }

    /// @dev Restringe la función al owner o al contrato JoyfeGame.
    modifier onlyOwnerOrJuego() {
        if (msg.sender != owner && msg.sender != juego) revert NoAutorizado(msg.sender);
        _;
    }

    // ---------------------------------------------------------------------
    // Constructor
    // ---------------------------------------------------------------------

    /// @notice Despliega la whitelist fijando al desplegador como owner.
    constructor() {
        owner = msg.sender;
    }

    // ---------------------------------------------------------------------
    // Administración
    // ---------------------------------------------------------------------

    /// @notice Autoriza al contrato JoyfeGame a operar sobre la whitelist.
    /// @param nuevoJuego Dirección del contrato JoyfeGame.
    function setJuego(address nuevoJuego) external onlyOwner {
        if (nuevoJuego == address(0)) revert DireccionCero();
        emit JuegoActualizado(juego, nuevoJuego);
        juego = nuevoJuego;
    }

    /// @notice Permite una dirección para que pueda jugar.
    /// @param cuenta Dirección a permitir.
    function permitir(address cuenta) external onlyOwnerOrJuego {
        if (cuenta == address(0)) revert DireccionCero();
        Estado actual = _estados[cuenta];
        if (actual == Estado.Permitida) revert YaPermitida(cuenta);
        if (actual == Estado.Baneada) revert CuentaBaneada(cuenta);
        _estados[cuenta] = Estado.Permitida;
        emit DireccionPermitida(cuenta, msg.sender);
    }

    /// @notice Banea una dirección: no podrá jugar hasta que el owner la desbanee.
    /// @param cuenta Dirección a banear.
    function banear(address cuenta) external onlyOwnerOrJuego {
        if (cuenta == address(0)) revert DireccionCero();
        _estados[cuenta] = Estado.Baneada;
        emit DireccionBaneada(cuenta, msg.sender);
    }

    /// @notice Desbanea una dirección y la deja sin registrar.
    /// @dev Solo el owner puede desbanear.
    /// @param cuenta Dirección a desbanear.
    function desbanear(address cuenta) external onlyOwner {
        if (_estados[cuenta] != Estado.Baneada) revert NoEstaBaneada(cuenta);
        _estados[cuenta] = Estado.SinRegistrar;
        emit DireccionDesbaneada(cuenta, msg.sender);
    }

    // ---------------------------------------------------------------------
    // Consultas
    // ---------------------------------------------------------------------

    /// @notice Indica si una dirección está permitida para jugar.
    /// @param cuenta Dirección a consultar.
    /// @return true si su estado es Permitida.
    function isAllowed(address cuenta) external view returns (bool) {
        return _estados[cuenta] == Estado.Permitida;
    }

    /// @notice Indica si una dirección está baneada.
    /// @param cuenta Dirección a consultar.
    /// @return true si su estado es Baneada.
    function isBanned(address cuenta) external view returns (bool) {
        return _estados[cuenta] == Estado.Baneada;
    }

    /// @notice Devuelve el estado completo de una dirección.
    /// @param cuenta Dirección a consultar.
    /// @return estado Estado actual (SinRegistrar, Permitida o Baneada).
    function estadoDe(address cuenta) external view returns (Estado estado) {
        return _estados[cuenta];
    }
}
