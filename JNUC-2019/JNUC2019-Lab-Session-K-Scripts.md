# Hands On, Real-time Classic API Using ruby-jss
[(Home)](JNUC-2019)

## Lab Session Contents -10 - Scripts

[Previous](JNUC2019-Lab-Session-J-Deleting-Things) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-L-Advanced)

- If there's not time for this, we don't do it now
  - just take a quick look at it
  - check back here on their own and try it later


- Its great to have a live, interactive shell to do things in your JSS


- Now lets save some ruby into a script we can run whenever we need


- In our JSS we have:
  - a User Extension Attribute that marks some users as VIPs
  - a smart user group of those users
    - our company is volatile, people go in and out of this group a lot


- We want:
  - A Computer Group of computers assigned to those VIPs
  - A Mobile Device group of devices assigned to those VIPs



- In the Jamf UI, you can't create Computer or Device smart groups based on a User extension attribute


- Here's a script to automatically maintain static Computer and Device groups


- To make this work here in the lab, we'll each have to create our own computer and device groups, so when we can update the


- The user group and user EA already exists


- Think up a couple of unique names for your two groups and create them now:

```ruby
# CHANGE THE NAME IN THE QUOTES TO SOMETHING UNIQUE
JSS::ComputerGroup.make(name: 'ChrissVIP-Computers', type: :static).save ;0
# => 0

# CHANGE THE NAME IN THE QUOTES TO SOMETHING UNIQUE
JSS::MobileDeviceGroup.make(name: 'ChrissVIP-Devices', type: :static).save ;0
# => 0
```

- Notice that I'm using `make` and `save` on one line


- Doing so requires parentheses around the parameters for `make`, otherwise ruby wouldn't understand the whole line.


- Open a new terminal window, we'll use it to run our script, leaving our irb terminal in place


- Open up a text editor and paste in the script below
  - If you want to use vi or emacs, use the new terminal window.


- In the script change the COMPUTER_GROUP and DEVICE_GROUP values to the names of the groups you just created.
  - make sure to stay inside the quotes

```ruby
#!/usr/bin/ruby

require 'ruby-jss'

# CHANGE THE NAMES IN THE QUOTES TO SOMETHING UNIQUE
COMPUTER_GROUP = 'YOUR GROUP NAME HERE'
DEVICE_GROUP = 'YOUR GROUP NAME HERE'

JSS.api.connect server: 'tryitout.jamfcloud.com', user: 'jnuc2019', pw: :prompt

# Fetch the Smart User Group
# Its based on User Ext Attrib 'vip' containing 'yes'
user_group = JSS::UserGroup.fetch name: 'VIPs'

# Fetch the Static Groups
comp_group = JSS::ComputerGroup.fetch name: COMPUTER_GROUP
dev_group = JSS::MobileDeviceGroup.fetch name: DEVICE_GROUP

# Clear out the group memberships in the static groups
comp_group.clear
dev_group.clear

# loop thru the user ids in the user group
user_group.member_ids.each do |user_id|

  # fetch the user object
  user = JSS::User.fetch id: user_id

  puts "--- Processing user: #{user.name}"

  # loop thru their computers, adding to the computer group
  user.computers.each do |comp|
    comp_group.add_member comp[:id]
    puts "  ..Added Computer '#{comp[:name]}''"
  end # user.computers.each

  # loop thru their devices, adding to the device group
  user.mobile_devices.each do |dev|
    dev_group.add_member dev[:id]
    puts "  ..Added Device '#{dev[:name]}'"
  end # user.mobile_devices

end # user_group.member_ids.each

puts '--- Done with users'

# add_member doesn't save immediately like change_membership
# so we need to save the group changes
comp_group.save
puts '--- Saved Computer Group'

dev_group.save
puts '--- Saved Mobile Device Group'

puts 'All Done!'
```

- Save the script some where on your computer

- make the file executable
  - In the new terminal, type `chmod 755 /path/to/script`


- before we run the script, take a moment to look through it
  - The comments explain what its doing


- Now you can run it by name in the new terminal: `/path/to/scripts`


- You'll be prompted for the password, use anything


- when it's finished, lets check in irb to see if the groups now have members

```ruby
pp JSS::ComputerGroup.fetch(name: 'ChrissVIP-Computers').member_names ;
# [Array of names]
# => 0

pp JSS::MobileDeviceGroup.fetch(name: 'ChrissVIP-Devices').member_names ;0
# [Array of names]
# => 0
```

- Tada! A useful re-runable tool, in 27 lines of very readable code.


- In the real world, this script would be more robust and refined
  - catching errors and reporting them properly
  - adding and removing the members as needed, not clearing and re-adding them every time
  - If automated, output would go to a log file





[Previous](JNUC2019-Lab-Session-J-Deleting-Things) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-L-Advanced)
