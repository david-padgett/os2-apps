/*

   File        : HexDump.Cmd
   Module      : Utility
   System      : REXX
   Description : Displays a hex dump of a data block.
   Modified    : 09/01/93 DWP Created.
   Notes       :

*/

/*

   Function    : hexDump
   Description : Displays a block of data in a formatted hex dump.
   Inputs      : dataBlock              = The block of data to display.
                 excludedCharactersList = A list of characters that should not be displayed in the character portion of the dump.
                 displayOffsetFlag      = A flag indicating whether or not offset information should be displayed at the beginning
                                          of the line.
                 startingColumn         = The first column of each line in which data will be displayed.
                 outputFileName         = The name of the file in which to place the dump information.  If no output file is
                                          specified, the data will be displayed on the screen.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 09/01/93 DWP Initial coding.
   Notes       :

*/

hexDump:

   parse arg dataBlock, excludedCharactersList, displayOffsetFlag, startingColumn, outputFileName

   j = 1
   hexStr = ''
   charStr = ''

   do i = 1 to length(dataBlock)

      hexStr = hexStr || c2x(substr(dataBlock, i, 1)) || ' '

      if (pos(substr(dataBlock, i, 1), excludedCharactersList) = 0) then
         do

            charStr = charStr || substr(dataBlock, i, 1)

         end
      else
         do

            charStr = charStr || ' '

         end

      if (i / 16 = i % 16 | i = length(dataBlock)) then
         do

            if (displayOffsetFlag = 1) then
               do

                  str = left('', startingColumn - 1) || right(j - 1, 5) || ': ' || left(hexStr, 48) || ' ' || charStr

               end
            else
               do

                  str = left('', startingColumn - 1) || left(hexStr, 48) || ' ' || charStr

               end

            if (length(outputFileName) = 0) then
               do

                  say str

               end
            else
               do

                  call lineout outputFileName, str

               end

            j = j + 16
            hexStr = ''
            charStr = ''

         end

   end

return (0)

