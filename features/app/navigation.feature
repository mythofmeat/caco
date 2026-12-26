Feature: Getting around caco
  The library, Import, the Cacowards and Stats are views, one at a time in the middle of the
  window. Everything else is a tool, which opens in front of them. The sidebar has them all, and
  nearly everything can be done without leaving the keyboard.

  Rule: Every view is one click or one key away

    Scenario Outline: Going to the <view> view
      Given another view is on the screen
      When I press <keys>, or "<view>" in the sidebar
      Then the <view> view takes its place

      Examples:
        | view      | keys   |
        | Library   | Ctrl+1 |
        | Import    | Ctrl+2 |
        | Cacowards | Ctrl+3 |
        | Stats     | Ctrl+4 |

    Scenario: Going back to a view I have already looked at
      Given I have looked at the Stats view, and have finished "Scythe" since
      When I go to the Stats view
      Then "Scythe" is among the Completed

    Scenario: A sidebar with no room for everything
      Given caco's window is 800 by 400, which is as small as it goes
      When I look for a tool in the sidebar
      Then the collections and tools can be scrolled through
      And Settings and Help stay in view below them

  Rule: One key goes to the box that searches what is on the screen

    Scenario Outline: Pressing / with <what is on the screen>
      Given <what is on the screen> is on the screen
      When I press the / key
      Then what I type next goes in <the box>

      Examples:
        | what is on the screen            | the box                                   |
        | the Library view                 | the library's filter                      |
        | the Import view's idgames search | that search                               |
        | the Stats view                   | the library's filter, in the Library view |
        | the Cacowards view               | the library's filter, in the Library view |

  Rule: The library can be gone through and acted on with single keys

    Scenario Outline: The <key> key moves the selection
      Given the library is a list of 100 WADs, and the 50th is selected
      When I press <key>
      Then <what> is selected, and is on the screen

      Examples:
        | key       | what                         |
        | J or ↓    | the 51st                     |
        | K or ↑    | the 49th                     |
        | Page Down | one a screenful further down |
        | Page Up   | one a screenful further up   |
        | Home      | the first                    |
        | G twice   | the first                    |
        | End       | the last                     |
        | Shift+G   | the last                     |

    Scenario Outline: The <key> key with a WAD selected
      Given "Scythe" is selected in the library
      When I press <key>
      Then <what happens>

      Examples:
        | key         | what happens                               |
        | Enter or P  | "Scythe" is launched                       |
        | R           | I am asked how to start a demo of "Scythe" |
        | E           | the Edit dialog of "Scythe" opens          |
        | S           | the sessions of "Scythe" are shown         |
        | M           | the map stats of "Scythe" are shown        |
        | F           | the saves and demos of "Scythe" are shown  |
        | I           | its details are shown, or put away         |
        | D or Delete | I am asked whether to delete "Scythe"      |

  Rule: A key belongs to whatever is being used, and does nothing else besides

    Scenario: A menu that is open
      Given "Scythe" is selected, and its menu is open
      When I press Escape
      Then the menu closes, and "Scythe" is still selected

    Scenario: A letter with Ctrl held
      Given "Scythe" is selected in the library
      When I press Ctrl+D
      Then I am not asked whether to delete it

  Rule: The keys can be looked up

    Scenario: Asking for help
      When I press the ? key, or F1
      Then Help opens, with caco's keys, how to write a filter, and which version this is

    Scenario: On a Mac
      Given caco is running on a Mac
      When I open Help
      Then every key it gives with Ctrl elsewhere is given with Cmd
