
# Hands On, Real-time Jamf APIs Using ruby-jss

##  The Demo

In the following demo I'll be doing just that! 

I'll use `irb` and ruby-jss in a Terminal session to connect to a live Jamf Pro server and do things in realtime.

The things we do in irb apply directly to writing programs for automating repeated tasks. Just like bash code can be run live in a shell, or executed from a file, so can ruby be run live in irb, or exectuted from a file; the code is the same in both situations.

Here's what we'll cover:

- [Overview](A-Overview)
- [Launching irb & connecting to the API ](C-Connecting)
- Realtime Tasks
  - [Simple Lists of Computer Groups](D-Listing-Objects)
  - [A Quick Report](E-Quick-Report)
  - [Fetching Objects](F-Fetching-Objects)
  - [Creating Objects](G-Creating-Objects)
  - [Adding Computers to a Group](H-Adding-to-Groups)
  - [Changing an Extention Attribute Value](I-Changing-EAs)
  - [Deleting Things](J-Deleting-Things)
- [Saving & Running a Scripted Task](K-Scripts)
- [Documentation and Resources](L-Docs)
- [Advanced ruby-jss](M-Advanced)

More advanced stuff I won't cover in the demo, but may be mentioned:

* Client-side coding
* Scoping & Scope objects
* Criteria & Criterion objects
* Multiple simultaneous API connections
* Security considerations
* Server Clustering

[Previous](A-Overview) &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; [Next](C-Connecting)