Pod::Spec.new do |s|
  s.name         = 'MobClick'
  s.version      = '0.0.1'
  s.summary      = 'No-op stub for the removed UMengAnalytics pod'
  s.homepage     = 'https://github.com/opa334/TrollStore'
  s.license      = { :type => 'MIT', :file => 'LICENSE' }
  s.author       = { 'local' => 'local@example.com' }
  s.platform     = :ios, '14.0'
  s.source       = { :path => '.' }
  s.source_files = 'MobClickStub/MobClick.{h,m}'
  s.requires_arc = true
end
