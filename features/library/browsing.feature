Feature: Browsing the library
  The library is a grid of pictures or a list, in whatever order suits. One WAD at a time is
  selected, and that is the one the details are about and the keys act on, so moving the
  selection is also the way to read through a library.

  Rule: The library is in the order I choose, or in that of the collection I have open

    Scenario: Until I choose
      Given I have never changed how the library looks
      When caco starts
      Then the library is a grid, with what I played last first
      And that first WAD is selected, with its details beside the grid

    Scenario Outline: Pressing the heading "<heading>"
      Given the library is a list, in some other order
      When I press the heading "<heading>"
      Then the WADs go <first>
      And pressing it again turns them round

      Examples:
        | heading     | first                                      |
        | Title       | from A to Z                                |
        | Author      | from A to Z, by who made them              |
        | Rating      | from the highest rating to the lowest      |
        | Playtime    | from the most played to the least          |
        | Last Played | from the most recently played to the least |

    Scenario Outline: "<field>" and "<way>", for a WAD with nothing to go by
      Given "Mystery" is the only WAD in my library with no rating, no year and no sessions
      When I sort the library by "<field>", and "<way>"
      Then "Mystery" comes <place>

      Examples:
        | field       | way               | place |
        | Last Played | Most recent first | last  |
        | Last Played | Oldest first      | first |
        | Playtime    | Highest first     | last  |
        | Rating      | Highest first     | last  |
        | Rating      | Lowest first      | first |
        | Year        | Most recent first | last  |

    Scenario: No order at all
      When I sort the library by "Random"
      Then the WADs are shuffled, and there is no arrow to turn them round with
      And pressing F5 shuffles them again

  Rule: A WAD shows how far I have got with it, and when I last played it
    Only the maps it takes to finish a WAD fill its bar. Secret ones are counted beside them.

    Scenario: A WAD partway through
      Given "Scythe" is In Progress, with 12 of its 30 maps finished, and 1 of its 2 secret ones
      When I press "Grid"
      Then the bar across its picture is two fifths full
      And its details say "12 of 30 maps, 1 of 2 secret"

    Scenario Outline: A last session that began <when>
      Given my last session of "Scythe" began <when>
      When I press "List"
      Then "Scythe" has "<words>" under "Last Played"

      Examples:
        | when            | words      |
        | 50 minutes ago  | 50m ago    |
        | 3 hours ago     | 3h ago     |
        | 12 days ago     | 12d ago    |
        | 5 weeks ago     | 5w ago     |
        | 7 months ago    | 7mo ago    |
        | on 14 June 2019 | 2019-06-14 |

  Rule: What I was playing is above the library, ready to go on with

    Scenario: Going on with a WAD
      Given "Scythe" and "Sunlust" are In Progress, and "Sunlust" was played last
      When I sort the library by "Title", which puts "Scythe" first
      Then the banner above it says "CONTINUE PLAYING", and is about "Sunlust"
      And "Play" on the banner launches "Sunlust"

    Scenario Outline: The banner says "<heading>"
      Given <what is going on>
      When I filter the library by 'sunlust'
      Then the banner above the library still says "<heading>", and is about "Scythe"
      And there is no "Play" on it

      Examples:
        | heading         | what is going on                                        |
        | NOW PLAYING     | "Scythe" is running                                     |
        | RECORDING       | I am recording a demo of "Scythe"                       |
        | WATCHING A DEMO | I am watching a demo of "Scythe"                        |
        | DOWNLOADING     | I have played "Scythe", and its file is on its way here |

    Scenario Outline: No banner while <there is no use for one>
      Given nothing is running, and <there is no use for one>
      When I go to the Library view
      Then there is no banner above the library

      Examples:
        | there is no use for one                       |
        | nothing in my library is In Progress          |
        | the library is showing only what is Completed |
        | there is something in the library's filter    |

  Rule: Wherever I move the selection, it can be seen

    Scenario Outline: From the <from> WAD of a grid, with <key>
      Given the library is a grid of 23 WADs, five to a row, and the <from> is selected
      When I press <key>
      Then the <to> is selected, and is on the screen

      Examples: The fifth row has only three WADs in it
        | from | key    | to   |
        | 7th  | L or → | 8th  |
        | 7th  | H or ← | 6th  |
        | 7th  | J or ↓ | 12th |
        | 7th  | K or ↑ | 2nd  |
        | 5th  | L or → | 6th  |
        | 20th | J or ↓ | 23rd |
        | 23rd | J or ↓ | 23rd |
        | 3rd  | K or ↑ | 3rd  |

    Scenario: Going back to the top
      Given I am a long way down the library
      When I press Home
      Then the first WAD is selected
      And the banner and the status buttons above it can be seen again

  Rule: The selection stays with a WAD for as long as the library is showing it

    Scenario Outline: What is selected when <what happens>
      Given only the "Unplayed" button is on
      And the library shows Going Down, Scythe, Scythe 2 and Sunlust, in that order
      And "Scythe" is selected
      When <what happens>
      Then "<what is selected>" is selected

      Examples:
        | what happens                      | what is selected |
        | I sort the library another way    | Scythe           |
        | I filter the library by 'scythe'  | Scythe           |
        | I filter the library by 'sunlust' | Sunlust          |
        | I set "Scythe" to Abandoned       | Scythe 2         |
        | I delete "Scythe"                 | Scythe 2         |

    Scenario: Nothing selected
      Given nothing is selected, since I have pressed Escape
      When I press F5
      Then there is still nothing selected
      And pressing J or ↓ selects the first WAD

  Rule: A WAD's picture is its own title screen, or else one from the Doom Wiki

    Scenario Outline: The picture of a WAD with <what there is>
      Given "Sunlust" had <what there is> when caco started
      When I look at "Sunlust" in the grid
      Then its picture is <picture>

      Examples:
        | what there is                                      | picture                                  |
        | a file here, with a title screen in it             | that title screen                        |
        | a file here, as a zip with the WAD in it           | the title screen in the WAD              |
        | a file here with no title screen, and a wiki page  | the title screen on that page            |
        | no file here, and a wiki page                      | the title screen on that page            |
        | no file here, and a wiki page with no title screen | another from that page, never its trophy |
        | no file here, and no wiki page of its name         | a plain hatched tile                     |

  Rule: An empty library says what to do first

    Scenario Outline: An empty library when <how things are>
      Given there is nothing in my library
      And <how things are>
      When I go to the Library view
      Then it says "Your library is empty" and "<what it says>", with "<button>" beside that
      And it offers "Import a WAD" and "See the Cacowards"

      Examples:
        | how things are                | what it says                     | button      |
        | caco has found nyan-doom      | nyan-doom will run what you play | Settings    |
        | caco has found no sourceport  | No sourceport found              | Sourceports |
        | I have given caco no IWADs    | No game files yet                | IWADs       |
        | I have given caco three IWADs | 3 game files ready               | IWADs       |
