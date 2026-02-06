/*

   File        : XDel.Cmd
   Module      : Main
   System      : XDel
   Description : This program deletes the specified file or directory.
   Modified    : 02/17/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysGetKey', 'RexxUtil', 'SysGetKey'
   call RXFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'
   call RXFuncAdd 'SysFileDelete', 'RexxUtil', 'SysFileDelete'
   call RXFuncAdd 'SysRmDir', 'RexxUtil', 'SysRmDir'
 
/*

   Function    : main
   Description : The main entry point for the XDel program.
   Inputs      : commandLineArgs = The arguments which were specified on the command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 02/17/93 DWP Initial coding.
   Notes       :

*/

   parse arg commandLineArgs

   retVal = 0

   /*

       Display the help screen if no command line parameters were entered.  Otherwise, process the 
       command line parameters, if there are any.

   */

   if (length(commandLineArgs) = 0) then
      do

         retVal = 1
         call xdelDisplayHelpScreen

      end
   else
      do

         /*

            Initialize the processing switches to their default values.

         */

         confirmFlag = 1
         statusFlag = 0
         objectName = ''

         /*
 
            Continue until the entire command line has been processed.

         */

         ttlArgs = ArgList(commandLineArgs)
         i = 1

         do while (i <= ttlArgs & retVal = 0)
         
            parse pull currentParameter
            i = i + 1


            /*

               Determine if the current parameter is a file/directory name or a command line switch.

            */

            if (pos(left(currentParameter, 1), '/') = 0) then
               do

                  /*

                     Determine the real name of the object being deleted.

                  */

                  objectName = FullName(currentParameter)

                  if (length(objectName) = 0) then
                     do

                        retVal = 1

                     end

               end
            else
               do

                  switch = translate(substr(currentParameter, 2, 1))

                  select

                     /*

                        Turn off delete confirmation.

                     */

                     when (switch = 'N') then
                        do

                           confirmFlag = 0

                        end

                     /*
 
                        Turn on delete confirmation.

                     */

                     when (switch = 'Y') then
                        do
   
                           confirmFlag = 1

                        end

                     /*

                        Display status information.

                     */

                     when (switch = 'S') then
                        do
               
                           statusFlag = 1

                        end

                     /*

                        An invalid switch was entered, display the help screen and exit.

                     */

                     otherwise
                        do
 
                           confirmFlag = 0
                           retVal = 1
                           call xdelDisplayHelpScreen

                        end

                  end

               end
            
            /*

               Attempt to delete the object, if one has been found in the command line argument list.

            */

            if (length(objectName) > 0) then
               do

                  /*

                     Ask for confirmation unless the user explicitely requested no confirmation.

                  */

                  continueFlag = 1

                  if (confirmFlag = 1) then
                     do

                        say 'Delete "' || objectName || '", Are You Sure? (Y/N): '
                        response = translate(SysGetKey())
                        say

                        if (response \= 'Y') then
                           do

                              continueFlag = 0

                           end
 
                     end

                  /*

                     Delete the specified object only if the user has given explicit approval to do so.

                  */

                  if (continueFlag = 1 & retVal = 0) then
                     do

                        retVal = xdelMain(objectName, statusFlag)

                     end

                  objectName = ''

               end

         end

      end

return (retVal)

/*

   Function    : xdelMain
   Description : The main entry point for the XDel module.
   Inputs      : objectName = The name of the object to delete.
                 statusFlag = A flag indicating whether or not the XDel module should display status messages during processing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 02/10/93 DWP Initial coding.
   Notes       :

*/

