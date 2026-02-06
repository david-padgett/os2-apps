/*

   File        : SortFile.Cmd
   Module      : SortFile
   System      : Utility
   Description : Creates sorted versions of data files.
   Modified    : 11/10/93 DWP Created.
   Notes       :

*/

/*

   Function    : main
   Description : The main entry point to the SortFile program.
   Inputs      : Parms = A list of parameters entered during the invocation of the program.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 11/10/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   answer = 0
   ttlArgs = argList(Parms)

   if (ttlArgs = 0) then
      do

         answer = 1
 
      end
   else
      do

         inputFileName = ''
         outputFileName = ''
         keyStartPosition = 1
         keyLength = 0
         recordLength = 0
         removeDuplicateKeysFlag = 0

         /*

            Scan the command line.

         */

         do i = 1 to ttlArgs

            parse pull str

            select

               when (left(str, 1) = '/') then
                  do

                     select

                        when (translate(substr(str, 2, 1)) = 'S') then
                           do

                              keyStartPosition = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'L') then
                           do

                              keyLength = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'R') then
                           do

                              recordLength = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'X') then
                           do

                              removeDuplicateKeysFlag = 1

                           end

                        otherwise
                           do

                              answer = 2

                           end

                     end

                  end

               otherwise
                  do

                     if (length(inputFileName) = 0) then
                        do

                           inputFileName = str

                        end
                     else
                        do

                           if (length(outputFileName) = 0) then
                              do

                                 outputFileName = str

                              end
                           else
                              do

                                 answer = 3

                              end

                        end

                  end

            end

         end

      end

   /*

      If no errors occurred during processing of the command line, then attempt to sort the specified file.  Display the help
      screen if the command line was invalid.

   */

   if (answer = 0 & length(inputFileName) > 0 & length(outputFileName) > 0) then
      do

         answer = sortFile(inputFileName, outputFileName, keyStartPosition, keyLength, recordLength, removeDuplicateKeysFlag)

      end
   else
      do

         call displayHelpScreen

      end

return (answer)

/*

   Function    : sortFile
   Description : Sorts the specified file.
   Inputs      : fileName         = The name of the ASCII text file to examine.
                 keyStartPosition = The starting position of the key.
                 keyLength        = The length of the key.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 11/10/93 DWP Initial coding.
   Notes       :

*/

sortFile: procedure

   parse arg inputFileName, outputFileName, keyStartPosition, keyLength, recordLength, removeDuplicateKeysFlag

   answer = 0

   /*

      Open the input and output files.  Exit if an error occurs.

   */

   if (stream(inputFileName, 'C', 'OPEN READ') \= 'READY:') then
      do

         answer = 4

      end
   else
      do

         if (stream(outputFileName, 'C', 'OPEN') \= 'READY:') then
            do

               answer = 5

            end
         else
            do

               /*

                  Load the records, sort them, and then write them out.

               */

               totalRecords = loadInputFile(inputFileName, recordLength)
               call heapSort totalRecords, keyStartPosition, keyLength
               call writeOutputFile outputFileName, totalRecords, keyStartPosition, keyLength, recordLength, removeDuplicateKeysFlag

               /*

                  Close the output file.

               */

               if (stream(outputFileName, 'C', 'CLOSE') \= 'READY:') then
                  do

                     answer = 6

                  end

            end

         /*

            Close the input file.

         */

         if (stream(inputFileName, 'C', 'CLOSE') \= 'READY:') then
            do

               answer = 7

            end

      end

return (answer)

/*

   Function    : loadInputFile
   Description : Loads the specified input file, and places its contents on the current REXX queue.
   Inputs      : inputFileName = The name of the input file.
                 recordLength  = The length, in bytes, of each record in the input file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The total number of records pushed on the current REXX queue.
   Modified    : 11/10/93 DWP Initial coding.
   Notes       :

*/

loadInputFile: procedure

   parse arg inputFileName, recordLength

   answer = 0

   /*

      Read each of the lines/records in the input file, then place it in the current REXX queue.

   */

   do while (chars(inputFileName) > 0)

      if (recordLength = 0) then
         do

            push linein(inputFileName)

         end
      else
         do

            push charin(inputFileName,, recordLength)

         end

      answer = answer + 1

   end

return (answer)

/*

   Procedure   : writeOutputFile
   Description : Writes the contents of the current REXX queue to the specified output file.
   Inputs      : outputFileName          = The name of the file to write data to.
                 totalRecords            = The total number of records on the current REXX queue.
                 keyStartPosition        = The starting position of each key contained in the records on the current REXX queue.
                 keyLength               = The length of each key contained in the records on the current REXX queue.
                 recordLength            = The length of each record on the current REXX queue.
                 removeDuplicateKeysFlag = A flag indicating whether or not records with duplicate keys will be saved in the
                                           output file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Nothing.
   Modified    : 11/10/93 DWP Initial coding.
   Notes       :

*/

