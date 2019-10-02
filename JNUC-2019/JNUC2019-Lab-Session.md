<!-- TOC depthFrom:1 depthTo:6 withLinks:1 updateOnSave:1 orderedList:0 -->

- [Hands On, Real-time Classic API Using ruby-jss](#hands-on-real-time-classic-api-using-ruby-jss)
	- [Lab Session Contents](#lab-session-contents)
		- [Intro](#intro)
		- [Launching irb, loading ruby-jss](#launching-irb-loading-ruby-jss)
			- [connecting to the Classic API](#connecting-to-the-classic-api)
		- [Working with API objects](#working-with-api-objects)
			- [Listing API objects](#listing-api-objects)
			- [Ruby-basics: Collections & Symbols](#ruby-basics-collections-symbols)
			- [Symbols](#symbols)
			- [More API object listing](#more-api-object-listing)
			- [Ruby Basics: Iterators](#ruby-basics-iterators)
				- [Cached lists & refreshing](#cached-lists-refreshing)
			- [Fetching objects](#fetching-objects)
			- [Changing and updating objects](#changing-and-updating-objects)
			- [Creating objects](#creating-objects)
			- [Deleting objects](#deleting-objects)
		- [Real-life real-time examples](#real-life-real-time-examples)
			- [Updating extension attribute values](#updating-extension-attribute-values)
			- [Disabling all policies RIGHT NOW!](#disabling-all-policies-right-now)
		- [Creating an executable script](#creating-an-executable-script)
		- [Documentation](#documentation)
		- [Advanced ruby-jss](#advanced-ruby-jss)
		- [ruby basics](#ruby-basics)
			- [Methods](#methods)
			- [Variables, & Constants](#variables-constants)
			- [Strings](#strings)
			- [Collections: Arrays & Hashes](#collections-arrays-hashes)
			- [Symbols](#symbols)
			- [Nil and Truth](#nil-and-truth)

<!-- /TOC -->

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


- Slide 2: Lab Objectives
  - Hands-on experience with the Classic API using ruby-jss and irb as a live 'shell' to a JSS
  - Write an executable script automating an API task
  - Documentation overview & Online resources

- Slide 3: Agenda (only top-level items on slide)
  - Launching irb, connecting to the Classic API
  - Realtime tasks
    - A report of all managed, but unsupervised iPads whose users also have a mac laptop
      - API object lists, and the `all*` methods
    - Changing an extension attribute for all computers in a group
      - Fetching objects
      - Working with group objects
      - Working with computer objects
      - Working with extension attributes
  - Real life example
    - Disable all policies NOW! (but remember which ones we disabled)
  - Scripted task
    - Update static computer group from text file
  - Advanced ruby-jss
  - Documentation & Resources
  - Q & A

- We're going to jump right in and do realtime things with a live JSS.


### Launching irb, loading ruby-jss

- Slide 4 "Launching `irb` & Connecting to the Classic API"
- Switch to Terminal session
-  run `irb`


**A little about irb**

- `irb` stands for Interactive Ruby - its a realtime ruby interpreter - you can type ruby code into it just like you type bash code into a shell.

- When you enter a line of ruby code into irb, it always displays the 'return value' of what you typed, after a `=> `

- The default prompt for irb usually looks something like this: `irb(main):001:0> ` where 001 is the line number.

- If you're reading along, for clarity in this document, the irb examples will use `:>` as the prompt, and lots of the return values will be omitted.

**require ruby-jss**

- Once you're in irb, you have to tell ruby that you want to use ruby-jss. Do that with

```
:> require 'ruby-jss'
=> true
```

- Don't worry if you ever `require` something and it returns `false` - that just means that the thing you are requiring has already been required.

- Once ruby-jss has been required, ruby is now aware of a module called `JSS` which contains all of the ruby-jss.

- While we're requiring, lets do this

```
:> require 'pp'
=> true
```

pp is the 'Pretty Print' library, and it allows us to print out ruby objects in irb in a more readable format.

#### connecting to the Classic API

```
:> JSS.api.connect server: 'someserver.jamfcloud.com', user: 'api_user', pw: :prompt
Enter the password for JSS user api_user@someserver.jamfcloud.com:
=> "someserver.jamfcloud.com"
```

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


#### A quick report

- Jamf pro has a way to automate the generation of some kinds of reports. But occasionally you'll want something a bit more complex

- For example, A report listing the device name and user name for all iPads that are managed, and supervised, whose users also have a managed Mac laptop.

```ruby
mgd_laptops = JSS::Computer.all_laptops.select { |mac_summ| mac_summ[:managed] }

mgd_laptop_users = mgd_laptops.map { |mac_summ| mac_summ[:username] }

mgd_supd_ipads = JSS::MobileDevice.all_ipads.select { |ipad| ipad[:managed] && ipad[:supervised] }

mgd_supd_ipads.each do |ipad|
  next unless mgd_laptop_users.include? ipad[:username]

  puts "Supervised iPad '#{ipad[:name]}' SN: '#{ipad[:serial_number]}' - User '#{ipad[:username]}' has a managed mac laptop"
end ;0
```

- Lets look at this line-by-line and see what it did

```
:> mgd_laptops = JSS::Computer.all_laptops.select { |mac| mac[:managed] }
=> [lots of stuff]

:> pp mgd_laptops ;0
[lots of more readable stuff]
=> 0
```

- The core of this first line is `JSS::Computer.all_laptops`
  - This is calling the 'all_laptops' method (function) on the Computer class in the JSS module.

- Everything we do with ruby-jss will be in the JSS module

- There are lots of 'classes' in the JSS module which represent the different kinds of objects in the API
  - Computer, MobileDevice, Policy, ComputerGroup, NetworkSegment, and so on

- Those classes have a bunch of methods that retrieve lists of them. The most general being 'all'

```
:> pp JSS::Computer.all ;0
[lots of readable stuff]
=> 0

:> JSS::Computer.all.size
=> 3762
```

- these methods return Arrays of Hashes. Each Hash with some identifying data about the items in the list.
  - Every class has at least 'name' and 'id' in theese hashes, some have more.

- The other methods that start with `all_` are just manipulations of the `all` list:
  - all_names, all_ids, all_managed, all_laptops, all_ipads, and so on.
  - The documentation, which we will look at later, shows whats available in each class

- These methods cache their data - after you've retrieved the `all` list, it's saved in RAM and used from them on.
  - To re-read the list from the api, pass the ':refresh' parameter

```
:> JSS::Computer.all(:refresh).size
=> 3762
```

- Back to our first line
```
:> mgd_laptops = JSS::Computer.all_laptops.select { |mac| mac[:managed] }
=> [lots of stuff]
```

- `all_laptops` just filters out the list items where the model shows it isn't a laptop

- but we want to apply a second filter, getinng only the items where the computer is managed
  - fortunately the managed state of the computer is included in the summary data in the Hash.

- the `select` method is called an `iterator` - it loops (iterates) over the array and returns another array containing only the items we want.

- it passes each hash into the variable 'mac_summ' and runs the code between the braces.
  - If that code returns 'true' the item is added to a new array




  and returns to us a new array with only the items where :managed is true.
  - Each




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
:> JSS::Computer
=> JSS::Computer

:> JSS::Policy
=> JSS::Policy
```

The first thing you'll want to use them for is to ask the API for a list of all of the objects of each class

#### Listing API objects

- These classses have methods (functions) that can retrieve lists of the individual objects in the JSS:-

```
:> JSS::Policy.all
=> [lots of stuff]
```

That's kinda hard to read, so lets use pretty-print!

```
:> pp JSS::Policy.all ;0
[lots of more readable stuff]
=> 0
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
:> my_array = ['a String', 12, 3.1415]
=> ["a String", 12, 3.1415]

:> my_array[0]
=> "a String"

:> my_array[2]
=> 3.1415

:> my_array.last
=> 3.1415

:> my_array[0] = 'a new String'
=> "a new String"

:> my_array
=> ["a new String", 12, 3.1415]
```

**Hashes**
- A Hash is a group of key-value pairs
- The values and the keys can be any kind of object
  - keys are unique within a Hash
- You define them comma-separated in curly-braces
- You access the values by their keys, in square-brackets
- In other languages called: dicts, records, assocaiative arrays, objects, etc

```
:> my_hash = { 'name' => 'Herman', 'address' => '1313 Mockingbird Lane' }
=> {"name"=>"Herman", "address"=>"1313 Mockingbird Lane"}

:> my_hash['address']
=> "1313 Mockingbird Lane"

:> my_hash['city']
=> nil

:> my_hash['city'] = 'Mockingbird Heights'
=> "Mockingbird Heights"

:> my_hash
=> {"name"=>"Herman", "address"=>"1313 Mockingbird Lane", "city"=>"Mockingbird Heights"}
```

- Arrays and Hashes have LOTS of useful methods, please check out the documentation for them when you have a chance.

#### Symbols

- As you saw, the `.all` method for `JSS::Policy` returned an Array full of Hashes.  The keys in those hashes aren't quoted like strings, they start with a colon.

- Those are 'Symbols'. They are sort of like strings, but not really - you can think of them as 'labels'

- When used appropriately they are far more computationally efficient than strings

- The most common use for them is as Hash keys, in fact its so common there's a shortcut

```
:> new_hash = { :key1 => 'string1', :key2 => 'string2' }
=> {:key1=>"string1", :key2=>"string2"}

:> new_hash = { key1: 'string1', key2: 'string2' }
=> {:key1=>"string1", :key2=>"string2"}
```

- Back to ruby-jss

#### More API object listing

- The list-info for Policies is just the names and ids of all the policies

- Every kinds of object has at least name and id, some have more

```
:>  pp JSS::ComputerGroup.all ;0
[lots of readable stuff]
=> 0
```
- Groups have an `:is_smart` key

```
:>  pp JSS::MobileDevice.all ;0
[lots of readable stuff]
=> 0
```
- Mobile Devices (and Computers) have even more useful info
  - including other unique identifiers like serial number

- Sometimes you just want an array of names, or serial numbers or whatever, not the whole hash for each object

- ruby-jss can help with that

```
:>  pp JSS::Computer.all_serial_numbers ;0
[lots of readable stuff]
=> 0

:>  pp JSS::Policy.all_names ;0
[lots of readable stuff]
=> 0

:>  pp JSS::MobileDevice.all_ipads ;0
[lots of readable stuff]
=> 0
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
:> managed_comp_ids = []
=> []
```

 - then start our loop through `JSS::Computer.all` using `each`

 - Each item of the array is a hash, which will be put into the variable `comp_hash` each time through the loop

```
:> JSS::Computer.all.each do |comp_hash|
:>
```

- irb knows we opened a code block with `do` and is waiting for the contents of the block

- this line skips those that aren't managed, going to the next one in the array

```
:> next unless comp_hash[:managed]
:>
```

- This line appends the id to our new array

```
:> managed_comp_ids << comp_hash[:id]
:>
```

- and this ends the loop, the zero is for nicer output

```
:> end ;0
=> 0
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
:> my_array.each { |item|  puts item.class }
String
Fixnum
Float
=> ["a String", 12, 3.1415]
```


```
:>  my_array.each { |item|  puts item.class } ;0
String
Fixnum
Float
=> 0
```

**map**

`map` returns a new Array, where each item is the result of executing some code on the items of the original array:

```
:> nums = [1, 2, 3, 4]
=> [1, 2, 3, 4]

:> dbls = nums.map { |a_num| a_num * 2 }
=> [2, 4, 6, 8]
```

It isn't common to call `map` on Hashes, but when you do, you get back an Array with one item for each key-value pair in the Hash.

```
:> my_hash.map { |k,v| "#{k}:#{v}" }
=> ["name:Jeaux", "address:1313 Mockingbird Lane"]
```

**select**

`select` returns a new collection containing only the items from the original where the code block evaluates to true:

```
:> my_array.select { |i| i.is_a? Numeric }
=> [12, 3.1415]

:> my_hash.select { |k,v| v.length < 12 }
=> {"name"=>"Jeaux"}
```

There's a matching method `reject` which returns a new collection containing the items that do NOT evaluate to true.




Now lets look at the list of Computers

```
pp JSS::Computer.all ;0
[lots of computer stuff]
=> 0
```

We still get an Array of Hashes, but the Hashes have more data than just name and id.  Every API object class in ruby-jss has an `all` method
that returns this kind of Array, and the hashes all have at least names and ids.

Sometimes we want something simpler - just a list of the names, or the ids.

```
pp JSS::Computer.all_names ;0
[array of names]
=> 0

pp JSS::Computer.all_ids ;0
[array of ids]
=> 0

pp JSS::Computer.all_serial_numbers ;0
[array of sns]
=> 0
```

All API object classes have the `all_names` and `all_ids` methods too. Some have lots more.

How about a Hash mapping the id to the serial number,

```
pp JSS::Computer.map_all_ids_to :serial_number ;0
[Hash of ids => sns]
=> 0
```

If we invert that hash, the SN's become the keys, and the id's are the values, so we can easily look up the JSS id of
a computer when we know the SN

```
sn = 'XXYYXXYYXXYY'
JSS::Computer.map_all_ids_to(:serial_number).invert[sn]
=> 3762
```

Using the `select` iterator, we can get just the Mobile Devices whose names start with a capital M

```
pp JSS::MobileDevice.all_names.select { |name|  name.start_with? 'M' } ;0
[array of names]
=> 0
```

This is what's used in various methods like these
```
pp JSS::Computer.all_laptops ;0
[...]
=> 0

pp JSS::MobileDevice.all_apple_tvs ;0
[...]
=> 0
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
:>  puts 'Hi There'
Hi There
=> nil
```


To call a method on an object, attach it to the object with a dot.
The 'class' method returns the class of an object, what kind of a thing it is.

```
:> 'Hi There'.class
=> String
```

Methods _always_ return a value, though sometimes the return value doesn't matter. For example, `puts` always returns nil (more on nil later)
because the point of `puts` is what it _does_ not what it _returns_. However, the point of the `class` method is what it returns.

#### Variables, & Constants

Local variables are always lower-case alphanumerics, can include undescores, and cannot start with a number.
They are usually in `snake_case`. They are assigned with `=`

```
:> a_variable = 'A String'
  => "A String"
```

Constants must start with an uppercase letter, and are usually in SCREAMING_SNAKE_CASE. They are usually stored inside 'modules' or 'classes'

Here's the constant `PI` from the built-in module `Math`

```
:>  Math::PI
=> 3.141592653589793
```

Ruby has other kinds of variables that are beyond the scope of this lab.

#### Strings

A quick note about defining and working with Strings: They work very similarly to how they work in bash.

When you use single-quotes, none of the characters inside are treated as special, the string is literally what's between the single-quotes

```
:> oneliner = 'This string is \n one line'
=> "This string is \\n one line"

:> puts oneliner
This string is \n one line
  => nil
```

When you use double-quotes, special things can happen. For example, `\n` is interpreted as a newline.

```
:> twoliner = "This string is\ntwo lines"
=> "This string is\ntwo lines"

:> puts twoliner
This string is
two lines
=> nil
```

More importantly, inside double-quotes, you can do 'String interpolation', embedding variables and other values within the string,
like bash does.
With bash, you use `${variable}` and the {}'s are usually optional.
In ruby, you do it with `#{variable}` and the {}'s  are required.

```
:> puts "The variable 'oneliner' contains: #{oneliner}"
The variable 'oneliner' contains: This string is \n one line
=> nil
```

And is isn't just variables that work inside the `#{}` - any ruby expression will work.

```
:> puts "The value in the variable 'oneliner' is a #{oneliner.class}"
The value in the variable 'oneliner' is a String
=> nil
```

#### Collections: Arrays & Hashes

Lots of the data that you deal with in the API is in collections, either Arrays or Hashes, and often Arrays OF Hashes.

Array: an ordered group of values, accessed by their numeric, zero-based index. Values can be any kind of object.
```
:> my_array = ['a String', 12, 3.1415]
=> ["a String", 12, 3.1415]

:> my_array[0]
=> "a String"

:> my_array[2]
=> 3.1415

:> my_array[6]
=> nil

:> my_array.last
=> 3.1415

:> my_array[0] = 'a new String'
=> "a new String"

:> my_array
=> ["a new String", 12, 3.1415]
```



#### Symbols

Symbols in ruby are best thought of as 'labels'. They are often compared to Strings, but are used very diferently. A symbol is an
group of characters, usually in `snake_case` starting with a colon.

```
:> :foo_bar
=> :foo_bar
```

Using symbols where appropriate is faster and far more efficient than using Strings or other kinds of objects. The most
common use of symbols is as the keys of a Hash, and this is true of all Hashes in ruby-jss. To decide whether to use a String
or a Symnol, ask yourself: Am I using this value as a piece of text, or as a label to refer to someting else?

#### Nil and Truth

Nil is 'nothing' it is the non-value. It is often returned when there is nothing to return, for example when accessing a non-existing item in
an Array or Hash.

When doing boolean comparisons, nil is false. In fact, nil is the _only_ thing that is 'falsey', other than `false`, unlike most other languages.

```
:> puts "TRUE" if false
=> nil

:> puts "TRUE" if nil
=> nil

:> puts "TRUE" if 0
TRUE
=> nil
```
