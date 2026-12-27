require 'injectable/types'

using LowType::Syntax

# rubocop:disable-next Style/RedundantArrayConstructor, Style/HashConversion -- LowType's syntax for typed collections
describe Injectable::TypeCheck do
  def service(&block)
    Class.new do
      include Injectable

      class_eval(&block)
    end
  end

  describe '.argument' do
    context 'with a single type' do
      subject(:typed) do
        service do
          argument :limit, Integer
          define_method(:call) { limit }
        end
      end

      it 'accepts a value of that type' do
        expect(typed.call(limit: 5)).to eq 5
      end

      it 'rejects any other value' do
        expect { typed.call(limit: '5') }
          .to raise_error Injectable::ArgumentTypeError, 'argument limit must be Integer, got String'
      end

      it 'rejects nil' do
        expect { typed.call(limit: nil) }.to raise_error ArgumentError, 'argument limit must be Integer, got nil'
      end

      it 'is still required' do
        expect { typed.call }.to raise_error ArgumentError, 'missing keywords: limit'
      end

      it 'is inherited' do
        expect { Class.new(typed).call(limit: '5') }.to raise_error Injectable::ArgumentTypeError
      end

      it 'skips the check when LowType is disabled' do
        allow(LowType.config).to receive(:type_checking).and_return(false)

        expect(typed.call(limit: '5')).to eq '5'
      end
    end

    context 'with a default' do
      subject(:typed) do
        service do
          argument :limit, Integer | 10
          define_method(:call) { limit }
        end
      end

      it 'uses the default when omitted' do
        expect(typed.call).to eq 10
      end

      it 'accepts another value' do
        expect(typed.call(limit: 5)).to eq 5
      end

      it 'rejects an explicit nil' do
        expect { typed.call(limit: nil) }.to raise_error ArgumentError, 'argument limit must be Integer, got nil'
      end
    end

    it 'takes false as a default' do
      typed = service do
        argument :dry, Low::Types::Boolean | false
        define_method(:call) { dry }
      end

      expect([typed.call, typed.call(dry: true)]).to eq [false, true]
    end

    context 'with several types and nil' do
      subject(:typed) do
        service do
          argument :id, Integer | String | nil
          define_method(:call) { id }
        end
      end

      it 'accepts any of them, and can be omitted' do
        expect([typed.call, typed.call(id: nil), typed.call(id: 1), typed.call(id: 'a')]).to eq [nil, nil, 1, 'a']
      end

      it 'rejects any other value' do
        expect { typed.call(id: :a) }
          .to raise_error ArgumentError, 'argument id must be Integer | String | nil, got Symbol'
      end
    end

    context 'with an array type' do
      subject(:typed) do
        service do
          argument :ids, Array[Integer]
          define_method(:call) { ids }
        end
      end

      it 'accepts an array of that type' do
        expect(typed.call(ids: [1, 2])).to eq [1, 2]
      end

      it 'says which element is wrong' do
        expect { typed.call(ids: [1, 'b']) }.to raise_error ArgumentError, 'argument ids[1] must be Integer, got String'
      end
    end

    context 'with an array type that allows nil elements' do
      subject(:typed) do
        service do
          argument :ids, Array[Integer | nil]
          define_method(:call) { ids }
        end
      end

      it 'accepts them' do
        expect(typed.call(ids: [1, nil])).to eq [1, nil]
      end
    end

    context 'with a hash type' do
      subject(:typed) do
        service do
          argument :ages, Hash[String => Integer]
          define_method(:call) { ages }
        end
      end

      it 'accepts a hash of those types' do
        expect(typed.call(ages: { 'ann' => 1 })).to eq('ann' => 1)
      end

      it 'checks every pair, without showing the key' do
        expect { typed.call(ages: { 'ann' => 1, 'bob' => '2' }) }
          .to raise_error ArgumentError, 'argument ages has an entry that must be Integer, got String'
      end
    end

    context 'with a module' do
      subject(:typed) do
        service do
          argument :list, Enumerable
          define_method(:call) { list.to_a }
        end
      end

      it 'accepts objects that include it' do
        expect(typed.call(list: 1..2)).to eq [1, 2]
      end

      it 'rejects any other value' do
        expect { typed.call(list: 1) }.to raise_error ArgumentError, 'argument list must be Enumerable, got Integer'
      end
    end

    it 'rejects a default of the wrong type when declaring it' do
      expect { service { argument :limit, Integer | 'ten' } }
        .to raise_error ArgumentError, 'default for argument limit must be Integer, got String'
    end

    it 'rejects something that is not a type' do
      expect { service { argument :limit, 5 } }.to raise_error ArgumentError, 'argument limit has an invalid type: 5'
    end

    context 'with a type that allows nil and a default: option' do
      subject(:typed) do
        service do
          argument :limit, Integer | nil, default: 10
          define_method(:call) { limit }
        end
      end

      it 'uses the default only when omitted' do
        expect([typed.call, typed.call(limit: nil), typed.call(limit: 5)]).to eq [10, nil, 5]
      end
    end

    it 'rejects a default: option of the wrong type when declaring it' do
      expect { service { argument :limit, Integer, default: 'ten' } }
        .to raise_error ArgumentError, 'default for argument limit must be Integer, got String'
    end

    it 'rejects two defaults' do
      expect { service { argument :limit, Integer | 10, default: 5 } }
        .to raise_error ArgumentError, 'argument limit has two defaults: 10 and 5'
    end

    context 'with a hash type whose values are a union' do
      subject(:typed) do
        service do
          argument :ages, Hash[String => Integer | nil]
          define_method(:call) { ages }
        end
      end

      it 'accepts any of them' do
        expect(typed.call(ages: { 'ann' => 1, 'bob' => nil })).to eq('ann' => 1, 'bob' => nil)
      end

      it 'rejects any other value' do
        expect { typed.call(ages: { 'ann' => 'x' }) }.to raise_error Injectable::ArgumentTypeError
      end
    end

    context 'with an array of a module' do
      subject(:typed) do
        service do
          argument :lists, Array[Enumerable]
          define_method(:call) { lists }
        end
      end

      it 'accepts objects that include it' do
        expect(typed.call(lists: [[1], {}])).to eq [[1], {}]
      end

      it 'says which element is wrong' do
        expect { typed.call(lists: [[1], 2]) }
          .to raise_error ArgumentError, 'argument lists[1] must be Enumerable, got Integer'
      end
    end

    it 'names the keys of a schema, since the service declares them' do
      typed = service do
        argument :user, Low::Types::Schema[name: String]
        define_method(:call) { user }
      end

      expect { typed.call(user: { name: 1 }) }
        .to raise_error ArgumentError, 'argument user.name must be String, got Integer'
    end

    it 'explains how to turn types on' do
      hide_const('Injectable::TypeCheck')

      expect { service { argument :limit, Integer } }
        .to raise_error ArgumentError, "argument limit has a type, which needs `require 'injectable/types'`"
    end
  end

  describe '.initialize_with' do
    subject(:typed) do
      service do
        initialize_with :mode, Symbol | :fast
        define_method(:call) { mode }
      end
    end

    it 'uses the default' do
      expect(typed.call).to eq :fast
    end

    it 'checks the value' do
      expect { typed.new(mode: 'slow') }.to raise_error ArgumentError, 'argument mode must be Symbol, got String'
    end
  end

  describe '.returns' do
    subject(:typed) do
      service do
        argument :result
        returns Array[Integer] | nil
        define_method(:call) { result }
      end
    end

    it 'returns values of that type' do
      expect([typed.call(result: [1]), typed.call(result: nil)]).to eq [[1], nil]
    end

    it 'rejects any other value' do
      expect { typed.call(result: 'x') }
        .to raise_error Injectable::ReturnTypeError, 'returned value must be [Integer] | nil, got String'
    end

    it 'says which element is wrong' do
      expect { typed.call(result: [1, nil]) }
        .to raise_error Injectable::ReturnTypeError, 'returned value[1] must be Integer, got nil'
    end

    it 'is inherited' do
      expect { Class.new(typed).call(result: 'x') }.to raise_error Injectable::ReturnTypeError
    end

    it 'rejects defaults' do
      expect { service { returns Integer | 5 } }
        .to raise_error ArgumentError, 'returned value cannot have a default, other than nil'
    end
  end

  it 'does not hide a Type class of the app' do
    expect(Injectable.const_defined?(:Type, false)).to be false
  end

  it 'explains what to install when LowType is missing' do
    code = "def gem(*) = raise(Gem::LoadError, 'not in the bundle'); require 'injectable/types'"
    output = IO.popen([RbConfig.ruby, '-Ilib', '-e', code], err: %i[child out], &:read)

    expect(output).to include "injectable/types needs `gem 'lowtype', '~> 1.7'` in your Gemfile (not in the bundle)"
  end

  it 'loads the rest of Injectable' do
    code = "require 'injectable/types'; Class.new { include Injectable; argument :limit, Integer | 10 }"

    expect(system(RbConfig.ruby, '-Ilib', '-e', code, err: File::NULL)).to be true
  end
end