writeOutputFile: procedure

   parse arg outputFileName, totalRecords, keyStartPosition, keyLength, recordLength, removeDuplicateKeysFlag

   previousRec = ''

   /*

      Retrieve the records from the current REXX queue and place it in the output file.

   */

   do totalRecords

      writeFlag = 1
      parse pull currentRec

      /*

         If duplicate keys are to be removed, then determine if a duplicate key has been encountered.

      */

      if (removeDuplicateKeysFlag = 1) then
         do

            if (keyLength = 0) then
               do

                  writeFlag = \(substr(currentRec, keyStartPosition) = substr(previousRec, keyStartPosition))

               end
            else
               do

                  writeFlag = \(substr(currentRec, keyStartPosition, keyLength) = substr(previousRec, keyStartPosition, keyLength))

               end

            previousRec = currentRec

         end

      /*

         Write out the line/record.

      */

      if (writeFlag = 1) then
         do

            if (recordLength = 0) then
               do

                  call lineout outputFileName, currentRec

               end
            else
               do

                  call charout outputFileName, currentRec

               end

         end

   end

return

/*

   Procedure   : displayHelpScreen
   Description : Displays the help screen.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Nothing.
   Modified    : 11/10/93 DWP Initial coding.
   Notes       :

*/

displayHelpScreen: procedure

   say ''
   say 'SortFile V1.0'
   say ''
   say '   Usage: SortFile {[/](S | L | R | X)} <inputFileName> [<outputFileName>]'
   say ''
   say '   Parameters:'
   say ''
   say '      inputFileName  = The name of the file to sort.'
   say '      outputFileName = The name of the sorted file.'
   say ''
   say '   Switches:'
   say ''
   say '      S = Starting position of key (default is 1).'
   say '      L = Length of key (default is entire record).'
   say '      R = Length of record (default is end of line).'
   say '      X = Exclude records with duplicate keys (default is no).'

return

/*

   Function    : privateHeapSort
   Description : This function is private, and should be used only by the function heapSort().
   Inputs      : firstRecord      = The lower bounds of privateSortList.
                 lastRecord       = The upper bounds of privateSortList.
                 keyStartPosition = The starting position of the key.
                 keyLength        = The length of the key.  A value of zero indicates that the key is variable length.  For
                                    variable length keys, the rest of the record is used in the comparision.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/08/93 DWP Initial coding.
   Notes       : 1)  The array privateSortList must be defined by the calling procedure or function.
                 2)  This function was derived from the book 'Data Structurs and Algorithms', by Aho, Hopcroft, and Ullman;
                     Addison-Wesley Publishing Company, page 273.

*/

privateHeapSort: procedure expose privateSortList.

   arg firstRecord, lastRecord, keyStartPosition, keyLength

   r = firstRecord

   do while (r <= lastRecord % 2)

      x = 2 * r
      y = x + 1

      if (keyLength > 0) then
         do

            rVal = substr(privateSortList.r, keyStartPosition, keyLength)
            xVal = substr(privateSortList.x, keyStartPosition, keyLength)
            yVal = substr(privateSortList.y, keyStartPosition, keyLength)

         end
      else
         do

            rVal = substr(privateSortList.r, keyStartPosition)
            xVal = substr(privateSortList.x, keyStartPosition)
            yVal = substr(privateSortList.y, keyStartPosition)

         end

      select

         when (lastRecord = x) then
            do

               if (rVal > xVal) then
                  do

                     temp = privateSortList.r
                     privateSortList.r = privateSortList.x
                     privateSortList.x = temp

                  end

               r = lastRecord

            end

         when (rVal > xVal & xVal <= yVal) then
            do

               temp = privateSortList.r
               privateSortList.r = privateSortList.x
               privateSortList.x = temp
               r = x

            end

         when (rVal > yVal & yVal < xVal) then
            do

               temp = privateSortList.r
               privateSortList.r = privateSortList.y
               privateSortlist.y = temp
               r = y

            end

         otherwise
            do

               r = lastRecord

            end

      end

   end

return (0)

/*

   Function    : heapSort
   Description : Sorts the data on the current REXX queue using the heap sort algorithm. 
   Inputs      : listSize         = The size of the list to be sorted.
                 keyStartPosition = The starting position of the key.
                 keyLength        = The length of the key.  A value of zero indicates that the key is variable length.  For
                                    variable length keys, the rest of the record is used in the comparision.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/08/93 DWP Initial coding.
   Notes       : 1)  This function expects listSize elements to be in the current REXX queue.  The contents of the current REXX
                     queue, therefore, should contain the list to be sorted.
                 2)  This function was derived from the book 'Data Structurs and Algorithms', by Aho, Hopcroft, and Ullman;
                     Addison-Wesley Publishing Company, page 274.
*/

heapSort: procedure

   parse arg listSize, keyStartPosition, keyLength

   do i = 1 to listSize

      parse pull privateSortList.i

   end

   do i = (listSize % 2) to 1 by -1

      call privateHeapSort i, listSize, keyStartPosition, keyLength

   end

   do i = listSize to 2 by -1

      temp = privateSortList.1
      privateSortList.1 = privateSortList.i
      privateSortList.i = temp
      call privateHeapSort 1, i - 1, keyStartPosition, keyLength

   end

   do i = 1 to listSize

      push privateSortList.i

   end

return (0)

