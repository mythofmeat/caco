Feature: Finding and importing WADs from idgames
  idgames is the archive most Doom WADs since 1994 have been uploaded to, each as a zip with a
  text file beside it that says what it is. The Import view searches it through an index caco
  keeps on this machine. Importing an upload adds what is known about it to the library, and its
  file follows when the WAD is first played.

  Background:
    Given the index of idgames is complete

  Rule: A search looks for every word, anywhere in a title, author, file name or description

    Scenario Outline: Searching idgames for '<query>'
      Given the <field> of an upload is "<value>"
      When I search idgames for '<query>'
      Then the upload is in the results

      Examples:
        | field       | value                                            | query        |
        | title       | Sunlust                                          | sunl         |
        | title       | Ад на Земле                                      | АД           |
        | author      | Ribbiks & Dannebubinga                           | dannebubinga |
        | author      | Laocoön                                          | laocoon      |
        | file name   | thepact_1_2.zip                                  | thepact_1_2  |
        | description | 32 maps, designed to be played from pistol start | pistol start |

    Scenario: Words that are in different places
      Given "Scythe" is an upload by Erik Alm
      When I search idgames for 'alm scythe'
      Then "Scythe" is in the results, with one word in its author and the other in its title
      And uploads with only one of the two words in them are left out

  Rule: The closer an upload's name is to what I searched for, the higher it comes

    Scenario: The order of the results
      When I search idgames for 'scythe'
      Then the results are in this order:
        | "Scythe", which is called exactly that       |
        | "Scythe 2", and whatever else starts with it |
        | what has it further on in its title          |
        | what has it further on in its file name      |
        | what has it in its author's name             |
        | what only mentions it in its description     |

    Scenario: Uploads that are equally close
      Given two WADs and a newer demo all mention "pistol start" in their descriptions
      When I search idgames for 'pistol start'
      Then the newer of the two WADs comes first, and then the older
      And the demo comes after both, like anything from outside the archive's "levels" folder

  Rule: While nothing has been searched for, the newest uploads are there to look through

    Scenario Outline: The newest uploads, when <what I do>
      When <what I do>
      Then the hundred newest uploads on idgames are listed, with the newest first
      And the search box is empty, with "Newest on idgames" beside it

      Examples:
        | what I do                                                     |
        | I go to the Import view for the first time since caco started |
        | I press "Newest" after searching for something                |

  Rule: A result says what it is, and whether I have it already

    Scenario: Looking at a result before importing it
      Given "Sunlust" is in the results
      When I select it
      Then it says beside the results:
        | by Ribbiks & Dannebubinga        |
        | Date: 2015-08-09                 |
        | File: sunlust.zip                |
        | In: levels/doom2/Ports/megawads/ |
      And it gives the description, and the rating on idgames if anybody has rated it

    Scenario: Uploads that share a file name
      Given seven different uploads on idgames are called "castle.zip"
      When I search idgames for 'castle.zip'
      Then all seven are in the results
      And each one says, once it is selected, which of the archive's folders it is in

    Scenario Outline: An upload that idgames describes with <something odd>
      Given idgames describes an upload with <something odd>
      When I select the upload in the results
      Then <what I read>

      Examples:
        | something odd                                           | what I read                         |
        | a title that is only a number, as "vtm_2014.zip" has    | its title is "2014"                 |
        | "&amp;" in its description where its author typed "&"   | its description has "&" there       |
        | "<br>" in its description where its author began a line | its description begins a line there |

    Scenario: A result that is in my library already
      Given "Sunlust" is in my library, from idgames
      When I search idgames for 'sunlust', and select "Sunlust" in the results
      Then it says "✓ In your library"
      And it has "Show" where the others have "Import"
      And "Show", Enter and a double click all go to it in the library

  Rule: Importing adds a WAD to the library, and its file comes when it is first played

    Scenario Outline: Importing the selected result with <how>
      Given "Sunlust" is selected in the results
      When I import it with <how>
      Then "Sunlust" is in my library
      And its result says "✓ In your library"
      And the status bar says "Imported Sunlust."

      Examples:
        | how                 |
        | the "Import" button |
        | the Enter key       |
        | a double click      |

    Scenario: What a WAD is given by the archive
      When I import "Sunlust" from idgames
      Then "Sunlust" is in my library with these details:
        | author     | Ribbiks & Dannebubinga |
        | year       |                   2015 |
        | file name  | sunlust.zip            |
        | idgames ID |                  18168 |
      And its description starts with the one on idgames
      And it is Unplayed, with no rating until I give it one

    Scenario: The file stays where it is for now
      When I import "Sunlust" from idgames
      Then "sunlust.zip" isn't downloaded
      And the details of "Sunlust" say "Not here yet. Downloads when you play it."

    Scenario: Enter while I am typing a search
      Given "Sunlust" is selected in the results
      And I have typed 'scythe' in the search box
      When I press Enter
      Then idgames is searched for 'scythe'
      And nothing is imported

  Rule: Where idgames can't say what an upload is, its text file does
    The text files have been filled in by hand since 1994, in whatever editor somebody had, and the
    oldest are from before there was a form to fill in.

    Scenario Outline: A text file saved <how>
      Given the text file of an upload was saved <how>, with "<name>" in its description
      When caco reads it
      Then the description in the results has "<name>" in it

      Examples:
        | how                     | name         |
        | by an editor on DOS     | Raphaël      |
        | by an editor on Windows | Denis Müller |
        | as UTF-8                | Laocoön      |

    Scenario Outline: A text file that <says something odd>
      Given the text file of an upload <says something odd>
      When caco reads it
      Then <what comes of it>

      Examples:
        | says something odd                                  | what comes of it                              |
        | gives no title, as "asdoom.txt" doesn't             | the upload is called "asdoom", after its file |
        | still has "(title of your masterpiece)" for a title | the upload is called after its file           |
        | names who uploaded it, and then who made it         | its author is whoever made it                 |
        | is older than the form, and has no fields in it     | its first lines are the description           |
