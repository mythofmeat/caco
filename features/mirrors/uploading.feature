Feature: Putting files on a mirror
  A mirror fills up as I play. Whenever caco gets hold of a file that it couldn't get again, it
  offers to put a copy on a mirror, and what was here before the mirror was can go there in one go.

  Rule: A file that caco can't fetch again is offered to my mirrors, once I am free to answer

    Scenario: Linking a file by hand
      Given I have a mirror called "home", which caco may upload to
      And I have played "Lonesome Road", and the "WAD Unavailable" dialog has opened
      When I link "~/Downloads/lonesome-road.zip" there
      Then "Lonesome Road" is launched
      And the "Keep a Copy on Your Mirror?" dialog opens once I have closed the game

    Scenario Outline: Getting a file by <means>
      Given I have a mirror called "home", which caco may upload to
      When I <do this>
      Then the "Keep a Copy on Your Mirror?" dialog opens, once nothing else is open or running

      Examples:
        | means                        | do this                                                     |
        | downloading it in my browser | link the download that caco has noticed for "Lonesome Road" |
        | importing it                 | import "~/Downloads/lonesome-road.zip"                      |

    Scenario Outline: A file that isn't offered, because <of this>
      Given caco has linked a file to a WAD, and <of this>
      When I am free to answer
      Then nothing is asked about it

      Examples:
        | of this                                 |
        | the WAD is on idgames as well           |
        | that very file is on "home" already     |
        | caco may upload to none of my mirrors   |
        | I have moved the WAD to the Trash since |

    Scenario: More than one mirror
      Given caco may upload to "home" and "nas", and only read from "web"
      When the "Keep a Copy on Your Mirror?" dialog opens
      Then it offers "Upload to home" and "Upload to nas", and nothing for "web"
      And the file goes only to the one I choose

    Scenario: Not now
      Given the "Keep a Copy on Your Mirror?" dialog is open for "Lonesome Road"
      When I press "Not Now"
      Then nothing is uploaded
      And "Lonesome Road" is among what the Mirrors tool offers to upload

  Rule: Once a file is on a mirror, caco can fetch it again

    Scenario: Uploading a file
      Given the "Keep a Copy on Your Mirror?" dialog is open for "Lonesome Road"
      When I press "Upload to home"
      Then the status bar says "Uploaded lonesome-road.zip to home."
      And "Lonesome Road" is a WAD that caco can fetch from then on

    Scenario: A WAD that is on idgames, from the Edit dialog
      Given "Scythe" is in my library, from idgames
      And the file of "Scythe" is on this machine, and not on "home"
      When I press "Upload to home" in its Edit dialog
      Then its file is uploaded to "home", and the dialog stays open

    Scenario: The desktop got there first
      Given I have uploaded "lonesome-road.zip" to "home" from the desktop
      And the laptop has the same file, and hasn't read "home" since
      When I upload it from the laptop
      Then it isn't sent a second time
      And the status bar says "home already has lonesome-road.zip."

  Rule: Filling a mirror shows what would go before anything does

    Scenario: What is worth uploading
      Given caco may upload to "home", and these are in my library:
        | WAD           | its file                        |
        | Lonesome Road | is here                         |
        | My House      | is here, and on my other mirror |
        | Sunlust       | is here, and on idgames         |
        | Eviternity    | is here, and on "home"          |
        | The Warrens   | isn't here                      |
      When I press "Upload 2 WADs" beside "home" in the Mirrors tool
      Then it lists "Lonesome Road", and "My House" for a second copy
      And nothing goes until I press "Upload 2 to home"

  Rule: A long upload goes on by itself, and each WAD in it succeeds or fails on its own

    Scenario: Closing the Mirrors tool halfway
      Given 12 WADs are being uploaded to "home"
      When I close the Mirrors tool
      Then the uploads go on, and the status bar says how many are done
      And "See the Upload" in the Mirrors tool goes back to them

    Scenario: Stopping halfway
      Given 12 WADs are being uploaded to "home", and the third of them is on its way
      When I press "Stop"
      Then the third is finished, and the fourth isn't started
      And the status bar says "Stopped after uploading 3 WADs to home."

    Scenario: One WAD that won't go
      Given I have pressed "Upload 3 to home", and the file of "My House" has been deleted
      When the uploads are over, with the Mirrors tool still showing them
      Then the other two are on "home"
      And the status bar warns "Uploaded 2 WADs to home. 1 WAD did not make it: see Mirrors."
      And the Mirrors tool says that it was "My House", and why

  Rule: caco writes to a mirror only when it could read it first
    The index is the only list of what a mirror has, and there is nothing to make another from.

    Scenario Outline: Uploading to a mirror <that can't be read>
      Given "home" is a mirror <that can't be read>
      When I upload "lonesome-road.zip" to it
      Then the status bar says that the upload failed, and why
      And nothing is written to "home", or made where it would be

      Examples:
        | that can't be read              |
        | on a drive that isn't mounted   |
        | with an index from a newer caco |
        | with an index that isn't JSON   |

  Rule: Where an index can only be replaced by deleting it, the new one is stored beside it first

    Scenario: Cut off while replacing the index
      Given "gitea" is on a server that won't write over a file, as Gitea won't
      And caco was cut off between deleting the old index and putting the new one in its place
      When another machine reads "gitea"
      Then it finds the whole of the new index as "index/index.json.new"
      And the next upload puts "index/index.json" back
