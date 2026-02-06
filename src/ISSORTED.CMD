/*

   File        : isSorted.Cmd
   Module      : IsSorted
   System      : Utility
   Description : Determines whether or not an ASCII text file is in sorted order.
   Modified    : 07/09/93 DWP Created.
   Notes       :

*/

/*

   Function    : main
   Description : The main entry point to the IsSorted program.
   Inputs      : Parms = A list of parameters entered during the invocation of the program.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/09/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   ttlArgs = argList(Parms)

   if (ttlArgs = 0) then
      do

         say ''
         say 'isSorted Version 1.0.0'
         say ''
         say '   Usage: isSorted {<fileName> [<keyStartPosition> [<keyLength>]]}'
         say ''
         say '   Parameters:'
         say ''
         say '      fileName         = The name of the file to inspect.'
         say '      keyStartPosition = The starting position of the key (default = 1).'
         say '      keyLength        = The length of the key (default = 0, entire line).'

      end
   else
      do

         do i = 1 to ttlArgs

            parse pull arg.i

         end

         if (ttlArgs < 3) then
            do

               arg.3 = 0

               if (ttlArgs < 2) then
                  do

                     arg.2 = 1

                  end

            end

         result = isSorted(arg.1, arg.2, arg.3)

         select

            when (result = 0) then
               do

                  say 'The file is in sorted order.'

               end

            when (result = -1) then
               do

                  say 'An error occurred during processing.'

               end

            otherwise
               do

                  say 'The file is not in sorted order, starting at line ' || result || '.'

               end

         end

      end

return (result)

/*

   Function    : isSorted
   Description : Determines whether or not an ASCII text file is in sorted order.
   Inputs      : fileName         = The name of the ASCII text file to examine.
                 keyStartPosition = The starting position of the key.
                 keyLength        = The length of the key.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : A value of zero if the file is in sorted order, a value of 1 if the file is not 
                 in sorted order, or a value of -1 if an error occurred during processing.
   Modified    : 07/09/93 DWP Initial coding.
   Notes       :

*/

isSorted: procedure

   parse arg fileName, keyStartPosition, keyLength

   errMsg = stream(fileName, 'C', 'OPEN READ')

   if (errMsg \= 'READY:') then
      do

         result = -1

      end
   else
      do

         result = 0
         currentLine = ''
         currentLineNumber = 0

         do while (lines(fileName) > 0)

            previousLine = currentLine
            currentLine = linein(fileName)
            currentLineNumber = currentLineNumber + 1
 
            if (keyLength = 0) then
               do

                  currentLine = substr(currentLine, keyStartPosition)

               end
            else
               do

                  currentLine = substr(currentLine, keyStartPosition, keyLength)

               end

            if (previousLine > currentLine) then
               do

                  result = currentLineNumber
                  leave

               end

         end

         errMsg = stream(fileName, 'C', 'CLOSE')

         if (errMsg \= 'READY:') then
            do
 
               result = -1

            end

      end

return (result)

