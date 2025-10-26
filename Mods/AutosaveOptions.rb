#===============================================================================
# ** Autosave Options Mod
#-------------------------------------------------------------------------------
# Adds autosave option to the settings menu
#===============================================================================

# Add autosave attribute to PokemonOptions if it doesn't exist
class PokemonOptions
  attr_accessor :autosave unless method_defined?(:autosave)
  
  def fixMissingValues
    @autosave = 0 if @autosave.nil? # 0 is on, 1 is off
  end
end

# Add autosave option to the options menu
class PokemonOptionScene
  alias_method :initOptions_original, :initOptions
  
  def initOptions
    optionList = initOptions_original
    
    # Insert autosave option after autorunning
    autosave_index = optionList.find_index { |opt| opt.name == _INTL("Autorunning") }
    if autosave_index
      optionList.insert(autosave_index + 1, EnumOption.new(
        _INTL("Autosave"), [_INTL("On"), _INTL("Off")],
        proc { $Settings.autosave },
        proc { |value| $Settings.autosave = value },
        "Automatically saves the game every 5 minutes."
      ))
    end
    
    return optionList
  end
end
