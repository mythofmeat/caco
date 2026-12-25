Feature: What caco knows about a WAD
  Beside the library is everything about the WAD that is selected: what to do next with it, how
  far I have got, what it has won, what it runs with, and where its file is. What changes from
  one evening to the next, its status and its rating, is changed right there.

  Rule: The details are about whatever is selected

    Scenario: Reading through the library
      Given "Scythe" is selected, and its details are beside the library
      When I select "Sunlust"
      Then the details are about "Sunlust", with its own picture, tags, notes and description

    Scenario: A window with no room for both
      Given caco's window is 800 by 400, which is as small as it goes
      And "Scythe" is selected
      When I press I
      Then the details of "Scythe" open in a dialog in front of the library
      And pressing Escape closes it, with "Scythe" still selected

  Rule: The biggest button is the next step towards playing the WAD

    Scenario Outline: The biggest button when <how things are>
      Given <how things are>
      When I select "My House"
      Then the biggest button in its details is <the button>

      Examples:
        | how things are                                 | the button                                 |
        | the file of "My House" is on this machine      | "Play"                                     |
        | one of my mirrors has the file, and I don't    | "Download & Play"                          |
        | the file isn't here, and caco can't fetch it   | "Get in Browser"                           |
        | caco is waiting for my browser to get the file | "Waiting for Download…", and can't be used |
        | "My House" is running                          | "Playing…", and can't be used              |
        | "Scythe" is running                            | "Play", and can't be used                  |

  Rule: What hasn't happened, or hasn't been set, isn't mentioned

    Scenario: A WAD I have played
      Given I have played "Scythe" for 3 hours in 2 sessions, the last of them 3 days ago
      And I have finished it twice, and recorded 4 demos of it
      When I select "Scythe"
      Then its details say:
        | Played      | 3h 0m, 2 sessions |
        | Last played | 3d ago            |
        | Finished    | Twice             |
        | Demos       |                 4 |
      And its card in the grid says "Completed ×2", for as long as that is its status

    Scenario: A WAD nothing has happened to yet
      Given "Scythe" has just been imported, and all that was found out is who made it and when
      When I select "Scythe"
      Then its details have its author, its year, its status, a rating to give it, and its file
      And they say nothing about playing it, its tags, its awards or what it runs with

    Scenario: What a WAD runs with
      Given "Scythe" is set to the IWAD "doom2", the complevel 9 and the profile "speedruns"
      And no sourceport is set for it
      When I select "Scythe"
      Then all that its details say about running it is:
        | IWAD      | doom2     |
        | Complevel | Boom      |
        | Profile   | speedruns |

  Rule: Where a WAD's file is, is said in plain words

    Scenario Outline: The file of a WAD that <where it is>
      Given "My House" <where it is>
      When I select "My House"
      Then its details say "<words>"

      Examples:
        | where it is                                     | words                                                |
        | is on this machine, and is 5.3 MB               | On this machine, 5.3 MB.                             |
        | isn't here, but is on one of my mirrors         | Not here yet. Downloads when you play it.            |
        | can't be fetched, and has gone from ~/Downloads | Not on this machine. Last seen in ~/Downloads.       |
        | can't be fetched, and has never been here       | Not on this machine, and not on a mirror or idgames. |

  Rule: Status and rating are changed where they are shown

    Scenario: Changing the status
      Given "Sunlust" is In Progress, and has never been finished
      When I pick "Completed" for it in its details
      Then "Sunlust" is Completed in the library, among the Cacowards and in Stats
      And its details say that it has been finished "Once"

    Scenario Outline: Pressing the <star> star of a WAD with <before>
      Given "Scythe" has <before>
      When I press the <star> star in its details
      Then "Scythe" has <after>

      Examples:
        | before    | star   | after     |
        | no rating | fourth | 4 stars   |
        | 4 stars   | second | 2 stars   |
        | 4 stars   | fourth | no rating |

  Rule: A tag, an award or a page in the details can be followed

    Scenario Outline: Pressing <what> in the details
      Given "Sunlust" is in my library, from idgames, with the tag "megawad"
      And it won a Cacoward in 2015
      When I press <what> in its details
      Then <what I get to>

      Examples:
        | what                   | what I get to                             |
        | "megawad"              | the library is filtered by 'tag:megawad'  |
        | "2015 Winner"          | the Cacowards view opens, on 2015         |
        | "Open doomworld.com ↗" | the page it came from opens in my browser |
