/*

   File        : FullName.Cmd
   Module      : Utility
   System      : REXX
   Description : Determines the fully qualified path and name of a file or directory.
   Modified    : 04/21/93 DWP Created.
   Notes       :

*/

/*

   Function    : fullName
   Description : The entry point to the FullName Main module.
   Inputs      : fileName = The file for which the fully qualified path and name is desired.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The fully qualified name of the paramter fileName.  If an empty string is returned, then the fully qualified file
                 name could not be resolved.
   Modified    : 04/21/93 DWP Initial coding.
   Notes       :

*/

fullName:

   parse arg fileName

   workFileName = strip(translate(fileName, '"', ''))
   location = ''
   path = ''
   retVal = ''

   /*

      Determine how the specified file name should be processed.

   */

   select

      /*

         A UNC name was used in the path.

     */

      when (left(workFileName, 2) = '\\') then
         do

            /*

               Locate the end of the server name portion of the path.

            */

            endOfServerNamePos = pos('\', substr(workFileName, 3, length(workFileName))) + 2

            if (endOfServerNamePos < 3 | endOfServerNamePos >= length(workFileName)) then
               do

                  retVal = -1

               end
            else
               do

                  /* 

                     Locate the end of the network name portion of the path.

                  */

                  endOfNetworkNamePos = pos('\', substr(workFileName, endOfServerNamePos + 1, length(workFileName))) + endOfServerNamePos

                  if (endOfNetworkNamePos <= endOfServerNamePos) then
                     do

                        endOfNetworkNamePos = length(workFileName) + 1

                     end

                  /*

                     Extract the server name and network name from the path, then construct the location and path of the file name.

                  */

                  serverName = substr(workFileName, 3, endOfServerNamePos - 3)
                  networkName = substr(workFileName, endOfServerNamePos + 1, endOfNetworkNamePos - endOfServerNamePos - 1)
                  location = '\\' || serverName || '\' || networkName
                  path = right(workFileName, length(workFileName) - endOfNetworkNamePos + 1)

                  /*

                     If no path was specified, then return the root directory as the directory name.

                  */

                  if (length(path) = 0) then
                     do

                        path = '\'

                     end

               end

         end

      /*

         A complete path without the drive letter was specified.

      */

      when (left(workFileName, 1) = '\') then
         do

            path = filespec('DRIVE', directory()) || workFileName

         end

      /*

         A drive letter and a colon were used in the path.

      */

      when (pos(translate(left(workFileName, 1)), xrange('A', 'Z')) > 0 & substr(workFileName, 2, 1) = ':') then
         do

            /*

               Construct the location and path of the specified file name.  

            */

            location = left(workFileName, 2)
            path = right(workFileName, length(workFileName) - 2)

            if (substr(workFileName, 3, 1) \= '\') then
               do

                  /*

                     The full path was not specified, so determine what the full path is.

                  */

                  currentDir = directory()
                  tempDir = directory(location)
                  currentDir = directory(currentDir)
                  tempDir = privateRemoveTrailingBackslash(tempDir)
                  path = right(tempDir, length(tempDir) - 2) || '\' || path

               end

         end

      /*

         Nothing describing the location of the file name, other than a partial path, was specified.

      */

      otherwise
         do

            /*

               Get the current directory, then construct the location and path of the specified file name.

            */

            currentDir = directory()
            location = left(currentDir, 2)
            path = right(currentDir, length(currentDir) - 2)

            if (right(path, 1) \= '\') then
               do

                  path = path || '\'

               end

            path = path || workFileName

         end

   end

   /*

      Simplify the path as much as possible.

   */

   i = 1

   do while (i <= length(path))

      select

         /*

            Remove the previous directory plus the reference to the previous directory when '\..' is encountered.

         
         */

         when (substr(path, i, 3) = '\..') then
            do

               /*

                  Locate the beginning of the previous directory.

               */

               j = i - 1

               do while (j > 0)

                  if (substr(path, j, 1) = '\') then
                     do

                        leave

                     end

                  j = j - 1

               end

               if (j < 1) then
                  do
 
                     j = 1

                  end

               /*

                  Remove the previous path and the string '\..'.

               */ 

               path = delstr(path, j, i - j + 3)
               i = j - 1

               if (i < 1) then
                  do

                     i = 1

                  end

            end

         /*

            Remove all references ('\.') to the current directory.

         */

         when (substr(path, i, 2) = '\.') then
            do
   
               path = delstr(path, i, 2)

            end

         otherwise
            do

               i = i + 1

            end

      end

   end

   /*

      Remove trailing backslashes.

   */

   if (length(path) > 1) then
      do

         path = privateRemoveTrailingBackslash(path)

      end

   /*

      If the real name of the parent directory of a root directory was asked for, return an empty string.

   */

   if (right(path, 1) = ':') then
      do

         location = ''
         path = ''

      end

   /*

      Build the result.

   */

   retVal = location || path

return (retVal)

/*

   Function    : privateRemoveTrailingBackslash
   Description : Removes the trailing backslash of the specified path, if it exists.
   Inputs      : pathSpec = The path to modify.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the parameter Path.  If Path ended with a backslash, then the backslash will be absent.
   Modified    : 04/21/93 DWP Initial coding.
   Notes       :

*/

privateRemoveTrailingBackslash: procedure

   parse arg pathSpec

   if (right(pathSpec, 1) = '\') then
      do

         retVal = left(pathSpec, length(pathSpec) - 1)

      end
   else
      do

         retVal = pathSpec

      end

return (retVal)

