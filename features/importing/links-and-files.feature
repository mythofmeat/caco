Feature: Importing from a link or a file
  Not every WAD is on idgames, the Doom Wiki or the forums, and some are on this machine already.
  A title and a link, or a title and a file, are enough to put one in the library.

  Rule: A form says what it can't do without

    Scenario Outline: The "<tab>" tab's form without <what>
      Given I have filled in all of the form on the "<tab>" tab but <what>
      When I press "Import"
      Then the form says "<message>"
      And nothing is added to my library

      Examples:
        | tab        | what        | message                  |
        | Doomworld  | the address | Forum URL is required    |
        | URL        | the link    | Download URL is required |
        | URL        | the title   | Title is required        |
        | Local File | the file    | File is required         |

    Scenario: Enter in a form
      Given I have typed a link and a title on the "URL" tab
      When I press Enter while I am still in one of them
      Then the WAD is imported, as it is with "Import"

    Scenario: Tags typed in a form
      When I import a WAD with the tags 'Slaughter, to play , '
      Then it has the tags "slaughter" and "to play", and no others

  Rule: An import finishes by itself, whatever I am looking at by then

    Scenario: Looking at something else in the meantime
      Given I have pressed "Import" on the "Local File" tab, and have gone to another tab since
      When the import finishes
      Then the status bar says so
      And the form on the "Local File" tab is empty, ready for the next one

    Scenario: A file that isn't there
      Given I have typed the path of a file that isn't there on the "Local File" tab
      When I press "Import"
      Then the status bar says that the import failed, and why
      And the form still has everything I typed

  Rule: Importing a link downloads nothing from it

    Scenario: A link to somebody's site
      When I import 'https://example.com/castle.html' from the "URL" tab, with the title 'Castle'
      Then "Castle" is in my library, from a link
      And nothing is downloaded
      And "Open example.com ↗" in its details opens the link

  Rule: A file stays where it is, and is played from there
    One in a zip is unpacked in the cache first, and the zip stays where it is.

    Scenario: A file in my Downloads folder
      Given "sunlust.wad" is in my Downloads folder
      When I import it from the "Local File" tab
      Then the file is still in my Downloads folder, and there is no copy of it anywhere else
      And playing the WAD loads that file

  Rule: A file needs a title, and its name gives one to start from

    Scenario Outline: Choosing "<file>"
      When I choose "<file>" with "Browse…"
      Then the title in the form is "<title>", to be imported as it is or changed first

      Examples:
        | file                  | title             |
        | sunlust.wad           | sunlust           |
        | Ancient_Aliens-v2.zip | Ancient Aliens-v2 |
        | Purgatory V1.1.pk3    | Purgatory V1.1    |

    Scenario: A title I have typed already
      Given I have typed 'Ancient Aliens' as the title on the "Local File" tab
      When I choose "Ancient_Aliens-v2.zip" with "Browse…"
      Then the title is still "Ancient Aliens"

  Rule: A file can be dropped anywhere on the window

    Scenario Outline: Dropping a file on the <view> view
      Given I am dragging "my_new_map.wad" over the <view> view, which says "Drop to import"
      When I let go of it
      Then the Import view's "Local File" tab opens, with the file and the title "my new map" in it
      And nothing is imported until I press "Import"

      Examples:
        | view      |
        | Library   |
        | Import    |
        | Cacowards |
        | Stats     |

    Scenario: Dropping several files at once
      When I drop three files on the window
      Then the form has the first of them in it
      And the status bar warns "One file at a time: this is the first of them."

    Scenario: Dropping a file while a dialog is open
      Given the Settings dialog is open
      When I drag a file over the window, and let go of it there
      Then nothing has said "Drop to import", and nothing comes of it

    Scenario: A desktop where a dropped file never arrives
      Given caco is running under Wayland, where nothing dropped on its window reaches it
      When I go to the Import view's "Local File" tab
      Then it says nothing about dropping a file
      And "Browse…" is there to choose one with
