Feature: Being told what happened
  The line along the bottom of the window says what caco is doing and how the last thing went.
  Nothing in it has to be answered, and an error stays until there is something newer to say.

  Rule: A message stays long enough to be read, and to be acted on

    Scenario Outline: How long <a message> stays
      Given the status bar has just said <what>
      When I do nothing about it
      Then it goes <when>

      Examples:
        | a message | what                                        | when                                  |
        | news      | how something went                          | after 6 seconds                       |
        | an offer  | how something went, with a button beside it | after 12 seconds                      |
        | a warning | something I might want to look into         | after 15 seconds                      |
        | an error  | that something couldn't be done             | only when something newer replaces it |

    Scenario: A warning or an error
      When the status bar warns me about something, or says what couldn't be done
      Then there is a "⚠" in front of it, as well as a colour of its own

    Scenario: Putting a message away
      Given the status bar says "Moved Scythe to the Trash." and offers "Undo"
      When I press the "×" beside it
      Then the message is gone, and so is "Undo"
      And "Scythe" stays in the Trash

    Scenario: Only the latest message
      Given the status bar says that a launch failed
      When I delete "Scythe"
      Then the status bar says "Moved Scythe to the Trash." and nothing about the launch

    Scenario: A message longer than the window is wide
      Given the status bar has more to say than there is room for
      When I rest the pointer on it
      Then all of it is shown

  Rule: A message offers the one thing there is to do about it

    Scenario Outline: "<button>"
      When <what happens>
      Then the status bar says "<text>"
      And it offers "<button>", which <what it does>

      Examples:
        | button           | what happens                                       | text                                                                      | what it does                  |
        | Undo             | I delete "Scythe"                                  | Moved Scythe to the Trash.                                                | takes it back out             |
        | Show             | an import of "Sunlust" finishes                    | Imported Sunlust.                                                         | goes to it in the library     |
        | Open Sourceports | there is a newer release of nyan-doom to build     | nyan-doom has an update.                                                  | opens the Sourceports tool    |
        | Open Settings    | I play "Scythe" with no sourceport to play it with | Nothing to play it with: caco couldn't find a sourceport on this machine. | opens Settings, to choose one |

  Rule: A WAD that is running, or on its way somewhere, is mentioned for as long as that lasts

    Scenario Outline: "<text>"
      When <what is going on>
      Then the status bar says "<text>" until it is over

      Examples:
        | text                              | what is going on                                     |
        | Playing Scythe…                   | "Scythe" is running                                  |
        | Recording Scythe…                 | "Scythe" is running, and a demo of it being recorded |
        | Watching a demo of Scythe…        | a demo of "Scythe" is being played back              |
        | Downloading Sunlust…              | the file of "Sunlust" is on its way, to be played    |
        | Uploading: My House...            | "My House" is on its way to a mirror                 |
        | Waiting for download: My House... | I am getting "My House" in my browser                |

    Scenario: News while a WAD is running
      Given "Scythe" is running
      When an import of "Sunlust" finishes
      Then the status bar says both "Playing Scythe…" and "Imported Sunlust."

  Rule: In the library, it also says how much is showing and what can be pressed

    Scenario Outline: How much of the library is showing
      Given there are 116 WADs in my library
      When the library is showing <what>
      Then the status bar says "<text>"

      Examples:
        | what                         | text           |
        | all of them                  | 116 WADs       |
        | the 12 that match its filter | 12 of 116 WADs |

    Scenario: Nothing to report
      Given "Scythe" is selected in the library
      When there is nothing else for the status bar to say
      Then it says which keys play, edit and describe "Scythe", and which one goes to the filter
