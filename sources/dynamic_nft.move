/// Module: dynamic_nft
module dynamic_nft::dynamic_nft;

use sui::event;
use sui::url::{Self, Url};

public struct NFTMinted has copy, drop, store {
    nft_id: ID,
    name: vector<u8>,
    creator: address,
}

public struct ImageUrlUpdated has copy, drop, store {
    nft_id: ID,
    new_image_url: Url,
    updater: address,
}

public struct DynamicNft has key, store {
    id: UID,
    name: vector<u8>,
    image_url: Url,
    creator: address,
}

#[allow(lint(self_transfer))]
public fun mint_dynamic_nft(
    name: vector<u8>,
    image_url: vector<u8>,
    ctx: &mut TxContext,
){
    let sender = tx_context::sender(ctx);
    let nft: DynamicNft = DynamicNft {
        id: object::new(ctx),
        name,
        image_url: url::new_unsafe_from_bytes(image_url),
        creator: sender,
    };
    event::emit(NFTMinted {
        nft_id: object::id(&nft),
        name: nft.name,
        creator: sender,
    });
    transfer::public_transfer(nft, sender);
}

public fun transfer_nft(nft: DynamicNft, recipient: address) {
    // Transfer the NFT to the recipient
    transfer::public_transfer(nft, recipient);
}

public fun update_image_url(nft: &mut DynamicNft, new_image_url: vector<u8>, ctx: &mut TxContext) {
    assert!(tx_context::sender(ctx) == nft.creator, 1); // Only creator can update
    nft.image_url = url::new_unsafe_from_bytes(new_image_url);

    // Emit an event for the update
    event::emit(ImageUrlUpdated {
        nft_id: object::id(nft),
        new_image_url: nft.image_url,
        updater: tx_context::sender(ctx),
    });
}

// For Move coding conventions, see
// https://docs.sui.io/concepts/sui-move-concepts/conventions
