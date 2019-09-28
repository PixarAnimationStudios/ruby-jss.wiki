# Hands On, Real-time Classic API Using ruby-jss

## Lab Session Contents


### installing ruby-jss and launching irb

### ruby basics

#### Methods, Variables, & Constants

A 'method' is just a function - a command that you send to ruby, or some object in ruby, that executes some code.

To call a method on ruby itself, you just type it, like `puts`. To call a method on an object, attach it to the object with a dot

```
irb(main):029:0>  puts 'Hi There'
Hi There
=> nil

irb(main):030:0> 'Hi There'.class
=> String
```

Methods _always_ return a value, though sometimes the return value doesn't matter, for example, `puts` always returns nil (more on nil later)

Local variables are always lower-case alphanumerics, can include undescores, and cannot start with a number. They are assigned with `=`
```
a_variable = 'A String'
```

Constants must start with an uppercase letter, and are usuall ALL_UPPERCASE. They are usually stored inside 'modules' or 'classes'

```
Math::PI
=> 3.141592653589793
```


#### Collections: Arrays & Hashes

Lots of the data that you deal with in the API is in collections, either Arrays or Hashes, and often Arrays OF Hashes.

Array: an ordered group of values, accessed by their numeric, zero-based index

Hash: a group of key-value pairs, values are accessed by their key

```
irb(main):001:0> my_array = ['a String', 12, 3.1415]
=> ["a String", 12, 3.1415]

irb(main):002:0> my_array[0]
=> "a String"

irb(main):003:0> my_array[2]
=> 3.1415

irb(main):004:0> my_array[6]
=> nil

irb(main):005:0> my_array.last
=> 3.1415

irb(main):006:0> my_hash = { 'name' => 'Jeaux', 'address' => '1313 Mockingbird Lane' }
=> {"name"=>"Jeaux", "address"=>"1313 Mockingbird Lane"}

irb(main):008:0* my_hash['address']
=> "1313 Mockingbird Lane"

```
#### Iterators

While ruby has for-loops, they aren't used often, iterators are used instead.

Iterators are methods that loop through the items in a collection, and executes a block code on each of them.

There are lots of iterators, we will look at three.

The most common and general purpose is:

**each**

The `each` method just passes each item into one or two variables used in your block of code and then executes the block.

The code block starts with the word 'do' followed by a pair of vertical pipes containing the varibales to use.
Below that are the lines of your code block. The block is ended by the word 'end'

```
irb(main):010:0* my_array.each do |item|
irb(main):011:1* puts item.class
irb(main):012:1> end
String
Fixnum
Float
=> ["a String", 12, 3.1415]

irb(main):016:0> my_hash.each do |key, val|
irb(main):017:1* puts "#{key} is: #{val}"
irb(main):018:1> end
name is: Jeaux
address is: 1313 Mockingbird Lane
=> {"name"=>"Jeaux", "address"=>"1313 Mockingbird Lane"}
```

You can also use curly braces instead of 'do' and 'end'. This is common if your code block is only one line long:

```
irb(main):031:0> my_array.each { |item|  puts item.class }
String
Fixnum
Float
=> ["a String", 12, 3.1415]
```
The return value of `each` is the collection itself, which can get annoying in irb if the collection is large,  so to suppress is, add `;0` to the end.
```
irb(main):032:0> my_array.each { |item|  puts item.class } ;0
String
Fixnum
Float
=> 0
```

**map**

`map` returns a new Array, where each item is the result of executing some code on the items of the original array:

```
irb(main):033:0> nums = [1, 2, 3, 4]
=> [1, 2, 3, 4]

irb(main):034:0> dbls = nums.map { |a_num| a_num * 2 }
=> [2, 4, 6, 8]
```

It isn't common to call `map` on Hashes, but when you do, you get back an Array with one item for each key-value pair in the Hash.

```
irb(main):041:0> my_hash.map { |k,v| "#{k}:#{v}" }
=> ["name:Jeaux", "address:1313 Mockingbird Lane"]
```

**select**

`select` returns a new collection containing only the items from the original where the code block evaluates to true:

```
irb(main):045:0> my_array.select { |i| i.is_a? Numeric }
=> [12, 3.1415]

irb(main):048:0* my_hash.select { |k,v| v.length < 12 }
=> {"name"=>"Jeaux"}
```

There's a matching method `reject` which returns a new collection containing the items that do NOT evaluate to true.

#### Symbols

#### Nil and Truth

  Nil is 'nothing' it is the non-value. It is often returned when there is nothing to return.

  When doing boolean comparisons, nil is false. In fact, nil is the _only_ thing that is false, other than `false`

```
irb(main):022:0* puts "TRUE" if false
=> nil

irb(main):023:0> puts "TRUE" if nil
=> nil

irb(main):024:0> puts "TRUE" if 0
TRUE
=> nil
```

### ruby-jss basics
  - connecting to the API
  - listing objects
  - fetching objects
  - changing and updating objects
  - creating objects
  - deleting objects
  -
### Real-life examples
  - updating extension attribute values
  - disabling all policies RIGHT NOW!!
  - ...

### Documentation

### Advanced ruby-jss

* Client-side coding
* Scoping & Scope objects
* Criteria & Criterion objects
* Multiple simultaneous API connections
* security considerations
* The Jamf Pro API
* Server Clustering
