
### Realtime Tasks

- Now that we're connected, we're going to do some real-time tasks with our JSS.

- These tasks are definitely contrived, but will hopefully give you an idea of the possibilities.

- I do these kinds of one-off tasks frequently. In my world, they mostly have to do with moving data between Jamf Pro and our LDAP server.

- along we way, we'll take some tangents to look a little more deeply into ruby-jss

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
