Feature: Finding and importing WADs from the Doom Wiki
  The Doom Wiki has a page on most well-known WADs, with a box of facts on it: who made the WAD
  and when, and which game and sourceport it needs. Importing a page puts the WAD in the library
  with those filled in. The wiki has no files itself, but many of its pages lead to idgames.

  Rule: Only pages about a WAD are found

    Scenario: Looking for a WAD
      Given the Doom Wiki has a page about "Scythe", with a box of facts on it
      And it has a page about Erik Alm, who made "Scythe", with no such box
      When I search the Doom Wiki for 'scythe'
      Then "Scythe" is in the results, with its author, its year and the sourceport it needs
      And Erik Alm is not

    Scenario: Looking at a page before importing it
      Given "Sunlust" is in the results
      When I select it
      Then its author, year, IWAD and sourceport are beside the results, as its page gives them
      And so is the first paragraph of the page

    Scenario: A search that finds no WAD
      Given no page about a WAD on the Doom Wiki has 'sunlsut' in it
      When I search the Doom Wiki for 'sunlsut'
      Then it says "No results", and that fewer words or part of a name may find more

  Rule: A WAD is given what its page says, with the usual wiki markup taken out

    Scenario: A page with everything filled in
      Given the box on the page about "Sunlust" says:
        | name       | Sunlust                |
        | author     | Ribbiks & dannebubinga |
        | year       |                   2015 |
        | IWAD       | Doom II                |
        | sourceport | Boom-compatible        |
      And I have added "doom2.wad" to the IWADs tool
      When I import "Sunlust" from the Doom Wiki
      Then "Sunlust" is in my library, by Ribbiks & dannebubinga, and from 2015
      And it is set to the IWAD "doom2" and the complevel 9
      And its description is the first paragraph of the page
      And "Open doomwiki.org ↗" in its details goes back to the page

    Scenario: A page with nothing filled in
      Given a page whose box has none of its facts filled in
      When I import the page
      Then the WAD is called what the page is called
      And its author, year, IWAD and complevel are left for me to fill in

    Scenario: A paragraph with links, bold type and a footnote
      Given the first paragraph of a page has links, bold type and a footnote in it
      When I import the page
      Then the WAD's description is that paragraph in plain words, without the footnote

    Scenario: A paragraph of 800 characters
      Given the first paragraph of a page is 800 characters of plain English
      When I import the page
      Then the WAD's description is 500 characters long, and ends in "..."

    Scenario: A game I don't have
      Given the page about "Curse of D'Sparil" says that it is for Heretic
      And I have not added Heretic to the IWADs tool
      When I import "Curse of D'Sparil" from the Doom Wiki
      Then "Curse of D'Sparil" is in my library, with no IWAD set

  Rule: The sourceport on a page gives the complevel, or the kind of sourceport a WAD needs

    Scenario Outline: The complevel for "<sourceport>"
      Given the page of a WAD gives its sourceport as "<sourceport>"
      When I import the page
      Then the WAD has the complevel <complevel>

      Examples: The highest counts, where a page gives two
        | sourceport                        | complevel |
        | Vanilla                           |         2 |
        | Limit-removing                    |         2 |
        | Boom-compatible                   |         9 |
        | MBF-compatible                    |        11 |
        | MBF21-compatible                  |        21 |
        | Boom-compatible, MBF21-compatible |        21 |

    Scenario Outline: A page that asks for <sourceport>
      Given the page of a WAD gives its sourceport as "<sourceport>"
      When I import the page
      Then the WAD is set to need a sourceport like "<kind>"
      And it has no complevel set

      Examples:
        | sourceport      | kind     |
        | GZDoom          | zdoom    |
        | DSDA-Doom       | dsda     |
        | Eternity Engine | eternity |

  Rule: A page that leads to idgames makes a WAD caco can fetch

    Scenario Outline: A page that leads to idgames by <how>
      Given the index of idgames is complete
      And the page about "Sunlust" leads to its upload on idgames by <how>
      When I import "Sunlust" from the Doom Wiki
      Then "Sunlust" has the idgames ID 18168
      And caco can fetch its file

      Examples:
        | how                                                             |
        | its ID there, 18168                                             |
        | its place in the archive, "levels/doom2/Ports/megawads/sunlust" |

    Scenario Outline: A page that <leads nowhere>
      Given a page about a WAD <leads nowhere>
      When I import the page
      Then the WAD is in my library, with everything else that the page says
      And caco can't fetch its file

      Examples:
        | leads nowhere                                                                   |
        | has no link to idgames                                                          |
        | links to a place in the archive that neither the index nor idgames itself knows |
