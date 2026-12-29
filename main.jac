"""fs1-app - Entry Point.

Combines server-side endpoints with the client-side UI.

"""
#mynew imports
# Import Markets module
import from modules.markets.api { create_market,list_markets, get_market,update_market, delete_market,filter_markets,link_market_to_ward, list_markets_by_ward,list_markets_by_subcounty,list_markets_by_county, reassign_market_to_ward }
# Locations module
import from modules.locations.api { create_county,create_subcounty,list_subcounties,create_ward,list_wards }
# Audit history walkers
import from modules.audit.api {
    list_market_ward_audits
}
import from modules.markets.models { Market }
import from jaclang { JacRuntime as Jac }
import from jaclang.runtime.archetype { Archetype }

import from endpoints { Message, PostMessage, ListMessages }
# Client-side UI

import from .frontend { app as ClientApp }

def:pub app -> JsxElement {
    <ClientApp/>
}

# Lesson 32: Test authenticated access

def:protect check_authentication -> dict[str, str] {

    return {
        "message": "Authenticated request accepted",
        "root_id": jid(root)
        
    };
}
# Lesson 32: Inspect shared graph roots

def:protect check_shared_graph -> dict[str, str] {

    return {
        "authenticated_root": jid(root),
        "shared_root": jid(root.shared)
    };
}

# # Lesson 32: Compare private and shared Market visibility

def:protect check_shared_markets -> dict[str, int] {

    private_markets = [root -->][?:Market];

    shared_markets = [root.shared -->][?:Market];

    return {
        "private_count": len(private_markets),
        "shared_count": len(shared_markets)
    };
}

# Lesson 32: Count Markets in the shared graph

def:pub check_guest_markets -> dict[str, int] {

    markets = [root.shared -->][?:Market];

    return {
        "total_markets": len(markets)
    };
}

# Lesson 32: Inspect Market ownership

def:pub inspect_market_ownership -> list[dict[str, str]] {

    markets = [root.shared -->][?:Market];

    results: list[dict[str, str]] = [];

    for market in markets {

        results.append({
            "market_name": market.market_name,
            "market_id": market.market_id,
            "owner_root_id": str(Jac.owner_of(market as Archetype))
        });
    }

    return results;
}