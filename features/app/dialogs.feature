Feature: Dialogs
  Whatever a dialog is about, it behaves like all the others. Nothing behind it can be touched by
  accident, its buttons are always in view, and it can be answered from the keyboard. The one
  exception is "Download Finished", which waits in a corner without stopping anything else.

  Rule: While a dialog is open, nothing behind it can be touched

    Scenario: Clicking beside a dialog
      Given Settings is open in front of the library
      When I double-click a WAD that can be seen beside it
      Then nothing is launched
      And Settings is still open

    Scenario: The keys that act on a WAD
      Given "Scythe" is selected in the library, and the Storage tool is open in front of it
      When I press the keys that play, edit and delete a WAD
      Then nothing happens to "Scythe"

    Scenario: Going through a dialog with the Tab key
      Given Settings is open
      When I go on pressing Tab after its last control
      Then I only ever reach controls of its own, and never the sidebar's

    Scenario: The key that closes a dialog does nothing else
      Given "Scythe" is selected in the library, and its Edit dialog is open
      When I press Escape
      Then the Edit dialog closes
      And "Scythe" is still selected

  Rule: A dialog always fits in the window, with its buttons in view

    Scenario: The smallest window there is
      Given caco's window is 800 by 400, which is as small as it goes
      When I open Settings
      Then all of the dialog is inside the window
      And "Cancel" and "Save" stay where they are while the settings scroll above them

  Rule: Escape takes one step back

    Scenario: Out of a dialog
      Given I have changed the default IWAD in Settings, and not saved it
      When I press Escape
      Then Settings closes
      And the default IWAD is what it was

    Scenario: Out of a question that a dialog is asking
      Given the Storage tool is asking whether to delete the files nothing uses
      When I press Escape
      Then the question goes away, and the files are still there
      And the Storage tool is still open

    Scenario Outline: Not out of <something> halfway
      Given the <tool> tool is busy with <something>
      When I press Escape
      Then the <tool> tool stays open, and goes on

      Examples:
        | tool        | something                                |
        | Sourceports | building a sourceport                    |
        | Enrich      | looking up what is missing about my WADs |

  Rule: Ctrl+Enter presses a dialog's main button

    Scenario: Saving without reaching for the mouse
      Given I have typed another title for "Scythe" in its Edit dialog
      When I press Ctrl+Enter
      Then "Scythe" has the new title, and the dialog has closed

    Scenario: A button that is waiting for something
      Given I have unticked everything in the list on the "Clean" tab of the Storage tool
      When I press Ctrl+Enter
      Then nothing is cleaned up
      And resting the pointer on "Clean" says "Tick what you want to go first"
