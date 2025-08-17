// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import "openzeppelin-contracts/contracts/token/ERC1155/ERC1155.sol";

contract DualStandardNFT is ERC721, ERC1155 {
    uint256 public nextTokenId = 1;

    constructor() ERC721("Dual Standard NFT", "DUAL") ERC1155("") {}

    function mint(address to) public {
        _mint(to, nextTokenId);
        nextTokenId++;
    }

    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC721, ERC1155) returns (bool) {
        return super.supportsInterface(interfaceId);
    }

    // This internal function MUST be overridden to resolve the conflict between the parent contracts.
    function _setApprovalForAll(
        address owner,
        address operator,
        bool approved
    ) internal override(ERC721, ERC1155) {
        // We explicitly call both parent implementations to ensure state is consistent in both.
        ERC721._setApprovalForAll(owner, operator, approved);
        ERC1155._setApprovalForAll(owner, operator, approved);
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) public override(ERC1155) {
        require(
            from == _msgSender() || isApprovedForAll(from, _msgSender()),
            "ERC1155: caller is not owner nor approved"
        );
        for (uint256 i = 0; i < amount; i++) {
            uint256 tokenIdToTransfer = id + i;
            _transfer(from, to, tokenIdToTransfer);
        }
    }

    // This override may be needed depending on the OZ version to resolve other internal conflicts.
    function _update(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts
    ) internal override(ERC1155) {
        super._update(from, to, ids, amounts);
    }
}
