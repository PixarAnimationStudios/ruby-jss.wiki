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
