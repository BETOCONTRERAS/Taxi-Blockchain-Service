Principle 1: Design Before Code



Participants (who interact):

\- Customer (orders a taxi,

&#x09;chooses destination (km),

&#x09;makes an exact payment)



\- Taxi Driver (drives the car,

&#x09;chooses from what km starts charging 10% more per km (if destination >100km price per km +10%),

&#x09;withdrawns payment)

\- Regulation Entity (sets price per km for all taxis)







Scope / Non-scope

In scope

•	Owner only - km price increase (kmIncrease).

•	Customer - Exact payment made for the destination km (chooseDestination).

•	Owner withdrawal of accumulated funds (withdrawBalance).

•	Public reads (getPricePerKM, getPricePerKM\_Increase, destanation, public vars).



Out of scope

•	Car-type availability options.

•	Taxi Driver, Customer personal info (i.e. Name, email, phone number)

•	Refunds, tips, discounts, taxes.

•	Booking for an specific time.





Data model (high level)

•	taxiDriver : address (may change, many taxi drivers might available)

•	ownerBalance : uint256

•	pricePerKM : uint256

•	kmIncrease : uint256

•	destination : uint256

•	taxiDriverBalance : uint256







Identify Users \& Use Cases

Actors

• taxiDriver

o	Drives the car

o	Sets from what km (within range)the price is increased by 10%

o	Withdraw accumulated funds

o	View menu price per km / destination



•	Customer

o	View menu price per km

o	Place an order (exact ether)



•	regulationEntity

o	Sets price per km

o	View menu price per km / destination





Use Cases



•	Drives car (taxiDriver)-> drives the car ; emits arrivedDestination

•	Sets price per km (regulationEntity)  sets price per km in wei (1 Ether = 1000000000000000000 or 10 18 wei)

•	chooseDestination (Customer)  pay price per km × quantity exactly; emits destination \& paymentReceived.

•	Withdraw balance (Owner)  transfer accumulated ownerBalance to owner if arrivedDestination is true.

•	View price per km, km range (Anyone)  read-only getPricePerKM, kmIncrease.







DATA

|pricePerKM|uint256|set price given by regulationEntity|
|-|-|-|
|chooseDestination|uint256|given by Customer, emits destination and pays destination.price|
|destination|uint256|emitted by Customer after chooseDestination. If destination > kmIncrease = destination.price \* 1.10|
|kmIncrease|uint256|set by the taxiDriver, after how many km will the taxiDriver increase by 10% the pricePerKM|
|destination.price|uint256()|Exact  price per km  = pricePerKM \* destination<br />(1 eth = 10 18 wei)|
|driving|String|Can only be called by taxiDriver. It simulates driving|
|taxiDriver|address|Contract admin; deployer; withdraws funds; controls menu|
|km|uint256|value to store number values to work with, and to get input from customer|





ROLES

|onlyTaxiDriver|taxiDriver|Calls: withdrawBalance, kmIncrease, driving|
|-|-|-|
|Customer|Any EOA/contract willing to pay exact wei|Calls: chooseDestination,|
|regulationEntity|adderss|Calls: sets pricePerKM|
|Public|Anyone|view Only|





RULES



|Rule|Description|Purpose|
|-|-|-|
|Exact payment|msg.value == totalPrice in chooseDestination.|Prevents underpayment or overpayment.|
|10% distance increase|If km > kmIncrease, the fare is pricePerKM × km × 110 / 100.|Applies the higher fare only when the journey exceeds the driver’s threshold.|
|Positive distance and fare settings|km, pricePerKM and kmIncrease must be greater than zero.|Prevents invalid journeys and fares being calculated before required settings exist.|
|Role restrictions|Only regulationEntity can call setPricePerKM; only taxiDriver can set kmIncrease, simulate driving or withdraw.|Keeps fare setting, driver actions and withdrawals within their assigned roles.|
|One active journey|chooseDestination requires journeyInProgress to be false.|Prevents a new journey from overwriting the active journey’s destination.|
|Arrival required before withdrawal|withdrawBalance requires arrivedDestination to be true.|Prevents the driver withdrawing fares before a journey is marked complete.|
|CEI withdrawal pattern|withdrawBalance clears ownerBalance before transferring funds.|Reduces re-entrancy risk by updating contract accounting before the external call.|
|Checked transfer|The withdrawal uses call and requires the transfer to succeed.|Supports contract wallets and reverts safely if the transfer fails.|
|Overflow protection|Solidity 0.8 checked arithmetic applies to fare calculations and balances.|Reverts calculations that exceed the `uint256` range.|





TRANSACTIONS / VIEWS

|withdrawBalance|Transaction|Sends funds to owner; zeroes ownerBalance.|
|-|-|-|
|chooseDestination|Transaction(payable)|Called by Customer; emits destination and pays destination.price|
|getDestination|view|returns km (uint256); no state change|
||||





Contract Diagram (structure and access rules)





Contract: Taxi Services



Attributes

•	taxiDriver : address

•	taxiDriverBalance : uint256

•	kmIncrease : uint256

•	menu : mapping(uint256 ⇒ MenuItem)

•	struct MenuItem { name : string; price : uint256 }



Events

•	chooseDestination(uint km , uint kmIncrease, uint pricePerKM)

•	PaymentReceived(customer, amount)



Access Rules

•	onlyTaxiDriver → kmIncrease, withdrawBalance, driving

•	Public/Anyone → getDestination, public variables

•	Customer flow → chooseDestination with exact payment

•	regulationEntity → asign pricePerKM (uint)



Functions

•	constructor() → sets taxiDriver = msg.sender



•	chooseDestination(uint km) payable  -> checks if pricePerKM is correct

&#x09;	(given by regulationEntity and calls);

&#x09;	calls kmValidation() as a checker. Assigns value to destination, if 		(!kmValidation) make customer pay destination.price, else 			destination.price \* 1.10.



•	kmValidation (uint km, uint kmIncrease) -> validates If destination > 			kmIncrease. Boolean



•	withdrawBalance() onlyTaxiDriver



•	getDestination(uint destination) view returns (uint km)

