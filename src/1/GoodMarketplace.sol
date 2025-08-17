// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./IAmbiguousNFT.sol";

/**
 * @title GoodMarketplace
 * @dev A marketplace with robust detection logic. It will reject contracts
 * that implement conflicting standards.
 */
contract GoodMarketplace {
    bytes4 private constant ERC721_INTERFACE_ID = 0x80ac58cd;
    bytes4 private constant ERC1155_INTERFACE_ID = 0xd9b67a26;

    function executeSale(
        IAmbiguousNFT token,
        address from,
        address to,
        uint256 tokenId,
        uint256 price
    ) public {
        bool isERC721 = token.supportsInterface(ERC721_INTERFACE_ID);
        bool isERC1155 = token.supportsInterface(ERC1155_INTERFACE_ID);

        // --- MITIGATION ---
        // Check for ambiguity and revert if the contract is non-standard.
        require(
            !(isERC721 && isERC1155),
            "Ambiguous token standard: supports both ERC721 and ERC1155"
        );

        require(isERC721, "Token is not a valid ERC721");

        // Now we can safely call the correct ERC721 transfer function.
        // The `price` is used for payment logic, not for the `amount` of assets.
        token.transferFrom(from, to, tokenId);
    }
}
