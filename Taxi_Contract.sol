// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
// Define the Restaurant contract
contract Restaurant {
    // State variable that stores the owner's address (An Ethereum address is 20 bytes = 160 bits.)
    address public owner;  
    // State variable that keeps track of the owner's balance within the contract (32 bytes)
    uint public ownerBalance;

    // Define the structure of a menu item
    struct MenuItem {
        string name; // Name of the item (e.g., "Burger")
        uint price;  // Price of the item in wei (smallest unit of Ether)
    }

    // Mapping to store menu items, accessible by an item ID (integer)
    mapping(uint => MenuItem) public menu;
    uint public menuItemCount; // Counter for menu items, used to assign unique IDs

    // Events that will be emitted during certain actions, helpful for tracking in the blockchain
    event MenuItemAdded(uint itemId, string name, uint price); // Emitted when a new item is added to the menu
    event OrderPlaced(address customer, uint itemId, uint quantity, uint totalCost); // Emitted when an order is placed
    event PaymentReceived(address customer, uint amount); // Emitted when payment is received for an order

    // Modifier to restrict certain functions to the owner only
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can perform this action."); // Check that the function caller is the owner
        _; // Continue executing the function
    }

    // Constructor function, runs only once when the contract is deployed
    constructor() {
        owner = msg.sender; // Set the contract deployer as the owner
    }

    // Function to add a new item to the menu
    function addMenuItem(string memory _name, uint _price) public onlyOwner {
        // Create a new menu item and store it in the menu mapping
        menu[menuItemCount] = MenuItem(_name, _price);
        emit MenuItemAdded(menuItemCount, _name, _price); // Emit an event for tracking
        menuItemCount++; // Increment the menu item count
    }

    // Function to place an order for a specific item and quantity
    function placeOrder(uint _itemId, uint _quantity) public payable {
        require(_itemId < menuItemCount, "Invalid menu item."); // Ensure the item ID is valid
        MenuItem memory item = menu[_itemId]; // Retrieve the menu item based on item ID
        uint totalCost = item.price * _quantity; // Calculate the total cost of the order
        require(msg.value == totalCost, "Incorrect payment amount."); // Ensure the sent amount matches the total cost

        ownerBalance += msg.value; // Update the owner's balance in the contract with the payment
        emit OrderPlaced(msg.sender, _itemId, _quantity, totalCost); // Emit an event for the order placement
        emit PaymentReceived(msg.sender, msg.value); // Emit an event for the payment received
    }

    // Function that allows the owner to withdraw funds from the contract balance
    function withdrawBalance() public onlyOwner {
        uint amount = ownerBalance; // Retrieve the current balance available for withdrawal
        ownerBalance = 0; // Reset the owner's balance to zero after withdrawal
        payable(owner).transfer(amount); // Transfer the balance to the owner's address
    }

    // Function to get details of a specific menu item
    function getMenuItem(uint _itemId) public view returns (string memory name, uint price) {
        require(_itemId < menuItemCount, "Invalid menu item."); // Ensure the item ID is valid
        MenuItem memory item = menu[_itemId]; // Retrieve the item details
        return (item.name, item.price); // Return the item's name and price
    }
}
