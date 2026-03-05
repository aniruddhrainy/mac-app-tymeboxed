require 'xcodeproj'

project_path = '/Users/aniruddh/.gemini/antigravity/scratch/MacBlocker/TymeBoxed/TymeBoxed.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# 1. Create Helper Group and add files
main_group = project.main_group
helper_group = main_group.new_group('TymeBoxedHelper', 'TymeBoxedHelper')

main_swift = helper_group.new_file('main.swift')
service_swift = helper_group.new_file('BlockerXPCService.swift')
protocol_swift = helper_group.new_file('BlockerXPCProtocol.swift')
info_plist = helper_group.new_file('Info.plist')
launchd_plist = helper_group.new_file('com.tymeboxed.helper.plist')

# Also add BlockerXPCProtocol to the main app group so the main app can compile it
# Wait, let's just use the file reference we already created
app_target = project.targets.find { |t| t.name == 'TymeBoxed' }
app_target.source_build_phase.add_file_reference(protocol_swift)

# 2. Add new Command Line Tool Target
helper_target = project.new_target(:command_line_tool, 'TymeBoxedHelper', :osx, '13.0')
helper_target.build_configurations.each do |config|
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.tymeboxed.helper'
  config.build_settings['INFOPLIST_FILE'] = 'TymeBoxedHelper/Info.plist'
  config.build_settings['CODE_SIGN_STYLE'] = 'Automatic'
  config.build_settings['DEVELOPMENT_TEAM'] = ''
  config.build_settings['SWIFT_VERSION'] = '5.0'
end

# 3. Add sources to Helper Target
helper_target.source_build_phase.add_file_reference(main_swift)
helper_target.source_build_phase.add_file_reference(service_swift)
helper_target.source_build_phase.add_file_reference(protocol_swift)

# 4. Add Helper as a dependency to Main App
app_target.add_dependency(helper_target)

# 5. Add Copy Files Phase for LaunchDaemon Plist
# Destination 0 is Wrapper, 1 is Executables. For Contents/Library/LaunchDaemons we need Wrapper (1) and subpath
# Destination values: 
# Wrapper = 1
# Executables = 6
# Resources = 7
copy_plist_phase = project.new(Xcodeproj::Project::Object::PBXCopyFilesBuildPhase)
copy_plist_phase.name = 'Copy LaunchDaemon Plist'
copy_plist_phase.dst_path = 'Contents/Library/LaunchDaemons'
copy_plist_phase.dst_subfolder_spec = '1' # Wrapper
app_target.build_phases << copy_plist_phase
copy_plist_phase.add_file_reference(launchd_plist)

# 6. Add Copy Files Phase for Helper Executable
copy_exec_phase = project.new(Xcodeproj::Project::Object::PBXCopyFilesBuildPhase)
copy_exec_phase.name = 'Copy Helper Executable'
copy_exec_phase.dst_path = ''
copy_exec_phase.dst_subfolder_spec = '6' # Executables (Contents/MacOS)
app_target.build_phases << copy_exec_phase
copy_exec_phase.add_file_reference(helper_target.product_reference)

project.save
puts "Successfully updated Xcode project with TymeBoxedHelper target."
