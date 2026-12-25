Feature: A WAD that comes in a zip
  Most zips only carry a WAD and its text file, and no sourceport can be relied on to look inside
  one. Others are what a ZDoom-family sourceport plays whole, with sounds and definitions in them.
  caco tells the two apart by what is in them, whatever they are called.

  Rule: A zip that only wraps files a sourceport loads is handed over as those files

    Scenario Outline: A zip holding <what>
      Given the file of "My House" is "myhouse.zip", holding <what>
      When I play "My House"
      Then the sourceport is given "<file>", unpacked from the zip
      And it isn't given the zip

      Examples:
        | what                                                | file        |
        | "myhouse.pk3" and "readme.txt"                      | myhouse.pk3 |
        | a folder with "myhouse.wad" and "myhouse.txt" in it | myhouse.wad |
        | "myhouse.wad", some screenshots and a demo          | myhouse.wad |
        | "myhouse.wad", and what a Mac adds in "__MACOSX"    | myhouse.wad |

  Rule: Any other archive is handed over whole
    A ZDoom-family sourceport reads more out of an archive than the WADs in it, such as sounds,
    definitions and single maps. At any sign of that, the archive is what is played.

    Scenario Outline: A zip with <something else> beside its WAD
      Given the file of "My House" is "myhouse.zip", holding "myhouse.wad" and <something else>
      When I play "My House"
      Then the sourceport is given "myhouse.zip" itself

      Examples:
        | something else                      |
        | "mapinfo.txt", which is no readme   |
        | a "sounds" folder with sounds in it |
        | a "maps" folder with maps in it     |
        | "music.mid"                         |
        | another zip                         |

    Scenario Outline: "<file>", which <why>
      Given the file of "My House" is "<file>", which <why>
      When I play "My House"
      Then the sourceport is given "<file>" itself

      Examples:
        | file        | why                              |
        | myhouse.zip | has a password                   |
        | myhouse.7z  | is a kind that caco doesn't open |

  Rule: Several files in a zip load by name, whatever order the zip has them in, and patches last

    Scenario Outline: A pack of WADs and patches, under <sourceport>
      Given the file of "Sunlust" is a zip holding these, in this order:
        | zz.bex        |
        | music.WAD     |
        | maps.deh      |
        | extra/Map.wad |
        | a_res.wad     |
      And "Sunlust" is set to be played with <sourceport>
      When I play "Sunlust"
      Then <sourceport> is given a_res.wad, Map.wad and then music.WAD, with "-file"
      And it is given maps.deh and then zz.bex, <how>

      Examples:
        | sourceport | how                              |
        | nyan-doom  | with "-deh"                      |
        | uzdoom     | with "-file" too, after the WADs |

  Rule: What is unpacked is only a spare copy, and is tidied away once the zip has gone

    Scenario Outline: What was unpacked, once "<WAD>" <what has happened>
      Given I have played "<WAD>" from a zip
      And "<WAD>" <what has happened>
      When caco starts
      Then what was unpacked from that zip is gone from the cache

      Examples:
        | WAD      | what has happened                            |
        | Sunlust  | has had its file deleted in the Storage tool |
        | My House | has had its file deleted, and not by caco    |
        | Scythe   | has been put in the Trash                    |

    Scenario: What was unpacked has been tidied away
      Given I have played "Sunlust" from "sunlust.zip"
      And some of what was unpacked from it has been deleted from the cache
      When I play "Sunlust"
      Then it is unpacked again, whole, and "Sunlust" is launched

  Rule: A zip that can't be unpacked isn't played
    A file in a zip can have a name that points outside the folder it is unpacked into. Nothing is
    ever written there.

    Scenario Outline: A zip that <problem>
      Given the file of "Sunlust" is a zip that <problem>
      When I play "Sunlust"
      Then nothing is launched
      And the status bar says that it couldn't be unpacked, and why
      And nothing that was in the zip is left in the cache, or anywhere else outside it

      Examples:
        | problem                                     |
        | there is no room to unpack                  |
        | has a file called "../../sunlust.wad" in it |
