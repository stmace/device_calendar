#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html
#
Pod::Spec.new do |s|
  s.name             = 'device_calendar'
  s.version          = '0.0.1'
  s.summary          = 'A new flutter plugin project.'
  s.description      = <<-DESC
A new flutter plugin project.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.swift_version = '5.0'
  s.source_files = 'device_calendar/Sources/device_calendar/**/*.swift'
  # One copy of the source for iOS and macOS (pubspec sharedDarwinSource).
  s.ios.dependency 'Flutter'
  s.osx.dependency 'FlutterMacOS'
  # EventKitUI (the event sheet) is iOS only.
  s.ios.frameworks = 'EventKit', 'EventKitUI'
  s.osx.frameworks = 'EventKit'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }

  # Flutter's minimum, and the Package.swift platform. Was '8.0', below
  # anything current Flutter can build for.
  s.ios.deployment_target = '13.0'
  # macOS 14 is where full-access calendar permission (requestFullAccessToEvents)
  # arrives; matches Package.swift.
  s.osx.deployment_target = '14.0'
end

