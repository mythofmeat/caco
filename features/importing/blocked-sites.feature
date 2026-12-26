Feature: Sites that only let a browser in
  idgames, the Doom Wiki and Doomworld are each behind a service that can ask a visitor to prove
  that they have a browser. A browser does it unnoticed, and caco can't do it at all. It can be
  one site today and another tomorrow, so caco says which one it was, and does without it.

  Rule: A challenge is told from an answer, and from any other refusal

    Scenario Outline: An answer with the status <status> and <header>
      When a site answers with the status <status> and <header>
      Then caco takes it for <what>

      Examples:
        | status | header                                    | what                        |
        |    403 | the header "cf-mitigated: challenge"      | a challenge from Cloudflare |
        |    503 | the header "cf-mitigated: challenge"      | a challenge from Cloudflare |
        |    202 | the header "x-amzn-waf-action: challenge" | a challenge from AWS WAF    |
        |    405 | the header "x-amzn-waf-action: captcha"   | a challenge from AWS WAF    |
        |    403 | neither of those headers                  | a refusal, and no challenge |
        |    200 | the header "server: cloudflare"           | what was asked for          |

  Rule: caco says which site turned it away, and what there is to do about it

    Scenario Outline: "<site>" turns caco away when I <do this>
      Given "<site>" answers with a challenge from Cloudflare
      When I <do this>
      Then caco says "<site> blocked the request (Cloudflare challenge)."
      And it says that trying again may not help, and to add the WAD from a link or a file instead

      Examples:
        | site      | do this                                      |
        | Doom Wiki | search the Doom Wiki for 'scythe'            |
        | Doomworld | import the thread of "Lonesome Road"         |
        | idgames   | search idgames, when there is no index of it |

    Scenario: A search with an earlier one still on the screen
      Given the results of a search of the Doom Wiki are on the screen
      When I search it for 'scythe', and it turns caco away
      Then the reason is given in place of the results, which are gone
      And nothing says "No results"

    Scenario: A page that isn't the thread
      Given Doomworld answers with a challenge, on a page called "Just a moment..."
      When I import the thread of "Lonesome Road"
      Then the import fails, and there is no "Just a moment..." in my library
      And the address of the thread is still in the form

  Rule: Only what can't be done without the site stops

    Scenario Outline: With <site> turning caco away, I <do this>
      Given <site> answers everything with a challenge
      When I <do this>
      Then <this happens>

      Examples:
        | site                            | do this                                                                  | this happens                                                    |
        | the Doom Wiki                   | import "Sunlust" from idgames                                            | "Sunlust" is in my library, with what idgames says about it     |
        | idgames itself                  | search idgames, with a complete index                                    | the results are the same as ever, and nothing is said about it  |
        | idgames itself                  | play "Sunlust", which I imported from idgames, and whose file isn't here | its file is downloaded from a public mirror, and it is launched |
        | the public mirror I have chosen | play "Sunlust", whose file isn't here                                    | its file is downloaded from the next mirror, and it is launched |

    Scenario: Enriching a library while the Doom Wiki turns caco away
      Given the Doom Wiki answers everything with a challenge
      When I press "Enrich Library" in the Enrich tool
      Then the Doom Wiki is asked once, and not again
      And every WAD with a file on this machine is still gone over
      And the report says that the wiki turned caco away, and how many WADs it couldn't check there

  Rule: Where I haven't asked a site for anything, the status bar says nothing about it

    Scenario Outline: A challenge while caco <does this by itself>
      Given <site> answers everything with a challenge
      When caco <does this by itself>
      Then the status bar says nothing about it
      And <this is what I get>

      Examples:
        | site           | does this by itself                            | this is what I get                              |
        | the Doom Wiki  | looks up a WAD I have just imported            | the WAD has what its own source says about it   |
        | the Doom Wiki  | looks for a picture of a WAD with no file here | the WAD has a plain hatched tile                |
        | idgames itself | updates its index of idgames as it starts      | the index is made from the archive's text files |
