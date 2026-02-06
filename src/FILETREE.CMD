/* */

   call RXFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'

   parse arg Parms

   totalFiles = 0
   displayFilesFlag = 1
   displayTotalsFlag = 1
   ttlArgs = argList(Parms)

   do i = 1 to ttlArgs
 
      parse pull currentArg

      select

         when (pos(left(currentArg, 1), '-\') \= 0) then
            do

               select

                  when (translate(right(currentArg, length(currentArg) - 1)) = 'F') then
                     do
         
                        displayFilesFlag = 0

                     end

                  when (translate(right(currentArg, length(currentArg) - 1)) = 'T') then
                     do

                        displayTotalsFlag = 0

                     end

                  otherwise
                     do
                     end

               end

            end

         otherwise
            do

               result = SysFileTree(currentArg, 'rawDataList.', 'BST')

               if (result = 0) then
                  do

                     totalFiles = totalFiles + rawDataList.0

                     do j = 1 to rawDataList.0 while (displayFilesFlag = 1)

                        say rawDataList.j

                     end

                  end

            end

      end

   end

   if (displayTotalsFlag = 1) then
      do

         say ''
         say 'Total Files = ' || totalFiles

      end
