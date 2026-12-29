# Shared graph relationships for FSDMS

import from modules.locations.models { Ward }
import from modules.markets.models { Market }

# A Ward hosts a Market

edge Hosts: Ward --> Market {
}