xdelMain: procedure

   parse arg objectName, statusFlag

   /*

      Determine if the object being deleted is a file or a directory.  If it is a file, then get a list of all matching files
      in and beneath the specified path.

   */

   if (right(objectName, 1) \= '\' & SysFileTree(objectName, fileList, 'FO') = 0 & fileList.0 > 0) then
      do

         if (SysFileTree(objectName, fileList, 'FOS') = 0 & fileList.0 > 0) then
            do

               /*

                  Delete all of the specified files.

               */

               do i = 1 to fileList.0

                  tempResult = xdelDeleteFile(fileList.i, statusFlag)

                  if (tempResult \= 0) then
                     do

                        retVal = tempResult

                     end

               end

            end

      end

   /*

      If the object being deleted is a directory, then remove all of the files and sub-directories beneath it.  Then remove the 
      object.

   */

   if (right(objectName, 1) = '\' | fileList.0 = 0) then
      do

         currentDirectory = directory()
         call directory '\'
         retVal = SysFileTree(objectName, fileList, 'D')
 
         if (retVal = 0 & fileList.0 > 0) then
            do

               /*

                  Turn off the system, hidden, and read-only attributes of the files in the specified directory and all 
                  sub-directories.  Then remove all of the subdirectories in the specified directory.

               */

               if (right(objectName, 1) = '\') then
                  do

                     objectName = left(objectName, length(objectName) - 1)

                  end

               '@ATTRIB -R -H -S /S "' || objectName || '\* " 2>NUL >NUL'

               retVal = SysFileTree(objectName || '\*', fileList, 'DOS')

               if (retVal = 0 & fileList.0 > 0) then
                  do

                     do i = fileList.0 to 1 by -1

                        tempResult = xdelDeleteDirectory(fileList.i, statusFlag)

                        if (tempResult \= 0) then
                           do

                              retVal = tempResult

                           end

                     end

                  end

               /*

                  Delete the specified directory.

               */

               tempResult = xdelDeleteDirectory(objectName, statusFlag)

               if (tempResult \= 0) then
                  do

                     retVal = tempResult

                  end

            end

         call directory currentDirectory

      end

   return (retVal)

/*

   Function    : xdelDeleteFile
   Description : Deletes the specified file, and optionally displays the status.
   Inputs      : fileName   = The name of the file to delete.
                 statusFlag = A flag indicating whether or not status information is to be displayed.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 02/17/93 DWP Initial coding.
   Notes       :

*/

xdelDeleteFile: procedure

   parse arg fileName, statusFlag

   if (statusFlag = 1) then
      do

         Say 'Deleting the file "' || fileName || '"'

      end

   retVal = SysFileDelete(fileName)

return (retVal)

/*

   Function    : xdelDeleteDirectory
   Description : Deletes the specified directory and all of the files in it.
   Inputs      : directoryName = The name of the object to delete.
                 statusFlag    = A flag indicating whether or not the XDel module should display status messages during processing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 02/17/93 DWP Initial coding.
   Notes       :

*/

xdelDeleteDirectory: procedure

   parse arg directoryName, statusFlag

   retVal = 0

   if (statusFlag = 1) then
      do

         Say 'Deleting the directory "' || directoryName || '"'

      end


   '@DEL /N "' || directoryName || '\*" >NUL 2>NUL'

   tempResult = SysRmDir(directoryName)

   if (tempResult \= 0) then
      do

         retVal = tempResult

      end

return (retVal)

/*

   Procedure   : xdelDisplayHelpScreen
   Description : Displays the help screen for the XDel program.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Nothing.
   Modified    : 02/17/93 DWP Initial coding.
   Notes       :

*/

xdelDisplayHelpScreen: procedure

   /*

      Display the help screen.

   */

   say
   say 'XDel V1.1'
   say
   say '   Usage:'
   say
   say '      XDel [(/ | -)<Switch>] ObjectName'
   say
   say '      Parameter Values'
   say
   say '         ObjectName = The name of the files or directory to be deleted.'
   say
   say '      Switch Values'
   say
   say '         Y = Ask for confirmation before deleting object (default)'
   say '         N = Do not ask for confirmation before deleting object'
   say '         S = Display status information during processing'
   say
   say '   Note:'
   say
   say '      All files/directories matching ObjectName will be deleted, including'
   say '      those files/directories that are in sub-directories beneath ObjectName.'
   say '      This program, if not used properly, could permanently remove important'
   say '      files.  Use with extreme caution.'

return

