Feature: Where caco keeps things
  Everything is in one of three places, going by what it would take to get it back. The data
  directory is worth keeping, and is what to copy to another machine. The cache can be deleted, as
  long as what it holds can still be had from where it came. The third is for what is only true of
  this machine, and travels with neither.

  Rule: What can't be made again is in the data directory

    Scenario Outline: Where <what> goes
      When caco has <what> to keep
      Then it goes in "<name>" in the data directory

      Examples:
        | what                                     | name           |
        | my library                               | library.db     |
        | a record of what happens on each machine | sync           |
        | settings that travel with the library    | config.toml    |
        | how the library was last laid out        | gui-state.json |
        | a WAD's saves, stats and demos           | data           |
        | a WAD's file that it can't fetch again   | wads           |
        | an IWAD                                  | iwads          |
        | an id24 WAD                              | id24           |
        | a companion file                         | companions     |
        | a sourceport config profile              | profiles       |
        | a backup, of saves or of the library     | backups        |

    Scenario Outline: What I can add there myself
      When I put a ".toml" file in "<name>" in the data directory
      Then caco goes by it for <what>, as well as by what it came with

      Examples:
        | name        | what                              |
        | sourceports | building a sourceport             |
        | cacowards   | what has won a Cacoward, and when |

    Scenario: Copying the data directory to another machine
      Given I have copied the data directory to a machine that has never run caco
      When caco starts there
      Then the library has the same WADs, with their saves, stats and play history
      And the WADs in "wads" can be played, wherever the data directory is on that machine

  Rule: What can be made again is in the cache

    Scenario Outline: Where <what> goes in the cache
      When caco has <what> to keep
      Then it goes in "<name>" in the cache

      Examples:
        | what                                           | name             |
        | a WAD's file that it can fetch again           | wads             |
        | what was in a zip, unpacked for the sourceport | unpacked         |
        | a picture of a WAD                             | thumbnails       |
        | a sourceport it has built                      | sourceports      |
        | the source code it built one from              | sourceports-src  |
        | its index of idgames                           | idgames-index.db |

    Scenario: Deleting the cache
      Given every WAD in the cache is on idgames, or on one of my mirrors
      And caco isn't running, and I have deleted the whole of its cache
      When caco starts
      Then the library has the same WADs, with their saves, stats and play history
      And a WAD that was in the cache is downloaded again when I play it
      And a sourceport that caco had built is there once I build it again

  Rule: What is only true of this machine is in neither

    Scenario Outline: <file>
      When caco has <what> to keep
      Then it goes in "<file>" in the folder for this machine

      Examples:
        | file               | what                                                 |
        | machine.toml       | settings about this machine, such as its sourceports |
        | machine-id         | which machine this is                                |
        | mirror-tokens.toml | a mirror's token or password                         |

  Rule: All three are where this system keeps such things

    Scenario Outline: The usual places on <system>
      Given nothing has been set to say otherwise
      When caco starts for the first time on <system>
      Then the data directory is "<data directory>"
      And the cache is "<cache>"
      And the folder for this machine is "<this machine>"

      Examples:
        | system | data directory                     | cache                 | this machine               |
        | Linux  | ~/.local/share/caco                | ~/.cache/caco         | ~/.config/caco             |
        | macOS  | ~/Library/Application Support/caco | ~/Library/Caches/caco | ~/Library/Preferences/caco |

    Scenario: Linux with XDG directories of my own
      Given XDG_DATA_HOME is "/srv/data", and XDG_CACHE_HOME is "/srv/cache"
      When caco starts
      Then the data directory is "/srv/data/caco", and the cache is "/srv/cache/caco"

  Rule: Any of them can be put somewhere else with an environment variable

    Scenario Outline: <variable>
      When I start caco with <variable> set to a path
      Then <what> is there instead

      Examples:
        | variable            | what                                                           |
        | CACO_HOME           | the data directory                                             |
        | CACO_CACHE_HOME     | the cache                                                      |
        | CACO_DB_PATH        | the library, with what caco keeps beside it                    |
        | CACO_CONFIG         | "config.toml", with this machine's settings and name beside it |
        | CACO_DATA_DIR       | the folder of WADs' saves, stats and demos                     |
        | CACO_SYNC_DIR       | the folder of what happens on each machine                     |
        | CACO_CACHE_DIR      | the folder of WADs' files that caco can fetch again            |
        | CACO_IDGAMES_INDEX  | the index of idgames                                           |
        | CACO_MACHINE_CONFIG | "machine.toml"                                                 |
        | CACO_MACHINE_ID     | "machine-id"                                                   |
        | CACO_TOKEN_FILE     | "mirror-tokens.toml"                                           |

    Scenario: Trying caco out without touching my library
      When I start caco with CACO_HOME set to "/tmp/try", and CACO_CACHE_HOME to "/tmp/try-cache"
      Then it has a library, a cache, settings and a machine's name of its own
      And what is only true of this machine goes beside that folder, as "/tmp/try.machine.toml"

    Scenario: A path that isn't a full one
      Given I am in the folder "/home/me/doom"
      When I start caco with CACO_HOME set to "library"
      Then the data directory is "/home/me/doom/library"
      And it is the same folder for the sourceports that caco starts
