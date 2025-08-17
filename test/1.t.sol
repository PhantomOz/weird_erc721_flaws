// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/1/DualStandardNFT.sol";
import {BadMarketplace} from "../src/1/BadMarketplace.sol";
import "../src/1/GoodMarketplace.sol";

contract DualStandardTest is Test {
    DualStandardNFT internal dualNft;
    BadMarketplace internal badMarketplace;
    GoodMarketplace internal goodMarketplace;

    address internal seller = makeAddr("seller");
    address internal buyer = makeAddr("buyer");

    function setUp() public {
        dualNft = new DualStandardNFT();
        badMarketplace = new BadMarketplace();

        // Seller mints 10 unique NFTs (Token IDs 1 through 10)
        for (uint i = 0; i < 10; i++) {
            dualNft.mint(seller);
        }
    }

    function test_Exploit_IncorrectAssetAmountTransferred() public {
        uint256 tokenIdToSell = 1;
        uint256 price = 5;
        vm.prank(seller);
        dualNft.setApprovalForAll(address(badMarketplace), true);

        assertEq(dualNft.ownerOf(1), seller);
        assertEq(dualNft.ownerOf(5), seller);

        // --- FIX: Explicitly cast the contract to the required interface ---
        badMarketplace.executeSale(
            IAmbiguousNFT(address(dualNft)),
            seller,
            buyer,
            tokenIdToSell,
            price
        );

        assertEq(dualNft.ownerOf(1), buyer, "Token 1 should be transferred");
        assertEq(dualNft.ownerOf(2), buyer, "Token 2 should be transferred");
        assertEq(dualNft.ownerOf(3), buyer, "Token 3 should be transferred");
        assertEq(dualNft.ownerOf(4), buyer, "Token 4 should be transferred");
        assertEq(dualNft.ownerOf(5), buyer, "Token 5 should be transferred");
        assertEq(
            dualNft.ownerOf(6),
            seller,
            "Token 6 should NOT be transferred"
        );
    }

    function test_Mitigation_AmbiguousStandardIsRejected() public {
        goodMarketplace = new GoodMarketplace();

        uint256 tokenIdToSell = 1;
        uint256 price = 5;

        vm.expectRevert(
            "Ambiguous token standard: supports both ERC721 and ERC1155"
        );
        // --- FIX: Explicitly cast the contract to the required interface ---
        goodMarketplace.executeSale(
            IAmbiguousNFT(address(dualNft)),
            seller,
            buyer,
            tokenIdToSell,
            price
        );
    }
}
