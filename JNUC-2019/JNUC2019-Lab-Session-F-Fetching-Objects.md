# Hands On, Real-time Classic API Using ruby-jss
[(Home)](JNUC-2019)

## Lab Session Contents - 5 - Fetching Objects

[Previous](JNUC2019-Lab-Session-E-Quick-Report) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-G-Creating-Objects)

----

- Let's get a report of all policies with custom triggers

- Unfortunately, the summary-list data from `Policies.all` only includes their name and id:


```ruby
pp JSS::Policy.all ;0
# [Array of Hashes]
# => 0
```

#### Fetching all policies

- For any other info about a policy, we must fetch the full policy from the API and look at it

- This is slower, but gives us far more info to work with than the summary-lists

```ruby
JSS::Policy.all_ids.each do |polid|
  pol = JSS::Policy.fetch id: polid
  next unless pol.trigger_events[:trigger_other]
  puts "Name: '#{pol.name}'\n  Custom Trigger: '#{pol.trigger_events[:trigger_other]}'"
end ;0
# [lines of output]
# => 0
```

- Here we're using `each` to loop thru the ids of all policies


- Each time thru, we use the id to fetch the full Policy object
  - We store it in the variable `pol`


- `pol` contains an object, an 'instance' of the class `JSS::Policy`
  - Instances of classes have their own methods, separate from the methods of the class itself


- Policy objects have a `trigger_events` method that returns a hash of event keys
  - Most of the event keys have the value `true` or `false`
  - Except the `:trigger_other` key, it contains either
    - A string, the custom trigger
    - `nil` (which means 'nothing' and acts like 'false')


- So the `next` line skips those that have no custom trigger

- Finally we print out two line with the policy name and the trigger string.

----

[Previous](JNUC2019-Lab-Session-E-Quick-Report) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-G-Creating-Objects)
