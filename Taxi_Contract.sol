// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title Taxi Services
/// @notice Demonstration contract for taxi fares and a simulated journey lifecycle.
contract TaxiServices {
    address public taxiDriver;
    address public regulationEntity;

    uint256 public ownerBalance;
    uint256 public pricePerKM;
    uint256 public kmIncrease;
    uint256 public destination;
    uint256 public taxiDriverBalance;

    bool public journeyInProgress;
    bool public arrivedDestination;

    event PricePerKMSet(address indexed regulationEntity, uint256 pricePerKM);
    event KMIncreaseSet(address indexed taxiDriver, uint256 kmIncrease);
    event DestinationChosen(
        address indexed customer,
        uint256 destinationKM,
        uint256 kmIncrease,
        uint256 pricePerKM,
        uint256 totalPrice
    );
    event PaymentReceived(address indexed customer, uint256 amount);
    event ArrivedDestination(address indexed taxiDriver, uint256 destinationKM);
    event BalanceWithdrawn(address indexed taxiDriver, uint256 amount);

    modifier onlyTaxiDriver() {
        require(msg.sender == taxiDriver, "Only the taxi driver can call this function");
        _;
    }

    modifier onlyRegulationEntity() {
        require(msg.sender == regulationEntity, "Only the regulation entity can call this function");
        _;
    }

    constructor(address _regulationEntity) {
        require(_regulationEntity != address(0), "Invalid regulation entity");
        taxiDriver = msg.sender;
        regulationEntity = _regulationEntity;
    }

    /// @notice Regulator sets the base fare, denominated in wei per kilometre.
    function setPricePerKM(uint256 _pricePerKM) external onlyRegulationEntity {
        require(_pricePerKM > 0, "Price per km must be greater than zero");
        pricePerKM = _pricePerKM;
        emit PricePerKMSet(msg.sender, _pricePerKM);
    }

    /// @notice Driver chooses the threshold after which the fare is 10% higher.
    function setKMIncrease(uint256 _kmIncrease) external onlyTaxiDriver {
        require(_kmIncrease > 0, "Threshold must be greater than zero");
        kmIncrease = _kmIncrease;
        emit KMIncreaseSet(msg.sender, _kmIncrease);
    }

    /// @notice Customer selects a destination distance and pays the exact fare.
    /// @dev If the distance is greater than kmIncrease, the total fare is 110% of base.
    /// Integer division rounds any fractional wei down.
    function chooseDestination(uint256 _km) external payable {
        require(!journeyInProgress, "A journey is already in progress");
        require(_km > 0, "Distance must be greater than zero");
        require(pricePerKM > 0, "Base fare has not been set");
        require(kmIncrease > 0, "Distance threshold has not been set");

        uint256 totalPrice = pricePerKM * _km;
        if (_km > kmIncrease) {
            totalPrice = (totalPrice * 110) / 100;
        }
        require(msg.value == totalPrice, "Payment must equal the exact fare");

        destination = _km;
        ownerBalance += msg.value;
        journeyInProgress = true;
        arrivedDestination = false;

        emit DestinationChosen(msg.sender, _km, kmIncrease, pricePerKM, totalPrice);
        emit PaymentReceived(msg.sender, msg.value);
    }

    /// @notice Simulates the driver completing the currently active journey.
    /// @dev This is a manual simulation; it does not verify GPS or real-world arrival.
    function driving() external onlyTaxiDriver {
        require(journeyInProgress, "No journey is in progress");
        journeyInProgress = false;
        arrivedDestination = true;
        emit ArrivedDestination(msg.sender, destination);
    }

    /// @notice Driver withdraws accumulated fares after a journey has been marked complete.
    function withdrawBalance() external onlyTaxiDriver {
        require(arrivedDestination, "A journey must arrive before withdrawal");
        uint256 amount = ownerBalance;
        require(amount > 0, "No balance to withdraw");

        // Checks-effects-interactions: clear accounting before transferring funds.
        ownerBalance = 0;
        taxiDriverBalance += amount;
        arrivedDestination = false;

        (bool success, ) = payable(taxiDriver).call{value: amount}("");
        require(success, "Withdrawal transfer failed");
        emit BalanceWithdrawn(taxiDriver, amount);
    }

    /// @notice Returns the current base fare in wei per kilometre.
    function getPricePerKM() external view returns (uint256) {
        return pricePerKM;
    }

    /// @notice Returns the distance threshold for the 10% fare increase.
    function getPricePerKM_Increase() external view returns (uint256) {
        return kmIncrease;
    }

    /// @notice Returns the current destination distance in kilometres.
    function getDestination() external view returns (uint256) {
        return destination;
    }
}
