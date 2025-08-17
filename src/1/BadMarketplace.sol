// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./IAmbiguousNFT.sol";

contract BadMarketplace {
    bytes4 private constant ERC1155_INTERFACE_ID = 0xd9b67a26;

    function executeSale(
        IAmbiguousNFT token,
        address from,
        address to,
        uint256 tokenId,
        uint256 price
    ) public {
        if (token.supportsInterface(ERC1155_INTERFACE_ID)) {
            token.safeTransferFrom(from, to, tokenId, price, "");
        }
    }
}
