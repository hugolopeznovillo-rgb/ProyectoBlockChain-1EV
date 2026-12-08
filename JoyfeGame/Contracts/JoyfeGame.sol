// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @dev Interfaz mínima de JoyfeToken que necesita JoyfeGame.
interface IJoyfeToken {
    function mint(address destino, uint256 cantidad) external;
    function transferFrom(address origen, address destino, uint256 cantidad) external returns (bool);
}

/// @dev Interfaz mínima de JoyfeWhitelist que necesita JoyfeGame.
interface IJoyfeWhitelist {
    function permitir(address cuenta) external;
    function banear(address cuenta) external;
    function isAllowed(address cuenta) external view returns (bool);
    function isBanned(address cuenta) external view returns (bool);
}

/// @title JoyfeGame
/// @notice Punto de entrada de la economía on-chain de JoyfeGame.
/// @dev Es el único contrato con el que habla el jugador. Internamente llama a
///      JoyfeWhitelist (para saber si puede jugar) y a JoyfeToken (para mintear
///      y cobrar JOY). Acumula el ETH de los swaps y lo envía automáticamente al
///      owner cuando se alcanza el umbral configurado.
contract JoyfeGame {
    // ---------------------------------------------------------------------
    // Tipos de datos
    // ---------------------------------------------------------------------

    /// @notice Datos de un jugador registrado. No se guarda ningún dato personal.
    struct Jugador {
        string aliasJugador; // Alias (nick) elegido por el jugador
        uint64 fechaAlta; // timestamp del registro
        uint32 itemsComprados; // número de ítems comprados
        uint32 nivel; // nivel del jugador (funcionalidad libre)
    }

    /// @notice Ítem del catálogo de la tienda.
    struct Item {
        string nombre;
        uint256 precio; // precio en JOY (18 decimales)
        uint256 stock; // unidades disponibles
        bool activo; // si se puede comprar
    }

    // ---------------------------------------------------------------------
    // Errores personalizados
    // ---------------------------------------------------------------------

    /// @notice El llamante no es el owner del contrato.
    error NotOwner(address caller);
    /// @notice El jugador no está registrado en el juego.
    error JugadorNoRegistrado(address jugador);
    /// @notice El jugador está baneado y no puede operar.
    error JugadorBaneado(address jugador);
    /// @notice La dirección no está permitida en la whitelist.
    error NoPermitido(address jugador);
    /// @notice El jugador ya está registrado.
    error YaRegistrado(address jugador);
    /// @notice El alias está vacío.
    error AliasVacio();
    /// @notice Se ha enviado ETH cero en el swap.
    error ImporteCero();
    /// @notice El ítem no existe en el catálogo.
    error ItemNoExiste(uint256 itemId);
    /// @notice El ítem no está activo.
    error ItemNoActivo(uint256 itemId);
    /// @notice No hay stock suficiente del ítem.
    error SinStock(uint256 itemId);
    /// @notice El jugador no tiene ese ítem en el inventario.
    error ItemNoEnInventario(uint256 itemId);
    /// @notice La retirada de ETH al owner ha fallado.
    error RetiradaFallida(address owner, uint256 importe);
    /// @notice Reentrada detectada durante la retirada automática.
    error Reentrada();
    /// @notice La dirección indicada es la dirección cero.
    error DireccionCero();

    // ---------------------------------------------------------------------
    // Eventos
    // ---------------------------------------------------------------------

    /// @notice Se emite al registrar un jugador con su alias.
    event JugadorRegistrado(address indexed jugador, string aliasJugador, uint64 fechaAlta);
    /// @notice Se emite al dar de alta (permitir) un jugador.
    event JugadorPermitido(address indexed jugador, address indexed operador);
    /// @notice Se emite al banear un jugador.
    event JugadorBaneadoEvent(address indexed jugador, address indexed operador);
    /// @notice Se emite al comprar JOY con ETH.
    event SwapRealizado(address indexed jugador, uint256 ethEntregado, uint256 joyRecibido);
    /// @notice Se emite al crear un ítem del catálogo.
    event ItemCreado(uint256 indexed itemId, string nombre, uint256 precio, uint256 stock);
    /// @notice Se emite al activar o desactivar un ítem.
    event ItemEstadoCambiado(uint256 indexed itemId, bool activo);
    /// @notice Se emite al comprar un ítem con JOY.
    event ItemComprado(address indexed jugador, uint256 indexed itemId, uint256 precio, uint256 stockRestante);
    /// @notice Se emite al regalar un ítem a otro jugador (funcionalidad libre).
    event ItemRegalado(address indexed de, address indexed para, uint256 indexed itemId);
    /// @notice Se emite al enviar automáticamente el ETH acumulado al owner.
    event FondosRetirados(address indexed owner, uint256 importe);

    // ---------------------------------------------------------------------
    // Estado
    // ---------------------------------------------------------------------

    /// @notice Owner del juego: administra el catálogo y recibe el ETH.
    address public owner;
    /// @notice Contrato del token JOY.
    IJoyfeToken public immutable token;
    /// @notice Contrato de la whitelist.
    IJoyfeWhitelist public immutable whitelist;

    /// @notice Tipo de cambio fijo: JOY que se reciben por 1 ETH.
    uint256 public tipoCambio;
    /// @notice Umbral de ETH a partir del cual se retira automáticamente al owner.
    uint256 public umbralRetirada;

    /// @notice Número de ítems creados en el catálogo.
    uint256 public totalItems;

    /// @dev Datos de cada jugador registrado.
    mapping(address jugador => Jugador datos) private _jugadores;
    /// @dev Ítems del catálogo por id.
    mapping(uint256 itemId => Item item) private _items;
    /// @dev Inventario: jugador => itemId => cantidad.
    mapping(address jugador => mapping(uint256 itemId => uint256 cantidad)) private _inventario;
    /// @dev Lista de itemId que el jugador ha tenido alguna vez (para consultas).
    mapping(address jugador => uint256[] itemIds) private _inventarioIds;

    /// @dev Guarda contra reentrancia en la retirada automática.
    bool private _retirando;

    // ---------------------------------------------------------------------
    // Modificadores
    // ---------------------------------------------------------------------

    /// @dev Restringe la función al owner.
    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        _;
    }

    /// @dev Restringe la función a un jugador registrado y no baneado.
    modifier onlyAllowedPlayer() {
        if (bytes(_jugadores[msg.sender].aliasJugador).length == 0) revert JugadorNoRegistrado(msg.sender);
        if (whitelist.isBanned(msg.sender)) revert JugadorBaneado(msg.sender);
        _;
    }

    // ---------------------------------------------------------------------
    // Constructor
    // ---------------------------------------------------------------------

    /// @notice Despliega el juego enlazando token y whitelist.
    /// @param token_ Dirección del contrato JoyfeToken.
    /// @param whitelist_ Dirección del contrato JoyfeWhitelist.
    /// @param umbralRetirada_ Umbral en wei a partir del cual se retira el ETH (testnet: 0.01 ETH).
    /// @param tipoCambio_ JOY que se entregan por 1 ETH.
    constructor(address token_, address whitelist_, uint256 umbralRetirada_, uint256 tipoCambio_) {
        if (token_ == address(0) || whitelist_ == address(0)) revert DireccionCero();
        owner = msg.sender;
        token = IJoyfeToken(token_);
        whitelist = IJoyfeWhitelist(whitelist_);
        umbralRetirada = umbralRetirada_;
        tipoCambio = tipoCambio_;
    }

    // ---------------------------------------------------------------------
    // Administración (owner)
    // ---------------------------------------------------------------------

    /// @notice Da de alta (permite) un jugador llamando a la whitelist.
    /// @param jugador Dirección del jugador.
    function permitirJugador(address jugador) external onlyOwner {
        whitelist.permitir(jugador);
        emit JugadorPermitido(jugador, msg.sender);
    }

    /// @notice Banea un jugador llamando a la whitelist.
    /// @param jugador Dirección del jugador.
    function banearJugador(address jugador) external onlyOwner {
        whitelist.banear(jugador);
        emit JugadorBaneadoEvent(jugador, msg.sender);
    }

    /// @notice Crea un ítem nuevo en el catálogo.
    /// @param nombre Nombre del ítem.
    /// @param precio Precio en JOY (18 decimales).
    /// @param stock Unidades disponibles.
    /// @return itemId Identificador del ítem creado.
    function crearItem(string calldata nombre, uint256 precio, uint256 stock)
        external
        onlyOwner
        returns (uint256 itemId)
    {
        itemId = totalItems;
        _items[itemId] = Item({nombre: nombre, precio: precio, stock: stock, activo: true});
        totalItems = itemId + 1;
        emit ItemCreado(itemId, nombre, precio, stock);
    }

    /// @notice Activa o desactiva un ítem del catálogo.
    /// @param itemId Identificador del ítem.
    /// @param activo Nuevo estado.
    function setItemActivo(uint256 itemId, bool activo) external onlyOwner {
        if (itemId >= totalItems) revert ItemNoExiste(itemId);
        _items[itemId].activo = activo;
        emit ItemEstadoCambiado(itemId, activo);
    }

    /// @notice Cambia el umbral de retirada automática de ETH.
    /// @param nuevoUmbral Umbral en wei.
    function setUmbralRetirada(uint256 nuevoUmbral) external onlyOwner {
        umbralRetirada = nuevoUmbral;
    }

    /// @notice Cambia el tipo de cambio ETH→JOY.
    /// @param nuevoTipoCambio JOY por 1 ETH.
    function setTipoCambio(uint256 nuevoTipoCambio) external onlyOwner {
        tipoCambio = nuevoTipoCambio;
    }

    // ---------------------------------------------------------------------
    // Registro y juego
    // ---------------------------------------------------------------------

    /// @notice Registra al llamante con un nick.
    /// @dev Debe estar permitido y no baneado en la whitelist. No admite datos personales.
    /// @param nick Nick del jugador.
    function registrar(string calldata nick) external {
        if (bytes(nick).length == 0) revert AliasVacio();
        if (!whitelist.isAllowed(msg.sender)) revert NoPermitido(msg.sender);
        if (whitelist.isBanned(msg.sender)) revert JugadorBaneado(msg.sender);
        if (bytes(_jugadores[msg.sender].aliasJugador).length != 0) revert YaRegistrado(msg.sender);

        _jugadores[msg.sender] = Jugador({aliasJugador: nick, fechaAlta: uint64(block.timestamp), itemsComprados: 0, nivel: 1});
        emit JugadorRegistrado(msg.sender, nick, uint64(block.timestamp));
    }

    /// @notice Compra JOY enviando ETH al tipo de cambio fijo.
    /// @dev Si tras el swap el saldo del contrato alcanza el umbral, el ETH se
    ///      envía automáticamente al owner (sin función de retirada manual).
    function comprarJoy() external payable onlyAllowedPlayer {
        if (msg.value == 0) revert ImporteCero();
        uint256 joy = (msg.value * tipoCambio) / 1 ether;
        token.mint(msg.sender, joy);
        emit SwapRealizado(msg.sender, msg.value, joy);
        _retirarSiAlcanzaUmbral();
    }

    /// @notice Compra un ítem del catálogo pagando con JOY.
    /// @dev Requiere haber hecho `approve` a este contrato por el precio del ítem.
    /// @param itemId Identificador del ítem.
    function comprarItem(uint256 itemId) external onlyAllowedPlayer {
        if (itemId >= totalItems) revert ItemNoExiste(itemId);
        Item storage item = _items[itemId];
        if (!item.activo) revert ItemNoActivo(itemId);
        if (item.stock == 0) revert SinStock(itemId);

        item.stock -= 1;
        _jugadores[msg.sender].itemsComprados += 1;
        _anadirAlInventario(msg.sender, itemId);

        // El JOY pagado va a la tesorería del owner.
        token.transferFrom(msg.sender, owner, item.precio);

        emit ItemComprado(msg.sender, itemId, item.precio, item.stock);
    }

    /// @notice Funcionalidad libre: regala un ítem del inventario a otro jugador.
    /// @param itemId Ítem a regalar.
    /// @param destinatario Jugador registrado que lo recibe.
    function regalarItem(uint256 itemId, address destinatario) external onlyAllowedPlayer {
        if (_inventario[msg.sender][itemId] == 0) revert ItemNoEnInventario(itemId);
        if (bytes(_jugadores[destinatario].aliasJugador).length == 0) revert JugadorNoRegistrado(destinatario);
        if (whitelist.isBanned(destinatario)) revert JugadorBaneado(destinatario);

        _inventario[msg.sender][itemId] -= 1;
        _anadirAlInventario(destinatario, itemId);

        emit ItemRegalado(msg.sender, destinatario, itemId);
    }

    // ---------------------------------------------------------------------
    // Retirada automática de ETH
    // ---------------------------------------------------------------------

    /// @notice Recibe ETH enviado directamente y aplica la misma regla de retirada.
    receive() external payable {
        _retirarSiAlcanzaUmbral();
    }

    /// @dev Si el saldo del contrato alcanza el umbral, envía TODO el ETH al owner.
    ///      Se comprueba en el mismo momento en que el contrato sabe que ha recibido
    ///      ETH (dentro del swap y en `receive`), sin oráculos ni servicios externos.
    function _retirarSiAlcanzaUmbral() private {
        if (_retirando) revert Reentrada();
        uint256 saldo = address(this).balance;
        if (saldo == 0 || saldo < umbralRetirada) return;

        _retirando = true;
        (bool ok, ) = payable(owner).call{value: saldo}("");
        _retirando = false;
        if (!ok) revert RetiradaFallida(owner, saldo);
        emit FondosRetirados(owner, saldo);
    }

    // ---------------------------------------------------------------------
    // Consultas
    // ---------------------------------------------------------------------

    /// @notice Devuelve el perfil de un jugador.
    /// @param jugador Dirección del jugador.
    /// @return nick Alias del jugador.
    /// @return fechaAlta Timestamp del registro.
    /// @return itemsComprados Número de ítems comprados.
    /// @return nivel Nivel actual del jugador.
    /// @return registrado true si el jugador existe.
    function getPerfil(address jugador)
        external
        view
        returns (string memory nick, uint64 fechaAlta, uint32 itemsComprados, uint32 nivel, bool registrado)
    {
        Jugador storage j = _jugadores[jugador];
        return (j.aliasJugador, j.fechaAlta, j.itemsComprados, j.nivel, bytes(j.aliasJugador).length != 0);
    }

    /// @notice Devuelve el inventario de un jugador.
    /// @param jugador Dirección del jugador.
    /// @return itemIds Identificadores de los ítems poseídos.
    /// @return cantidades Cantidad de cada ítem.
    function getInventario(address jugador)
        external
        view
        returns (uint256[] memory itemIds, uint256[] memory cantidades)
    {
        uint256[] storage ids = _inventarioIds[jugador];
        uint256 total;
        for (uint256 i = 0; i < ids.length; i++) {
            if (_inventario[jugador][ids[i]] > 0) total++;
        }
        itemIds = new uint256[](total);
        cantidades = new uint256[](total);
        uint256 k;
        for (uint256 i = 0; i < ids.length; i++) {
            uint256 id = ids[i];
            uint256 cantidad = _inventario[jugador][id];
            if (cantidad > 0) {
                itemIds[k] = id;
                cantidades[k] = cantidad;
                k++;
            }
        }
    }

    /// @notice Devuelve los datos de un ítem del catálogo.
    /// @param itemId Identificador del ítem.
    /// @return item Datos del ítem.
    function getItem(uint256 itemId) external view returns (Item memory item) {
        if (itemId >= totalItems) revert ItemNoExiste(itemId);
        return _items[itemId];
    }

    /// @notice Indica cuántas unidades de un ítem tiene un jugador.
    /// @param jugador Dirección del jugador.
    /// @param itemId Identificador del ítem.
    /// @return cantidad Unidades en el inventario.
    function cantidadDeItem(address jugador, uint256 itemId) external view returns (uint256 cantidad) {
        return _inventario[jugador][itemId];
    }

    // ---------------------------------------------------------------------
    // Internas
    // ---------------------------------------------------------------------

    /// @dev Añade una unidad de ítem al inventario, registrando el id la primera vez.
    function _anadirAlInventario(address jugador, uint256 itemId) private {
        if (_inventario[jugador][itemId] == 0) {
            _inventarioIds[jugador].push(itemId);
        }
        _inventario[jugador][itemId] += 1;
    }
}
