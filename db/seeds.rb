[
  { name: "COMSATS University Islamabad", subdomain: "comsats", active: true },
  { name: "Lahore University of Management Sciences", subdomain: "lums", active: true },
  { name: "National University of Sciences and Technology", subdomain: "nust", active: true },
  { name: "FAST University", subdomain: "fast", active: true }
].each { |data| University.find_or_create_by(subdomain: data[:subdomain]) { |u| u.name = data[:name]; u.active = data[:active] } }

puts "Universities created! Access at:"
University.where(active: true).each { |uni| puts "http://#{uni.subdomain}.lvh.me:5173" }
