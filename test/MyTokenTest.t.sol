// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/IERC6093.sol";

contract MyTokenTest is Test {
    MyToken internal token;

    address internal owner = makeAddr("owner");
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    uint256 internal constant INITIAL_SUPPLY = 1_000_000;
    uint256 internal constant INITIAL_SUPPLY_WEI = INITIAL_SUPPLY * 1e18;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event TokensMinted(address indexed to, uint256 amount);

    function setUp() public {
        token = new MyToken(owner, INITIAL_SUPPLY);
    }

    /* ---------------------------------------------------------------------- */
    /*                              DEPLOYMENT                                */
    /* ---------------------------------------------------------------------- */

    function test_DeploymentSetsOwner() public view {
        assertEq(token.owner(), owner);
    }

    function test_DeploymentRevertsOnZeroInitialSupply() public {
        vm.expectRevert(MyToken.MyToken__InvalidInitialSupply.selector);
        new MyToken(owner, 0);
    }

    function test_DeploymentRevertsOnZeroOwner() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableInvalidOwner.selector, address(0)));
        new MyToken(address(0), INITIAL_SUPPLY);
    }

    function test_InitialSupplyGoesToOwner() public view {
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI);
    }

    /* ---------------------------------------------------------------------- */
    /*                            TOKEN METADATA                              */
    /* ---------------------------------------------------------------------- */

    function test_Name() public view {
        assertEq(token.name(), "Nexora Token");
    }

    function test_Symbol() public view {
        assertEq(token.symbol(), "NXR");
    }

    function test_Decimals() public view {
        assertEq(token.decimals(), 18);
    }

    function test_InitialSupplyIsScaledByDecimals() public view {
        assertEq(token.totalSupply(), INITIAL_SUPPLY * 10 ** token.decimals());
    }

    /* ---------------------------------------------------------------------- */
    /*                               TRANSFERS                                */
    /* ---------------------------------------------------------------------- */

    function test_TransferMovesTokens() public {
        vm.prank(owner);
        bool ok = token.transfer(alice, 1_000e18);
        assertTrue(ok);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - 1_000e18);
        assertEq(token.balanceOf(alice), 1_000e18);
    }

    function test_TransferEmitsEvent() public {
        vm.expectEmit(true, true, false, true, address(token));
        emit Transfer(owner, alice, 500e18);

        vm.prank(owner);
        token.transfer(alice, 500e18);
    }

    function test_TransferRevertsOnInsufficientBalance() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, alice, 0, 1e18));

        vm.prank(alice);
        token.transfer(bob, 1e18);
    }

    function test_TransferToZeroAddressReverts() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InvalidReceiver.selector, address(0)));

        vm.prank(owner);
        token.transfer(address(0), 1e18);
    }

    function test_TransferToSelfKeepsBalance() public {
        vm.prank(owner);
        token.transfer(owner, 1_000e18);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI);
    }

    /* ---------------------------------------------------------------------- */
    /*                        APPROVALS AND ALLOWANCES                        */
    /* ---------------------------------------------------------------------- */

    function test_ApproveSetsAllowance() public {
        vm.prank(owner);
        bool ok = token.approve(alice, 300e18);
        assertTrue(ok);

        assertEq(token.allowance(owner, alice), 300e18);
    }

    function test_ApproveEmitsEvent() public {
        vm.expectEmit(true, true, false, true, address(token));
        emit Approval(owner, alice, 300e18);

        vm.prank(owner);
        token.approve(alice, 300e18);
    }

    function test_ApproveToZeroAddressReverts() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InvalidSpender.selector, address(0)));

        vm.prank(owner);
        token.approve(address(0), 1e18);
    }

    function test_AllowanceStartsAtZero() public view {
        assertEq(token.allowance(owner, bob), 0);
    }

    /* ---------------------------------------------------------------------- */
    /*                              TRANSFER FROM                             */
    /* ---------------------------------------------------------------------- */

    function test_TransferFromMovesTokensAndSpendsAllowance() public {
        vm.prank(owner);
        token.approve(alice, 700e18);

        vm.prank(alice);
        bool ok = token.transferFrom(owner, bob, 700e18);
        assertTrue(ok);

        assertEq(token.balanceOf(bob), 700e18);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - 700e18);
        assertEq(token.allowance(owner, alice), 0);
    }

    function test_TransferFromRevertsOnInsufficientAllowance() public {
        vm.prank(owner);
        token.approve(alice, 100e18);

        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientAllowance.selector, alice, 100e18, 101e18));

        vm.prank(alice);
        token.transferFrom(owner, bob, 101e18);
    }

    function test_TransferFromRevertsOnInsufficientBalance() public {
        vm.prank(alice);
        token.approve(owner, 10e18);

        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, alice, 0, 1e18));

        vm.prank(owner);
        token.transferFrom(alice, bob, 1e18);
    }

    function testFuzz_TransferRoundTrip(uint256 amount) public {
        amount = bound(amount, 0, INITIAL_SUPPLY_WEI);

        vm.prank(owner);
        token.transfer(alice, amount);

        assertEq(token.balanceOf(alice), amount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI);
    }

    /* ---------------------------------------------------------------------- */
    /*                                 MINTING                                */
    /* ---------------------------------------------------------------------- */

    function test_OwnerCanMint() public {
        vm.prank(owner);
        token.mint(alice, 250e18);

        assertEq(token.balanceOf(alice), 250e18);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI + 250e18);
    }

    function test_MintEmitsEvents() public {
        vm.expectEmit(true, true, false, true, address(token));
        emit Transfer(address(0), alice, 250e18);

        vm.prank(owner);
        token.mint(alice, 250e18);
    }

    function test_MintRevertsWhenNotOwner() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice));

        vm.prank(alice);
        token.mint(alice, 250e18);
    }

    function test_MintRevertsWhenCallerIsZeroAddress() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, address(0)));

        vm.prank(address(0));
        token.mint(alice, 1e18);
    }

    function test_MintToZeroAddressReverts() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InvalidReceiver.selector, address(0)));

        vm.prank(owner);
        token.mint(address(0), 1e18);
    }

    /* ---------------------------------------------------------------------- */
    /*                                 BURNING                                */
    /* ---------------------------------------------------------------------- */

    function test_BurnReducesBalanceAndTotalSupply() public {
        vm.prank(owner);
        token.burn(400e18);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - 400e18);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI - 400e18);
    }

    function test_BurnEmitsTransferToZero() public {
        vm.expectEmit(true, true, false, true, address(token));
        emit Transfer(owner, address(0), 400e18);

        vm.prank(owner);
        token.burn(400e18);
    }

    function test_BurnRevertsOnInsufficientBalance() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, alice, 0, 1e18));

        vm.prank(alice);
        token.burn(1e18);
    }

    function test_BurnFromUsesAllowance() public {
        vm.prank(owner);
        token.approve(alice, 100e18);

        vm.prank(alice);
        token.burnFrom(owner, 100e18);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - 100e18);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI - 100e18);
        assertEq(token.allowance(owner, alice), 0);
    }

    function test_BurnFromRevertsOnInsufficientAllowance() public {
        vm.prank(owner);
        token.approve(alice, 10e18);

        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientAllowance.selector, alice, 10e18, 11e18));

        vm.prank(alice);
        token.burnFrom(owner, 11e18);
    }

    /* ---------------------------------------------------------------------- */
    /*                              ACCESS CONTROL                            */
    /* ---------------------------------------------------------------------- */

    function test_NonOwnerCannotMintAfterOwnershipTransfer() public {
        vm.prank(owner);
        token.transferOwnership(alice);
        assertEq(token.owner(), alice);

        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, owner));

        vm.prank(owner);
        token.mint(owner, 1e18);
    }

    function test_OwnershipTransferToZeroAddressReverts() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableInvalidOwner.selector, address(0)));

        vm.prank(owner);
        token.transferOwnership(address(0));
    }

    /* ---------------------------------------------------------------------- */
    /*                             INVARIANT CHECK                            */
    /* ---------------------------------------------------------------------- */

    function testFuzz_TotalSupplyTracksMintAndBurn(uint256 mintAmount, uint256 burnAmount) public {
        mintAmount = bound(mintAmount, 1, INITIAL_SUPPLY_WEI);
        burnAmount = bound(burnAmount, 0, INITIAL_SUPPLY_WEI);

        vm.prank(owner);
        token.mint(owner, mintAmount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI + mintAmount);

        vm.prank(owner);
        token.burn(burnAmount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI + mintAmount - burnAmount);
    }
}
