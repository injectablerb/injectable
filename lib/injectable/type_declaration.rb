module Injectable
  # Turns the types given to the macros into checks.
  # It's apart from ClassMethods so its methods can't clash with the service's.
  # @private
  module TypeDeclaration
    module_function

    # The options of an argument, with its type and default if it has them.
    # The type is optional, so the options can come in its place.
    def argument_options(name, type, options)
      return type if type.is_a?(Hash) && type.keys.all?(Symbol)
      return options if type.nil?

      check = build(type, label: "argument #{name}", error_class: :ArgumentTypeError)
      default = check.default? ? { default: check.default } : {}
      check_default!(name, check, options[:default]) if options.key?(:default)

      { **default, **options, type_check: check }
    end

    def returned_value(type)
      check = build(type, label: 'returned value', error_class: :ReturnTypeError)
      return check if !check.default? || check.default.nil?

      raise ArgumentError, 'returned value cannot have a default, other than nil'
    end

    def build(type, label:, error_class:)
      unless defined?(Injectable::TypeCheck)
        raise ArgumentError, "#{label} has a type, which needs `require 'injectable/types'`"
      end

      TypeCheck.new(type, label: label, error_class: Injectable.const_get(error_class))
    end

    # `Integer | nil, default: 10` is fine: nil is only one of the types
    def check_default!(name, check, default)
      if check.default? && !check.default.nil?
        raise ArgumentError, "argument #{name} has two defaults: #{check.default.inspect} and #{default.inspect}"
      end

      check.check_default!(default)
    end
  end
end
