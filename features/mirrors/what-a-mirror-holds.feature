Feature: What a mirror holds
  Every mirror has an index of the files on it. Going by that, caco knows which of my WADs it can
  get back from there, whichever machine a file came from and whatever it was called on the way.

  Rule: A WAD whose file caco has seen goes by that file, and by nothing else
    It makes no difference where the file was, or how long ago. A newer release is another file,
    and nobody asked for the one to be swapped for the other.

    Scenario Outline: A mirror that has <what>
      Given caco has recorded what the file of "Lonesome Road" is
      And the file of "Lonesome Road" is not on this machine
      And my mirror "home" has <what>
      When I play "Lonesome Road"
      Then <what happens>

      Examples:
        | what                                            | what happens                       |
        | the very same zip, under another name           | that zip is fetched from "home"    |
        | another zip, with the same WAD in it            | that zip is fetched from "home"    |
        | the WAD that was in the zip, by itself          | that WAD is fetched from "home"    |
        | a newer release, from the same Doomworld thread | the "WAD Unavailable" dialog opens |

  Rule: A WAD whose file caco has never seen goes by what its source calls it
    From the strongest to the weakest: its idgames ID, a Cacoward it won, its Doomworld thread, and
    its page on the Doom Wiki.

    Scenario Outline: Telling "<WAD>" by <what>
      Given "<WAD>" is in my library, <from where>, and caco has never seen its file
      And the index of "home" has <this> beside one of its files
      When I play "<WAD>"
      Then that file is fetched from "home"

      Examples:
        | WAD           | what                         | from where                                                         | this                                       |
        | Sunlust       | its idgames ID               | from idgames, with the ID 18168                                    | "idgames": 18168                           |
        | Lonesome Road | its thread                   | from "https://www.doomworld.com/forum/topic/151858-lonesome-road/" | "doomworld": 151858                        |
        | Lonesome Road | an old address of its thread | from "https://www.doomworld.com/vb/thread/151858"                  | "doomworld": 151858                        |
        | Lonesome Road | its page on the Doom Wiki    | from "https://doomwiki.org/wiki/Lonesome_Road"                     | "doomwiki": "Lonesome Road"                |
        | Lonesome Road | a Cacoward it won            | from a link, and its Cacoward is linked to it                      | "cacowards": ["2025-winner-lonesome-road"] |

    Scenario: Two releases that share a page on the Doom Wiki
      Given "Scythe" is in my library, from the Doom Wiki, and has an idgames ID
      And caco has never seen its file
      And "home" has a file listed under the same page, with another idgames ID
      When I play "Scythe"
      Then its file is fetched from idgames, and the one on "home" is left alone

    Scenario: Several releases from one thread
      Given "Lonesome Road" is in my library, from a Doomworld thread
      And caco has never seen its file
      And "home" has three releases from that thread, uploaded in May, November and August
      When I play "Lonesome Road"
      Then the one uploaded in November is fetched

  Rule: A WAD on a mirror is one caco can fetch, for as long as the mirror's index lists it

    Scenario Outline: A lost WAD has turned up on a mirror, and <caco reads it again>
      Given "Lonesome Road" is lost on the laptop
      And its file has been uploaded to "home" from the desktop, since the laptop last read "home"
      When <caco reads it again>
      Then "Lonesome Road" isn't lost any more, and playing it fetches the file

      Examples:
        | caco reads it again                           |
        | caco starts on the laptop                     |
        | I press "Read Them Again" in the Mirrors tool |
        | I press Ctrl+R                                |

    Scenario Outline: The only mirror with a WAD's file, when <what happens>
      Given caco can fetch "Lonesome Road", and only from "home"
      When <what happens>
      Then caco can't fetch it any more

      Examples:
        | what happens                                                    |
        | I stop using "home"                                             |
        | "home" is read again, after the file was taken out of its index |

  Rule: What a mirror holds is what it said the last time it answered
    A mirror that doesn't answer says nothing about what is on it, and a laptop away from home is no
    reason to call half a library lost. One that does answer is believed, even if it has no index:
    taking a file for one that can be fetched, when it can't, is how an only copy gets cleaned up.

    Scenario Outline: A mirror that <doesn't answer>
      Given "home" had the file of "Lonesome Road" the last time it was read
      And now it <doesn't answer>
      When caco starts
      Then the status bar warns "Could not read mirror home: <why>"
      And "Lonesome Road" is still a WAD that caco can fetch

      Examples:
        | doesn't answer                    | why                                  |
        | is on a drive that isn't mounted  | /mnt/nas/doom-mirror is not there    |
        | keeps caco waiting for 30 seconds | timed out                            |
        | answers with an error             | HTTP 503 Service Unavailable         |
        | wants to see a browser            | Cloudflare answered with a challenge |

    Scenario: Two mirrors that don't answer
      Given neither "home" nor "nas" can be reached
      When caco starts
      Then the status bar warns "Could not read 2 mirrors: home, nas"
      And the Mirrors tool says what went wrong with each, and what each had the last time

    Scenario: A mirror that has been emptied
      Given "home" had the file of "Lonesome Road" the last time it was read
      And since then everything on it has been deleted, its index included
      When caco starts
      Then caco can't fetch "Lonesome Road" any more
      And the status bar says nothing about "home"
