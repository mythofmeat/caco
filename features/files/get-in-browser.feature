Feature: Getting a WAD through my browser
  Some sites turn caco away and let a browser through, and some links only a person can follow. Get
  opens the page and watches my Downloads folder, so that all I have to do is download the file. It
  asks before it touches anything, as the folder is mine and the file may be for something else.

  Rule: Get opens the page nearest to the file, and keeps the others to hand

    Scenario Outline: Getting <what>
      Given I have no file for <what>
      When I press "Get in Browser" for it
      Then my browser opens <page>
      And the status bar says which site that is, and which folder is being watched

      Examples: A WAD from a Doomworld thread
        | what                                                        | page                |
        | a WAD whose thread links to a share page, and then to a zip | the link to the zip |
        | a WAD whose thread links to a share page                    | the share page      |
        | a WAD whose thread links to no file                         | the thread          |

      Examples: A Cacoward entry that isn't in my library
        | what                                               | page                               |
        | an entry with an idgames page and a thread         | its page on idgames                |
        | an entry with a thread and a page on the Doom Wiki | its thread                         |
        | an entry with only a page on the Doom Wiki         | that page                          |
        | an entry with no page of its own                   | that year's Cacowards on Doomworld |

    Scenario: The page that opened is no use
      Given caco is waiting for the download of "Lonesome Road"
      When I press "Waiting for download: Lonesome Road..." in the status bar
      Then every page that caco knows for it can be opened from there
      And I can stop waiting from there

  Rule: A file is asked about if it is new, has stopped growing, and looks like a WAD

    Scenario: A download finishes
      Given caco is waiting for the download of "Lonesome Road"
      When "road.zip" finishes downloading
      Then the "Download Finished" dialog opens in the corner, over whatever else is open
      And it asks "Link road.zip to Lonesome Road?"
      And it says whether linking moves the file or copies it

    Scenario Outline: Nothing is asked about <what>
      Given caco is waiting for the download of "Lonesome Road"
      And all there is in my Downloads folder is <what>
      When a minute goes by
      Then nothing is asked

      Examples:
        | what                                                       |
        | a "scythe.zip" that was there before I pressed Get         |
        | "road.zip.crdownload", which Chrome is still writing       |
        | an empty "road.zip", which Firefox makes before it is done |
        | a "road.zip" that is still growing                         |
        | "road.pdf"                                                 |

    Scenario: A download that replaces an older one
      Given "road.zip" was in my Downloads folder before I pressed Get for "Lonesome Road"
      When my browser replaces it with a newer "road.zip"
      Then I am asked whether to link it to "Lonesome Road"

  Rule: Nothing is linked until I say so, and linking launches nothing

    Scenario: Linking what has landed
      Given I am asked whether to link "road.zip" to "Lonesome Road"
      When I press "Link"
      Then the status bar says "Linked road.zip to Lonesome Road."
      And caco is no longer waiting for it
      And nothing is launched

    Scenario Outline: "<file>" lands while I am getting two WADs
      Given I am getting "Lonesome Road", whose file was once called "lr_rc2.pk3"
      And I am getting "My House", which I asked for after it
      When "<file>" finishes downloading
      Then I am asked whether to link it to "<first>"
      And "Not This One" asks the same about "<second>"

      Examples: A name that is like one of them
        | file                  | first         | second        |
        | lonesome_road_1.2.zip | Lonesome Road | My House      |
        | lr_rc3.pk3            | Lonesome Road | My House      |
        | myhouse.zip           | My House      | Lonesome Road |

      Examples: A name that says nothing, so the one I asked for last
        | file        | first    | second        |
        | 1f3a9.zip   | My House | Lonesome Road |
        | archive.zip | My House | Lonesome Road |

    Scenario: A file that is for something else
      Given I am asked whether to link "invoices.zip" to "Lonesome Road"
      When I press "Not This One"
      Then the file is left where it is, and I am not asked about it again
      And caco goes on waiting for the download of "Lonesome Road"

  Rule: caco waits for an hour, and only for as long as the file is wanted

    Scenario: An hour goes by
      Given caco is waiting for the download of "Lonesome Road"
      When an hour has gone by with nothing linked to it
      Then the status bar says "Stopped waiting for Lonesome Road's download."
      And what lands in my Downloads folder after that is not asked about

    Scenario Outline: Waiting no longer, because <why>
      Given caco is waiting for the download of "Lonesome Road"
      When <what I do>
      Then caco is no longer waiting for it
      And what lands in my Downloads folder after that is not asked about

      Examples:
        | why               | what I do                                           |
        | I have had enough | I press "Stop Waiting"                              |
        | it has a file     | I link a file to "Lonesome Road" that I had already |

  Rule: A Cacoward entry gets a WAD of its own along with its file

    Scenario: An entry that isn't in my library
      Given "Lonesome Road" is a Cacoward entry, and isn't in my library
      And I am asked whether to link "road.zip" to it
      When I press "Link"
      Then "Lonesome Road" is in my library, with the author and the year of its award
      And "road.zip" is its file, and the entry is linked to it

    Scenario Outline: An entry whose WAD is <where> already
      Given "Lonesome Road" is a Cacoward entry that isn't linked to a WAD
      And a WAD with that very file, or one imported from its thread, is <where> already
      And I am asked whether to link "road.zip" to it
      When I press "Link"
      Then the status bar says <what>
      And "road.zip" is left in my Downloads folder

      Examples:
        | where                        | what                                              |
        | in my library, with its file | that I already have it, and under which title     |
        | in the Trash                 | to restore it from Storage, and then get it again |

  Rule: If something goes wrong, caco says so and goes on waiting

    Scenario: No browser will open
      Given this machine has nothing that caco can open a browser with
      When I press "Get in Browser" for "Lonesome Road"
      Then the status bar says that a browser couldn't be opened, and gives the page's address
      And caco is waiting for the download all the same

    Scenario: The Downloads folder is on a drive that isn't mounted
      Given my Downloads folder can't be read
      When I press "Get in Browser" for "Lonesome Road"
      Then its page opens all the same
      And the status bar warns once that the folder can't be read, and can be set in Settings
      And what lands there once it can be read is asked about

    Scenario: A file that has gone by the time I link it
      Given I am asked whether to link "road.zip" to "Lonesome Road"
      And "road.zip" has been deleted since
      When I press "Link"
      Then the status bar says that it couldn't be linked, and why
      And caco goes on waiting for the download of "Lonesome Road"
