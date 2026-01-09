//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SupplyChain {
    address public owner;

    constructor() {
        owner = msg.sender;  // msg.sender = address that deployed the contract
    }

    // Modifier: reusable code that runs before a function
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");  // FIXED: added semicolon and error message
        _;  // This means "run the rest of the function here"
    }

    // Enum: a custom type with predefined options (like a dropdown menu)
    enum Stage {
        Init,
        RawMaterialSupply,
        Manufacture,
        Distribution,
        Retail,
        Sold
    }

    // Counters to track how many of each participant type we have
    uint256 public productCtr = 0;
    uint256 public rmsCtr = 0;      // FIXED: was unit256
    uint256 public manCtr = 0;      // FIXED: was unit256
    uint256 public disCtr = 0;      // FIXED: was unit256
    uint256 public retCtr = 0;      // FIXED: was unit256

    // Struct: a custom data type (like a class in other languages)
    struct Product {
        uint256 id;
        string name;
        string description;
        uint256 RMSid;  // Which raw material supplier
        uint256 MANid;  // Which manufacturer
        uint256 DISid;  // Which distributor
        uint256 RETid;  // Which retailer
        Stage stage;    // Current stage in supply chain
    }

    // Mapping: like a dictionary/hash table. Key -> Value
    mapping(uint256 => Product) public ProductStock;

    struct rawMaterialSupplier {
        address addr;
        uint256 id;
        string name;
        string place;
    }

    mapping(uint256 => rawMaterialSupplier) public RMS;

    struct manufacturer {
        address addr;
        uint256 id;
        string name;
        string place;
    }

    mapping(uint256 => manufacturer) public MAN;

    struct distributor {
        address addr;
        uint256 id;
        string name;
        string place;
    }

    mapping(uint256 => distributor) public DIS;

    struct retailer {
        address addr;
        uint256 id;
        string name;
        string place;
    }

    mapping(uint256 => retailer) public RET;

    // ============ ADDING PARTICIPANTS (only owner can add) ============

    function addRMS(address _address, string memory _name, string memory _place) public onlyOwner {
        rmsCtr++;
        RMS[rmsCtr] = rawMaterialSupplier(_address, rmsCtr, _name, _place);
    }

    function addManufacturer(address _address, string memory _name, string memory _place) public onlyOwner {
        manCtr++;
        MAN[manCtr] = manufacturer(_address, manCtr, _name, _place);
    }

    function addDistributor(address _address, string memory _name, string memory _place) public onlyOwner {
        disCtr++;
        DIS[disCtr] = distributor(_address, disCtr, _name, _place);
    }

    function addRetailer(address _address, string memory _name, string memory _place) public onlyOwner {
        retCtr++;
        RET[retCtr] = retailer(_address, retCtr, _name, _place);
    }

    // ============ HELPER FUNCTIONS ============

    function showStage(uint256 _productID) public view returns (string memory) {
        require(productCtr > 0, "No products exist");
        if(ProductStock[_productID].stage == Stage.Init) return "Product Ordered";  // FIXED: missing quote
        else if(ProductStock[_productID].stage == Stage.RawMaterialSupply) return "Raw Material Supply Stage";
        else if(ProductStock[_productID].stage == Stage.Manufacture) return "Manufacturer Stage";
        else if(ProductStock[_productID].stage == Stage.Distribution) return "Distribution Stage";
        else if(ProductStock[_productID].stage == Stage.Retail) return "Retail Stage";
        else if(ProductStock[_productID].stage == Stage.Sold) return "Product Sold";
        return "";
    }

    // Private view functions to find participant IDs by address
    function findRMS(address _address) private view returns(uint256) {  // FIXED: added parameter
        require(rmsCtr > 0, "No RMS registered");
        for(uint256 i = 1; i <= rmsCtr; i++) {
            if(RMS[i].addr == _address) return RMS[i].id;
        }
        return 0;
    }

    function findMAN(address _address) private view returns(uint256) {  // FIXED: added return type
        require(manCtr > 0, "No manufacturers registered");
        for (uint256 i = 1; i <= manCtr; i++) {
            if(MAN[i].addr == _address) return MAN[i].id;
        }
        return 0;
    }

    function findDIS(address _address) private view returns (uint256) {
        require(disCtr > 0, "No distributors registered");
        for(uint256 i = 1; i <= disCtr; i++) {
            if (DIS[i].addr == _address) return DIS[i].id;
        }
        return 0;  // FIXED: moved inside function
    }

    function findRET(address _address) private view returns(uint256) {  // FIXED: added view
        require(retCtr > 0, "No retailers registered");
        for(uint256 i = 1; i <= retCtr; i++) {  // FIXED: was i < retCtr
            if(RET[i].addr == _address) return RET[i].id;
        }
        return 0;
    }

    // ============ SUPPLY CHAIN STAGE FUNCTIONS ============

    function RMSsupply(uint256 _productID) public {
        require(_productID > 0 && _productID <= productCtr, "Invalid product ID");
        uint256 _id = findRMS(msg.sender);  // FIXED: was findRMS() without parameter
        require(_id > 0, "Caller is not a registered RMS");
        require(ProductStock[_productID].stage == Stage.Init, "Product not in Init stage");
        ProductStock[_productID].RMSid = _id;
        ProductStock[_productID].stage = Stage.RawMaterialSupply;
    }

    function Manufacturing(uint256 _productID) public {
        require(_productID > 0 && _productID <= productCtr, "Invalid product ID");
        uint256 _id = findMAN(msg.sender);
        require(_id > 0, "Caller is not a registered manufacturer");
        require(ProductStock[_productID].stage == Stage.RawMaterialSupply, "Product not ready for manufacturing");  // FIXED: semicolon
        ProductStock[_productID].MANid = _id;
        ProductStock[_productID].stage = Stage.Manufacture;
    }

    function Distribute(uint256 _productID) public {
        require(_productID > 0 && _productID <= productCtr, "Invalid product ID");
        uint256 _id = findDIS(msg.sender);
        require(_id > 0, "Caller is not a registered distributor");
        require(ProductStock[_productID].stage == Stage.Manufacture, "Product not ready for distribution");
        ProductStock[_productID].DISid = _id;
        ProductStock[_productID].stage = Stage.Distribution;
    }

    function Retail(uint256 _productID) public {  // FIXED: unit256 -> uint256
        require(_productID > 0 && _productID <= productCtr, "Invalid product ID");  // FIXED: _ProductID -> _productID
        uint256 _id = findRET(msg.sender);
        require(_id > 0, "Caller is not a registered retailer");
        require(ProductStock[_productID].stage == Stage.Distribution, "Product not ready for retail");
        ProductStock[_productID].RETid = _id;
        ProductStock[_productID].stage = Stage.Retail;
    }

    function sold(uint256 _productID) public {  // FIXED: pbulic -> public
        require(_productID > 0 && _productID <= productCtr, "Invalid product ID");  // FIXED: _ProductID -> _productID
        uint256 _id = findRET(msg.sender);
        require(_id > 0, "Caller is not a registered retailer");
        require(_id == ProductStock[_productID].RETid, "Only assigned retailer can mark as sold");
        require(ProductStock[_productID].stage == Stage.Retail, "Product not in retail stage");  // FIXED: = to ==
        ProductStock[_productID].stage = Stage.Sold;
    }

    function addProduct(string memory _name, string memory _description) public onlyOwner {  // FIXED: onlyByOwner -> onlyOwner
        require((rmsCtr > 0) && (manCtr > 0) && (disCtr > 0) && (retCtr > 0), "All participant types must be registered");
        productCtr++;
        ProductStock[productCtr] = Product(productCtr, _name, _description, 0, 0, 0, 0, Stage.Init);  // FIXED: product -> Product, STAGE -> Stage
    }
}