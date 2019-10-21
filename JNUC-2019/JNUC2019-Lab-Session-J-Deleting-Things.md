# Hands On, Real-time Classic API Using ruby-jss
[(Home)](JNUC-2019)

## Lab Session Contents - 9 - Deleting Things

[Previous](JNUC2019-Lab-Session-I-Changing-EAs) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-K-Scripts)

----

- Let's now delete the 5 computers we created for the lab

- There are two ways to delete API objects in ruby-jss

1. If you already have a fetched instance of the object, you can just call its `delete` method
   - Lets delete the computer we just fetched a moment ago:

```ruby
comp_to_check.delete
# => nil
```

2. If you haven't fetched the thing yet, you can use the `delete` method on the class itself
   - It takes an array of ids, which we happen to have already in `group.member_ids`

- This is faster if you haven't fetched, because fetching an object can be slow

```ruby
JSS::Computer.delete group.member_ids
# => [568]
```

- This method returns another array of the ids that it did not delete, because they didn't exist

- In this case, thats the id of the individual one we just deleted above

----

[Previous](JNUC2019-Lab-Session-I-Changing-EAs) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [TOC](JNUC2019-Lab-Session-A-TOC) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](JNUC2019-Lab-Session-K-Scripts)
