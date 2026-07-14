// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./LiquidityPool.sol";

/**
 * @title PoolFactory
 * @dev Factory contract for creating and managing regional liquidity pools
 */
contract PoolFactory {
    address public owner;
    address[] public pools;
    address public stakingTokenAddress;
    
    mapping(string => bool) public regionExists;
    mapping(address => string) public poolToRegion;
    mapping(string => address) public regionToPool;
    
    event PoolCreated(
        address indexed poolAddress, 
        string regionName, 
        address indexed createdBy
    );
    
    event StakingTokenUpdated(address indexed newStakingToken);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "PoolFactory: caller is not the owner");
        _;
    }
    
    constructor(address _stakingTokenAddress) {
        require(_stakingTokenAddress != address(0), "PoolFactory: invalid staking token address");
        owner = msg.sender;
        stakingTokenAddress = _stakingTokenAddress;
    }
    
   function createPool(string memory _regionName) external onlyOwner {
    require(bytes(_regionName).length > 0, "PoolFactory: region name cannot be empty");
    require(!regionExists[_regionName], "PoolFactory: region already exists");
    require(stakingTokenAddress != address(0), "PoolFactory: staking token not set");
    
    LiquidityPool newPool = new LiquidityPool(_regionName, owner, stakingTokenAddress, address(this));
    
    address poolAddress = address(newPool);
    require(poolAddress != address(0), "PoolFactory: pool deployment failed");
    
    pools.push(poolAddress);
    regionExists[_regionName] = true;
    poolToRegion[poolAddress] = _regionName;
    regionToPool[_regionName] = poolAddress;
    
    emit PoolCreated(poolAddress, _regionName, msg.sender);
}
    
    function getPools() external view returns (address[] memory) {
        return pools;
    }
    
    function updateStakingToken(address _newStakingToken) external onlyOwner {
        require(_newStakingToken != address(0), "PoolFactory: invalid staking token address");
        stakingTokenAddress = _newStakingToken;
        emit StakingTokenUpdated(_newStakingToken);
    }
}
