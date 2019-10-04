# Hands On, Real-time Classic API Using ruby-jss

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


----
----
END
----
----





Everything down here is cruft/notes, etc.  it'll go away eventually






#### Changing Extention Attribute Values


### A Real Life Example

#### Emergency Policy Shutdown









### Working with API objects

- You probably already think about the stuff in you JSS as 'objects' - things like Computers, Mobile Devices, Policies, Packages, Scripts, Profiles, and so on.

- The API also presents those things as objects, and so does ruby-jss.

- In ruby, objects are defined in 'classes'  - a class is a kind of object.

- The JSS module contains classes representing most of the kinds of objects in the JSS

- To refer to them, append them to the module name with two colons

```
JSS::Computer
# => JSS::Computer

JSS::Policy
# => JSS::Policy
```

The first thing you'll want to use them for is to ask the API for a list of all of the objects of each class

#### Listing API objects

- These classses have methods (functions) that can retrieve lists of the individual objects in the JSS:-

```
JSS::Policy.all
# => [lots of stuff]
```

That's kinda hard to read, so lets use pretty-print!

```
pp JSS::Policy.all ;0
[lots of more readable stuff]
# => 0
```

- Whats up with the `;0` at the end?
  Because of how irb works, after we pretty-print the result of `JSS::Policy.all`, irb spits it out to the screen again, not pretty-printed. When the thing we're looking at is big, we'd have to scroll back up to see even the end of the pretty-printed version. The `;0` prevents that.

- As you can see, the `.all` method returns an Array of Hashes, one for each policy. Each Hash contains the policy's :id and :name

#### Ruby-basics: Collections & Symbols

- A 'collection' is a kind of object that holds zero or more other objects.

- Most programming languages have at least one kind of collection

- Ruby has several, we'll look at two

**Arrays**
- An array is an ordered list of values
- The values can be any kind of object
- You define them comma-separated in square-brackets
- You access the values by their numeric, zero-based index, in square-brackets

```
my_array = ['a String', 12, 3.1415]
# => ["a String", 12, 3.1415]

my_array[0]
# => "a String"

my_array[2]
# => 3.1415

my_array.last
# => 3.1415

my_array[0] = 'a new String'
# => "a new String"

my_array
# => ["a new String", 12, 3.1415]
```

**Hashes**
- A Hash is a group of key-value pairs
- The values and the keys can be any kind of object
  - keys are unique within a Hash
- You define them comma-separated in curly-braces
- You access the values by their keys, in square-brackets
- In other languages called: dicts, records, assocaiative arrays, objects, etc

```
my_hash = { 'name' => 'Herman', 'address' => '1313 Mockingbird Lane' }
# => {"name"=>"Herman", "address"=>"1313 Mockingbird Lane"}

my_hash['address']
# => "1313 Mockingbird Lane"

my_hash['city']
# => nil

my_hash['city'] = 'Mockingbird Heights'
# => "Mockingbird Heights"

my_hash
# => {"name"=>"Herman", "address"=>"1313 Mockingbird Lane", "city"=>"Mockingbird Heights"}
```

- Arrays and Hashes have LOTS of useful methods, please check out the documentation for them when you have a chance.

#### Symbols

- As you saw, the `.all` method for `JSS::Policy` returned an Array full of Hashes.  The keys in those hashes aren't quoted like strings, they start with a colon.

- Those are 'Symbols'. They are sort of like strings, but not really - you can think of them as 'labels'

- When used appropriately they are far more computationally efficient than strings

- The most common use for them is as Hash keys, in fact its so common there's a shortcut

```
new_hash = { :key1 => 'string1', :key2 => 'string2' }
# => {:key1=>"string1", :key2=>"string2"}

new_hash = { key1: 'string1', key2: 'string2' }
# => {:key1=>"string1", :key2=>"string2"}
```

- Back to ruby-jss

#### More API object listing

- The list-info for Policies is just the names and ids of all the policies

