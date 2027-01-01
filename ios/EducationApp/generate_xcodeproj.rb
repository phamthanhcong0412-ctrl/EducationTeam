#!/usr/bin/env ruby
# Generate EducationApp.xcodeproj from the directory tree (mirrors SwiftBaseApp).
# Usage: ruby generate_xcodeproj.rb

require 'xcodeproj'
require 'fileutils'

proj_name = 'EducationApp'
test_target_name = 'EducationAppTests'
proj_path = "#{proj_name}.xcodeproj"
root = File.expand_path(__dir__)
Dir.chdir(root)

FileUtils.rm_rf(proj_path) if Dir.exist?(proj_path)

project = Xcodeproj::Project.new(proj_path)
target = project.new_target(:application, proj_name, :ios, '15.0')
group = project.main_group.new_group(proj_name, proj_name)

# Add Swift source files preserving nested folder groups
Dir.glob("#{proj_name}/**/*.swift").sort.each do |path|
  rel = path.sub("#{proj_name}/", '')
  comps = rel.split('/')
  file_name = comps.pop
  cur = group
  comps.each do |folder|
    existing = cur.groups.find { |g| g.display_name == folder }
    cur = existing || cur.new_group(folder, folder)
  end
  ref = cur.new_file(file_name)
  target.add_file_references([ref])
end

# Resources: LaunchScreen.storyboard
app_group = group.groups.find { |g| g.display_name == 'Application' } || group.new_group('Application', 'Application')
sb_ref = app_group.new_file('LaunchScreen.storyboard')
target.resources_build_phase.add_file_reference(sb_ref)

# Localization: en/vi Localizable.strings
res_group = group.groups.find { |g| g.display_name == 'Resource' } || group.new_group('Resource', 'Resource')
localizable = project.new(Xcodeproj::Project::Object::PBXVariantGroup)
localizable.name = 'Localizable.strings'
localizable.source_tree = '<group>'
res_group.children << localizable
%w[en vi].each do |lang|
  ref = project.new(Xcodeproj::Project::Object::PBXFileReference)
  ref.name = lang
  ref.path = "#{lang}.lproj/Localizable.strings"
  ref.source_tree = '<group>'
  ref.last_known_file_type = 'text.plist.strings'
  localizable.children << ref
end
target.resources_build_phase.add_file_reference(localizable)
project.root_object.known_regions = (project.root_object.known_regions + %w[en vi]).uniq

# XIB files (every screen and custom cell is built with Interface Builder XIB)
Dir.glob("#{proj_name}/**/*.xib").sort.each do |path|
  rel = path.sub("#{proj_name}/", '')
  comps = rel.split('/')
  file_name = comps.pop
  cur = group
  comps.each do |folder|
    existing = cur.groups.find { |g| g.display_name == folder }
    cur = existing || cur.new_group(folder, folder)
  end
  xib_ref = cur.new_file(file_name)
  target.resources_build_phase.add_file_reference(xib_ref)
end

# App target build settings
target.build_configurations.each do |config|
  bs = config.build_settings
  bs['INFOPLIST_FILE'] = "#{proj_name}/Info.plist"
  bs['GENERATE_INFOPLIST_FILE'] = 'NO'
  bs['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.education.app'
  bs['PRODUCT_NAME'] = proj_name
  bs['SWIFT_VERSION'] = '5.0'
  bs['TARGETED_DEVICE_FAMILY'] = '1,2'
  bs['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
  bs['CODE_SIGNING_ALLOWED'] = 'NO'
  bs['CODE_SIGN_IDENTITY'] = ''
  bs['CODE_SIGNING_REQUIRED'] = 'NO'
end

# Unit Test target
if Dir.exist?(test_target_name)
  test_target = project.new_target(:unit_test_bundle, test_target_name, :ios, '15.0')
  test_target.add_dependency(target)
  test_group = project.main_group.new_group(test_target_name, test_target_name)
  Dir.glob("#{test_target_name}/**/*.swift").sort.each do |path|
    file_name = File.basename(path)
    ref = test_group.new_file(file_name)
    test_target.add_file_references([ref])
  end
  test_target.build_configurations.each do |config|
    bs = config.build_settings
    bs['BUNDLE_LOADER'] = '$(TEST_HOST)'
    bs['TEST_HOST'] = "$(BUILT_PRODUCTS_DIR)/#{proj_name}.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/#{proj_name}"
    bs['GENERATE_INFOPLIST_FILE'] = 'YES'
    bs['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.education.app.tests'
    bs['SWIFT_VERSION'] = '5.0'
    bs['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
  end
end

project.save

scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(target)
scheme.set_launch_target(target)
scheme.save_as(proj_path, proj_name, true)

puts "Generated #{proj_path} — #{Dir.glob("#{proj_name}/**/*.swift").size} swift files, #{Dir.glob("#{proj_name}/**/*.xib").size} xib files"
