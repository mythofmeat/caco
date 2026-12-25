Feature: When caco syncs, and what it says about it
  Moving the files between machines is somebody else's job, and the only thing to set up in caco is
  where they are. It writes this machine's log and reads the others' by itself, and says something
  when news has come from another machine, or when it can't write to the folder.

  Rule: Syncing needs nothing from me

    Scenario Outline: caco syncs when <something happens>
      When <something happens>
      Then what I have done on this machine is written to its log
      And whatever is new in the other machines' logs is in the library

      Examples:
        | something happens                         |
        | caco starts                               |
        | half a minute has gone by since last time |
        | a WAD I was playing is closed             |
        | I open the Sync tool                      |
        | I press "Sync Now" in the Sync tool       |

    Scenario: News that arrives while I am looking at the library
      Given the library is on the screen
      When the laptop's log arrives, and says that "Scythe" was imported there
      Then "Scythe" turns up in the library within half a minute, without my pressing anything

    Scenario: Closing caco straight after changing something
      Given I have just given "Sunlust" 5 stars
      When I close caco
      Then the rating is in this machine's log

    Scenario: Closing caco when the sync folder doesn't answer
      Given the sync folder is on a network drive that has stopped answering
      When I close caco
      Then it waits for no more than two seconds
      And whatever it couldn't write is written the next time it can be

  Rule: A sync that goes well and brings nothing new isn't mentioned, unless I asked for it

    Scenario Outline: News of <what is new>
      When caco finds <what is new> in the logs
      Then the status bar says "<said>"

      Examples:
        | what is new                                                | said                              |
        | one change, made on a machine called "laptop"              | Merged 1 change from laptop.      |
        | twelve changes, made on "laptop"                           | Merged 12 changes from laptop.    |
        | two changes made on "laptop", and three on another machine | Merged 5 changes from 2 machines. |

    Scenario: Asking when there is nothing new
      Given no other machine has done anything since the last time
      When I press "Sync Now" in the Sync tool
      Then the status bar says "Nothing new from other machines."

    Scenario Outline: A sync that finds <nothing to tell me>
      When caco syncs by itself, and finds <nothing to tell me>
      Then the status bar says nothing about it

      Examples:
        | nothing to tell me                                                     |
        | that nothing is new anywhere                                           |
        | only something of this machine's to write down                         |
        | only this machine's own log, for a library that is being built again   |
        | only something that has to wait, since what it is about hasn't arrived |

  Rule: The Sync tool says how far each machine has got

    Scenario: The machines it has heard from
      Given I am on the laptop, where I have just given "Sunlust" 5 stars
      And the last thing the desktop is known to have done was three days ago
      When I open the Sync tool
      Then it says where the sync folder is, and to leave "library.db" out of what I sync
      And it lists the machines, with the most recently active first, and how much each has done:
        | Machine               | Last active             | Changes |
        | laptop (this machine) | just now (2026-12-25)   |     412 |
        | desktop               | 3 days ago (2026-12-22) |    1280 |

    Scenario: Giving a computer another name
      Given this computer was called "laptop" when caco first ran on it
      When I give the computer another name, and start caco again
      Then the Sync tool still calls it "laptop"
      And caco goes on adding to the same log

    Scenario Outline: What is still waiting, and what for
      Given <something is waiting>
      When I open the Sync tool
      Then it says "<said>"

      Examples:
        | something is waiting                                                      | said                                                                           |
        | a tag has arrived, and the WAD that it is on hasn't                       | 1 change is waiting for something it refers to, which hasn't arrived yet.      |
        | the desktop has a newer caco, and has added two lines this one can't read | 2 changes are from a newer version of caco. Update this machine to apply them. |

  Rule: If caco can't write to the sync folder, it keeps what it has to write, and goes on reading

    Scenario: It can't be written to
      Given caco can't write to the sync folder
      When I give "Sunlust" 5 stars
      Then "Sunlust" has them here all the same
      And the status bar warns that the folder can't be written to, but not at every sync
      And the Sync tool goes on saying that changes are kept until it can
      And the rating is written to this machine's log once it can be

    Scenario: It can be read, and not written to
      Given caco can read the sync folder, and can't write to it
      When the laptop's log has something new in it
      Then that is in the library here all the same

  Rule: Each machine has its sync folder where I say

    Scenario: A sync tool that only carries one folder
      Given caco is new on the laptop, and nothing but "~/Nextcloud" goes between my machines
      When I set "Sync folder" to "~/Nextcloud/caco" in Settings on the laptop
      Then what I do on the laptop from then on is logged there
      And that is where the laptop looks for the desktop's log
      And "library.db" stays where it was
      And nothing changes on the desktop, where the setting is its own
