Feature: Fetching a WAD's file
  caco fetches a WAD's file when I play the WAD and the file isn't on this machine. Any place that
  has it can be down on the day, so caco goes through all that it knows of, my own first, and hands
  a sourceport nothing but a file that has arrived whole.

  Background:
    Given "Sunlust" is in my library, from idgames
    And "Lonesome Road" is in my library, from a Doomworld thread
    And neither of their files is on this machine

  Rule: My own stores are tried first, and then the public mirrors, from the one I chose on

    Scenario: Everywhere that a WAD on idgames is looked for
      Given my mirrors are "home" and "nas", in that order, and both have the file of "Sunlust"
      And I have a copy of idgames
      When I play "Sunlust"
      Then caco tries these in turn, until one of them gives it the file:
        | "home", and then "nas"                       |
        | my copy of idgames                           |
        | the public mirror chosen as "idgames mirror" |
        | the other public mirrors, one after another  |

    Scenario: Going round the public mirrors
      Given "idgames mirror" is "mirror.braindrainlan.nu" in Settings
      And I have no mirror of my own, and no public mirror can be reached
      When I play "Sunlust"
      Then caco tries these in turn:
        | mirror.braindrainlan.nu |
        | files.xvertigox.com     |
        | youfailit.net           |
        | www.quaddicted.com      |
        | ftpmirror1.infania.net  |

  Rule: One place that fails is no reason to give up

    Scenario Outline: "home" lists the file, but <what is wrong>
      Given my mirror "home" lists the file of "Sunlust", but <what is wrong>
      When I play "Sunlust"
      Then its file is downloaded from a public mirror, and it is launched

      Examples:
        | what is wrong                          |
        | its server can't be reached            |
        | the drive it is on isn't mounted       |
        | the file has gone from it              |
        | the file there is not the one it lists |

  Rule: If no place will do, I am told what went wrong with the first
    The first is the likeliest to have had the file, and if it is mine I can do something about it.

    Scenario Outline: Nowhere can be reached, and I have <stores>
      Given I have <stores>
      And nowhere that has the file of "Sunlust" can be reached
      When I play "Sunlust"
      Then the "WAD Unavailable" dialog opens, and says what went wrong with <the first>
      And it says nothing about the others

      Examples:
        | stores                                        | the first                                    |
        | a mirror that lists it, and a copy of idgames | the mirror                                   |
        | a copy of idgames, and no other mirror        | the copy                                     |
        | no mirror of my own                           | the public mirror chosen as "idgames mirror" |

    Scenario: The only mirror that lists a file has lost it
      Given only my mirror "home" lists the file of "Lonesome Road", and it has gone from there
      When I play "Lonesome Road"
      Then the "WAD Unavailable" dialog opens, and says:
        """
        Mirror home: its index lists lonesome-road.zip, but the file is not there
        """

    Scenario: A WAD that has been taken off idgames
      Given every public mirror answers, and none has the file of "Sunlust" any more
      And I have no mirror of my own
      When I play "Sunlust"
      Then the "WAD Unavailable" dialog says "Could not find Sunlust on any idgames mirror"

  Rule: A file is not used until all of it is here, and is what it was said to be
    What comes from a mirror of mine has to match the size and the SHA-256 in its index. idgames
    gives no hashes, so what comes from there only has to be as long as the server says it is.

    Scenario Outline: What "home" sends is <not right>
      Given only my mirror "home" lists the file of "Lonesome Road"
      And what it sends is <not right>
      When I play "Lonesome Road"
      Then nothing is launched, and what was sent is deleted
      And the "WAD Unavailable" dialog says that it isn't what the index of "home" lists

      Examples:
        | not right                        |
        | shorter than its index says      |
        | longer than its index says       |
        | the right size, and another file |

    Scenario: The connection is lost halfway
      Given half of "sunlust.zip" has come from a public mirror, as "sunlust.zip.partial"
      When the connection is lost
      Then "sunlust.zip.partial" is deleted, and there is no "sunlust.zip" in the cache
      And the next public mirror is asked for the whole of it

  Rule: A download leaves alone whatever has its name already

    Scenario: Two uploads to idgames with one file name
      Given two WADs in my library are both "castle.zip" on idgames, and I have only played one
      When I play the other
      Then its file is saved as "castle-1a2b3c4d.zip", with the start of its SHA-256 in the name
      And the "castle.zip" that was there is as it was

    Scenario: The very file is in the cache already
      Given "lonesome-road.zip" is in the cache, left over from another time
      And my mirror "home" lists that very file for "Lonesome Road"
      When I play "Lonesome Road"
      Then it is launched with the one in the cache, and nothing is downloaded

  Rule: caco waits for as long as a file keeps coming, and not for long once nothing does

    Scenario Outline: The first public mirror <does what>
      Given the public mirror chosen as "idgames mirror" <does what>
      When I play "Sunlust"
      Then <what caco does>

      Examples:
        | does what                                      | what caco does                                           |
        | sends the file a little at a time, for an hour | "Sunlust" is launched once all of it is here             |
        | can't be connected to                          | the next one is tried, after 10 seconds at the most      |
        | takes the connection, and never answers        | the next one is tried, after 30 seconds                  |
        | stops sending halfway through the file         | the next one is tried, after 30 seconds with nothing new |

  Rule: caco never tries a page that is meant for a browser

    Scenario: A thread that links to a share page
      Given the thread of "Lonesome Road" links to its file on a share page
      And none of my mirrors has it
      When I play "Lonesome Road"
      Then neither the thread nor the share page is asked for anything
      And the "WAD Unavailable" dialog opens
