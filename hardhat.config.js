require("@nomicfoundation/hardhat-toolbox");
require("@chainlink/env-enc").config

const SEPOLIA_URL = process.env.SEPOLIA_URL
const PRIVATE_KEY = process.env.PRIVATE_KEY
/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: "0.8.28",
  networks: {
    sepolia: {
      url: "https://worldchain-sepolia.g.alchemy.com/v2/wAIi3ahD5-5sBR-A4vcq4",
      accounts: ["40f5d77eb94dd941dd0500f91ea4a1eb50abe7e8217f7eba6698df8e4c303c27"]
    }
  }
};

/* 
Test_only account private key:
40f5d77eb94dd941dd0500f91ea4a1eb50abe7e8217f7eba6698df8e4c303c27
*/