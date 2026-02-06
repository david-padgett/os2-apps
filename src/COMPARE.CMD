/*

   File        : Compare.Cmd
   Module      : Compare
   System      : Utility
   Description : Compares the contents of two text files.
   Modified    : 07/14/93 DWP Created.
   Notes       :

*/

/*

   Function    : main
   Description : The main entry point to the Compare program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/14/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   ttlArgs = argList(Parms)

   do i = 1 to ttlArgs

      parse pull arg.i

   end

   if (ttlArgs \= 2) then
      do

         say ''
         say 'Compare V1.0'
         say ''
         say '   Usage: Compare [<fileName1> <fileName2>]'
         say ''
         say '   Parameters:'
         say ''
         say '      fileName1 = The first of two files to be compared.'
         say '      fileName2 = The second of two files to be compared.'

      end
   else
      do

         result = CompareMain(arg.1, arg.2)

      end

return (result)

/*

   Function    : compareFiles
   Description : Compares two files.
   Inputs      : fileName1 = The first of two files to be compared.
                 fileName2 = The second of two files to be compared.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/14/93 DWP Initial coding.
   Notes       :

*/

CompareMain: procedure

   parse arg fileName1, fileName2

   result = 0
   fileName1CurrentLine = 0 
   getNewLine1flag = 1
   fileName2CurrentLine = 0
   getNewLine2Flag = 1

   do while (lines(fileName1) > 0 | lines(fileName2) > 0)

      if (lines(fileName1) = 0) then
         do

            line1 = ''
            getNewLine1Flag = 0

         end
      else
         do

            if (getNewLine1Flag = 1) then
               do

                  line1 = linein(fileName1)
                  fileName1CurrentLine = fileName1CurrentLine + 1

               end
 
         end

      if (lines(fileName2) = 0) then
         do

            line2 = ''
            getNewLine2Flag = 0

         end
      else
         do

            if (getNewLine2Flag = 1) then
               do

                  line2 = linein(fileName2)
                  fileName2CurrentLine = fileName2CurrentLine + 1

               end

         end

      select

         when (line1 < line2) then
            do

               say 'Unequal lines:'
               say '   ' || right(fileName1CurrentLine, 10) || ' ' || line1
               say '   ' || right(fileName2CurrentLine, 10) || ' ' || line2

               if (lines(fileName1) > 0) then
                  do

                     getNewLine2Flag = 0

                  end
               else
                  do

                     getNewLine2Flag = 1

                  end

               result = -1

            end

         when (line1 > line2) then
            do

               say 'Unequal lines:'
               say '   ' || right(fileName1CurrentLine, 10) || ' ' || line1
               say '   ' || right(fileName2CurrentLine, 10) || ' ' || line2

               if (lines(fileName2) > 0) then
                  do

                     getNewLine1Flag = 0

                  end
               else
                  do

                     getNewLine1Flag = 1

                  end

               result = -1

            end

         otherwise
            do

               getNewLine1Flag = 1
               getNewLine2Flag = 1

            end

      end  

   end 

   say ''
   say 'Total lines in "' || fileName1 || '" = ' || fileName1CurrentLine
   say 'Total lines in "' || fileName2 || '" = ' || fileName2CurrentLine

   if (result = 0) then
      do
 
         say 'The files are identical.'

      end
   else
      do

         say 'The files are different.'

      end

return (result)

/*

   Function    : CompareMain
   Description : The main entry point to the Compare Main module.
   Inputs      : fileName1 = The first of two files to be compared.
                 fileName2 = The second of two files to be compared.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/14/93 DWP Initial coding.
   Notes       :

*/

CompareMain: procedure

   parse arg fileName1, fileName2

   errMsg = stream(fileName1, 'C', 'OPEN READ')

   if (errMsg \= 'READY:') then
      do

         errMsg = 'Unable to open in read mode the file "' || fileName1 || '".'
         result = -1

      end
   else
      do

         errMsg = stream(fileName2, 'C', 'OPEN READ')

         if (errMsg \= 'READY:') then
            do

               errMsg = 'Unable to open in read mode the file "' || fileName2 || '".'
               result = -1

            end
         else
            do

               result = compareFiles(fileName1, fileName2)
               errMsg = stream(fileName2, 'C', 'CLOSE')

               if (errMsg \ 'READY:') then
                  do

                     errMsg = 'Unable to close the file "' || fileName2 || '".'
                     result = -1

                  end

            end

         errMsg = stream(fileName1, 'C', 'CLOSE')

         if (errMsg \ 'READY:') then
            do

               errMsg = 'Unable to close the file "' || fileName1 || '".'
               result = -1

            end

      end

   if (result \= 0) then
      do

         say errMsg

      end

return (result)

