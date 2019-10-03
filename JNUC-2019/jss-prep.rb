require 'ruby-jss'
JSS::VERSION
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

# make sure our computer ext attr is what we want
ea_name = 'JNUC-2019-LabUser'
ea_id = JSS::ComputerExtensionAttribute.valid_id ea_name, :refresh
JSS::ComputerExtensionAttribute.delete ea_id if ea_id ; pp JSS.api.object_list_cache

sleep 5 # let the JSS catch up

# TODO  Note concerns of speed/timing to sam


ea = nil
ea = JSS::ComputerExtensionAttribute.make name: ea_name
ea.data_type = 'String'
ea.description = 'The name of the lab attendee who created this computer'
ea.input_type = 'Text Field'
ea.save

# Clean up any items made in testing
grp_name = 'my-awesome-computer-group'
grp_id = JSS::ComputerGroup.valid_id grp_name
JSS::ComputerGroup.delete grp_id if grp_id

comp_base_name = 'my-awesome-computer'
victim_ids = JSS::Computer.map_all_ids_to(:name, :refresh).select { |id, name| name.start_with? comp_base_name }.keys
JSS::Computer.delete victim_ids
