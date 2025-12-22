#!/usr/bin/env ruby
require 'xcodeproj'

project_path = 'FlightSearch.xcodeproj'
project = Xcodeproj::Project.open(project_path)

target = project.targets.find { |t| t.name == 'FlightSearch' }

# Find and remove PassengerView.swift from build phase
target.source_build_phase.files.each do |build_file|
  if build_file.file_ref&.path == 'PassengerView.swift'
    puts "Removing PassengerView.swift from build phase"
    target.source_build_phase.files.delete(build_file)
  end
end

project.save

puts "✅ PassengerView.swift removed from build phase"
