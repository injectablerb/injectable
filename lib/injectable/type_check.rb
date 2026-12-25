module Injectable
  class ArgumentTypeError < ArgumentError
  end

  class ReturnTypeError < TypeError
  end

  # Checks values against a LowType type expression, like `String | nil`
  # @private
  class TypeCheck
    # @param expression [Low::TypeExpression, Module, Array, Hash]
    # @param label [String] what's being checked, for the error messages
    # @param error_class [Class] what to raise when a value doesn't match
    def initialize(expression, label:, error_class:)
      @label = label
      @error_class = error_class
      @expression = cast(expression)
      check_default!(default) if default? && !default.nil?
    end

    def default?
      expression.optional?
    end

    def default
      expression.default_value
    end

    # Does nothing when LowType's type checking is disabled
    def check!(value)
      return unless LowType.config.type_checking
      return if obvious_match?(expression, value)

      mismatch = mismatch_for(value)
      raise error_class, message_for(mismatch) if mismatch
    end

    def check_default!(value)
      mismatch = mismatch_for(value)
      raise ArgumentError, "default for #{message_for(mismatch)}" if mismatch
    end

    private

    attr_reader :expression, :label, :error_class

    # LowType builds an object per value it checks, which is slow for long arrays.
    # This only says yes to plain classes and arrays of them; LowType decides the rest.
    def obvious_match?(type, value)
      case type
      when Low::TypeExpression then type.types.any? { |option| obvious_match?(option, value) }
      when Array then obvious_array_match?(type, value)
      when Module then value.is_a?(type)
      end
    end

    def obvious_array_match?(types, value)
      types.one? && value.is_a?(Array) && value.all? { |element| obvious_match?(types.first, element) }
    end

    def cast(expression)
      return expression if expression.is_a?(Low::TypeExpression)
      return Low::TypeExpression.new(type: expression) if type?(expression)

      raise ArgumentError, "#{label} has an invalid type: #{expression.inspect}"
    end

    # LowType::TypeQuery.type? says no to modules, and to collections of anything
    # but plain classes, although it can check them
    def type?(type)
      case type
      when Low::TypeExpression, Module then true
      when Array then types?(type)
      when Hash then type.one? && types?(type.first)
      else Low::TypeQuery.type?(type)
      end
    end

    def types?(types)
      types.any? && types.all? { |type| type?(type) }
    end

    # LowType takes nil for any type with a default. Here defaults are only for
    # omitted arguments, so nil needs to be one of the types.
    def mismatch_for(value)
      if value.nil? && default? && !default.nil?
        return Low::TypeErrors::SchemaNode.new(path: '', type: expression, value: nil)
      end

      expression.errors(value).first
    end

    # Values are left out, since they could be sensitive. So are the keys of typed
    # hashes, which are data too.
    def message_for(mismatch)
      found = mismatch.value.nil? ? 'nil' : mismatch.value.class

      "#{label}#{location(mismatch.path)} must be #{mismatch.expected}, got #{found}"
    end

    def location(path)
      return '' if path.empty?
      return ' has an entry that' if data_keys?(expression)

      path.start_with?('[') ? path : ".#{path}"
    end

    def data_keys?(type)
      case type
      when Low::TypeExpression then type.types.any? { |option| data_keys?(option) }
      when Low::Types::Schema::Definition then type.fields.values.any? { |field| data_keys?(field) }
      when Array then type.any? { |element| data_keys?(element) }
      else type.is_a?(Hash)
      end
    end
  end
end
