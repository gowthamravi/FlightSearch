#!/usr/bin/env ruby
require 'xcodeproj'
require 'fileutils'

# Feature-Based MVVM Structure Automation Script
# Usage: ruby create_feature.rb <feature_name> [--with-model] [--with-viewmodel]
#
# This script creates a new feature following the MVVM architecture pattern:
# Features/
#   ├── <FeatureName>/
#   │   ├── Models/        (optional, use --with-model)
#   │   ├── Views/
#   │   └── ViewModels/    (optional, use --with-viewmodel)

class FeatureGenerator
  def initialize(feature_name, options = {})
    @feature_name = feature_name
    @with_model = options[:with_model]
    @with_viewmodel = options[:with_viewmodel]
    @project_path = 'FlightSearch.xcodeproj'
    @base_path = 'FlightSearch/Features'
  end

  def create
    puts "Creating feature: #{@feature_name}"

    # Create folder structure
    create_folders

    # Create template files
    create_view_file
    create_viewmodel_file if @with_viewmodel
    create_model_file if @with_model

    # Add to Xcode project
    add_to_xcode_project

    puts "✅ Feature '#{@feature_name}' created successfully!"
    puts "\nCreated structure:"
    print_structure
  end

  private

  def create_folders
    feature_path = "#{@base_path}/#{@feature_name}"

    # Always create Views folder
    FileUtils.mkdir_p("#{feature_path}/Views")

    # Conditionally create other folders
    FileUtils.mkdir_p("#{feature_path}/Models") if @with_model
    FileUtils.mkdir_p("#{feature_path}/ViewModels") if @with_viewmodel
  end

  def create_view_file
    view_path = "#{@base_path}/#{@feature_name}/Views/#{@feature_name}View.swift"
    content = <<~SWIFT
      //
      //  #{@feature_name}View.swift
      //  FlightSearch
      //
      //  Created by Automation Script on #{Time.now.strftime('%d/%m/%Y')}.
      //

      import SwiftUI

      struct #{@feature_name}View: View {
          #{@with_viewmodel ? "@StateObject private var viewModel: #{@feature_name}ViewModel\n" : ""}
          var body: some View {
              VStack {
                  Text("#{@feature_name} View")
                      .font(.title)
              }
              .navigationTitle("#{@feature_name}")
          }
          #{@with_viewmodel ? "\n    init(viewModel: #{@feature_name}ViewModel) {\n        _viewModel = StateObject(wrappedValue: viewModel)\n    }" : ""}
      }

      #Preview {
          #{@feature_name}View(#{@with_viewmodel ? "viewModel: #{@feature_name}ViewModel()" : ""})
      }
    SWIFT

    File.write(view_path, content)
    puts "Created: #{view_path}"
  end

  def create_viewmodel_file
    viewmodel_path = "#{@base_path}/#{@feature_name}/ViewModels/#{@feature_name}ViewModel.swift"
    content = <<~SWIFT
      //
      //  #{@feature_name}ViewModel.swift
      //  FlightSearch
      //
      //  Created by Automation Script on #{Time.now.strftime('%d/%m/%Y')}.
      //

      import Foundation
      import Combine

      class #{@feature_name}ViewModel: ObservableObject {
          // MARK: - Published Properties
          @Published var isLoading: Bool = false

          // MARK: - Private Properties
          private var cancellables = Set<AnyCancellable>()

          // MARK: - Initialization
          init() {
              // Initialize view model
          }

          // MARK: - Public Methods

          // MARK: - Private Methods
      }
    SWIFT

    File.write(viewmodel_path, content)
    puts "Created: #{viewmodel_path}"
  end

  def create_model_file
    model_path = "#{@base_path}/#{@feature_name}/Models/#{@feature_name}.swift"
    content = <<~SWIFT
      //
      //  #{@feature_name}.swift
      //  FlightSearch
      //
      //  Created by Automation Script on #{Time.now.strftime('%d/%m/%Y')}.
      //

      import Foundation

      struct #{@feature_name}: Identifiable, Codable {
          let id: UUID

          init(id: UUID = UUID()) {
              self.id = id
          }
      }
    SWIFT

    File.write(model_path, content)
    puts "Created: #{model_path}"
  end

  def add_to_xcode_project
    project = Xcodeproj::Project.open(@project_path)
    target = project.targets.find { |t| t.name == 'FlightSearch' }

    # Find or create Features group
    features_group = project.main_group.find_subpath('FlightSearch/Features', true)

    # Create feature group
    feature_group = features_group.new_group(@feature_name, @feature_name)

    # Add Views group and file
    views_group = feature_group.new_group('Views', 'Views')
    view_file = views_group.new_file("#{@base_path}/#{@feature_name}/Views/#{@feature_name}View.swift")
    target.add_file_references([view_file])

    # Add ViewModels group and file if needed
    if @with_viewmodel
      viewmodels_group = feature_group.new_group('ViewModels', 'ViewModels')
      viewmodel_file = viewmodels_group.new_file("#{@base_path}/#{@feature_name}/ViewModels/#{@feature_name}ViewModel.swift")
      target.add_file_references([viewmodel_file])
    end

    # Add Models group and file if needed
    if @with_model
      models_group = feature_group.new_group('Models', 'Models')
      model_file = models_group.new_file("#{@base_path}/#{@feature_name}/Models/#{@feature_name}.swift")
      target.add_file_references([model_file])
    end

    project.save
    puts "Added to Xcode project"
  end

  def print_structure
    puts "Features/"
    puts "  └── #{@feature_name}/"
    puts "      ├── Models/ (#{@feature_name}.swift)" if @with_model
    puts "      ├── Views/ (#{@feature_name}View.swift)"
    puts "      └── ViewModels/ (#{@feature_name}ViewModel.swift)" if @with_viewmodel
  end
end

# Parse command line arguments
if ARGV.empty?
  puts "Usage: ruby create_feature.rb <feature_name> [--with-model] [--with-viewmodel]"
  puts "\nExamples:"
  puts "  ruby create_feature.rb Profile --with-viewmodel"
  puts "  ruby create_feature.rb Booking --with-model --with-viewmodel"
  exit 1
end

feature_name = ARGV[0]
options = {
  with_model: ARGV.include?('--with-model'),
  with_viewmodel: ARGV.include?('--with-viewmodel')
}

generator = FeatureGenerator.new(feature_name, options)
generator.create
