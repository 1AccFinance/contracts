// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LogicV2 {
    uint256 public value;
    function setValue(uint256 _value) public {
        value = _value * 2;
    }
}
