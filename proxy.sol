// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract Proxy {
    // EIP-1967 storage slots (避免存储冲突)
    bytes32 private constant IMPLEMENTATION_SLOT = bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);
    bytes32 private constant ADMIN_SLOT = bytes32(uint256(keccak256("eip1967.proxy.admin")) - 1);

    event Upgraded(address indexed newImplementation);
    event AdminChanged(address previousAdmin, address newAdmin);

    constructor(address _implementation, address _admin) {
        require(_implementation.code.length > 0, "Invalid implementation");
        require(_admin != address(0), "Invalid admin");
        _setImplementation(_implementation);
        _setAdmin(_admin);
    }

    modifier onlyAdmin() {
        require(msg.sender == _admin(), "Proxy: caller is not admin");
        _;
    }

    // 获取实现与管理员地址
    function implementation() public view returns (address) {
        return _implementation();
    }

    function admin() public view returns (address) {
        return _admin();
    }

    // 升级逻辑合约
    function upgradeTo(address newImplementation) external onlyAdmin {
        require(newImplementation.code.length > 0, "Invalid implementation");
        _setImplementation(newImplementation);
        emit Upgraded(newImplementation);
    }

    // 更新管理员
    function updateAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "Invalid admin");
        emit AdminChanged(_admin(), newAdmin);
        _setAdmin(newAdmin);
    }

    fallback() external payable {
        _delegate(_implementation());
    }

    receive() external payable {
        _delegate(_implementation());
    }

    function _delegate(address impl) internal {
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }

    // 内部函数：设置实现和管理员地址
    function _setImplementation(address newImplementation) private {
        assembly {
            sstore(IMPLEMENTATION_SLOT, newImplementation)
        }
    }

    function _implementation() private view returns (address impl) {
        assembly {
            impl := sload(IMPLEMENTATION_SLOT)
        }
    }

    function _setAdmin(address newAdmin) private {
        assembly {
            sstore(ADMIN_SLOT, newAdmin)
        }
    }

    function _admin() private view returns (address adm) {
        assembly {
            adm := sload(ADMIN_SLOT)
        }
    }
}

