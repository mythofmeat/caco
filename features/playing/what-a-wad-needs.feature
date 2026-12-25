Feature: Working out what a WAD needs
  A WAD is made for one game and one complevel, and over the wrong ones it has missing textures,
  broken maps and demos that don't play back. Most WADs give away what they need, so the first
  launch reads the file and fills in what nobody has said.

  Background:
    Given nyan-doom is my default sourceport
    And "doom2" is my default IWAD

  Rule: What I set for a WAD is never replaced by what caco works out

    Scenario: A WAD with an IWAD and a complevel set
      Given "Scythe" is set to the IWAD "plutonia" and the complevel 9
      And its file looks like one for Doom II, with the complevel 4
      When I play "Scythe"
      Then it is played over "plutonia" with the complevel 9
      And neither setting has changed

    Scenario Outline: The complevel '<typed>'
      When I set the complevel of "Scythe" to '<typed>'
      Then "Scythe" has the complevel <complevel>

      Examples:
        | typed          | complevel |
        |              9 |         9 |
        | boom           |         9 |
        | vanilla        |         2 |
        | limit-removing |         2 |
        | mbf            |        11 |
        | MBF21          |        21 |

    Scenario: A complevel there is no such thing as
      When I set the complevel of "Scythe" to '22' and press "Save Changes"
      Then the dialog says "Invalid complevel", and stays open
      And nothing about "Scythe" is saved

    Scenario Outline: Launch arguments typed as <typed>
      When I set the launch arguments of "Scythe" to <typed>
      Then playing "Scythe" passes on <arguments>

      Examples:
        | typed                       | arguments                                           |
        | '-fast -nomusic'            | "-fast" and "-nomusic"                              |
        | '["-fast", "-nomusic"]'     | "-fast" and "-nomusic"                              |
        | '["-file", "my music.wad"]' | "-file" and "my music.wad", which has a space in it |

    Scenario: Launch arguments that are half a list
      When I set the launch arguments of "Scythe" to '["-fast"' and press "Save Changes"
      Then the dialog says that they are invalid, and stays open
      And nothing about "Scythe" is saved

  Rule: The IWAD is worked out from a WAD's maps and the walls in them

    Scenario Outline: Maps like <maps>, with <walls>
      Given "Sunlust" has no IWAD set
      And its maps are named like <maps>, and their walls have <walls>
      When I play "Sunlust"
      Then it is played over "<IWAD>"

      Examples:
        | maps  | walls                                        | IWAD     |
        | E1M1  | nothing that belongs to one game             | doom     |
        | MAP01 | nothing that belongs to one game             | doom2    |
        | MAP01 | a texture made of graphics only TNT has      | tnt      |
        | MAP01 | a texture made of graphics only Plutonia has | plutonia |

    Scenario Outline: Another game's graphics that prove nothing, because <why>
      Given "Sunlust" has no IWAD set, and maps named like MAP01
      And it lists a texture made of graphics only TNT has, but <why>
      When I play "Sunlust"
      Then it is played over "doom2"

      Examples:
        | why                                                |
        | no wall in any of its maps has that texture        |
        | it brings those graphics itself                    |
        | it uses another made of graphics only Plutonia has |

    Scenario Outline: A WAD that could be for anything, because <why>
      Given "Sunlust" has no IWAD set, and <why>
      When I play "Sunlust"
      Then it is played over "doom2", my default IWAD
      And it still has no IWAD set

      Examples:
        | why                                             |
        | it has no maps                                  |
        | it has maps named like E1M1 and like MAP01 both |
        | its maps have names of their own, such as BTW01 |
        | it is a PK3, which caco doesn't look into       |

    Scenario: No IWAD to be had from anywhere
      Given "Sunlust" has no IWAD set, and has no maps
      And there is no default IWAD in Settings
      When I play "Sunlust"
      Then nyan-doom is started without being told an IWAD, and finds one for itself if it can

  Rule: The complevel is what a WAD says it is, or else the least that what it uses needs

    Scenario Outline: A WAD with <what it has>
      Given "Sunlust" has no complevel set
      And its file has <what it has>
      When I play "Sunlust"
      Then it is played with the complevel <complevel>

      Examples: The first of these it has decides
        | what it has                                        | complevel |
        | a COMPLVL lump that says "boom"                    |         9 |
        | a COMPLVL lump that is the single byte 21          |        21 |
        | a UMAPINFO lump                                    |        21 |
        | a DEHACKED patch for Doom version 2021             |        21 |
        | a DEHACKED patch that gives a monster "MBF21 Bits" |        21 |
        | maps named like E1M1 and no others                 |         2 |
        | maps named like MAP01                              |         4 |

    Scenario Outline: A WAD that gives no complevel away, because <why>
      Given "Sunlust" has no complevel set, and <why>
      When I play "Sunlust"
      Then nyan-doom isn't told a complevel
      And it still has none set

      Examples:
        | why                                             |
        | it has no maps, and says nothing about one      |
        | its maps have names of their own, such as BTW01 |
        | it is a PK3, which caco doesn't look into       |

  Rule: What caco works out is filled in once, and is mine to change

    Scenario: The first launch of a WAD
      Given "Sunlust" has neither an IWAD nor a complevel set
      And its file calls for "doom2" and the complevel 4
      When I play "Sunlust"
      Then "Sunlust" is set to the IWAD "doom2" and the complevel 4 from then on
      And if I set either to something else in Edit, the next launch leaves it at that

    Scenario: Having it worked out again
      Given caco has set "Sunlust" to the complevel 4
      When I empty its complevel in Edit, and play it
      Then it is worked out from the file again, and filled in

    Scenario Outline: With "<setting>" off
      Given "<setting>" is off in Settings
      And "Sunlust" has neither an IWAD nor a complevel set
      When I play "Sunlust"
      Then <what happens>

      Examples:
        | setting                                       | what happens                               |
        | Work out which IWAD a WAD needs from its file | it is played over "doom2", my default IWAD |
        | Work out a WAD's complevel from its file      | nyan-doom isn't told a complevel           |
