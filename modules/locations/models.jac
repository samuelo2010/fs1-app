# Administrative location models for FSDMS

node County {
    has county_id: str;
    has county_name: str;
    has county_status: str = "active";
}

# SubCounty node
node SubCounty {
    has subcounty_id: str;
    has subcounty_name: str;
    has subcounty_status: str = "active";
}


# Ward node
node Ward {
    has ward_id: str;
    has ward_name: str;
    has ward_status: str = "active";
}

# Administrative location relationships

# County contains SubCounty
edge ContainsSubCounty: County --> SubCounty {
}

# SubCounty contains Ward
edge ContainsWard: SubCounty --> Ward {
}