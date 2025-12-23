#!/usr/bin/env ruby
require 'xcodeproj'

# Add File to Xcode Project Script
# Usage: ruby add_file_to_project.rb <file_path> [group_path]
#
# This script adds an existing Swift file to the Xcode project
# and optionally places it in a specific group

class FileAdder
  def initialize(file_path, group_path = nil)
    @file_path = file_path
    @group_path = group_path
    @project_path = 'FlightSearch.xcodeproj'
  end

  def add
    unless File.exist?(@file_path)
      puts "❌ Error: File not found: #{@file_path}"
      exit 1
    end

    project = Xcodeproj::Project.open(@project_path)
    target = project.targets.find { |t| t.name == 'FlightSearch' }

    # Determine the group
    if @group_path
      group = project.main_group.find_subpath(@group_path, true)
    else
      # Use the file's directory as the group path
      dir_path = File.dirname(@file_path)
      group = project.main_group.find_subpath(dir_path, true)
    end

    # Add file reference
    file_ref = group.new_file(@file_path)

    # Add to build phase if it's a Swift file
    if @file_path.end_with?('.swift')
      target.add_file_references([file_ref])
      puts "✅ Added #{@file_path} to build phase"
    else
      puts "✅ Added #{@file_path} as resource"
    end

    project.save
    puts "Project saved successfully"
  end
end

# Parse command line arguments
if ARGV.empty?
  puts "Usage: ruby add_file_to_project.rb <file_path> [group_path]"
  puts "\nExamples:"
  puts "  ruby add_file_to_project.rb FlightSearch/Features/Profile/Views/ProfileView.swift"
  puts "  ruby add_file_to_project.rb FlightSearch/Core/Utils/Helper.swift FlightSearch/Core/Utils"
  exit 1
end

file_path = ARGV[0]
group_path = ARGV[1]

adder = FileAdder.new(file_path, group_path)
adder.add
