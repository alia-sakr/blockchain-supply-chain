// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// ─────────────────────────────────────────────────────────────────────────────
//  SupplyChain_test.sol
//  Remix IDE Unit Tests  (paste into tests/ folder in Remix)
//  Run via: Remix → Plugin Manager → "Solidity Unit Testing"
// ─────────────────────────────────────────────────────────────────────────────

import "remix_tests.sol";
import "remix_accounts.sol";
import "../SupplyChain.sol";

contract SupplyChainTest {

    SupplyChain sc;

    // Remix test accounts
    address acc0 = TestsAccounts.getAccount(0); // manufacturer
    address acc1 = TestsAccounts.getAccount(1); // buyer

    // ── setUp runs before every test function ─────────────────────────────────
    function beforeEach() public {
        sc = new SupplyChain();   // deployer (this contract) = manufacturer
    }

    // ── Test 1: Manufacturer is set correctly on deploy ───────────────────────
    /// #sender: account-0
    function testManufacturerIsDeployer() public {
        Assert.equal(
            sc.manufacturer(),
            address(this),
            "Manufacturer should be the deployer"
        );
    }

    // ── Test 2: Product count starts at zero ─────────────────────────────────
    function testInitialProductCountIsZero() public {
        Assert.equal(sc.productCount(), uint(0), "Initial product count should be 0");
    }

    // ── Test 3: createProduct increments counter ──────────────────────────────
    function testCreateProductIncrementsCounter() public {
        sc.createProduct("Laptop", 1 ether);
        Assert.equal(sc.productCount(), uint(1), "Product count should be 1 after creation");
    }

    // ── Test 4: Created product has correct name and price ───────────────────
    function testCreatedProductDetails() public {
        sc.createProduct("Phone", 2 ether);
        (uint id, string memory name, uint price, SupplyChain.State state, , ) = sc.getProduct(1);

        Assert.equal(id,    uint(1),     "Product ID should be 1");
        Assert.equal(name,  "Phone",     "Product name should be Phone");
        Assert.equal(price, 2 ether,     "Product price should be 2 ether");
        Assert.equal(uint(state), uint(SupplyChain.State.Created), "State should be Created");
    }

    // ── Test 5: getStateLabel returns 'Created' after creation ───────────────
    function testStateLabelAfterCreate() public {
        sc.createProduct("Tablet", 1 ether);
        string memory label = sc.getStateLabel(1);
        Assert.equal(label, "Created", "State label should be Created");
    }

    // ── Test 6: Creating multiple products increments counter correctly ───────
    function testMultipleProductsCounter() public {
        sc.createProduct("Item A", 1 ether);
        sc.createProduct("Item B", 2 ether);
        sc.createProduct("Item C", 3 ether);
        Assert.equal(sc.productCount(), uint(3), "Product count should be 3");
    }

    // ── Test 7: Price must be greater than zero (expect revert) ───────────────
    /// #sender: account-0
    function testCreateProductZeroPriceFails() public {
        (bool success, ) = address(sc).call(
            abi.encodeWithSignature("createProduct(string,uint256)", "BadItem", uint(0))
        );
        Assert.equal(success, false, "Should revert when price is 0");
    }

    // ── Test 8: Non-manufacturer cannot create product (expect revert) ────────
    /// #sender: account-1
    function testNonManufacturerCannotCreate() public {
        (bool success, ) = address(sc).call(
            abi.encodeWithSignature("createProduct(string,uint256)", "Hack", uint(1 ether))
        );
        Assert.equal(success, false, "Non-manufacturer should not be able to create a product");
    }

    // ── Test 9: Seller cannot buy their own product (expect revert) ───────────
    function testSellerCannotBuyOwnProduct() public {
        sc.createProduct("Watch", 1 ether);
        (bool success, ) = address(sc).call{value: 1 ether}(
            abi.encodeWithSignature("payForProduct(uint256)", uint(1))
        );
        Assert.equal(success, false, "Seller should not be able to buy their own product");
    }

    // ── Test 10: Cannot ship a product that hasn't been paid ─────────────────
    function testCannotShipUnpaidProduct() public {
        sc.createProduct("Camera", 1 ether);
        (bool success, ) = address(sc).call(
            abi.encodeWithSignature("shipProduct(uint256)", uint(1))
        );
        Assert.equal(success, false, "Should not be able to ship an unpaid product");
    }
}
