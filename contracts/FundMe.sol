// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";


contract FundMe {
    mapping (address => uint256) public fundersToAmount;
    
    AggregatorV3Interface internal dataFeed;

    uint256 constant MINIMUM_VALUE = 1e18; // 1e18 = 100000000000000

    uint256 constant TARGET = 1000 * 10 ** 18;
    address public owner;

    uint256 deploymentTimestamp;
    uint256 lockTime;

    address erc20Addr;

    bool public getFundSucess = false;

    constructor(uint256 _lockTime) {
        // Sepolia testnet
        dataFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        owner = msg.sender;
        deploymentTimestamp = block.timestamp;
        lockTime = _lockTime;
    }


    function fund() external payable {
        require(block.timestamp < deploymentTimestamp + lockTime, "Window is closed");
        require(convertEthToUsd(msg.value) >= MINIMUM_VALUE, "Send more ETH");
        fundersToAmount[msg.sender] = msg.value;
    }

    function getChainlinkDataFeedLatestAnswer() public view returns (int) {
        // prettier-ignore
        (
            /* uint80 roundId */,
            int256 answer,
            /*uint256 startedAt*/,
            /*uint256 updatedAt*/,
            /*uint80 answeredInRound*/
        ) = dataFeed.latestRoundData();
        return answer;
    }

    function convertEthToUsd(uint256 ethAmount) internal
    view
    returns(uint256) {
        uint256 ethPrice = uint256(getChainlinkDataFeedLatestAnswer());
        return ethAmount * ethPrice / (10 ** 8);
    }

    function getFund() external windowClosed onlyOwner {
        require(convertEthToUsd(address(this).balance) >= TARGET, "Target is not reached");
        payable(msg.sender).transfer(address(this).balance);
        fundersToAmount[msg.sender] = 0;
        getFundSucess = true; //flag
    }

    function transferOwnership(address newOnwer) public onlyOwner {
        owner = newOnwer;
    
    }

    function refund() external windowClosed {
        require(convertEthToUsd(address(this).balance) < TARGET, "Target is reached.");
        require(fundersToAmount[msg.sender] != 0, "there is no fund for you.");
        bool sucess;
        (sucess, ) = payable(msg.sender).call{value: fundersToAmount[msg.sender]}("");
        fundersToAmount[msg.sender] = 0;
    
    }

    function setErc20Addr(address _erc20Addr) public onlyOwner {
        erc20Addr = _erc20Addr;
    }

    function setFunderToAmount(address funder, uint256 amountToUpdate) external {
        require(msg.sender == erc20Addr, "You do not have permission to call this function");
        fundersToAmount[funder] = amountToUpdate;
    }

    modifier windowClosed() {
        require(block.timestamp  >= deploymentTimestamp + lockTime, "Window is closed");
        _;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "this function can only be called by the owner");
        _;
    }
}