- Every kinds of object has at least name and id, some have more

```
 pp JSS::ComputerGroup.all ;0
[lots of readable stuff]
# => 0
```
- Groups have an `:is_smart` key

```
 pp JSS::MobileDevice.all ;0
[lots of readable stuff]
# => 0
```
- Mobile Devices (and Computers) have even more useful info
  - including other unique identifiers like serial number

- Sometimes you just want an array of names, or serial numbers or whatever, not the whole hash for each object

- ruby-jss can help with that

```
 pp JSS::Computer.all_serial_numbers ;0
[lots of readable stuff]
# => 0

 pp JSS::Policy.all_names ;0
[lots of readable stuff]
# => 0

 pp JSS::MobileDevice.all_ipads ;0
[lots of readable stuff]
# => 0
```

#### Ruby Basics: Iterators

- When we have an array or hash, we'll almost certainly need to loop thru its items at some point.

- While ruby has for-loops, they aren't used often, iterators are used instead.

- Iterators are methods that loop through ('iterate over') the items in a collection, executing a block code on each of item.

- There are lots of iterators, we will look at two.

**each**

- The most common and general purpose is `each`

- It passes each item of the collection into one or two variables used in your block of code and then executes the block.

- The code block starts with the word 'do' followed by a pair of vertical pipes containing the variables to use, and ends with the word 'end'.  In between are the lines of your code that use the variables.

- Lets loop through the array of all computers and fill another array with the id numbers of those that are managed

- first make an empty array to hold the ids

```
managed_comp_ids = []
# => []
```

 - then start our loop through `JSS::Computer.all` using `each`

 - Each item of the array is a hash, which will be put into the variable `comp_hash` each time through the loop

```
JSS::Computer.all.each do |comp_hash|
:>
```

- irb knows we opened a code block with `do` and is waiting for the contents of the block

- this line skips those that aren't managed, going to the next one in the array

```
next unless comp_hash[:managed]
:>
```

- This line appends the id to our new array

```
managed_comp_ids << comp_hash[:id]
:>
```

- and this ends the loop, the zero is for nicer output

```
end ;0
# => 0
```

- now just type `managed_comp_ids` and irb will show us the new array

- the whole loop looks like this


```
managed_comp_ids = []
JSS::Computer.all.each do |comp_hash|
  next unless comp_hash[:man
  managed_comp_ids << comp_hash[:id]
end ;0
```



- This example also shows the use of 'puts' to print a line to stdout with a newline
  - like `echo` in bash
- It also shows how to embed variables and other ruby expressions into a double-quote string
  - like `"${var}"` in bash

- The return value of `each` is the collection itself, which can get annoying in irb if the collection is large, so to suppress is, add `;0` to the end.


- You can also use curly braces instead of 'do' and 'end'. This is preferred if your code block is only one line long:

```
my_array.each { |item|  puts item.class }
String
Fixnum
Float
# => ["a String", 12, 3.1415]
```


```
 my_array.each { |item|  puts item.class } ;0
String
Fixnum
Float
# => 0
```

**map**

`map` returns a new Array, where each item is the result of executing some code on the items of the original array:

```
nums = [1, 2, 3, 4]
# => [1, 2, 3, 4]

dbls = nums.map { |a_num| a_num * 2 }
# => [2, 4, 6, 8]
```

It isn't common to call `map` on Hashes, but when you do, you get back an Array with one item for each key-value pair in the Hash.

```
my_hash.map { |k,v| "#{k}:#{v}" }
# => ["name:Jeaux", "address:1313 Mockingbird Lane"]
```

**select**

`select` returns a new collection containing only the items from the original where the code block evaluates to true:

```
my_array.select { |i| i.is_a? Numeric }
# => [12, 3.1415]

my_hash.select { |k,v| v.length < 12 }
# => {"name"=>"Jeaux"}
```

There's a matching method `reject` which returns a new collection containing the items that do NOT evaluate to true.




