Feature: Recipes for building sourceports
  A recipe is a few lines of text that say where a sourceport's source code is, how to build it
  and what that takes. It goes wherever my library goes, so what was built on one machine can be
  built again on another, whatever system that has.

  Rule: caco comes with recipes for nyan-doom and uzdoom

    Scenario: Without a recipe of my own
      Given the "sourceports" folder of my data directory has nothing in it, or isn't there
      When I open the Sourceports tool
      Then these can be built:
        | sourceport | from                                      |
        | nyan-doom  | https://github.com/andrikpowell/nyan-doom |
        | uzdoom     | https://github.com/UZDoom/uzdoom          |

  Rule: A recipe of mine is added by its name, and replaces any other of that name
    My recipes are in ".toml" files in the "sourceports" folder of the data directory, one or
    more to a file.

    Scenario: A sourceport caco has no recipe for
      Given "woof.toml" is one of those files, and says:
        """
        [woof]
        repo = "https://github.com/fabiangreffrath/woof"
        binary = "woof"
        [woof.build]
        system = "cmake"
        generator = "Ninja"
        args = ["-DCMAKE_BUILD_TYPE=Release"]
        [woof.deps]
        arch = ["cmake", "ninja", "openal"]
        """
      When I open the Sourceports tool
      Then woof can be built as well as nyan-doom and uzdoom, and from any of its releases
      And on Arch, caco looks for those three packages first

    Scenario: What a recipe can say
      When I write a recipe of my own
      Then it can have these fields, of which it needs the first three:
        | field           | what it says                                                     |
        | repo            | the git repository that the source code is in                    |
        | binary          | what the sourceport's own executable is called                   |
        | build.system    | "cmake", which is the only one there is so far                   |
        | build.generator | what cmake builds with, such as "Ninja"                          |
        | build.args      | anything else to tell cmake                                      |
        | source_subdir   | which folder of the repository to build, if it isn't the top one |
        | patches         | files with changes to make to the source code                    |
        | ref             | the branch or tag to build, if it isn't the latest release       |
        | first_release   | the first release that is its own, and not an older project's    |
        | deps.arch       | the packages it needs, by their names on Arch                    |
        | deps.fedora     | the same on Fedora                                               |
        | deps.brew       | the same with Homebrew                                           |

    Scenario: Changing a recipe that caco comes with
      Given a recipe of mine for uzdoom says where its code is, its executable and "cmake", no more
      When I look at uzdoom in the Sourceports tool
      Then that is the whole recipe, with nothing filled in from caco's own
      And ZDoom's old 2.8.1 can be picked, as mine doesn't say which release was uzdoom's first
      And nyan-doom is still built as caco's own recipe says

    Scenario: A recipe that says which version to build
      Given my recipe for uzdoom has 'ref = "5.0.2"', and uzdoom isn't built
      When I look at uzdoom in the Sourceports tool
      Then 5.0.2 is picked, and not the latest release
      And I can still pick another, which doesn't change the recipe

    Scenario: The same name in two files of mine
      Given "a.toml" and "b.toml" both have a recipe for uzdoom
      When I look at uzdoom in the Sourceports tool
      Then it goes by the one in "b.toml", which comes last by name

    Scenario: A recipe for a sourceport caco knows nothing about
      Given I have built "my-own-doom", which caco knows nothing about, from a recipe of mine
      When I play "Scythe" with it
      Then my-own-doom starts with "scythe.wad" loaded
      And it is given nothing about folders, saves, complevels or profiles

  Rule: Patches are made to the source code as its project has it

    Scenario: Rebuilding with a patch of my own
      Given my recipe for uzdoom has "tweaks.patch", which is beside it in the "sourceports" folder
      And uzdoom has been built with it before
      When I rebuild uzdoom
      Then the patch is made to the project's own source code, and not on top of last time's

    Scenario Outline: A patch that <what is wrong with it>
      Given caco has built uzdoom, and my recipe has since had a patch added to it
      And that patch <what is wrong with it>
      When I rebuild uzdoom
      Then the tool says that it failed at "patch", and <what else it says>
      And WADs are still played with the build there was

      Examples:
        | what is wrong with it       | what else it says        |
        | isn't where the recipe says | where it looked for it   |
        | doesn't fit the source code | which file it didn't fit |

  Rule: A recipe file that caco can't make sense of stops building, and never playing

    Scenario Outline: A recipe file with <mistake>
      Given uzdoom is my default sourceport, and caco has built it
      And a recipe file of mine has <mistake>
      When I open the Sourceports tool
      Then it says what is wrong and in which file, and there is nothing to build
      But WADs are still played with the uzdoom that is built

      Examples:
        | mistake                                            |
        | a quote that is never closed                       |
        | a recipe with a "ref" for uzdoom, and nothing else |
        | a build system other than "cmake"                  |
        | a first release that isn't a version number        |

  Rule: Recipes go where my library goes, and builds stay behind

    Scenario: Taking my library to another machine
      Given I have a recipe for woof, and have built it on this machine
      When I copy the data directory to another machine, and open the Sourceports tool there
      Then woof is "not built", and can be built there
