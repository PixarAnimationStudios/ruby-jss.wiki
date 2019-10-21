# Hands On, Real-time Classic API Using ruby-jss
[(Home)](JNUC-2019)

## Lab Session Contents - 5 - Fetching Objects

[Previous](JNUC2019-Lab-Session-E-Quick-Report) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-G-Creating-Objects)

- Lets get a report of all policies with custom triggers...

- Unfortunately, the list-data for `Policies.all `only includes their name and id.


```ruby
pp JSS::Policy.all ;0
# [Array of Hashes]
# => 0
```

- For any other info about a policy, you have to fetch the full policy from the API and look at it

- This is slower, but gives us far more power.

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
  - we store it in the variable `pol`


- `pol` contains an object - an 'instance' of the class `JSS::Policy`


- Policy objects have a `trigger_events` method that returns a hash of event keys
  - most of the event keys have the value `true` or `false`
  - Except `:trigger_other` key, it contains either
    - a string, the custom trigger
    - `nil` (which acts like 'false')


- so the `next` command skips those that have `nil`

- and we print out two line with the policy name and the trigger string.


[Previous](JNUC2019-Lab-Session-E-Quick-Report) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-G-Creating-Objects)
