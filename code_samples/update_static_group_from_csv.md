
This will set the membership of a static computer group from the computer names contained in a local CSV file

```ruby
require 'ruby-jss'
require 'csv'

# This csv file contains the computers that should be in the group
# Computer names are in the first field of this csv file.
# Get the names into an array

desired_comp_names = CSV.read('/path/to/computernames.csv').map(&:first)

# connect to Jamf Pro
# you'll be prompted for the password, or it can be given with the 'connect' command

Jamf.connect 'https://apiuser@myjamfhost.jamfcloud.com'

# get the group by name

static_group = Jamf::ComputerGroup.fetch name: 'StaticGroupName'

# replace any existing membership with the desired names

static_group.members = desired_comp_names

# save your changes

static_group.save
```
