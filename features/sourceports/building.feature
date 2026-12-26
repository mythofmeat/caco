Feature: Building a sourceport from its source code
  Hardly any system has a package for nyan-doom or uzdoom. The Sourceports tool downloads the
  source code of either, compiles it, and keeps what comes out to itself, so that caco can play
  with it on a machine where neither is installed.

  Rule: What caco builds is for caco alone, and is used ahead of an installed one of its name

    Scenario: Building one that isn't on this machine
      Given uzdoom is my default sourceport, and isn't on this machine
      When I build it in the Sourceports tool
      Then the tool says "Built uzdoom." when it is done
      And WADs are played with that build
      And nothing on this machine has changed outside caco's cache

    Scenario: Building one that is installed as well
      Given nyan-doom is my default sourceport, and is installed on this machine
      When I build nyan-doom in the Sourceports tool
      Then WADs are played with the one that caco built
      And the installed one is as it was

    Scenario: Making a build the default
      Given nyan-doom is my default sourceport, and caco has built uzdoom
      When I press "Use as Default" for uzdoom in the Sourceports tool
      Then the tool says "uzdoom is now the default sourceport."
      And a WAD with nothing said about its sourceport is played with uzdoom from then on

    Scenario: A build that has gone with the cache
      Given nyan-doom is my default sourceport, built by caco and installed as well
      And I have since deleted caco's cache
      When I play "Scythe"
      Then it is played with the installed nyan-doom

  Rule: What a build needs is looked for before anything is downloaded

    Scenario Outline: Getting what is missing on <system>
      Given neither ninja nor OpenAL's headers are installed on <system>
      When I look at uzdoom in the Sourceports tool
      Then it gives me "<command>" to copy, and doesn't run it

      Examples:
        | system             | command                                        |
        | Arch               | sudo pacman -S --needed ninja openal           |
        | EndeavourOS        | sudo pacman -S --needed ninja openal           |
        | Fedora             | sudo dnf install ninja-build openal-soft-devel |
        | Fedora Asahi Remix | sudo dnf install ninja-build openal-soft-devel |
        | macOS              | brew install ninja openal-soft                 |

    Scenario Outline: Building uzdoom without <what>
      caco can't tell a library that is needed from one that is only nice to have, so it leaves
      that for the build to find out.

      Given caco is running on Arch Linux, and <what> isn't installed
      When I look at uzdoom in the Sourceports tool
      Then it says "<message>"
      And "Build" <can or can't> be pressed

      Examples:
        | what      | message                                         | can or can't |
        | ninja     | Missing build tools: ninja                      | can't        |
        | waylandpp | Not installed: waylandpp. Some may be optional. | can          |

    Scenario: A system caco has no package names for
      Given caco is running on Debian, and cmake isn't installed
      When I look at uzdoom in the Sourceports tool
      Then it says that cmake is missing
      And it says which systems it knows the packages of, and gives no command

  Rule: A build is shown as it goes, and the one thing to do about it is to stop it

    Scenario: Watching a build
      When I build uzdoom in the Sourceports tool
      Then the tool says which step it is at: "fetch", "configure", "compile" and then "install"
      And it shows what the build prints, as it prints it
      And its only button is "Stop Build"

  Rule: The last build that worked is left alone until the new one has compiled

    Scenario: A build that fails
      Given caco has built uzdoom, and WADs are played with that
      When I rebuild it, and it doesn't compile
      Then the tool says that it failed at "compile", and the last of what the compiler said
      And WADs are still played with the build there was

    Scenario: A build that I stop
      Given caco has built uzdoom, and is rebuilding it
      When I press "Stop Build" while it is still compiling
      Then the tool ends up saying that the build was cancelled
      And WADs are still played with the build there was

    Scenario: Building from scratch
      Given uzdoom goes on failing to build because of what earlier builds have left behind
      When I tick "Build from scratch", and build it
      Then its source code is downloaded again, and nothing from an earlier build is used

  Rule: Removing a build deletes what caco built, and nothing else

    Scenario: Removing a build
      Given nyan-doom is my default sourceport, built by caco and installed as well
      When I press "Remove" for nyan-doom in the Sourceports tool
      Then the tool says "Removed nyan-doom."
      And WADs are played with the installed one

    Scenario: Removing one of two builds
      Given caco has built uzdoom 5.0.3, and 5.0.2 since
      When I press "Remove" for uzdoom in the Sourceports tool
      Then it is 5.0.2 that is deleted
      And WADs are played with 5.0.3 again

    Scenario: A folder that caco didn't make
      Each build has a "caco-sourceport.toml" in its folder, which says what it is.

      Given caco has built no uzdoom, and there is one of my own in the folder its builds go in
      And that one has no "caco-sourceport.toml"
      When I look at uzdoom in the Sourceports tool
      Then it says "Not built yet."
      And there is no "Remove" for the one that is mine
