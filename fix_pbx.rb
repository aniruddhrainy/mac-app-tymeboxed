require 'xcodeproj'

project_path = '/Users/aniruddh/.gemini/antigravity/scratch/MacBlocker/TymeBoxed/TymeBoxed.xcodeproj'
project = Xcodeproj::Project.open(project_path)

helper_target = project.targets.find { |t| t.name == 'TymeBoxedHelper' }
helper_target.build_configurations.each do |config|
  config.build_settings['PRODUCT_NAME'] = 'TymeBoxedHelper'
  config.build_settings['PRODUCT_MODULE_NAME'] = 'TymeBoxedHelper'
end

project.save
puts "Fixed PRODUCT_NAME for TymeBoxedHelper"
