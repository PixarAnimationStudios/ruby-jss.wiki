# Hands On, Real-time Classic API Using ruby-jss
[(Home)](JNUC-2019)

## Lab Session Contents - 8 - Changing an Extention Attribute for the Computers in a Group

[Previous](JNUC2019-Lab-Session-H-Adding-to-Groups) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-J-Deleting-Things)

----

#### Modifying extension attribute values

- Here's something a bit more practical
  - Lets change an extension attribute value for all the members of our group


- This would work for smart groups, as well as static groups

- First, fetch the group you're interested in, we'll use the group we just created

```ruby
group = JSS::ComputerGroup.fetch name: grp_name ;0
# => 0
```

- Here's the extension attribute we'll change, put its name into a variable:

```ruby
ea_name = 'JNUC-2019-LabUser'
# => "JNUC-2019-LabUser"
```

- Now put your desired value into a variable also, use any text you'd like:

```ruby
ea_value = 'Jeaux Bleaux'
# => "Jeaux Bleaux"
```

- Now we loop through the group members using `each` on the array of `member_ids` from the group:

```ruby
group.member_ids.each do |comp_id|
  computer = JSS::Computer.fetch id: comp_id

  orig_val = computer.ext_attrs[ea_name]

  computer.set_ext_attr ea_name, ea_value

  computer.save

  puts "Changed EA '#{ea_name}' from '#{orig_val}' to '#{ea_value}' for computer '#{computer.name}' "
end
# [ lines of output]
# => [ array of member ids, from 'each' ]
```

- In the loop, we fetch the JSS::Computer object by its id


- We store the original value of the EA in a variable, for reporting
  - JSS::Computer objects have a method `ext_attrs` that returns a hash of EA names (hash keys) to EA values (hash values)
  - For us, the original EA value will be blank, since we just created these computer records


- We then set the EA to the desired value
  -  JSS::Computer objects have a method `set_ext_attr` that takes two parameters, the EA name, and the new value

- Save our changes for this computer

- Print out a line saying what we did

- To check our work, re-fetch one of the computers, and look at the value

```ruby
comp_to_check = JSS::Computer.fetch id: group.member_ids.sample ;0
# => 0

comp_to_check.ext_attrs[ea_name]
# => "Jeaux Bleaux"
```

- The `sample` method on an array will return a random item from the array
  - Using it with `group.member_ids` will give us one of the ids from our group

- Use that id to re-fetch the computer object

- Then we look at the value of the EA

----

[Previous](JNUC2019-Lab-Session-H-Adding-to-Groups) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-J-Deleting-Things)
