Feature: Passwords and tokens for mirrors
  A server may want to know who is asking. What I give caco for that is kept apart from everything
  else that it saves, because the data directory is meant to be copied, synced or kept in git, and
  a token in there would go wherever it does.

  Rule: A saved token is in a file of its own, which only I can read

    Scenario: Saving a token
      Given I have filled in "gitea" in the Mirrors tool, with its token, and it has passed its test
      When I press "Finish"
      Then the token is in "mirror-tokens.toml", under the name "gitea"
      And nobody else who uses this machine can read that file
      And there is nothing of the token in the data directory, "config.toml" included

    Scenario: A data directory that is a git repository
      Given I have started caco with CACO_HOME set to "/srv/doom", which is a git repository
      When I save a token for "gitea"
      Then it goes beside that folder and not in it, in "/srv/doom.mirror-tokens.toml"

    Scenario: A token file that others can read
      Given "mirror-tokens.toml" has a token for "nas", and anybody on this machine can read it
      When I save a token for "gitea"
      Then the file has both tokens in it, and only I can read it

    Scenario: A library that has come without its tokens
      Given the laptop has a copy of the desktop's data directory, with "gitea" among the mirrors
      And "gitea" can't be read without a token
      When caco starts on the laptop
      Then the status bar warns that "gitea" needs a token, which the Mirrors tool can save

  Rule: A token in an environment variable is used before a saved one

    Scenario Outline: CACO_MIRROR_TOKEN is <state>
      Given "gitea" is set to read its token from CACO_MIRROR_TOKEN
      And a token is saved for "gitea" as well
      And CACO_MIRROR_TOKEN is <state>
      When caco reads "gitea"
      Then it uses <which>

      Examples:
        | state   | which                     |
        | set     | the token in the variable |
        | empty   | the saved token           |
        | not set | the saved token           |

    Scenario: Saving no token at all
      Given I have filled in "gitea" with the variable CACO_MIRROR_TOKEN, and no token
      When I finish setting it up
      Then "config.toml" has the name of the variable
      And what is in the variable is saved nowhere

  Rule: With a username, a token is a password
    Gitea takes a token by itself. The usual WebDAV servers want a username and a password, and
    turn a token away.

    Scenario Outline: What a server is sent when a mirror has <what>
      Given I have given a mirror <what>
      When caco asks its server for anything
      Then the request has <header>

      Examples:
        | what                      | header                                                    |
        | only a token              | "Authorization: Bearer", with the token                   |
        | a username and a password | "Authorization: Basic", with both                         |
        | only a username           | "Authorization: Basic", with the username and no password |
        | neither                   | no "Authorization"                                        |

  Rule: A saved token stays until I replace it, or say to forget it

    Scenario: Editing a mirror without typing its token again
      Given a token is saved for "gitea"
      When I change the package of "gitea", leave "Token" blank, and finish
      Then the token that was saved is used for the new package

    Scenario: Renaming a mirror that has a token
      Given a token is saved for "gitea"
      When I change its name to "work" in the Mirrors tool, and finish
      Then the token is saved under the name "work", and not under "gitea"

    Scenario Outline: Forgetting a token, when I <do this>
      Given a token is saved for "gitea"
      When I <do this>
      Then there is no token for it in "mirror-tokens.toml"

      Examples:
        | do this                                                 |
        | edit "gitea", press "Forget the Saved One", and save it |
        | stop using "gitea"                                      |

  Rule: When a server says no, I am told whether a token is missing or wrong

    Scenario Outline: A server that says no, when <what caco has>
      Given "gitea" can't be read without a token, and <what caco has>
      When caco starts
      Then the status bar warns "Could not read mirror gitea: HTTP 401 Unauthorized: <why>"

      Examples:
        | what caco has                                    | why                                                  |
        | caco has none                                    | it needs a token or password, which Mirrors can save |
        | the variable for it, CACO_MIRROR_TOKEN, is empty | CACO_MIRROR_TOKEN is not set                         |
        | the saved one has been revoked                   | it refused the token or password                     |
