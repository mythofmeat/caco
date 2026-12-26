Feature: IWADs, the original games' files
  Every WAD is played over one of the original games. caco keeps copies of the ones I own and
  knows which game and which version each of them is, so a WAD only has to name its game and is
  given the best file there is for it.

  Rule: A game's file is known by its contents, or failing that by its name

    Scenario Outline: Adding "<file>", which is <contents>
      When I add "<file>" in the IWADs tool
      Then it is listed as version "<version>" of the game "<game>"

      Examples:
        | file       | contents                            | game  | version |
        | DOOM2.WAD  | Doom II v1.9                        | doom2 | v1.9    |
        | backup.wad | The Ultimate Doom                   | doom  | v1.9ud  |
        | doom2.wad  | Doom II from the KEX release        | doom2 | kex     |
        | doom2.wad  | no version of Doom II caco has seen | doom2 | unknown |

    Scenario: caco keeps its own copy
      When I add "~/games/DOOM2.WAD", which is Doom II v1.9
      Then caco has a copy of it, as "iwads/v1.9/doom2.wad" in its data directory
      And "~/games/DOOM2.WAD" is where it was

    Scenario: A file that is something else
      When I add "scythe.wad" in the IWADs tool
      Then it says "That doesn't look like an IWAD or an id24 WAD."
      And nothing is copied

    Scenario: Taking one out again
      Given I have added "~/games/DOOM2.WAD" to the IWADs tool
      When I delete it there
      Then it is no longer listed, and caco's copy of it is gone
      And "~/games/DOOM2.WAD" is where it was

  Rule: A WAD names a game, and caco chooses the version

    Scenario Outline: With <versions> of "<game>"
      Given I have added <versions> of "<game>" to the IWADs tool
      And "Scythe" is set to the IWAD "<game>"
      When I play "Scythe"
      Then it is played over the <chosen> one

      Examples: What most WADs were made for comes first, and a version nobody knows comes last
        | game     | versions          | chosen   |
        | doom     | v1.9 and v1.9ud   | v1.9ud   |
        | doom     | kex and enhanced  | enhanced |
        | doom2    | bfg and v1.9      | v1.9     |
        | doom2    | unknown and kex   | kex      |
        | plutonia | unity and v1.9alt | v1.9alt  |

    Scenario Outline: Freedoom stands in for "<game>"
      Given the only IWADs I have are the two of Freedoom, which I have added to the IWADs tool
      And "Scythe" is set to the IWAD "<game>"
      When I play "Scythe"
      Then it is played over <stand-in>

      Examples:
        | game     | stand-in          |
        | doom     | Freedoom: Phase 1 |
        | doom2    | Freedoom: Phase 2 |
        | tnt      | Freedoom: Phase 2 |
        | plutonia | Freedoom: Phase 2 |

  Rule: An IWAD can also stay where I keep it

    Scenario: A folder of IWADs
      Given the setting "iwad_dirs" lists "~/games/doom", which has a "doom2.wad" in it
      And I have added nothing to the IWADs tool
      When I play "Scythe", which is set to the IWAD "doom2"
      Then it is played over "~/games/doom/doom2.wad"

    Scenario: A WAD set to a file rather than to a game
      Given "Scythe" is set to the IWAD "/games/doom/doom2-german.wad"
      When I play "Scythe"
      Then it is played over that file

    Scenario: A game that is nowhere to be found
      Given "Scythe" is set to the IWAD "heretic", which I don't have
      When I play "Scythe"
      Then the sourceport is told to use "heretic", in case it can find it where caco couldn't

  Rule: A WAD with a COMPLVL lump is given the id24 resources I have, before everything else

    Scenario: A WAD that says which complevel it is for
      Given I have added "id24res.wad", which the IWADs tool lists on its "id24" tab
      And the file of "Sunlust" has a COMPLVL lump
      And "Sunlust" has the companion file "music.wad"
      When I play "Sunlust"
      Then "id24res.wad", "music.wad" and the WAD's own file are loaded, in that order

    Scenario: Legacy of Rust, which has resources of its own
      Given I have added "id24res.wad" and the four resource WADs Legacy of Rust comes with
      When I play "Legacy of Rust", whose file is "id1.wad" and has a COMPLVL lump
      Then all five of them are loaded, and then "id1.wad"

    Scenario: Resources I don't have
      Given I have added no id24 WADs to the IWADs tool
      And the file of "Sunlust" has a COMPLVL lump
      When I play "Sunlust"
      Then only its own file is loaded, and nothing is said about it