Now lets look at the list of Computers

```
pp JSS::Computer.all ;0
[lots of computer stuff]
# => 0
```

We still get an Array of Hashes, but the Hashes have more data than just name and id.  Every API object class in ruby-jss has an `all` method
that returns this kind of Array, and the hashes all have at least names and ids.

Sometimes we want something simpler - just a list of the names, or the ids.

```
pp JSS::Computer.all_names ;0
[array of names]
# => 0

pp JSS::Computer.all_ids ;0
[array of ids]
# => 0

pp JSS::Computer.all_serial_numbers ;0
[array of sns]
# => 0
```

All API object classes have the `all_names` and `all_ids` methods too. Some have lots more.

How about a Hash mapping the id to the serial number,

```
pp JSS::Computer.map_all_ids_to :serial_number ;0
[Hash of ids => sns]
# => 0
```

If we invert that hash, the SN's become the keys, and the id's are the values, so we can easily look up the JSS id of
a computer when we know the SN

```
sn = 'XXYYXXYYXXYY'
JSS::Computer.map_all_ids_to(:serial_number).invert[sn]
# => 3762
```

Using the `select` iterator, we can get just the Mobile Devices whose names start with a capital M

```
pp JSS::MobileDevice.all_names.select { |name|  name.start_with? 'M' } ;0
[array of names]
# => 0
```

This is what's used in various methods like these
```
pp JSS::Computer.all_laptops ;0
[...]
# => 0

pp JSS::MobileDevice.all_apple_tvs ;0
[...]
# => 0
```

##### Cached lists & refreshing
All of these methods are based in the data retrieved by the `all` method. Because that data can be slow to retrieve, it is cached in RAM
when it is first accessed. Subsquent calls to any of the `all` methods use the cached data.  If you want to re-read the data from the API
again, pass any true value in to the method. I usually use the symbol :refresh, so that my code is clear about what its doing.

```
pp JSS::Computer.all_laptops :refresh ;0

pp JSS::MobileDevice.map_all_ids_to :name, :refresh ;0
```

#### Fetching objects

Now that we know the names, ids, and other data about the objects in our JSS, lets actually retrieve some of them.

Use the ids, names, serialnumbers, etc. that are on the sheet that was on your desk when you say down - That way we won't all
try to make changes to the same objects and stomp on each other.

```
a_computer = JSS::Computer.fetch id: 1234 ;0

a_device = JSS::MobileDevice.fetch sn: 'xxxxxxxxxx' ;0

a_policy = JSS::Policy.fetch name: 'policy name' ;0
```

Have a look at them using pp - they're big, you'll need to scroll around to see them all

```
pp a_computer ;0

pp a_device ;0

pp a_policy ;0
```

Lets access some data from them

```
a_computer.name
a_computer.username
a_computer.total_ram
a_computer.ext_attrs
a_computer.computer_groups

a_policy.scripts
a_policy.category
a_policy.frequency
a_policy.in_self_service?
a_policy.trigger_events

a_device.certificates
a_device.model
a_device.udid
a_device.supervised?
a_device.pending_mdm_commands
a_device.managed?
```

We can send mdm commands and look at management data & history

```
a_device.send_blank_push
a_computer.installed_app_store_apps
a_computer.usage_logs
```

These are just a tiny sample of the data available in these objects.

#### Changing and updating objects
#### Creating objects
#### Deleting objects

### Real-life real-time examples
#### Updating extension attribute values

#### Disabling all policies RIGHT NOW!

### Creating an executable script

### Documentation

The full documentation for ruby-jss is available at

### Advanced ruby-jss

* Client-side coding
* Scoping & Scope objects
* Criteria & Criterion objects
* Multiple simultaneous API connections
* security considerations
* The Jamf Pro API
* Server Clustering

----
----
----



















### ruby basics

Before we get into ruby-jss, lets cover just a few basics of using ruby itself.
Follow along in your irb window as we explore some ruby basics.

