```ruby

# This file is for chris to prep the JSS at 'tryitout.jamfcloud.com'
# before the lab session.

# Its a good example of a one-off task that he regularly does in irb
# usin ruby-jss.


require 'ruby-jss'

JSS.api.connect server: 'tryitout.jamfcloud.com', user: 'jnuc2019', pw: :prompt

# Make sure that at least one user of a managed & supervised ipad has a laptop also
# if not, make two
mgd_laptop_users = JSS::Computer.all_laptops.select { |macinfo| macinfo[:managed] }.map { |macinfo| macinfo[:username] }

mgd_supd_ipads = JSS::MobileDevice.all_ipads.select { |ipad| ipad[:managed] && ipad[:supervised] }

reportable_count = mgd_supd_ipads.select { |ipad| mgd_laptop_users.include? ipad[:username] }.size

if reportable_count.zero?
  # if none, assign the first two mgd/supd ipads to the first two laptop users
  2.times do |idx|
    ipad = JSS::MobileDevice.fetch id mgd_supd_ipads[idx][:id]
    user = mgd_laptop_users[idx]
    ipad.username = user
    ipad.save
  end
end

# Make sure at least two policies have custom triggers
pols_with_cust_triggers = []
JSS::Policy.all_ids.each do |polid|
  pol = JSS::Policy.fetch id: polid
  next unless pol.trigger_events[:trigger_other]
  pols_with_cust_triggers << polid
end

if pols_with_cust_triggers.size < 2
  done = 0
  while done < 2
    polid = JSS::Policy.all_ids.sample
    pol = JSS::Policy.fetch id: polid
    next if pol.trigger_events[:trigger_other]
    pol.set_trigger_event(:custom, 'JNUC-2019')
    pol.save
    done += 1
  end
end

# make sure our computer ext attr is what we want
ea_name = 'JNUC-2019-LabUser'
ea_id = JSS::ComputerExtensionAttribute.valid_id ea_name, :refresh
JSS::ComputerExtensionAttribute.delete ea_id if ea_id # ; pp JSS.api.object_list_cache

sleep 60 # let the JSS catch up

ea = nil
ea = JSS::ComputerExtensionAttribute.make name: ea_name
ea.data_type = 'String'
ea.description = 'The name of the lab attendee who created this computer'
ea.input_type = 'Text Field'
ea.save

###############

# Clean up any items made in testing

# Computer Group
grp_name = 'my-awesome-computer-group'

# get the group's id
grp_id = JSS::ComputerGroup.valid_id grp_name

# delete the group, this will refresh the cached list of groups
JSS::ComputerGroup.delete grp_id if grp_id

# TESTING Cloud stuff...
# counter
secs_passed = 0

# check every second to see if the name or id are still being returned
# by the API's full list
loop do
  puts "After #{secs_passed} seconds, re-reading from JSSResource/computergroups each time:"
  puts "  id #{grp_id} is in the list: #{JSS::ComputerGroup.all_ids.include? grp_id}"
  puts "  name #{grp_name} is in the list: #{JSS::ComputerGroup.all_names.include? grp_name}"
  sleep 1
  secs_passed += 1

  # refresh the cached list of groups again
  JSS::ComputerGroup.all :refresh
end

sleep 60 # let the JSS catch up

# Computers
comp_base_name = 'my-awesome-computer'
victim_ids = JSS::Computer.map_all_ids_to(:name, :refresh).select { |id, name| name.start_with? comp_base_name }.keys
JSS::Computer.delete victim_ids

# Make sure there's a 'vip' User ext attrib
ea_name = 'vip'
ea_id = JSS::UserExtensionAttribute.valid_id ea_name, :refresh
JSS::UserExtensionAttribute.delete ea_id if ea_id # ; pp JSS.api.object_list_cache

sleep 60 # let the JSS catch up

ea = nil
ea = JSS::UserExtensionAttribute.make name: ea_name
ea.data_type = 'String'
ea.description = 'If yes, this user is a Very Important Pigeon'
ea.input_type = 'Text Field'
ea.save

# make sure at least 5 users have yes in that ea
user_ids = []

until user_ids.size == 5
  id = JSS::User.all_ids.sample
  user_ids << id unless user_ids.include? id
end

user_ids.each do |uid|
  user = JSS::User.fetch id: uid
  user.set_ext_attr ea_name, 'yes'
  user.save
end

# and a 'VIPs' Users smart group that uses it
ugrp_name = 'VIPs'
grp_id = JSS::UserGroup.valid_id ugrp_name, :refresh
JSS::UserGroup.delete grp_id if grp_id

grp = JSS::UserGroup.make name: ugrp_name, type: :smart

crtn_0 = JSS::Criteriable::Criterion.new(
  and_or: :and,
  name: 'vip',
  search_type: 'is',
  value: 'yes'
)
grp.criteria =  JSS::Criteriable::Criteria.new [crtn_0]
grp.save

```
