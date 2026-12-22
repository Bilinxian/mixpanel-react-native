require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name = "MixpanelReactNative"
  s.version = package['version']
  s.summary = package['description']
  s.description = package['description']
  s.license = package['license']
  s.author = { 'Mixpanel, Inc' => 'support@mixpanel.com' }
  s.homepage = package['homepage']
  s.platform = :ios, "15.1"
  s.source = { :git => "https://github.com/mixpanel/mixpanel-react-native.git", :tag => s.version }
  s.source_files = "ios/*.{h,m,mm}"
  s.requires_arc = true
  s.preserve_paths = 'LICENSE', 'README.md', 'package.json', 'index.ts'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }

  # 使用 ObjC SDK，桥接层不再包含 Swift 源码
  s.dependency "Mixpanel", '5.0.8'
  install_modules_dependencies(s)
end
