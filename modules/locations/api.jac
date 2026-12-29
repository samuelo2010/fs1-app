# Locations API declarations

import uuid;

import from .models { County,SubCounty, Ward, ContainsSubCounty,ContainsWard }

walker:pub create_county {
    has county_name: str;
    has county_status: str = "active";

    can create with Root entry;
}

# Create a sub-county within an existing county

walker:pub create_subcounty {
    has county_id: str;
    has subcounty_name: str;
    has subcounty_status: str = "active";

    can create with Root entry;
}

# List sub-counties belonging to a county

walker:pub list_subcounties {
    has county_id: str;

    can list_all with Root entry;
}

# Create a Ward within an existing SubCounty

walker:pub create_ward {
    has subcounty_id: str;
    has ward_name: str;
    has ward_status: str = "active";

    can create with Root entry;
}

# List wards belonging to a SubCounty

walker:pub list_wards {
    has subcounty_id: str;

    can list_all with Root entry;
}