require 'ruby-jss'

JSS.api.connect server: 'tryitout.jamfcloud.com', user: 'jnuc2019', pw: 'setup'

# Make sure that at least one user of a managed & supervised ipad has a laptop also
# if not, make two
mgd_laptop_users = JSS::Computer.all_laptops.select { |macinfo| macinfo[:managed] }.map { |macinfo| macinfo[:username] }
mgd_supd_ipads = JSS::MobileDevice.all_ipads.select { |ipad| ipad[:managed] && ipad[:supervised] }
reportable_count = mgd_supd_ipads.select { |ipad| mgd_laptop_users.include? ipad[:username] }.size

if reportable_count.zero?
  # if none, assign the first two mgd/supd ipads to the first two laptop users
  2.times do |idx|
    ipad = JSS::MobileDevice.fetch id mgd_supd_ipads[idx][:id]
    user = mgd_laptop_users[idx]
    ipad.username = user
    ipad.save
  end
end

# Make sure at least two policies have custom triggers
pols_with_cust_triggers = []
JSS::Policy.all_ids.each do |polid|
  pol = JSS::Policy.fetch id: polid
  next unless pol.trigger_events[:trigger_other]
  pols_with_cust_triggers << polid
end

if pols_with_cust_triggers.size < 2
  done = 0
  while done < 2
    polid = JSS::Policy.all_ids.sample
    pol = JSS::Policy.fetch id: polid
    next if pol.trigger_events[:trigger_other]
    pol.set_trigger_event(:custom, 'JNUC-2019')
    pol.save
    done += 1
  end
end

# Clean up any items made in testing

grp_name = 'my-awesome-computer-group'
JSS::ComputerGroup.delete JSS::ComputerGroup.map_all_ids_to(:name).invert[grp_name]

comp_base_name = 'my-awesome-computer'
victim_ids = JSS::Computer.map_all_ids_to(:name, :refresh).select { |id, name| name.start_with? comp_base_name }.keys
JSS::Computer.delete victim_ids
