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
