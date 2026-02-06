/*

   File        : MoveDir.Cmd
   Module      : MoveDir
   System      : Utility
   Description : Moves the contents of a directory to another directory.
   Modified    : 09/15/93 DWP Created.
   Notes       :

*/

/*

   Function    : moveDir
   Description : Moves the contents of a directory to another directory.
   Inputs      : sourceDirectory = The source directory.
                 targetDirectory = The target directory.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The total number of errors that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/15/93 DWP Initial coding.
   Notes       :

*/

moveDir:

   parse arg sourceDirectory, targetDirectory

   retVal = 0
   sourceDirectory = FullName(sourceDirectory)
   targetDirectory = FullName(targetDirectory)

   if (SysFileTree(targetDirectory, 'fileList', 'D') \= 0) then
      do

         retVal = retVal + 1

      end
   else
      do

         if (fileList.0 \= 1) then
            do

               retVal = retVal + 1

            end

      end

   if (retVal = 0 & SysFileTree(sourceDirectory || '\*', 'fileList', 'BT') = 0) then
      do

         do i = 1 to fileList.0

            currentFileName = right(fileList.i, length(fileList.i) - 35)
            newFileName = targetDirectory || '\' || filespec('NAME', currentFileName)
            attributes = substr(fileList.i, 29, 5)

            if (substr(attributes, 3, 1) = 'H' | substr(attributes, 5, 1) = 'S') then
               do
 
                  "@ATTRIB -H -S " || currentFileName || " >NUL 2>NUL"

               end

            "@MOVE " || currentFileName || " " || right(newFileName, length(newFileName) - 2) || " >NUL 2>NUL"

            if (rc \= 0) then
               do

                  retVal = retVal + 1

               end

            attribParms = ''

            if (substr(attributes, 3, 1) = 'H')  then
               do
 
                  attribParms = '+H '
 
               end

            if (substr(attributes, 5, 1) = 'S')  then
               do

                  attribParms = attribParms || '+S '

               end
            if (length(attribParms) \= 0) then
               do

                  "@ATTRIB " || attribParms || " " || right(newFileName, length(newFileName) - 2) || " >NUL 2>NUL"

                  if (rc \= 0) then
                     do

                        retVal = retVal + 1

                     end

               end

         end

      end

return (retVal)