#### Methods

A 'method' is just a function - a command that you send to ruby, or some object in ruby, that executes some code.

To call a method on ruby itself, you just type it, like `puts`  which is short for 'put string' - it prints a
string followed by a newline to stdout .

```
 puts 'Hi There'
Hi There
# => nil
```


To call a method on an object, attach it to the object with a dot.
The 'class' method returns the class of an object, what kind of a thing it is.

```
'Hi There'.class
# => String
```

Methods _always_ return a value, though sometimes the return value doesn't matter. For example, `puts` always returns nil (more on nil later)
because the point of `puts` is what it _does_ not what it _returns_. However, the point of the `class` method is what it returns.

#### Variables, & Constants

Local variables are always lower-case alphanumerics, can include undescores, and cannot start with a number.
They are usually in `snake_case`. They are assigned with `=`

```
a_variable = 'A String'
  => "A String"
```

Constants must start with an uppercase letter, and are usually in SCREAMING_SNAKE_CASE. They are usually stored inside 'modules' or 'classes'

Here's the constant `PI` from the built-in module `Math`

```
 Math::PI
# => 3.141592653589793
```

Ruby has other kinds of variables that are beyond the scope of this lab.

#### Strings

A quick note about defining and working with Strings: They work very similarly to how they work in bash.

When you use single-quotes, none of the characters inside are treated as special, the string is literally what's between the single-quotes

```
oneliner = 'This string is \n one line'
# => "This string is \\n one line"

puts oneliner
This string is \n one line
  => nil
```

When you use double-quotes, special things can happen. For example, `\n` is interpreted as a newline.

```
twoliner = "This string is\ntwo lines"
# => "This string is\ntwo lines"

puts twoliner
This string is
two lines
# => nil
```

More importantly, inside double-quotes, you can do 'String interpolation', embedding variables and other values within the string,
like bash does.
With bash, you use `${variable}` and the {}'s are usually optional.
In ruby, you do it with `#{variable}` and the {}'s  are required.

```
puts "The variable 'oneliner' contains: #{oneliner}"
The variable 'oneliner' contains: This string is \n one line
# => nil
```

And is isn't just variables that work inside the `#{}` - any ruby expression will work.

```
puts "The value in the variable 'oneliner' is a #{oneliner.class}"
The value in the variable 'oneliner' is a String
# => nil
```

#### Collections: Arrays & Hashes

Lots of the data that you deal with in the API is in collections, either Arrays or Hashes, and often Arrays OF Hashes.

Array: an ordered group of values, accessed by their numeric, zero-based index. Values can be any kind of object.
```
my_array = ['a String', 12, 3.1415]
# => ["a String", 12, 3.1415]

my_array[0]
# => "a String"

my_array[2]
# => 3.1415

my_array[6]
# => nil

my_array.last
# => 3.1415

my_array[0] = 'a new String'
# => "a new String"

my_array
# => ["a new String", 12, 3.1415]
```



#### Symbols

Symbols in ruby are best thought of as 'labels'. They are often compared to Strings, but are used very diferently. A symbol is an
group of characters, usually in `snake_case` starting with a colon.

```
:foo_bar
# => :foo_bar
```

Using symbols where appropriate is faster and far more efficient than using Strings or other kinds of objects. The most
common use of symbols is as the keys of a Hash, and this is true of all Hashes in ruby-jss. To decide whether to use a String
or a Symnol, ask yourself: Am I using this value as a piece of text, or as a label to refer to someting else?

#### Nil and Truth

Nil is 'nothing' it is the non-value. It is often returned when there is nothing to return, for example when accessing a non-existing item in
an Array or Hash.

When doing boolean comparisons, nil is false. In fact, nil is the _only_ thing that is 'falsey', other than `false`, unlike most other languages.

```
puts "TRUE" if false
# => nil

puts "TRUE" if nil
# => nil

puts "TRUE" if 0
TRUE
# => nil
```
