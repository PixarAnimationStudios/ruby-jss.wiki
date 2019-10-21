# Hands On, Real-time Classic API Using ruby-jss
[(Home)](JNUC-2019)

## Lab Session Contents - 3 - Listing Objects

[Previous](JNUC2019-Lab-Session-C-Connecting) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-E-Quick-Report)

### Realtime Tasks

- Now that we're connected, we'll do some real-time tasks with our JSS.

- These tasks are contrived, but will give you an idea of the possibilities.


- We'll take some tangents, looking a little more deeply into ruby & ruby-jss


- I do these kinds of one-off tasks frequently.
  - mostly moving data between Jamf Pro and our LDAP server.


### Simple List of Static and Smart Computer Groups

- Start simple, list the names of all static computer groups, then the smart ones

```ruby
JSS::ComputerGroup.all.each do |grp_data|
  next if grp_data[:is_smart]
  puts "Static Group: #{grp_data[:name]}"
end ;0
# [output of names embedded in strings]
# => 0
```

- Lets look at this line-by-line and see what it did

```ruby
# DO NOT PASTE THIS into irb, its just referring to the pasted stuff above
JSS::ComputerGroup.all.each do |grp_data|
```

- The JSS module has lots of classes that represent objects in the JSS
  - A 'class' is a _kind of thing_ defined in ruby
  - Here we're using `ComputerGroup`, defined in the `JSS` module


- Those JSS classes have methods for dealing with summary-lists from the API
  - A 'method' is like a function - a command you send to an object or ruby itself
  - JSS object classes have an `all` that method returns those summary lists.


- The list is an Array, and its items are Hashes.
  - An Array is an ordered group of things
  - A Hash is a group of key-value pairs, a.k.a. `dict`, `record`, `object`, `associative array`
  - To see the raw list, try this:

```ruby
pp JSS::ComputerGroup.all ;0
# [ Array of Hashes ]
# => 0
```

- The Hashes in the `all` Array have several keyed values, at least `:id` and `:name`
  - some classes have more info, as you can see groups have `:is_smart`


- back to that first line of code

```ruby
# DO NOT PASTE THIS into irb, its just referring to the pasted stuff above
JSS::ComputerGroup.all.each do |grp_data|
```

- We then called the `each` method on the array that we get from `all`.


- `each` is an 'iterator' method - it loops through the items in an array
  - each time thru, the next item is put into a temp. variable
  - that var. is used in the block of code you provide


- we use the variable `grp_data` to hold each hash as we loop thru they array of hashes

- Here's the block of code we run for each hash in the array

```ruby
# DO NOT PASTE THIS into irb, its just referring to the pasted stuff above
do |grp_data|
  next if grp_data[:is_smart]
  puts "Static Group: #{grp_data[:name]}"
end
```

- The first line inside the block skips to the next Hash if this is a smart group


- The second line prints a string containing the group name to stdout
  - Note how embedding stuff into strings is similar to bash.
    - dbl quotes
    - inside #{}


- the `end` marks the end of the code block started by `do`

- Thats all it takes to list the static groups


- While that's a totally valid way to do that, ruby-jss has some built-in shortcuts

- lets list the smart groups, but more concisely, in one line of code

```ruby
JSS::ComputerGroup.all_smart.each { |grp_data| puts grp_data[:name] } ;0
# [lines of output]
# => 0
```

- Blocks of code can use curly-braces, rather than `do` and `and`
  - Braces are preferred when the block is one short line
  - for multi-line blocks, or a single long line, `do` and `end` are standard


- The Group classes in ruby-jss have shortcut methods `all_smart` and `all_static`, which filter the Array you get from `all`

- Other classes have other shortcuts, for example Computers and MobileDevices have methods like `all_managed`, `all_laptops`, `all_ipads`


- There are also methods that give you simpler arrays
  - `all_ids`, and `all_names` are there for all object classes
  -  Some have others, e.g. `all_serial_numbers`, `all_mac_addresses` and so on.


- lets have a look

```ruby
pp JSS::DistributionPoint.all_names ;0
# [array of names]
# => 0

pp JSS::MobileDevice.all_wifi_mac_addresses ;0
# [array of macaddrs]
# => 0
```

- These methods are really just manipulating the same Array of Hashes that you get from `all`

- If you call one of these list methods more than once, first is slow, others are fast

- The `all` method caches the data in RAM the first time its used on a class.

- To refresh the cache and re-read the data from the API, just pass in the :refresh parameter


- here's the same list we just looked at
  - when we run it again, its fast, when we provide :refresh, its slower

```ruby
pp JSS::MobileDevice.all_wifi_mac_addresses ;0
# [array of macaddrs]
# => 0

pp JSS::MobileDevice.all_wifi_mac_addresses :refresh ;0
# [array of macaddrs]
# => 0
```


[Previous](JNUC2019-Lab-Session-C-Connecting) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-E-Quick-Report)
