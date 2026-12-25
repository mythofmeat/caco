Feature: Filtering the library with a query
  The box above the library takes a query: words, fields, "not" and "either", and wildcards for
  tags. A collection is a query like that, kept under a name.

  Background:
    Given these WADs are in my library:
      | title      | author                | year | status      | tags               |
      | Scythe     | Erik Alm              | 2003 | Completed   | megawad            |
      | Scythe 2   | Erik Alm              | 2005 | In Progress | megawad, slaughter |
      | Sunlust    | Ribbiks, Dannebubinga | 2015 | Unplayed    | megawad, cacoward  |
      | Going Down | Mouldy                | 2014 | Abandoned   | not-a-cacoward     |

  Rule: Words on their own are looked for in titles, authors and descriptions

    Scenario Outline: Searching for <query>
      When I filter the library by '<query>'
      Then the library shows only <shown>

      Examples:
        | query        | shown            |
        | scythe       | Scythe, Scythe 2 |
        | SCYTHE       | Scythe, Scythe 2 |
        | alm          | Scythe, Scythe 2 |
        | alm 2        | Scythe 2         |
        | "going down" | Going Down       |

    Scenario: A word that is only in a description
      Given the description of "Going Down" mentions an elevator
      When I filter the library by 'elevator'
      Then the library shows only Going Down

  Rule: A field looks at one thing about a WAD

    Scenario Outline: Part of a WAD's <field> is enough
      Given the <field> of "Sunlust" is "<value>", and of no other WAD
      When I filter the library by '<query>'
      Then the library shows only Sunlust

      Examples:
        | field          | value                 | query               |
        | title          | Sunlust               | title:sunl          |
        | title          | Sunlust               | name:sunl           |
        | author         | Ribbiks, Dannebubinga | author:danne        |
        | author         | Ribbiks, Dannebubinga | author:"ribbiks, d" |
        | file name      | sunlust.zip           | filename:sunl       |
        | IWAD           | plutonia              | iwad:pluto          |
        | config profile | speedruns             | config:speed        |

    Scenario Outline: A WAD's <field> has to match whole
      Given the <field> of "Sunlust" is "<value>", and of no other WAD
      When I filter the library by '<query>'
      Then the library shows only Sunlust

      Examples:
        | field     | value   | query           |
        | year      |    2015 | year:2015       |
        | source    | idgames | source:idgames  |
        | complevel |       9 | complevel:9     |
        | complevel |       9 | complevel:boom  |
        | complevel |      21 | complevel:mbf21 |

    Scenario Outline: Tags match in part, unless a wildcard says which part
      When I filter the library by '<query>'
      Then the library shows only <shown>

      Examples:
        | query          | shown                     |
        | tag:cacoward   | Sunlust, Going Down       |
        | tag:caco*      | Sunlust                   |
        | tag:*-cacoward | Going Down                |
        | tag:m?gawad    | Scythe, Scythe 2, Sunlust |

    Scenario Outline: "<short>" is short for the status "<status>"
      When I filter the library by 'status:<short>'
      Then the library shows the same WADs as 'status:<status>'

      Examples:
        | short    | status      |
        | u        | unplayed    |
        | p        | in-progress |
        | ip       | in-progress |
        | playing  | in-progress |
        | c        | completed   |
        | f        | completed   |
        | done     | completed   |
        | finished | completed   |
        | a        | abandoned   |
        | d        | abandoned   |
        | dropped  | abandoned   |

  Rule: Terms side by side must all match, and a comma between spaces means either

    Scenario Outline: Combining terms with '<query>'
      When I filter the library by '<query>'
      Then the library shows only <shown>

      Examples:
        | query                                   | shown             |
        | author:alm status:completed             | Scythe            |
        | status:unplayed , status:in-progress    | Scythe 2, Sunlust |
        | tag:megawad year:2003 , status:unplayed | Scythe, Sunlust   |

    Scenario: A comma inside quotes is part of the words
      Given "Doom , Too" is in my library
      When I filter the library by 'title:"doom , too"'
      Then the library shows only Doom , Too

  Rule: "^" or "-" in front of a term means anything but

    Scenario Outline: Leaving out what matches '<query>'
      When I filter the library by '<query>'
      Then the library shows only <shown>

      Examples:
        | query                               | shown                         |
        | ^status:completed                   | Scythe 2, Sunlust, Going Down |
        | -status:completed                   | Scythe 2, Sunlust, Going Down |
        | ^status:completed ^status:abandoned | Scythe 2, Sunlust             |
        | tag:megawad ^tag:slaughter          | Scythe, Sunlust               |

  Rule: Cacowards can be asked for by year, by award, or by both

    Scenario Outline: '<query>' finds WADs linked to <entries>
      Given one WAD in my library is linked to each kind of Cacoward entry there is
      When I filter the library by '<query>'
      Then the library shows only the WADs linked to <entries>

      Examples:
        | query                | entries                        |
        | cacoward:*           | any entry at all               |
        | cacoward:2015        | an entry from 2015             |
        | cacoward:winner      | a winner from any year         |
        | cacoward:w           | a winner from any year         |
        | cacoward:r           | a runner-up from any year      |
        | cacoward:hm          | an honorable mention, any year |
        | cacoward:m           | a Mordeth award from any year  |
        | cacoward:2015:winner | a winner from 2015             |
        | cacoward:doom-moma   | a Doom MoMA entry, any year    |

  Rule: Where a WAD's file is, and where it could come from, can be asked for

    Scenario Outline: '<query>' tells apart what is here from what can be fetched
      Given these WADs are the only ones in my library:
        | title         | came from          | its file is here |
        | Sunlust       | idgames            | yes              |
        | Scythe        | idgames            | no               |
        | Lonesome Road | a Doomworld thread | yes              |
        | My House      | a Doomworld thread | no               |
      When I filter the library by '<query>'
      Then the library shows only <shown>

      Examples:
        | query                 | shown                   |
        | retrievable:automatic | Sunlust, Scythe         |
        | retrievable:a         | Sunlust, Scythe         |
        | retrievable:manual    | Lonesome Road, My House |
        | retrievable:m         | Lonesome Road, My House |
        | retrievable:lost      | My House                |
        | avail:cached          | Sunlust, Lonesome Road  |
        | avail:downloadable    | Scythe, My House        |

    Scenario: A WAD with no file, no link and no mirror holding it
      Given "Mystery" has no file here, no page it came from, and is on none of my mirrors
      When I filter the library by 'avail:unavailable'
      Then the library shows only Mystery

    Scenario Outline: A WAD is found by <hash>
      Given caco has recorded what the file of "Sunlust" is
      When I filter the library by 'hash:' followed by <hash>
      Then the library shows only Sunlust

      Examples:
        | hash                                          |
        | the SHA-256 of its zip                        |
        | the SHA-1 of its zip                          |
        | the SHA-1 of the WAD inside its zip           |
        | the first eight characters of any one of them |

    Scenario Outline: WADs that are in the library twice
      Given "Sunlust" is in my library as a zip, and again as the WAD extracted from it
      When I filter the library by '<query>'
      Then the library shows <shown>

      Examples:
        | query   | shown                 |
        | dup:yes | only the two of them  |
        | dup:no  | every WAD but the two |

  Rule: What caco can't make sense of is never an error

    Scenario Outline: The rest of the query still counts beside '<term>'
      When I filter the library by '<term> tag:slaughter'
      Then the library shows only Scythe 2

      Examples:
        | term              |
        | year:soon         |
        | complevel:99      |
        | hash:not-a-hash   |
        | dup:perhaps       |
        | avail:somewhere   |
        | retrievable:maybe |

    Scenario: A field nobody has heard of is looked for as a word
      When I filter the library by 'mood:scythe'
      Then the library shows only Scythe, Scythe 2

    Scenario: A status nobody has heard of matches nothing
      When I filter the library by 'status:paused'
      Then the library shows nothing

  Rule: The status buttons and the filter narrow the library together

    Scenario: More than one status button is either of them
      Given the "Unplayed" and "In Progress" buttons are on
      When I filter the library by 'tag:megawad'
      Then the library shows only Scythe 2, Sunlust

    Scenario: A status button applies to both sides of an "either"
      Given the "Completed" button is on
      When I filter the library by 'year:2003 , year:2005'
      Then the library shows only Scythe

    Scenario: Nothing matches
      When I filter the library by 'nothing-has-this-name'
      Then the library says "No WADs match."
      And "Show All WADs" clears the filter and the status buttons

    Scenario: A WAD in the Trash is never found
      Given "Scythe" is in the Trash
      When I filter the library by 'scythe'
      Then the library shows only Scythe 2

  Rule: The library follows the filter as I type

    Scenario: Typing a filter
      When I type 'sunlust' in the filter and stop
      Then the library shows only Sunlust a moment later, without Enter being pressed

    Scenario Outline: Getting to the filter with <key>
      When I press <key> in the library
      Then the keyboard is in the filter
      And nothing has been typed into it

      Examples:
        | key    |
        | /      |
        | Ctrl+F |

    Scenario: The library's keys are only letters while I am typing
      Given "Scythe" is selected
      When I type 'scythe' in the filter
      Then "Scythe" is still selected, and nothing has opened

    Scenario: Enter finishes typing and plays nothing
      Given "Scythe" is selected
      And the keyboard is in the filter
      When I press Enter
      Then the keyboard goes back to the library
      And nothing is launched

    Scenario: Escape clears the filter before it touches the selection
      Given "Scythe" is selected
      And I have typed 'scythe' in the filter
      When I press Escape
      Then the filter is empty
      And "Scythe" is still selected
