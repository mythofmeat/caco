Feature: Setting up a mirror
  A mirror is my own store of WAD files, which any machine with my library can fetch from. caco
  comes with none. The Mirrors tool says what to do for each kind of store, does what it can by
  itself, and tries a mirror before it saves anything about it.

  Rule: Each kind of store is asked about only what caco can't work out by itself

    Scenario: Opening the Mirrors tool for the first time
      Given I have no mirrors
      When I open the Mirrors tool
      Then it asks "Where do you want to keep it?", and offers these:
        | store           | what it is                                                                    |
        | A Folder        | a folder on a NAS, an external drive, or anywhere else this machine can reach |
        | Gitea           | a package on a Gitea server                                                   |
        | WebDAV          | a folder on Nextcloud, on a NAS, or on a server of my own                     |
        | A Web Server    | a folder that something else fills, and a web server shares                   |
        | Copy of idgames | the archive itself, or part of it, which something else keeps up to date      |

    Scenario Outline: What "<store>" asks for
      When I choose "<store>" in the Mirrors tool
      Then it asks for <what>
      And it asks for a name, which is "<name>" unless that is taken, or I change it
      And caco <may upload or not>

      Examples:
        | store           | what                                                        | name    | may upload or not                        |
        | A Folder        | the folder                                                  | folder  | may upload to it, unless I turn that off |
        | Gitea           | the server, an owner, a package and a token                 | gitea   | may upload to it, unless I turn that off |
        | WebDAV          | an address, and a username and password if there is a login | webdav  | may upload to it, unless I turn that off |
        | A Web Server    | an address                                                  | web     | will only ever read from it              |
        | Copy of idgames | a folder or an address                                      | idgames | will only ever read from it              |

    Scenario: Where a package on Gitea is
      Given I have chosen "Gitea" in the Mirrors tool, and left the package as "doom-mirror"
      And I have typed the server 'https://git.example.org' and the owner 'doomer'
      When I press "Test It"
      Then caco tries "https://git.example.org/api/packages/doomer/generic/doom-mirror"

  Rule: A mirror is tried before it is saved

    Scenario Outline: Trying <what>
      Given I have filled in <what> as a mirror
      When I press "Test It"
      Then it says "<message>"
      And "Finish" takes the place of "Test It"

      Examples:
        | what                                       | message                                                                                          |
        | a folder that isn't there yet              | This folder isn't there yet. caco will create it when you finish.                                |
        | an empty folder                            | It answered. It's empty, so this will be a new mirror.                                           |
        | the folder of a mirror with 42 files on it | It answered, and holds 42 files.                                                                 |
        | a web server's address with no index there | It answered, but there is no index/index.json there. Is this the address of the mirror's folder? |

    Scenario: Finding out whether caco can upload
      Given I have filled in a folder that is there as a mirror, which caco may upload to
      When I press "Test It"
      Then caco writes a small file there, and takes it away again
      And it says "caco can write to it."

    Scenario Outline: A test that fails, when <what is wrong>
      Given I have filled in a mirror that caco may upload to, and <what is wrong>
      When I press "Test It"
      Then it says what went wrong, and to check <what to check>
      And it offers "Test Again" and "Add Anyway", and not "Finish"

      Examples:
        | what is wrong                           | what to check                                                            |
        | its server is down                      | the address, and that the server can be reached from this machine        |
        | its password for WebDAV is wrong        | the username and password                                                |
        | only half of its Gitea token was pasted | that the whole token was pasted, and that it may read and write packages |
        | Gitea knows of no such owner            | the owner                                                                |
        | I am not allowed to write to its folder | the folder's permissions                                                 |

    Scenario Outline: Changing <what> after a test has passed
      Given a mirror on WebDAV has passed its test
      When I change <what>
      Then what the test said about it is gone
      And "Test It" is back in place of "Finish"

      Examples:
        | what                    |
        | the address             |
        | the password            |
        | the name                |
        | whether caco may upload |

    Scenario: Adding a mirror that is down just now
      Given the test of "nas" has failed, because its server can't be reached
      When I press "Add Anyway"
      Then "nas" is saved as I filled it in
      And the status bar warns that it could not be read

  Rule: Finishing makes a new mirror ready, and leaves one that is in use as it is
    If caco may upload to a new mirror, it makes what that needs: the folder, whether here or on a
    WebDAV server, or the package on Gitea, and an index in it.

    Scenario: Finishing a mirror in a folder that isn't there yet
      Given "nas" has passed its test, with the folder "/mnt/nas/doom-mirror", which isn't there yet
      When I press "Finish"
      Then that folder is made, with an index in it that lists no files
      And "nas" is saved in "config.toml"
      And caco lists the WADs that could be uploaded to it, and waits for me to say so

    Scenario: Finishing a mirror that the desktop already uses
      Given there are 42 files on the mirror that the desktop has in "/mnt/nas/doom-mirror"
      When I finish setting up a mirror in the same folder on the laptop
      Then its index is as it was
      And what is on it can be fetched on the laptop too

  Rule: A mirror can be changed or given up at any time, and nothing on it is deleted

    Scenario: Changing where a mirror is
      Given my mirrors are "home" and "nas", in that order
      When I edit "home", give it another folder, and finish
      Then "home" is still the first of the two
      And what it holds is read from the other folder

    Scenario: Choosing which mirror is tried first
      Given my mirrors were "home" and "nas", in that order
      And I have pressed "Move Up" beside "nas"
      And both have the file of "Lonesome Road", which is not on this machine
      When I play "Lonesome Road"
      Then its file is fetched from "nas"

    Scenario: Giving up a mirror
      Given I have pressed "Remove" beside "home"
      And caco has said that it won't be able to get 3 WADs from it any more
      When I press "Stop Using It"
      Then "home" is gone from the Mirrors tool, and from "config.toml"
      And every file on it stays where it is

  Rule: A mirror can be written into "config.toml" by hand, and caco says so if it can't use it

    Scenario: Adding a mirror by hand while caco is running
      Given I have written this into "config.toml":
        """toml
        [[mirrors]]
        name      = "home"
        url       = "https://files.example.org/doom"
        username  = "doom"
        token_env = "CACO_MIRROR_TOKEN"
        write     = true
        """
      When I press Ctrl+R
      Then every mirror that I have is read again, and "home" for the first time
      And "home" is in the Mirrors tool, where it can be changed like any other

    Scenario Outline: A mirror with <mistake>
      Given "config.toml" has a mirror called "home", and then one called "<name>", with <mistake>
      When caco starts
      Then the status bar warns "Could not read mirror <name>: <why>"
      And caco can fetch what is on the first of them all the same

      Examples:
        | name | mistake                                | why                                                            |
        | nas  | both a "url" and a "path"              | set either a URL or a path, not both                           |
        | nas  | neither a "url" nor a "path"           | set a URL or a path                                            |
        | nas  | the url "ftp://files.example.org/doom" | ftp://files.example.org/doom is not an http:// or https:// URL |
        | nas  | the path "doom-mirror"                 | doom-mirror is not an absolute path                            |
        | nas  | the layout "idgmaes"                   | its layout is "idgmaes", which is neither "caco" nor "idgames" |
        | home | the name of the one before it          | another mirror has the same name                               |
