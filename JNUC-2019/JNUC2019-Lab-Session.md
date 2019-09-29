<!-- TOC -->

- [Hands On, Real-time Classic API Using ruby-jss](#hands-on-real-time-classic-api-using-ruby-jss)
  - [Lab Session Contents](#lab-session-contents)
    - [installing ruby-jss and launching irb](#installing-ruby-jss-and-launching-irb)
    - [ruby basics](#ruby-basics)
      - [Methods](#methods)
      - [Variables, & Constants](#variables--constants)
      - [Strings](#strings)
      - [Collections: Arrays & Hashes](#collections-arrays--hashes)
      - [Iterators](#iterators)
      - [Symbols](#symbols)
      - [Nil and Truth](#nil-and-truth)
    - [ruby-jss basics](#ruby-jss-basics)
      - [connecting to the Classic API](#connecting-to-the-classic-api)
      - [Listing objects](#listing-objects)
        - [Cached lists & refreshing](#cached-lists--refreshing)
      - [Fetching objects](#fetching-objects)
      - [changing and updating objects](#changing-and-updating-objects)
      - [creating objects](#creating-objects)
      - [deleting objects](#deleting-objects)
    - [Real-life examples](#real-life-examples)
      - [updating extension attribute values](#updating-extension-attribute-values)
      - [disabling all policies RIGHT NOW!](#disabling-all-policies-right-now)
    - [Creating an executable script](#creating-an-executable-script)
    - [Documentation](#documentation)
    - [Advanced ruby-jss](#advanced-ruby-jss)

<!-- /TOC -->

# Hands On, Real-time Classic API Using ruby-jss

## Lab Session Contents


### installing ruby-jss and launching irb

Hopefully you've installed ruby-jss on your computers already. If not, enter these commands in a terminal window:

     xcode-select --install
     sudo gem install ruby-jss --bindir /usr/local/bin

Once its installed, lets fire up `irb` in a terminal window. Just type `irb` and hit return.

`irb` stands for Interactive Ruby - its a realtime ruby interpreter - you can type ruby code into it just like you type bash code into a shell.

When you enter a line of ruby code into irb, it always displays the 'return value' of what you typed, after a `=> `

The default prompt for irb usually looks something like this: `irb(main):001:0> ` where 001 is the line number.

For clarity, in this document, the irb examples will use `:>` as the prompt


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

Hash: a group of key-value pairs, values are accessed by their key. Keys and values can be any kind of object, but keys are unique within the hash.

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

Arrays and Hashes have LOTS of useful methods, please check out the documentation for them when you have a chance.
For now, we'll look at some special ones called Iterators.

#### Iterators

While ruby has for-loops, they aren't used often, iterators are used instead.

Iterators are methods that loop through ('iterate over') the items in a collection, executing a block code on each of item.

There are lots of iterators, we will look at three.

The most common and general purpose is:

**each**

The `each` method just passes each item of the collection into one or two variables used in your block of code and then executes the block.

The code block starts with the word 'do' followed by a pair of vertical pipes containing the variables to use.
Below that are the lines of your code block. The block is ended by the word 'end' on a line by itself.

```
:> my_array.each do |item|
:> puts item.class
:> end
String
Fixnum
Float
=> ["a new String", 12, 3.1415]

:> my_hash.each do |key, val|
:> puts "#{key} is: #{val}"
:> end
name is: Herman
address is: 1313 Mockingbird Lane
city is: Mockingbird Heights
=> {"name"=>"Herman", "address"=>"1313 Mockingbird Lane", "city"=>"Mockingbird Heights"}
```

You can also use curly braces instead of 'do' and 'end'. This is preferred if your code block is only one line long:

```
:> my_array.each { |item|  puts item.class }
String
Fixnum
Float
=> ["a String", 12, 3.1415]
```

The return value of `each` is the collection itself, which can get annoying in irb if the collection is large, so to suppress is, add `;0` to the end.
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

### ruby-jss basics

Once you're in irb, you have to tell ruby that you want to use ruby-jss. Do that with

```
:> require 'ruby-jss'
=> true
```

Don't worry if you ever `require` something and it returns `false` - that just means that the thing you are requiring has already been required.

Once ruby-jss has been required, ruby is now aware of a module called `JSS` which contains all of the ruby-jss.

While we're requiring, lets do this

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
- The JSS module has a method `api` that returns the default APIConnection
- The APIConnection has a method `connect` that takes the parameters needed to connect to the server
- We call that method with the server name, user name, and we tell it to prompt us for the password
  - If you know the password, you can pass it directly, in quotes. Just beware of security issues.
- If the password is correct, the connection is made, and the `connect` method returns the server name.

#### Listing objects

The JSS module contains 'classes' (kinds of objects) representing most of the kinds of objects in the JSS. In ruby, modules and classes can
contain other modules and classes, much like how folders can contain other folders.  As with folders, you use a separator to join them together
into the hierarchical 'path'. The separator for this is `::`.

So, to use the `Computer` class, you refer to it as `JSS::Computer`, Policies are `JSS::Policy` and so on. Class names are always singular.

These classses have methods that can retrieve lists of the individual objects in the JSS:

```
:> JSS::Policy.all
=> [lots of stuff]
```

That's kinda hard to read, so lets use pretty print!

```
:> pp JSS::Policy.all ;0
[lots of readable stuff]
=> 0
```

Whats up with the `;0` at the end?  Well, pp prints the thing it was asked to, in this case the thing returned by `JSS::Policy.all`, but irb
will still show the return value of pp, which is the whole list as a blob. Adding the `;0` makes the value of the whole expression just a
zero, which is what irb shows after the prettyprint. To see the difference, try it without the ;0, you'll have to scroll up to see the
pretty print.

As you can see, the `.all` method returns an Array of Hashes, one for each policy. Each Hash contains the policy's :id and :name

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
