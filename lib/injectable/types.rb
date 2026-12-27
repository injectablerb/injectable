# Optional type checks for arguments and returned values, powered by LowType:
# https://github.com/low-rb/lowtype
#
# Injectable doesn't depend on it, so add `gem 'lowtype'` to your Gemfile first.
begin
  gem 'lowtype', '~> 1.7'
  require 'lowtype'
# Its spec runs in another process, which SimpleCov can't see
# simplecov:disable
rescue LoadError => e
  raise LoadError, "injectable/types needs `gem 'lowtype', '~> 1.7'` in your Gemfile (#{e.message})"
  # simplecov:enable
end

# Defines `|` for every class, so `String | nil` works. LowType only loads it when included in a class.
require 'syntax/union_types' if LowType.config.union_type_expressions

require 'injectable'
require 'injectable/type_check'
