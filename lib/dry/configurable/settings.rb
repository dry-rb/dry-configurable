# frozen_string_literal: true

module Dry
  module Configurable
    # A collection of defined settings on a given class.
    #
    # @api private
    class Settings
      include Dry::Equalizer(:settings)

      include Enumerable

      # Builds the {Data} class for {Config#to_data} on first use, then keeps it.
      #
      # A Settings object shares its cache with its copies, which includes the copies given to
      # subclasses. This way, a class and all its subclasses use one Data class, which saves memory
      # in apps with many subclasses. We share the cache, not the Data class itself, because
      # subclasses are usually defined before any config calls `#to_data`, so there is often no Data
      # class yet to copy.
      #
      # When a setting is added, that Settings object gets a new cache (see {Settings#<<}), so its
      # Data class gets the new member, and its copies keep the Data class for their own keys.
      #
      # @api private
      class DataClassCache
        def fetch(keys)
          @data_class ||= Data.define(*keys)
        end
      end

      # @api private
      attr_reader :settings

      # @api private
      def initialize(settings = EMPTY_ARRAY)
        @settings = settings.each_with_object({}) { |s, m| m[s.name] = s }
        @data_class_cache = DataClassCache.new
      end

      # @api private
      private def initialize_copy(source)
        @settings = source.settings.dup
        # Keep the data class cache that `dup` copied from the source, so we share it. See
        # DataClassCache for why.
      end

      # @api private
      def <<(setting)
        @data_class_cache = DataClassCache.new
        settings[setting.name] = setting
        self
      end

      # Returns a {Data} class with one member per defined setting, memoized for the lifetime of
      # the schema. Invalidated when new settings are added. Copies of these settings (such as
      # those of subclasses) share the same Data class until either side adds a setting.
      #
      # @return [Class]
      #
      # @api private
      def data_class
        @data_class_cache.fetch(keys)
      end

      # Returns the setting for the given name, if found.
      #
      # @return [Setting, nil] the setting, or nil if not found
      #
      # @api public
      def [](name)
        settings[name]
      end

      # Returns true if a setting for the given name is defined.
      #
      # @return [Boolean]
      #
      # @api public
      def key?(name)
        keys.include?(name)
      end

      # Returns the list of defined setting names.
      #
      # @return [Array<Symbol>]
      #
      # @api public
      def keys
        settings.keys
      end

      # @api public
      def each(&)
        settings.each_value(&)
      end
    end
  end
end
