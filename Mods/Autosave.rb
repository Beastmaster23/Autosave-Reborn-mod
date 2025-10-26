#===============================================================================
# ** Autosave Mod
#-------------------------------------------------------------------------------
# Adds automatic saving every 5 minutes when enabled in settings
#===============================================================================

class AutosaveManager
  @@last_autosave_time = 0
  @@autosave_interval = 300 # 5 minutes in seconds
  
  def self.update
    return unless $Settings && $Settings.autosave == 0 # 0 = on
    return unless $game_system && $game_map && $game_player
    return if $game_temp && $game_temp.message_window_showing
    return if $game_temp && $game_temp.menu_calling
    return if $game_temp && $game_temp.to_title
    return if $game_switches && $game_switches[:Mid_quicksave]
    
    current_time = Time.now.to_i
    if current_time - @@last_autosave_time >= @@autosave_interval
      perform_autosave
      @@last_autosave_time = current_time
    end
  end
  
  def self.perform_autosave
    return unless $Trainer && $game_system
    
    begin
      # Use pbSave to save the game (this handles all the backup logic and proper saving)
      if pbSave
        # Show brief notification using the same format as the game
        Kernel.pbMessage(_INTL("\\se[]Game automatically saved.\\se[save]\\wtnp[30]"))
      end
      
    rescue => e
      # Silently fail autosave to avoid disrupting gameplay
      # Could log to error file if needed
    end
  end
  
  def self.reset_timer
    @@last_autosave_time = Time.now.to_i
  end
end

# Hook into the main game update loop
class Scene_Map
  alias_method :update_original, :update
  
  def update
    update_original
    AutosaveManager.update
  end
end

# Reset autosave timer when game starts or loads
class Game_System
  alias_method :initialize_original, :initialize
  
  def initialize
    initialize_original
    AutosaveManager.reset_timer
  end
end

# Reset autosave timer when loading a save
if defined?(pbLoadGame)
  alias_method :pbLoadGame_original, :pbLoadGame
  
  def pbLoadGame(savefile)
    result = pbLoadGame_original(savefile)
    AutosaveManager.reset_timer
    return result
  end
end
