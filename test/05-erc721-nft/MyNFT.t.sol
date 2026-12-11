// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MyNFT} from "../../src/05-erc721-nft/MyNFT.sol";

contract MyNFTTest is Test {
    MyNFT internal nft;
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    function setUp() public {
        nft = new MyNFT();
    }

    function testMintTwoNftsWithDistinctIds() public {
        uint256 firstId = nft.mint(alice);
        uint256 secondId = nft.mint(alice);

        assertEq(firstId, 1);
        assertEq(secondId, 2);
        assertEq(nft.ownerOf(1), alice);
        assertEq(nft.ownerOf(2), alice);
        assertEq(nft.balanceOf(alice), 2);
    }

    function testTransferOneNftAndCheckOwners() public {
        nft.mint(alice); // token 1
        nft.mint(alice); // token 2

        vm.prank(alice);
        nft.transferFrom(alice, bob, 1);

        assertEq(nft.ownerOf(1), bob);
        assertEq(nft.ownerOf(2), alice);
        assertEq(nft.balanceOf(alice), 1);
        assertEq(nft.balanceOf(bob), 1);
    }

    function testNonOwnerCannotMint() public {
        vm.prank(alice);
        vm.expectRevert();
        nft.mint(alice);
    }

    function testStrangerCannotTransferOthersNft() public {
        nft.mint(alice);
        vm.prank(bob);
        vm.expectRevert();
        nft.transferFrom(alice, bob, 1);
    }

    function testOwnerOfNonexistentTokenReverts() public {
        vm.expectRevert();
        nft.ownerOf(999);
    }
}
