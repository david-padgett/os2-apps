/*

   File        : HeapSort.Cmd
   Module      : Utility
   System      : REXX
   Description : Sorts the contents of the current REXX queue.
   Modified    : 07/08/93 DWP Created.
   Notes       :

*/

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