Feature: Being told that another machine has newer saves
  Saves are files, and getting them from one machine to another is up to whatever syncs my other
  files. What caco can do is notice, before a launch, that another machine has saves which haven't
  got here. Playing on without them could cost me my place, so it asks.

  Background:
    Given "Sunlust" is in my library on my desktop and my laptop, with its file on both
    And "Ask before playing a WAD another machine has newer saves for" is on in Settings

  Rule: caco asks before I play without a newer save that another machine has

    Scenario: The save hasn't got here yet
      Given I saved "Sunlust" on the laptop, and the desktop has its log but not the save
      When I play "Sunlust" on the desktop
      Then nothing is launched
      And the "Newer Saves" dialog opens
      And it says that the laptop has a save which isn't on this machine, and from when

    Scenario Outline: Which of the laptop's saves are listed
      Given I last saved "Sunlust" on the laptop, which has <on the laptop>
      And the desktop has <on the desktop>
      When I play "Sunlust" on the desktop
      Then the "Newer Saves" dialog lists <listed>

      Examples:
        | on the laptop           | on the desktop                         | listed                              |
        | slot1.dsg and slot2.dsg | no saves                               | slot1.dsg and slot2.dsg             |
        | slot1.dsg and slot2.dsg | the same slot1.dsg, an older slot2.dsg | slot2.dsg                           |
        | a save in all 8 slots   | no saves                               | four of them, and then "and 4 more" |

  Rule: caco doesn't ask if the newest saves are the ones here, or if I am only watching

    Scenario Outline: Playing on the desktop when <what is so>
      Given <what is so>
      When I play "Sunlust" on the desktop
      Then it is launched, and nothing is asked

      Examples:
        | what is so                                                   |
        | the laptop's saves have got here                             |
        | I have saved on the desktop since I last saved on the laptop |
        | the desktop has a save, and the laptop has never had one     |
        | I have never saved on either machine                         |

    Scenario: The same slot was saved in on both
      Given I saved in slot 1 on the desktop, and later in slot 1 on the laptop
      And each has the other's log, and still has its own save
      When I play "Sunlust" on both
      Then the desktop asks about the laptop's save
      And the laptop asks nothing, since its own is the later of the two

    Scenario: Watching a demo
      Given the laptop has a save of "Sunlust" that hasn't got here
      When I watch a demo of "Sunlust" on the desktop
      Then it is played back, and nothing is asked

  Rule: Once I have played anyway, caco doesn't ask again until the other machine saves again

    Scenario: Playing anyway
      Given caco has asked about the laptop's save of "Sunlust"
      When I press "Play Anyway"
      Then "Sunlust" is launched, with the saves that are on this machine
      And caco doesn't ask about that save again

    Scenario: The laptop saves again after that
      Given I have played "Sunlust" anyway, without the laptop's save
      And I have since saved on the laptop again, and the desktop has its log
      When I play "Sunlust" on the desktop
      Then the "Newer Saves" dialog opens

    Scenario Outline: Waiting for the save, by pressing <key>
      Given caco has asked about the laptop's save of "Sunlust"
      When I press <key>
      Then nothing is launched
      And caco asks again the next time, unless the save has got here by then

      Examples:
        | key      |
        | "Cancel" |
        | Escape   |

    Scenario: It was a demo that I was about to record
      Given I chose to record a demo of "Sunlust", and where to start it
      And caco has asked about the laptop's save
      When I press "Play Anyway"
      Then the demo is recorded, from where I said

    Scenario: The file has changed as well
      Given the laptop has a save of "Sunlust" that hasn't got here
      And caco has just asked about its file, which isn't the one I last played
      When I press "Play Anyway" in the "File Changed" dialog
      Then nothing is launched yet, and the "Newer Saves" dialog opens
      And "Play Anyway" there launches it, with neither question asked again

  Rule: The question can be turned off

    Scenario Outline: "<setting>" is off
      Given "<setting>" is off in Settings
      And the laptop has a save of "Sunlust" that hasn't got here
      When I play "Sunlust" on the desktop
      Then it is launched, and nothing is asked

      Examples:
        | setting                                                        |
        | Ask before playing a WAD another machine has newer saves for   |
        | Keep each WAD's saves, stats and config in a folder of its own |
