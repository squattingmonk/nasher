# begin Nimble config (version 2)
when withDir(thisDir(), system.fileExists("nimble.paths")):
  include "nimble.paths"
# end Nimble config

# Print floats with the shortest text that reads back as the same value
# instead of C's %.16g, so truncateFloats' rounded values (95.9779) are
# written as rounded rather than as 95.97790000000001.
--define:nimPreviewFloatRoundtrip
