Feature: Settings
  Settings are a dialog for most people and two small text files for anybody who would rather
  edit those. What belongs to the library travels with it, and what belongs to one machine, such
  as where its sourceports are, stays there.

  Rule: Nothing changes until I save

    Scenario: Saving
      Given my default sourceport is dsda-doom
      When I set it to nyan-doom in Settings, and press "Save"
      Then the next WAD I play is played with nyan-doom, without starting caco again

    Scenario: A library somewhere else, which has to wait
      When I choose another "Library file" in Settings, and press "Save"
      Then the library on the screen stays until caco is started again

    Scenario: Thinking better of it
      Given I have changed several things in Settings
      When I press "Cancel"
      Then every one of them is as it was

    Scenario: Something that can't be understood
      When I set the launch arguments for every sourceport to '-file "my music.wad'
      And I press "Save"
      Then Settings says that its quotes don't match, and stays open
      And nothing is saved, whatever else I had changed

  Rule: Before anything is set, caco does as much as it can by itself

    Scenario: A new library's settings
      Given I have never changed a setting
      When I open Settings
      Then all of these are on:
        | setting                                                        |
        | Keep each WAD's saves, stats and config in a folder of its own |
        | Track per-map stats automatically                              |
        | Work out which IWAD a WAD needs from its file                  |
        | Work out a WAD's complevel from its file                       |
        | Look up what I import on the Doom Wiki                         |
        | Ask before playing a WAD another machine has newer saves for   |
      And once a day, caco looks for updates to sourceports and to the idgames index as it starts

  Rule: Launch arguments can be for every sourceport or for one

    Scenario: Arguments for one sourceport
      When I add "nyan-doom" under "Launch arguments for one sourceport"
      And I give it '-geometry 1920x1200', and press "Save"
      Then nyan-doom is started with them from then on, and no other sourceport is

    Scenario: A sourceport with nothing after it
      Given I have added "woof" under "Launch arguments for one sourceport", and left it empty
      When I press "Save"
      Then "woof" isn't there the next time I open Settings

  Rule: What belongs to this machine is kept apart from what belongs to the library

    Scenario Outline: Saving "<setting>"
      When I change "<setting>" in Settings, and press "Save"
      Then it is written to <file>, as "<key>"

      Examples: What belongs to this machine
        | setting                               | file         | key              |
        | Default sourceport                    | machine.toml | sourceport       |
        | ZDoom-family sourceport               | machine.toml | zdoom_sourceport |
        | Launch arguments for every sourceport | machine.toml | sourceport_args  |
        | Launch arguments for one sourceport   | machine.toml | executable_args  |
        | Default IWAD                          | machine.toml | iwad             |
        | Downloaded WADs folder                | machine.toml | cache_dir        |
        | Saves and stats folder                | machine.toml | data_dir         |
        | IWADs folder                          | machine.toml | iwad_dir         |
        | Sourceport profiles folder            | machine.toml | profile_dir      |
        | Library file                          | machine.toml | db_path          |
        | Downloads folder                      | machine.toml | downloads_dir    |
        | Sync folder                           | machine.toml | sync_dir         |

      Examples: What belongs to the library
        | setting                                                        | file        | key                          |
        | idgames mirror                                                 | config.toml | download_mirror              |
        | When linking a download                                        | config.toml | link_mode                    |
        | When a companion file is left unused                           | config.toml | companion_orphan_cleanup     |
        | Keep each WAD's saves, stats and config in a folder of its own | config.toml | manage_data_dirs             |
        | Track per-map stats automatically                              | config.toml | auto_stats                   |
        | Work out which IWAD a WAD needs from its file                  | config.toml | auto_detect_iwad             |
        | Work out a WAD's complevel from its file                       | config.toml | auto_detect_complevel        |
        | Look up what I import on the Doom Wiki                         | config.toml | auto_doomwiki_enrich         |
        | Ask before playing a WAD another machine has newer saves for   | config.toml | warn_newer_saves             |
        | Check built sourceports for updates every (days)               | config.toml | sourceport_update_check_days |
        | Update the idgames index every (days)                          | config.toml | idgames_index_check_days     |

    Scenario: A library that comes from another machine
      Given "config.toml" came with the library, and names a sourceport of the machine it came from
      And this machine has a "machine.toml" that names no sourceport
      When caco starts
      Then the other machine's sourceport is not used here

    Scenario: A machine that has never saved a setting
      Given "config.toml" says which sourceports to use
      And this machine has no "machine.toml"
      When I play "Scythe"
      Then it is played with the one that "config.toml" names
      And there is still no "machine.toml", since nothing has been saved

  Rule: The files can be edited by hand

    Scenario: Only what I have changed is in them
      Given only my default sourceport and the idgames mirror differ from what caco would do anyway
      When I look in "machine.toml" and "config.toml"
      Then there is one line in each

    Scenario: A setting the dialog doesn't have
      Given I have given "iwad_dirs" two folders in "machine.toml"
      When I change something else in Settings, and press "Save"
      Then "iwad_dirs" still has both of them

    Scenario: Editing them while caco is running
      Given I have changed "config.toml" in a text editor
      When I press Ctrl+R
      Then the status bar says "Settings reloaded from disk."
      And caco goes by what the file says now
