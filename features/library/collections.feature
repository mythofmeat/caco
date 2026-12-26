Feature: Collections
  A collection is a filter worth keeping, with a name in the sidebar and an order to show it in.
  It holds the question and not the answer, so WADs come and go in it as they are played, tagged
  and finished.

  Background:
    Given these WADs are in my library:
      | title      | status      | tags               | played for |
      | Going Down | Unplayed    | megawad            | 0 hours    |
      | Scythe     | Completed   | megawad            | 9 hours    |
      | Scythe 2   | In Progress | megawad, slaughter | 4 hours    |
      | Sunlust    | Unplayed    | megawad, slaughter | 1 hour     |
    And my collection "Slaughter" is 'tag:slaughter', by playtime with the highest first

  Rule: What is in a collection is whatever matches it now

    Scenario: A WAD that starts to match
      When I give "Going Down" the tag "slaughter"
      And I open the collection "Slaughter"
      Then the library shows only Scythe 2, Sunlust, Going Down

  Rule: The filter I am looking at can be kept as a collection

    Scenario: Keeping a filter
      Given I have filtered the library by 'tag:megawad', and sorted it by "Title"
      When I press "Save as Collection", save it as 'Megawads', and close the dialog
      Then the collection "Megawads" is in the sidebar
      And it is 'tag:megawad' by title, without my having entered either of those again

    Scenario: The status buttons are not part of it
      Given I have filtered the library by 'tag:megawad', with the "Completed" button on
      When I press "Save as Collection", and save it as 'Megawads'
      Then the collection "Megawads" is 'tag:megawad', whatever a WAD's status is

    Scenario Outline: A new collection with no <what is missing>
      When I save a new collection with the name '<name>' and the query '<query>'
      Then the dialog says "Name and query are required", and stays open
      And no collection is added

      Examples:
        | what is missing | name     | query       |
        | name            |          | tag:megawad |
        | query           | Megawads |             |

    Scenario: A name that another collection has
      When I save a new collection with the name 'Slaughter' and the query 'year:2015'
      Then it isn't added
      And the collection "Slaughter" is still 'tag:slaughter'

  Rule: Opening a collection puts its filter in the library, and its order if it has one

    Scenario: Opening one from anywhere in caco
      Given I am in the Stats view, and the library is sorted by "Title"
      When I open the collection "Slaughter"
      Then the Library view opens, with 'tag:slaughter' in its filter
      And it shows only Scythe 2, Sunlust, by playtime

    Scenario: A collection with no order of its own
      Given my collection "Megawads" is 'tag:megawad', in the order "Whatever it is now"
      And the library is sorted by "Title"
      When I open the collection "Megawads"
      Then the library is still sorted by "Title"

    Scenario: The status buttons go on counting
      Given the "Unplayed" button is on
      When I open the collection "Slaughter"
      Then the library shows only Sunlust

  Rule: Leaving a collection clears its filter, and keeps its order

    Scenario Outline: Leaving a collection by <how>
      Given the library was sorted by "Title" when I opened the collection "Slaughter"
      When I go to the <view or views>
      Then the library shows every WAD, with nothing in its filter
      And it is still sorted by playtime

      Examples:
        | how                       | view or views                            |
        | going to the Library view | Library view                             |
        | looking at another view   | Stats view, and back to the Library view |

  Rule: A collection can be changed or deleted, and the library keeps up if it is showing it

    Scenario: What can be changed about a collection
      When I edit the collection "Slaughter"
      Then I can give it another query and another order
      But I can't give it another name

    Scenario: Changing the collection that is open
      Given the library is showing the collection "Slaughter"
      When I give the collection the query 'tag:megawad', and close the dialog
      Then the library shows all four WADs

    Scenario: Deleting the collection that is open
      Given the library is showing the collection "Slaughter"
      When I delete the collection, and close the dialog
      Then it is gone from the sidebar
      And the library shows every WAD, with those that were in it still among them
