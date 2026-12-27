import unittest, os, strutils

import nasher/launch
import nasher/utils/[options, target]

# The game is replaced with a script that writes each argument it receives on a
# line of its own, so these tests check the command line without needing NWN.
when not defined(Windows):
  suite "Issue #129: play, test, and serve use the installed user directory":
    var tmp: string

    setup:
      tmp = getTempDir() / "nasher-test-launch-" & $getCurrentProcessId()
      removeDir(tmp)
      createDir(tmp / "bin")
      createDir(tmp / "user dir")

      let fake = tmp / "bin" / "fakebin.sh"
      writeFile(fake, "#!/bin/sh\nprintf '%s\\n' \"$@\" > \"" &
                      (tmp / "args.txt") & "\"\n")
      setFilePermissions(fake, {fpUserRead, fpUserWrite, fpUserExec})

    teardown:
      removeDir(tmp)

    proc launchedArgs(opts: Options): seq[string] =
      launch(opts, Target(name: "demo", file: "demo.mod"))
      readFile(tmp / "args.txt").strip.splitLines

    test "test passes -userdirectory to the game":
      let opts = newOptions()
      opts["command"] = "test"
      opts["gameBin"] = tmp / "bin" / "fakebin.sh"
      opts["installDir"] = tmp / "user dir"
      check opts.launchedArgs ==
        @["-userdirectory", tmp / "user dir", "+TestNewModule", "demo"]

    test "play passes -userdirectory to the game":
      let opts = newOptions()
      opts["command"] = "play"
      opts["gameBin"] = tmp / "bin" / "fakebin.sh"
      opts["installDir"] = tmp / "user dir"
      check opts.launchedArgs ==
        @["-userdirectory", tmp / "user dir", "+LoadNewModule", "demo"]

    test "serve passes -userdirectory to the server":
      let opts = newOptions()
      opts["command"] = "serve"
      opts["serverBin"] = tmp / "bin" / "fakebin.sh"
      opts["installDir"] = tmp / "user dir"
      check opts.launchedArgs ==
        @["-userdirectory", tmp / "user dir", "-module", "demo"]

    test "A relative installDir is made absolute":
      let opts = newOptions()
      opts["command"] = "test"
      opts["gameBin"] = tmp / "bin" / "fakebin.sh"
      opts["installDir"] = "tests"
      check opts.launchedArgs ==
        @["-userdirectory", getCurrentDir() / "tests", "+TestNewModule", "demo"]

    test "NWN_HOME is used when installDir is not set":
      let
        opts = newOptions()
        oldHome = getEnv("NWN_HOME")
      opts["command"] = "test"
      opts["gameBin"] = tmp / "bin" / "fakebin.sh"
      putEnv("NWN_HOME", tmp / "user dir")
      defer:
        if oldHome.len > 0: putEnv("NWN_HOME", oldHome)
        else: delEnv("NWN_HOME")
      check opts.launchedArgs ==
        @["-userdirectory", tmp / "user dir", "+TestNewModule", "demo"]
