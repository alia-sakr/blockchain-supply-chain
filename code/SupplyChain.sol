// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Supply Chain Smart Contract
// Based on Lab 8 and Lab 9 concepts
// Use Case: Product lifecycle tracking from manufacturer → shipment → delivery with payment

contract SupplyChain {

    // ─── State Enum (from Lab 8) ───────────────────────────────────────────────
    enum State { Created, Paid, Shipped, Received }

    // ─── Struct (from Lab 3) ──────────────────────────────────────────────────
    struct Product {
        uint    id;
        string  name;
        uint    price;       // price in wei
        State   state;
        address payable seller;
        address payable buyer;
    }

    // ─── State Variables ──────────────────────────────────────────────────────
    address public manufacturer;
    uint    public productCount;

    // Mapping (from Lab 2) ─ productId => Product
    mapping(uint => Product) public products;

    // ─── Events (from Lab 8) ──────────────────────────────────────────────────
    event ProductCreated(uint productId, string name, uint price, address seller);
    event ProductPaid   (uint productId, address buyer);
    event ProductShipped(uint productId);
    event ProductReceived(uint productId);

    // ─── Constructor (from Lab 5-eg3) ─────────────────────────────────────────
    constructor() {
        manufacturer = msg.sender;
        productCount = 0;
    }

    // ─── Modifiers (from Lab 5-eg3 & Lab 8) ──────────────────────────────────
    modifier onlyManufacturer() {
        require(msg.sender == manufacturer, "Only manufacturer allowed");
        _;
    }

    modifier onlySeller(uint _productId) {
        require(msg.sender == products[_productId].seller, "Not the seller");
        _;
    }

    modifier onlyBuyer(uint _productId) {
        require(msg.sender == products[_productId].buyer, "Not the buyer");
        _;
    }

    modifier inState(uint _productId, State _state) {
        require(products[_productId].state == _state, "Invalid state for this action");
        _;
    }

    // ─── Functions ────────────────────────────────────────────────────────────

    /**
     * @dev Create a new product (only manufacturer)
     * Builds on Lab 8 createProduct + Lab 9 price concept
     */
    function createProduct(string memory _name, uint _price) public onlyManufacturer {
        require(_price > 0, "Price must be greater than 0");
        productCount++;

        products[productCount] = Product({
            id:     productCount,
            name:   _name,
            price:  _price,
            state:  State.Created,
            seller: payable(msg.sender),
            buyer:  payable(address(0))
        });

        emit ProductCreated(productCount, _name, _price, msg.sender);
    }

    /**
     * @dev Buyer pays for a product (Lab 9 payForProduct + Lab 7-eg3 Ether transfer)
     */
    function payForProduct(uint _productId)
        public
        payable
        inState(_productId, State.Created)
    {
        Product storage p = products[_productId];
        require(msg.value == p.price, "Incorrect payment amount");
        require(msg.sender != p.seller, "Seller cannot buy own product");

        p.buyer = payable(msg.sender);
        p.state = State.Paid;

        // Transfer payment to seller (sendViaCall pattern from Lab 7-eg3)
        (bool sent, ) = p.seller.call{value: msg.value}("");
        require(sent, "Failed to send Ether");

        emit ProductPaid(_productId, msg.sender);
    }

    /**
     * @dev Seller ships the product after payment
     */
    function shipProduct(uint _productId)
        public
        onlySeller(_productId)
        inState(_productId, State.Paid)
    {
        products[_productId].state = State.Shipped;
        emit ProductShipped(_productId);
    }

    /**
     * @dev Buyer confirms receipt of the product
     */
    function confirmReceipt(uint _productId)
        public
        onlyBuyer(_productId)
        inState(_productId, State.Shipped)
    {
        products[_productId].state = State.Received;
        emit ProductReceived(_productId);
    }

    /**
     * @dev View product details (Lab 8 getProduct)
     */
    function getProduct(uint _productId)
        public
        view
        returns (
            uint    id,
            string memory name,
            uint    price,
            State   state,
            address seller,
            address buyer
        )
    {
        Product memory p = products[_productId];
        return (p.id, p.name, p.price, p.state, p.seller, p.buyer);
    }

    /**
     * @dev Returns a human-readable state label
     */
    function getStateLabel(uint _productId) public view returns (string memory) {
        State s = products[_productId].state;
        if (s == State.Created)  return "Created";
        if (s == State.Paid)     return "Paid";
        if (s == State.Shipped)  return "Shipped";
        if (s == State.Received) return "Received";
        return "Unknown";
    }
}
