Feature: The log files that machines share
  A machine's log is a folder of text files, with a line for each thing that happened. Any tool can
  carry them, anybody can read them, and a line is never changed or taken out once it is written.
  Every caco has to make sense of what any other wrote, older or newer, so what is said here is a
  promise to all of them.

  Rule: A machine only ever adds to the end of its own files

    Scenario: The first thing that happens on a machine
      Given caco has never been used on a machine called "ThinkPad.local"
      When I import "Sunlust" on it, in December 2026
      Then the sync folder has a folder for that machine, such as "thinkpad-3fa9c1d2"
      And the import is in the file "2026-12.jsonl" in it
      And nothing in any other machine's folder has changed

    Scenario: Two machines that have the same name
      Given both of my machines are called "localhost"
      When I have imported a WAD on each
      Then each has a folder of its own, "localhost-" and then eight hex digits, which differ

    Scenario: A new month
      It begins when it does in UTC, which can be some hours before or after it does here.

      Given the last thing I did on the laptop is in "2026-12.jsonl"
      When I play "Sunlust" on it in January
      Then the session is in "2027-01.jsonl"
      And "2026-12.jsonl" is as it was

    Scenario: A machine that has only read
      Given the laptop has read everything the desktop has done, and I have done nothing on it
      When I close caco on the laptop
      Then the sync folder has no folder for the laptop

  Rule: A line says what happened, to what, on which machine and when

    Scenario: What is in a line
      When I give "Sunlust" 5 stars on the laptop
      Then its log gets a line of JSON with these keys:
        | key     | in this line                         | what it is                                  |
        | v       |                                    1 | the version of the format                   |
        | id      | 5c1d0e9f7a6b4c3d8e2f1a0b9c8d7e6f     | this line's own name, which no other has    |
        | machine | laptop-3fa9c1d2                      | the machine it happened on                  |
        | clock   | 1798222507647.000000.laptop-3fa9c1d2 | what says which of two changes is the later |
        | at      | 2026-12-25T18:15:07.647Z             | when it happened, for people to read        |
        | op      | set                                  | whether it adds, sets or deletes something  |
        | kind    | wad                                  | what kind of thing it is about              |
        | key     | idgames-18168                        | which one                                   |
        | fields  | {"rating":5}                         | what is so from now on                      |

    Scenario Outline: What is written when I <do something>
      When I <do something> on the laptop
      Then its log gets a line with the op "<op>", the kind "<kind>" and the key <key>

      Examples:
        | do something                                | op     | kind          | key                                    |
        | import "Sunlust" from idgames               | add    | wad           | "idgames-18168"                        |
        | import "Lonesome Road" from its thread      | add    | wad           | "doomworld-151858"                     |
        | import a WAD from a file                    | add    | wad           | 32 hex digits, made up then            |
        | retitle "Sunlust"                           | set    | wad           | "idgames-18168"                        |
        | play "Sunlust"                              | add    | session       | 32 hex digits, made up then            |
        | close it again                              | set    | session       | the one it was given then              |
        | finish the first map of "Sunlust"           | add    | playthrough   | 32 hex digits, made up then            |
        | finish the last map of "Sunlust"            | add    | completion    | 32 hex digits, made up then            |
        | save "Sunlust", and close it                | set    | saves         | "idgames-18168/" and the laptop's name |
        | add "fixes.deh" as a companion of "Sunlust" | set    | companion     | the file's MD5                         |
        | add "fixes.deh" as a companion of "Sunlust" | set    | wad_companion | "idgames-18168/" and the file's MD5    |
        | tag "Sunlust" "slaughter"                   | set    | tag           | "idgames-18168/slaughter"              |
        | save a filter as the collection "To play"   | set    | collection    | "To play"                              |
        | link "Sunlust" to its Cacoward              | set    | cacoward      | "2015-winner-sunlust"                  |
        | empty the Trash, with "Sunlust" in it       | delete | wad           | "idgames-18168"                        |

    Scenario Outline: What is written when I <take something away>
      Only what is gone for good gets a "delete", and that is the one op with no "fields".

      When I <take something away> on the laptop
      Then its log gets a line with the op "set", the kind "<kind>" and <this> among its fields

      Examples:
        | take something away                          | kind          | this                     |
        | delete "Sunlust", to the Trash               | wad           | the time as "deleted_at" |
        | take the tag "slaughter" off "Sunlust"       | tag           | "present":0              |
        | take the companion "fixes.deh" off "Sunlust" | wad_companion | "present":0              |
        | delete the collection "To play"              | collection    | "present":0              |
        | unlink "Sunlust" from its Cacoward           | cacoward      | "wad":null               |

  Rule: A line counts once, however many times it turns up

    Scenario Outline: The same line again, <where>
      Given a session of "Sunlust" is in the laptop's log
      And the same line is there again, <where>
      When caco reads the logs on the desktop
      Then "Sunlust" has that session once

      Examples:
        | where                                                                          |
        | further down, since caco was cut off before it knew it had written it          |
        | in "2026-12.sync-conflict-20261225-181507-K3VQ2ZB.jsonl", which Syncthing made |
        | in the whole file, put back from a backup after it had been read               |

  Rule: caco uses what it can of a log, and a line that it can't use yet waits until it can

    Scenario Outline: A line that <can't be used yet>
      Given the desktop's log has a line that <can't be used yet>, with others after it
      When caco reads it on the laptop
      Then the others count straight away
      And that one counts as soon as <it can be>

      Examples:
        | can't be used yet                            | it can be                           |
        | is about a WAD whose own line hasn't arrived | the WAD's line does                 |
        | says 2 for "v", which this caco can't read   | the laptop is given a caco that can |
        | is of a kind that this caco hasn't heard of  | the laptop is given a caco that has |

    Scenario: A line that has something new in it
      Given a newer caco on the desktop writes a "difficulty" among a WAD's other fields
      When an older one reads the line on the laptop
      Then everything else in the line counts, and the "difficulty" is left out

    Scenario: A log from the first caco that kept one
      Given a log that was written by the first version of caco to keep any
      When today's caco reads it
      Then every line of it counts

  Rule: A damaged line is passed over, and the lines around it are still read

    Scenario Outline: A line that is <damaged>
      Given a line in the desktop's log is <damaged>
      And the lines around it are whole, and about other things
      When caco reads it on the laptop
      Then the whole ones count, and the damaged one is passed over

      Examples:
        | damaged                                              |
        | only "<<<<<<< HEAD", which a merge in git left there |
        | cut off in the middle                                |
        | not text                                             |

    Scenario: The power goes while caco is writing a line
      Given the laptop's log ends in the middle of a line, since the power went
      When caco next writes to it
      Then it starts on a new line
      And what it was writing when the power went is written again, whole

  Rule: A path for a name, a program caco doesn't know or a status there isn't is never used
    Something other than caco carried the file here, so a line in it could say anything.

    Scenario Outline: A line that gives a WAD the <setting> "<value>"
      Given a line in the desktop's log adds "Sunlust", with "<value>" as its <setting>
      When caco reads it on the laptop
      Then "Sunlust" is in the library, with everything else the line says about it
      And its <setting> is what it would be if the line hadn't said

      Examples:
        | setting        | value              |
        | file name      | ../../.bashrc      |
        | IWAD           | /etc/passwd        |
        | config profile | ../../../somewhere |
        | sourceport     | /tmp/evil          |
        | sourceport     | sh                 |
        | status         | owned              |

    Scenario Outline: A line that adds <something> with a path for its <part>
      Given a line in the desktop's log adds <something>, with "<value>" as its <part>
      When caco reads it on the laptop
      Then nothing is added to the library for it, and no file is touched

      Examples:
        | something        | part      | value         |
        | a companion file | file name | ../../.bashrc |
        | a WAD            | key       | ../../etc     |
