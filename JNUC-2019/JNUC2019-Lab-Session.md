# Hands On, Real-time Classic API Using ruby-jss

<!-- TOC -->

- [Lab Session Contents](#lab-session-contents)
  - [Intro](#intro)
  - [Launching irb, loading ruby-jss](#launching-irb-loading-ruby-jss)
    - [connecting to the Classic API](#connecting-to-the-classic-api)
  - [Realtime Tasks](#realtime-tasks)
    - [Simple Lista of Static and Smart Computer Groups](#simple-lista-of-static-and-smart-computer-groups)
    - [A Quick Report](#a-quick-report)
    - [Finding all Policies with Custom Triggers](#finding-all-policies-with-custom-triggers)
    - [Creting a Static Group](#creting-a-static-group)
    - [Creating 5 computers](#creating-5-computers)
    - [Adding Those Computers to the Group](#adding-those-computers-to-the-group)
    - [Changing and Extention Attribute for the Computers in a Group](#changing-and-extention-attribute-for-the-computers-in-a-group)
    - [Deleting Things](#deleting-things)
  - [Saving a Scripted Task](#saving-a-scripted-task)
  - [Advanced ruby-jss](#advanced-ruby-jss)
  - [Documentation and Resources](#documentation-and-resources)

<!-- /TOC -->

## Lab Session Contents

Since this is an interactive lab, and not a presentation, there aren't many slides.
This page is the basic script or playbook for the session.
Feel free to have it open during the lab to help you follow along, and come back afterwards for reference.

### Intro

- Slide 1:  Introductions
  - get ruby-jss installed during rest of intro
  ```
  xcode-select --install
  sudo gem install ruby-jss --bindir /usr/local/bin
  ```
  - The link to this page is shown

  - Sam introduces himself, and Dev. Relations

  - Sam talks a little about ruby-jss, introduces Chris

  - Chris introduces himself, gives short history of ruby-jss
    - Notice, as we go, that you will never see or type any XML or JSON


- Slide 2: Lab Objectives
  - Learn a little about Ruby and irb
  - Use ruby-jss and irb as a live 'shell' to a JSS, performing realtime tasks
  - Write an executable script automating a task
  - Documentation overview & Online resources

- Slide 3: Agenda (only top-level items on slide)
  - Launching irb, connecting to the Classic API
  - Realtime tasks
    - Simple Lists of Static & Smart Computer Groups
    - A report of all managed, but unsupervised iPads whose users also have a mac laptop
    - Finding all Policies with Custom Triggers
    - Creating a Static Group
    - Creating 5 Computers
    - Adding Those Computers to the Static Group
    - Changing an extension attribute for the computers in the group
    - Deleting things
  - Real life example
    - Disable all policies NOW! (but remember which ones we disabled)
  - Scripted task
    - Update static computer and device groups from members of smart user group
  - Advanced ruby-jss
  - Documentation & Resources
  - Q & A

- While we can't spend tons of time talking about the Ruby language, I will point out some useful stuff for ruby-newbies

- We're going to jump right in and do realtime things with a live JSS.


### Launching irb, loading ruby-jss

- Slide 4 "Launching `irb` & Connecting to the Classic API"
- Switch to Terminal session
- run `irb`


**A little about irb**

- `irb` stands for Interactive Ruby - its a realtime ruby interpreter - you can type ruby code into it just like you type bash code into a shell.

- When you enter a line of ruby code into irb, it always displays the 'return value' of what you typed, after a `=> `

- The default prompt for irb usually looks something like this: `irb(main):001:0> ` where 001 is the line number.

- If you're reading along, for clarity in this document, the irb examples will use NO prompt, so you can easily copy/paste the lines into your terminal
  - WARNING: Don't copy/paste lines where you need to create a new uniq name, or use one you created earlier

**require ruby-jss**

- Once you're in irb, you have to tell ruby that you want to use ruby-jss. Do that with

```
require 'ruby-jss'
# => true
```

- Don't worry if you ever `require` something and it returns `false` - that just means that the thing you are requiring has already been required.

- Once ruby-jss has been required, ruby is now aware of a module called `JSS` which contains all of the ruby-jss.

- While we're requiring, lets do this

```
require 'pp'
# => true
```

- pp is the 'Pretty Print' library, and it allows us to print out ruby objects in irb in a more readable format.

- You'll also see me ending a lot of my ruby commands with `;0` - this is just makes the irb responses even easier to read.  When writing scripts there's no need to do it.

#### connecting to the Classic API

```
JSS.api.connect server: 'tryitout.jamfcloud.com', user: 'jnuc2019', pw: :prompt
# Enter the password for JSS user jnuc2019@tryitout.jamfcloud.com:
# => "tryitout.jamfcloud.com"
```

enter anything you'd like for the password

Here's what we did:
- The JSS module has a method (function) `api` that returns the default APIConnection
- The APIConnection has a method `connect` that takes the parameters needed to connect to the server
- We call that method with the server name, user name, and we tell it to prompt us for the password
  - If you know the password, you can pass it directly, in quotes. Just beware of security issues.
- If the password is correct, the connection is made, and the `connect` method returns the server name.

### Realtime Tasks

- Now that we're connected, we're going to do some real-time tasks with our JSS.

- These tasks are definitely contrived, but will hopefully give you an idea of the possibilities.

- I do these kinds of one-off tasks frequently. In my world, they mostly have to do with moving data between Jamf Pro and our LDAP server.

- along we way, we'll take some tangents to look a little more deeply into ruby-jss

----

#### Simple Lista of Static and Smart Computer Groups

- Lets start simple, just a listing of the names of all the static computer groups, then the smart ones.

```
JSS::ComputerGroup.all.each do |grp_data|
  next if grp_data[:is_smart]
  puts "Static Group: #{grp_data[:name]}"
end ;0
# [list of names embedded in strings]
# => 0
```

- Lets look at this line-by-line and see what it did

`JSS::ComputerGroup.all.each do |grp_data|`

- The JSS module has lots of classes that represent objects in the JSS, in this case we're using the class `ComputerGroup`

- Those classes have methods for dealing with the list of all the objects of that class. The `all` method returns a list with summary data about each object.

- That list is an Array, and its items are Hashes. To see them, try this:

```
pp JSS::ComputerGroup.all ;0
# [ Array of Hashes ]
# => 0
```

- The Hashes in the `all` Array have at least `:id` and `:name`, some classes have more info, as you can see groups have `:is_smart`

- We then called the `each` method on the array.

- `each` is an 'iterator' method - it loops through the contents of the array, putting each array item into a temp. variable for use in the block of code that it will run for each item in the array.

- we use the variable `grp_data` to hold each hash as we loop thru

- The block of code we're running for each Hash is

```
next if grp_data[:is_smart]
puts "Static Group: #{grp_data[:name]}"
```

- The first line skips to the next Hash if this is a smart group

- The second line prints a string to stdout, containing the group name
  - Note that embedding stuff in strings is very similar to how Bash works.

- the `end` marks the end of the code block started by `do`

- While that's a totally valid way to do that, ruby-jss has some built-in shortcuts

- lets list the smart groups, but more concisely, using one line of code

```
JSS::ComputerGroup.all_smart.each { |grp_data| puts grp_data[:name] } ;0
# [lines of output]
# => 0
```

- When using blocks of code with `each` or other iterators, you can use curly-braces, rather than `do` and `and`
  - This is preferred when your code block is only one line, for multi-line blocks, `do` and `end` are standard

- The Group classes in ruby-jss have shortcut methods `all_smart` and `all_static`, which filter the Array you get from `all`

- Other classes have other shortcuts, for example Computers and MobileDevices have methods like `all_managed`, `all_laptops`, `all_ipads`

- There are also methods that give you simpler arrays - `all_ids`, and `all_names` are always there, but some, like Computers, also have `all_serial_numbers`, `all_mac_addresses` and so on.

```
pp JSS::DistributionPoint.all_names ;0
# [array of names]
# => 0

pp JSS::MobileDevice.all_wifi_mac_addresses ;0
# [array of macaddrs]
# => 0
```

- These `all_*` methods are really just manipulationg the same array of Hashes that you get from `all`

- You might have noticed that if you call one of the `all` methods on a a class more than once, the second and later calls are very fast

- Thats because the `all` method caches the data in RAM the first time its used on a class.

- To refresh the cache and re-read the data from the API, just pass in the :refresh parameter

- here's the same list we just looked at - when we run it again, its fast, when we provide :refresh, its slower

```
pp JSS::MobileDevice.all_wifi_mac_addresses ;0
# [array of macaddrs]
# => 0

pp JSS::MobileDevice.all_wifi_mac_addresses :refresh ;0
# [array of macaddrs]
# => 0
```

----

#### A Quick Report

- The Jamf Pro UI has a way to automate the generation of some kinds of reports. But occasionally you'll want something a bit more complex

- For example, A report listing the device name, serial, and username for all iPads that are managed, and supervised, whose users also have a managed Mac laptop.

```
mgd_laptops = JSS::Computer.all_laptops.select { |macinfo| macinfo[:managed] } ;0
# => 0

pp mgd_laptops ;0
# [array of hashes]
# =>0

mgd_laptops.size
# => 85
```

- Here we are using the `all_laptops` method to get the list of laptops

- But we only want the managed ones, so we use another iterator `select` to filter them out.

- Like `each` select loops thru and passes each hash into a block of code.

- as we loop thru, `select` remembers the ones where the code block evaluated to `true`

- our codeblock look at the `:managed` value in each array, which is true or false

- `select` then returns a new array, with only the hashes that were 'true'

- and we store that in the variable `mdg_laptops` to use later.

```
mgd_laptop_users = mgd_laptops.map { |macinfo| macinfo[:username] }  ;0
# => 0

pp mgd_laptop_users ;0
# [array of usernames]
# => 0
```

- Now we're using yet another iterator: `map`

- This loops thru the Hashes in the array, building another array with the value calculated in the code block

- Our code block is just extracting the :username value from the Hash

- so we end up with an array of username, which we store in the var. `mgd_laptop_users` to use later

```
mgd_supd_ipads = JSS::MobileDevice.all_ipads.select { |ipad| ipad[:managed] && ipad[:supervised] } ;0
# => 0
```

- here we're using `select` again, and using it on the Array of `all_ipads`. We're selecting the ipads thare are both managed and supervised

- and we're saving them in the var. `mgd_supd_ipads`

```
mgd_supd_ipads.each do |ipad|
next unless mgd_laptop_users.include? ipad[:username]
puts "Supervised iPad '#{ipad[:name]}' SN: '#{ipad[:serial_number]}' - User '#{ipad[:username]}' has a managed Mac laptop"
end ;0
# [lines of output]
# => 0
```

- and finally we put it all together using `each` to loop through our managed, supervised ipads

- we skip the ipad unless its user's name is in the list of laptop usernames we saved above

- and then we print a line of output

----

#### Finding all Policies with Custom Triggers

- Lets get a report of all policies with custom triggers...

- Unfortunately, the list-data for Policies.all only includes their name and id.

- If you want any other info about them you have to fetch each full policy from the API and look at it, so lets do that

- its way slower than using the list data

```
JSS::Policy.all_ids.each do |polid|
  pol = JSS::Policy.fetch id: polid
  next unless pol.trigger_events[:trigger_other]
  puts "Name: '#{pol.name}', Custom Trigger: '#{pol.trigger_events[:trigger_other]}'"
end ;0
# [lines of output]
# => 0
```

- Here we're using `each` to loop thru the ids of all policies

- we're using the id to fetch the full Policy object from the API and store it in the variable `pol`

- we now have whats called an 'instance' of the class `JSS::Policy` stored in that variable

- Policy objects have a 'trigger_events' method that returns a hash of event keys with the values true or false

- Except the `:trigger_other` key contains either a string with  the trigger, or `nil` (which acts like 'false')

- so the `next` command skips those that have nil

- and we print out a line with the policy name and the trigger string.

----

#### Creting a Static Group

- Lets create a static group and do some work with it.

- ruby-jss can be used to create smart groups, but dealing with criteria programmatically is a bit more complex than we have time for today

- I'll mention that and some other advanced things later, with info about documentation

- first, figure out a name for your group - something that no one else in this room is likely to use

```
grp_name = 'my-awesome-computer-group'
# => "my-awesome-computer-group"
```

- now lets create our group object in ruby - this just creates it locally in memory

```
my_grp = JSS::ComputerGroup.make name: grp_name, type: :static ;0
# => 0

pp my_grp ;0
# [group info]
# => 0
```

- Now we can save it in the JSS, and we'll get back the id of the newly-created group

```
my_grp_id = my_grp.save
# => 61
```

- Plasae make a note somewhere of the name and id of your group, in case you need to fetch it later

- Once you have an object

#### Creating 5 computers

- You rarely ever need to create computer records using the API. But we need to do that here, just so we each can have our own computer records to work with during this lab.

- We're going to create very minimal records, just enough to do what we need now.

- First, pick another unique name to use as the base name for your computers

```
comp_base_name = 'my-awesome-computer'
# => "my-awesome-computer"
```

- now make an empty array to hold the ids of the computers we create

```
new_comp_ids = []
# => []
```

- now we're going to do a loop 5 times and make new computer records using the name and the pass-number thru the loop

```
5.times do |pass_num|
  comp_name = "#{comp_base_name}-#{pass_num}"
  comp_sn = comp_name + "-sn"
  comp_udid = `uuidgen`.chomp
  comp = JSS::Computer.make name: comp_name, sn: comp_sn, udid: comp_udid; 0
  new_comp_ids << comp.save
  puts "Created Computer '#{comp_name}', id: #{new_comp_ids.last}"
end
# [ lines of output]
# => 5
```

- Oh look! An iterator method! They aren't just for arrays, `times` works with integers.

- Each time thru the loop, we take the integer we're on - starting with 0 - and create the computer name by joining it to the base name with a dash

- then we create the serialnumber by appending '-sn'

- then we create the udid by execting a shell command `uuidgen`  the `chomp` method removes the trailing newline we got from the shell

- then we make our local ruby computer instance, again, until we save it, it only exists in RAM, not in the JSS

- Then, in one step, we save it to the JSS, and append the resulting id number to the array of ids we created above.

- finally, we output a line saying what we did

- to see that your computers were created, try this

```
pp JSS::Computer.all_names(:refresh).select { |name| name.start_with? comp_base_name } ;0
```

#### Adding Those Computers to the Group

- There are a couple of ways to add and remove members from static groups

- The original way is to add them individually by name or id, then save the group back to the JSS

- `change_membership` is a little different from most methods that change objects. It uses the ability of the API to add and remove members directly via non-standard `PUT` tags, without locally changing the membership list and then saving the whole group,

```
my_grp.change_membership add_members: new_comp_ids
# => array of member data
```

- There's no need to do a `my_grp.save` when using `change_membership` - the changes are immediately applied to the JSS

- You can also provide a `remove_members:` parameter to add and remove at the same time.

#### Changing and Extention Attribute for the Computers in a Group

- here's something a bit more practical - Lets change an extension attribute value for all the members of our group

- this would work for smart groups, as well as static groups.

- first, fetch the gruop you're interested in - we'll use the group we just created

```
group = JSS::ComputerGroup.fetch name: grp_name ;0
# => 0
```

- now, put the name and desired value for the ext. attrib. into variables. This EA already exists, so use this one

- use your own name for the value

```
ea_name = 'JNUC-2019-LabUser'
# => "JNUC-2019-LabUser"

ea_value = 'Chris Lasell'
# => "Chris Lasell"
```

- and now we loop through the group members, fetching each computer, setting the ea, and saving our change

```
group.member_ids.each do |comp_id|
  computer = JSS::Computer.fetch id: comp_id
  orig_val = computer.ext_attrs[ea_name]
  computer.set_ext_attr ea_name, ea_value
  computer.save
  puts "Set EA for computer '#{computer.name}' from '#{orig_val}' to #{ea_value}"
end
# [ lines of output]
# => [ array of member ids, from 'each' ]
```

- To check our work, re-fetch one of the computers, and look at the value

```
comp_to_check = JSS::Computer.fetch id: group.member_ids.sample ;0
# => 0

comp_to_check.ext_attrs[ea_name]
# => "Chris Lasell"
```

#### Deleting Things

- There are two ways to delete API objects in ruby-jss

- If you already have a fetched instance of the object, you can just call its `delete` method

```
comp_to_check.delete
# => nil
```

- but if you haven't fetched the thing yet, you can use the `delete` method on the class itself, and pass it an array of ids

```
JSS::Computer.delete group.member_ids
# => [568]
```

- When using this method, what you get back is an array of the ids that it did not delete, because they didn't exist. In this case, thats the id of the individual one we just deleted above.


### Saving a Scripted Task

- while its great to have a live, interactive shell to do things in your JSS like this, you'll also probably want to write scripts to be run as needed, either manually or with launchd or cron

- Lets write a little script that updates a Static Computer Group and a Static MobileDevice Group, based on the contents of a Smart User Group

- For example, say you have a User Extension Attribute that marks users as VIPs, and you have a smart group of those users

- You can't create Computer or Device smart groups based on a User extension attribute - so here's how to automatically maintain computer and devices groups for those users

- To make this work, we'll have to all create or own computer and device groups, so when we update them, we don't stomp on each other

- Think up a couple of unique names for your two groups and create them now:

```
JSS::ComputerGroup.make(name: 'ChrissVIP-Computers', type: :static).save ;0
# => 0

JSS::MobileDeviceGroup.make(name: 'ChrissVIP-Devices', type: :static).save ;0
# => 0
```

```ruby
#!/usr/bin/ruby

require 'ruby-jss'

COMPUTER_GROUP = 'YOUR GROUP NAME HERE'
DEVICE_GROUP = 'YOUR GROUP NAME HERE'

JSS.api.connect server: 'tryitout.jamfcloud.com', user: 'jnuc2019', pw: :prompt

# Smart group based on User Ext Attrib 'vip' containing 'yes'
user_group = JSS::UserGroup.fetch name: 'VIPs'

# Static Groups
comp_group = JSS::ComputerGroup.fetch name: COMPUTER_GROUP
dev_group = JSS::MobileDeviceGroup.fetch name: DEVICE_GROUP

# Clear out the group memberships in the static groups
comp_group.clear
dev_group.clear

# loop thru the user ids in the user group
user_group.member_ids.each do |user_id|

  # fetch the user object
  user = JSS::User.fetch id: user_id

  puts "----- Processing user: #{user.name}"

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

puts '----- Done with users'

# add_member doesn't save immediately like change_membership
# so we need to save the group changes
comp_group.save
puts '----- Saved Computer Group'

dev_group.save
puts '----- Saved Mobile Device Group'

puts 'All Done!'

```

- Open your preferred text editor, and save this code into a file named 'update-vip-hardware-groups'

- make the file executable, `chmod 755 update-vip-hardware-groups`

- Now you can run it by name `./update-vip-hardware-groups`

- You'll be prompted for the password, and off it goes

- In the real world, this script would be more robust, for example, catching errors and reporting them properly, but for now this will do for

### Advanced ruby-jss

### Documentation and Resources
