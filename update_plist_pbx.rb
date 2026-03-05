require 'xcodeproj'

project_path = '/Users/aniruddh/.gemini/antigravity/scratch/MacBlocker/TymeBoxed/TymeBoxed.xcodeproj'
project = Xcodeproj::Project.open(project_path)

app_target = project.targets.find { |t| t.name == 'TymeBoxed' }
main_group = project.main_group.children.find { |g| g.path == 'TymeBoxed' }

# Add Info.plist file reference
info_plist_ref = main_group.new_file('Info.plist')

app_target.build_configurations.each do |config|
  config.build_settings['GENERATE_INFOPLIST_FILE'] = 'NO'
  config.build_settings['INFOPLIST_FILE'] = 'TymeBoxed/Info.plist'
end

project.save
puts "Successfully updated TymeBoxed target to use custom Info.plist"
