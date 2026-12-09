// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {FilForgeTestToken} from "../src/FilForgeTestToken.sol";

contract FilForgeTestTokenTest is Test {
    bytes32 private constant EIP712_DOMAIN_TYPEHASH =
        keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");
    bytes32 private constant PERMIT_TYPEHASH =
        keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)");

    FilForgeTestToken private token;
    uint256 private cap;
    address private recipient = makeAddr("recipient");

    function setUp() public {
        token = new FilForgeTestToken();
        cap = token.MAX_MINT_PER_CALL();
    }

    function test_Name() public view {
        assertEq(token.name(), "Fil Forge Test Token");
    }

    function test_Symbol() public view {
        assertEq(token.symbol(), "FFTT");
    }

    function test_Decimals() public view {
        assertEq(token.decimals(), 6);
    }

    function test_MaxMintPerCallIsTenThousandTokens() public view {
        assertEq(cap, 10_000e6);
    }

    function test_MintAtCapCreditsRecipient() public {
        token.mint(recipient, cap);
        assertEq(token.balanceOf(recipient), cap);
    }

    function test_MintAboveCapReverts() public {
        vm.expectRevert(abi.encodeWithSelector(FilForgeTestToken.MintAmountExceedsCap.selector, cap + 1, cap));
        token.mint(recipient, cap + 1);
    }

    function test_MintToZeroAddressReverts() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InvalidReceiver.selector, address(0)));
        token.mint(address(0), 1);
    }

    function test_AnyCallerCanMint() public {
        vm.prank(makeAddr("stranger"));
        token.mint(recipient, 1e6);
        assertEq(token.balanceOf(recipient), 1e6);
    }

    function testFuzz_MintSucceedsUpToCap(uint256 amount) public {
        amount = bound(amount, 0, cap);
        token.mint(recipient, amount);
        assertEq(token.balanceOf(recipient), amount);
    }

    function testFuzz_MintRevertsAboveCap(uint256 amount) public {
        amount = bound(amount, cap + 1, type(uint256).max);
        vm.expectRevert(abi.encodeWithSelector(FilForgeTestToken.MintAmountExceedsCap.selector, amount, cap));
        token.mint(recipient, amount);
    }

    function test_PermitSetsAllowance() public {
        (address owner, uint256 ownerKey) = makeAddrAndKey("owner");
        address spender = makeAddr("spender");
        uint256 deadline = block.timestamp + 1 hours;
        (uint8 v, bytes32 r, bytes32 s) = signPermit(ownerKey, owner, spender, 5e6, deadline);

        token.permit(owner, spender, 5e6, deadline, v, r, s);

        assertEq(token.allowance(owner, spender), 5e6);
    }

    function test_PermitWithExpiredDeadlineReverts() public {
        (address owner, uint256 ownerKey) = makeAddrAndKey("owner");
        address spender = makeAddr("spender");
        vm.warp(1_000_000);
        uint256 deadline = block.timestamp - 1;
        (uint8 v, bytes32 r, bytes32 s) = signPermit(ownerKey, owner, spender, 5e6, deadline);

        vm.expectRevert(abi.encodeWithSelector(ERC20Permit.ERC2612ExpiredSignature.selector, deadline));
        token.permit(owner, spender, 5e6, deadline, v, r, s);
    }

    /// Builds the EIP-712 digest from explicit domain fields, the way an
    /// off-chain signer would, instead of trusting token.DOMAIN_SEPARATOR().
    function signPermit(uint256 ownerKey, address owner, address spender, uint256 value, uint256 deadline)
        private
        view
        returns (uint8 v, bytes32 r, bytes32 s)
    {
        bytes32 domainSeparator = keccak256(
            abi.encode(
                EIP712_DOMAIN_TYPEHASH,
                keccak256(bytes("Fil Forge Test Token")),
                keccak256(bytes("1")),
                block.chainid,
                address(token)
            )
        );
        bytes32 structHash =
            keccak256(abi.encode(PERMIT_TYPEHASH, owner, spender, value, token.nonces(owner), deadline));
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", domainSeparator, structHash));
        return vm.sign(ownerKey, digest);
    }
}
