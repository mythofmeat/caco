Feature: Editing what caco knows about a WAD
  An import fills in what it can find out. The Edit dialog is for what it got wrong or left out,
  and for what only I know, such as my notes and my tags. What I do most often, giving a WAD a
  status or a rating, doesn't need it.

  Rule: What I save is what all of caco goes by from then on

    Scenario: Putting right what was found
      Given a WAD in my library is called "scythe", and has no author
      When I set its title to 'Scythe' and its author to 'Erik Alm', and press "Save Changes"
      Then the library shows it as "Scythe", by Erik Alm
      And the status bar says "WAD updated"

    Scenario: Emptying a field
      Given "Scythe" has the year 2003, and a description
      When I empty its year and its description, and press "Save Changes"
      Then it has neither any more

    Scenario: A link with spaces round it
      When I set the source URL of "My House" to ' https://example.com/myhouse.zip '
      And I press "Save Changes"
      Then the link is kept without the spaces

    Scenario: A WAD that has since reached idgames
      Given "Lonesome Road" is in my library, from a Doomworld thread
      And the file of "Lonesome Road" is not on this machine
      When I give it the idgames ID it has there now, and press "Save Changes"
      Then caco can fetch it, and its details offer "Download & Play"

  Rule: Nothing is saved until the title, year, complevel and launch arguments are all usable

    Scenario Outline: Setting the <field> to '<typed>'
      Given I have typed new notes for "Scythe" in its Edit dialog
      When I set its <field> to '<typed>' as well, and press "Save Changes"
      Then the dialog says "<what it says>", and stays open
      And nothing about "Scythe" is saved, its notes included

      Examples:
        | field     | typed | what it says           |
        | title     |       | Title is required      |
        | year      |  1992 | Year must be 1993-2100 |
        | year      |  2101 | Year must be 1993-2100 |
        | year      | soon  | Year must be 1993-2100 |
        | complevel |    99 | Invalid complevel      |

  Rule: A tag is kept in lower case, and a WAD has it once

    Scenario Outline: Adding the tag '<typed>'
      Given the only tag "Scythe" has is "megawad"
      When I type '<typed>' as a new tag and press Enter, and then press "Save Changes"
      Then the tags of "Scythe" are <tags>

      Examples:
        | typed           | tags                        |
        | Slaughter       | megawad and slaughter       |
        | slaughter, hard | hard, megawad and slaughter |
        | MEGAWAD         | megawad and no other        |

    Scenario: Taking a tag off
      Given "Scythe" has the tags "hard" and "megawad"
      When I press the "×" on "hard", and then press "Save Changes"
      Then 'tag:hard' no longer finds "Scythe" in the library

  Rule: What I haven't saved is dropped, however I leave, but companions change at once

    Scenario: Going from editing to deleting
      Given I have typed another title for "Scythe" in its Edit dialog
      When I press "Delete WAD", and then "Cancel" when I am asked about that
      Then "Scythe" is still in my library, under the title it had

  Rule: Status and rating can be set from a WAD's menu

    Scenario Outline: Picking <choice> under "<menu>"
      Given "Scythe" is Unplayed, and has 3 stars
      When I pick <choice> under "<menu>" in its menu
      Then "Scythe" <what it is now>

      Examples:
        | menu   | choice        | what it is now |
        | Status | "In Progress" | is In Progress |
        | Rating | five stars    | has 5 stars    |
        | Rating | "No Rating"   | has no rating  |
