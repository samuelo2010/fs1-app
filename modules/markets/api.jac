import from datetime { datetime, timezone }
import from modules.audit.models { MarketWardAudit }
# Import the Market node
import from .models { Market }
import uuid;
import from .validation { validate_market }
import from modules.locations.models {
    County,
    SubCounty,
    Ward,
    ContainsSubCounty,
    ContainsWard
}
import from shared.edges { Hosts }
# Declare the create_market walker
walker:pub create_market {

    
    has market_name: str;

    has market_type: str = "county";
    has market_status: str = "active";

    has latitude: float = 0.0;
    has longitude: float = 0.0;

    can create with Root entry;
}

# List registered markets

walker:pub list_markets {
    can list_all with Root entry;
}

# Get a specific market by its ID

walker:pub get_market {
    has market_id: str;

    can get with Root entry;
}

# Update an existing market

walker:pub update_market {

    has market_id: str;

    has market_name: str | None = None;
    has market_type: str | None = None;
    has market_status: str | None = None;

    has latitude: float | None = None;
    has longitude: float | None = None;

    can update with Root entry;
}

# Delete an existing market

walker:pub delete_market {
    has market_id: str;

    can delete with Root entry;
}

# Filter markets by type and status

walker:pub filter_markets {

    has market_type: str | None = None;
    has market_status: str | None = None;

    can filter with Root entry;
}
# Link an existing Market to an existing Ward

walker:pub link_market_to_ward {
    has market_id: str;
    has ward_id: str;

    can link with Root entry;
}

# List markets belonging to a Ward

walker:pub list_markets_by_ward {
    has ward_id: str;

    can list_all with Root entry;
}

# List markets belonging to a SubCounty

walker:pub list_markets_by_subcounty {
    has subcounty_id: str;

    can list_all with Root entry;
}

# List markets belonging to a County

walker:pub list_markets_by_county {
    has county_id: str;

    can list_all with Root entry;
}

# Reassign an existing Market to another Ward

walker:pub reassign_market_to_ward {
    has market_id: str;
    has current_ward_id: str;
    has new_ward_id: str;
    has reason: str;
    

    can reassign with Root entry;
}