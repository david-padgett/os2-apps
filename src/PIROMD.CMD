/*

   File        : Piromd.Cmd
   Module      : Main
   System      : Piromd
   Description : This program compares the contents of a workstation over a period of time.
   Modified    : 07/06/93 DWP Created.
   Notes       :

*/

   call RxFuncAdd 'SysDriveMap', 'RexxUtil', 'SysDriveMap'
   call RxFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'
   call RxFuncAdd 'SysTempFileName', 'RexxUtil', 'SysTempFileName'
   call RxFuncAdd 'SysFileDelete', 'RexxUtil', 'SysFileDelete'

/*

   Function    : main
   Description : The main entry point to the Piromd program.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/06/93 DWP Initial coding.
   Notes       : 1) Database structure:

                    Record structure for config.sys information:

                       Start   End   Length   Name
                        ---    ---    ---     --------------------
                          1      1      1     recordType
                          2      6      5     lineCurrentStatus
                          7      7      1     lineExistsFlag
                          8      8      1     lineType (1 = SET, 2 = DEVICE, 3 = DEVINFO, 4 = BASEDEV, 5 = IFS, 6 = RUN, 7 = PARM)
                          9     EOL     ?     lineValue
 

                    Record structure for file system information:

                       Start   End   Length   Name
                        ---    ---    ---     --------------------
                          1      1      1     recordType
                          2      6      5     filecCurrentStatus
                          7      7      1     fileExistsFlag
                          8     15      8     fileModifiedDate
                         16     29      5     fileModifiedTime
                         21     30     10     fileSize
                         31     35      5     fileAttributes
                         36    EOL      ?     fileName

*/

   parse arg Parms

   databaseFileName = ''
   reportFileName = ''
   configSysFileName = ''
   updateDatabaseFlag = 1
   ttlArgs = argList(Parms)

   /*

      Process the command-line arguments.

   */

   do i = 1 to ttlArgs

      pull str

      select

         when (pos(left(str, 1), '-\') > 0) then
            do

               if (translate(right(str, length(str) - 1)) = 'NU') then
                  do

                     updateDatabaseFlag = 0

                  end

            end

         otherwise
            do

               if (length(databaseFileName) = 0) then
                  do

                     databaseFileName = str

                  end
               else
                  do

                     if (length(reportFileName) = 0) then
                        do

                           reportFileName = str

                        end
                     else
                        do

                           if (length(configSysFileName) = 0) then
                              do

                                 configSysFileName = str

                              end

                        end

                  end

            end

      end 

   end 

   /*

      Initialize all of the parameters that weren't given values on the command line.

   */

   if (length(databaseFileName) = 0) then
      do

         databaseFileName = 'C:\OS2\Install\Piromd.Dat'

      end

   if (length(reportFileName) = 0) then
      do

         reportFileName = 'C:\OS2\Install\Piromd.Rpt.'

      end

   if (length(configSysFileName) = 0) then
      do

         configSysFileName = 'C:\Config.Sys'

      end

   /*

      Begin the main process.

   */

   result = PiromdMain(databaseFileName, reportFileName, configSysFileName, updateDatabaseFlag)

return (result)

/*

   Function    : argList
   Description : Splits a string containing a list of arguments into a list.  The arguments may be separated by white space,
                 single quote marks, or double quote marks.
   Inputs      : argumentList = The string which contains the arguments to separate.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The total number of arguments located in the argument list.  This is the total number of items placed in the
                 current REXX queue.
   Modified    : 04/26/93 DWP Initial coding.
   Notes       : The current REXX queue contains the separated argument list.

*/

argList: procedure

   parse arg argumentList

   str = strip(argumentList)
   strOffset = 0
   curArg = 0
   newArgFlag = 1
   exitFlag = 0
   firstPassFlag = 1

   /*

      Process the entire argument string.

   */

   do while (exitFlag = 0)

      /*

         Exit the loop if the end of the argument string has been encountered.

      */

      strOffset = strOffset + 1

      if (strOffset > length(str)) then
         do

            exitFlag = 1

         end
      else
         do

            /*

               If a new argument has been detected, then re-initialize the loop variables.

            */

            if (newArgFlag) then
               do

                  /*

                     Do not increment the argument counter during the first pass.

                  */

                  if (firstPassFlag = 1) then
                     do

                        curArg = 1
                        firstPassFlag = 0

                     end
                  else
                     do

                        curArg = curArg + 1

                     end

                  args.curArg = ''
                  argDetectedFlag = 0
                  singleQuoteArgDetectedFlag = 0
                  doubleQuotesArgDetectedFlag = 0
                  newArgFlag = 0

               end

            /*

               Determine what to do with the current character in the argument list.

            */

            select

               /*

                  The current character is a single quote.  If the single quote is the first character in the current argument,
                  then use it as the delimiter for the current argument.  Otherwise, treat it as a part of the argument.

               */

               when (substr(str, strOffset, 1) = "'") then
                  do

                     if (argDetectedFlag = 0) then
                        do

                           argDetectedFlag = 1
                           singleQuoteArgDetectedFlag = 1

                        end
                     else
                        do

                           if (singleQuoteArgDetectedFlag = 0) then
                              do

                                 args.curArg = args.curArg || substr(str, strOffset, 1)

                              end
                           else
                              do

                                 newArgFlag = 1

                              end

                        end

                  end

               /*

                  The current character is a double quote.  If the double quote is the first character in the current argument,
                  then use it as the delimiter for the current argument.  Otherwise, treat it as a part of the argument.

               */

               when (substr(str, strOffset, 1) = '"') then
                  do

                     if (argDetectedFlag = 0) then
                        do

                           argDetectedFlag = 1
                           doubleQuotesArgDetectedFlag = 1

                        end
                     else
                        do

                           if (doubleQuotesArgDetectedFlag = 0) then
                              do

                                 args.curArg = args.curArg || substr(str, strOffset, 1)

                              end
                           else
                              do

                                 newArgFlag = 1

                              end

                        end

                  end

               /*

                  The current character is a space.  If the current argument is delimited by single or double quotes, then treat
                  the space as part of the current argument.  Otherwise, treat the space as an argument delimiter.

               */

               when (substr(str, strOffset, 1) = ' ') then
                  do

                     if (singleQuoteArgDetectedFlag = 1 | doubleQuotesArgDetectedFlag = 1) then
                        do

                           args.curArg = args.curArg || substr(str, strOffset, 1)

                        end
                     else
                        do

                           if (argDetectedFlag = 1) then
                              do

                                 newArgFlag = 1

                              end

                        end

                  end

               /*

                  The current character is not a special delimiter character.  Treat it as part of the current argument.

               */

               otherwise
                  do

                     args.curArg = args.curArg || substr(str, strOffset, 1)
                     argDetectedFlag = 1

                  end

            end

         end

   end

   /*

      Place the argument list into the current REXX queue.

   */

   do i = 1 to curArg

      j = curArg - i + 1
      push args.j

   end


   /*

      Initialize the size of the list and the return value.

   */

   result = curArg

return (result)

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
 
/*

   Function    : initializeWorkstation
   Description : Initializes the workstation.
   Inputs      : databaseFileName = The name of the database which contains information about each of the files on the local DASD
                                    of the workstation being queried.
                 errorFileName    = The name of the file in which to place error messages.
   Updates     : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/07/93 DWP Initial coding.
   Notes       :

*/

initializeWorkstation: procedure

   parse arg databaseFileName, errorFileName

   /*

      Create the database file, if necessary.

   */

   result = 0
   errMsg = stream(databaseFileName, 'C', 'QUERY EXISTS')

   if (length(errMsg) = 0) then
      do

         errMsg = stream(databaseFileName, 'C', 'OPEN WRITE')

         if (errMsg \= 'READY:') then
            do

               errMsg = 'Unable to create/open the file "' || databaseFileName || '".'
               result = -1

            end
         else
            do

               result = charout(databaseFileName, d2c(26))
               errMsg = stream(databaseFileName, 'C', 'CLOSE')

               if (result \= 0 | errMsg \= 'READY:') then
                  do

                     errMsg = 'Unable to write to/close the file "' || databaseFileName || '".'
                     result = -1

                  end

            end

      end

   if (result \= 0) then
      do

         errMsg = lineout(errorFileName, errMsg)

      end

return (result)

/*

   Function    : loadDatabase
   Description : Loads the specified database into memory.
   Inputs      : databaseFileName = The name of the database which contains information about each of the files on the local DASD
                                    of the workstation being queried.
                 errorFileName    = The name of the file in which to place error messages.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/07/93 DWP Initial coding.
   Notes       :

*/

loadDatabase: procedure expose fileList. configList.

   parse arg databaseFileName, errorFileName

   /*

      Initialize the configList and fileList structures, then open the database.  If an error occurs, then exit.

   */

   configList.configSetListSize = 0
   configList.configParmListSize = 0
   configList.configDeviceListSize = 0
   configList.configDevinfoListSize = 0
   configList.configBaseDevListSize = 0
   configList.configIFSListSize = 0
   configList.configRunListSize = 0
   fileList.fileListSize = 0
   errMsg = stream(databaseFileName, 'C', 'OPEN READ')

   if (errMsg \= 'READY:') then
      do

         errMsg = 'Unable to open in read mode the file "' || databaseFileName || '".'
         result = -1

      end
   else
      do

         /*

            Load the database.

         */

         result = 0

         do while (lines(databaseFileName) > 0 & result = 0)

            str = linein(databaseFileName)

            /*

               Determine the record type.  Type '1' records are config records, type '2' records are file system records.

            */

            select

               when (left(str, 1) = '1') then
                  do

                     /*

                        Determine the configuration line type (1 = SET, 2 = DEVICE, 3 = DEVINFO, 4 = BASEDEV, 5 = IFS, 6 = RUN, 
                        7 = PARM).

                     */

                     select

                        when (substr(str, 8, 1) = '1') then
                           do

                              i = configList.configSetListSize + 1
                              configList.configSetList.lineCurrentStatus.i = substr(str, 2, 5)
                              configList.configSetList.lineExistsFlag.i = 0
                              str = right(str, length(str) - 8)
                              configList.configSetList.variableName.i = left(str, pos(',', str) - 1)
                              configList.configSetList.variableValue.i = right(str, length(str) - pos(',', str))
                              configList.configSetListSize = i

                           end

                        when (substr(str, 8, 1) = '2') then
                           do

                              i = configList.configDeviceListSize + 1
                              configList.configDeviceList.lineCurrentStatus.i = substr(str, 2, 5)
                              configList.configDeviceList.lineExistsFlag.i = 0
                              configList.configDeviceList.i = right(str, length(str) - 8)
                              configList.configDeviceListSize = i

                           end

                        when (substr(str, 8, 1) = '3') then
                           do

                              i = configList.configDevinfoListSize + 1
                              configList.configDevinfoList.lineCurrentStatus.i = substr(str, 2, 5)
                              configList.configDevinfoList.lineExistsFlag.i = 0
                              configList.configDevinfoList.i = right(str, length(str) - 8)
                              configList.configDevinfoListSize = i

                           end

                        when (substr(str, 8, 1) = '4') then
                           do

                              i = configList.configBasedevListSize + 1
                              configList.configBasedevList.lineCurrentStatus.i = substr(str, 2, 5)
                              configList.configBasedevList.lineExistsFlag.i = 0
                              configList.configBasedevList.i = right(str, length(str) - 8)
                              configList.configBasedevListSize = i

                           end

                        when (substr(str, 8, 1) = '5') then
                           do

                              i = configList.configIFSListSize + 1
                              configList.configIFSList.lineCurrentStatus.i = substr(str, 2, 5)
                              configList.configIFSList.lineExistsFlag.i = 0
                              configList.configIFSList.i = right(str, length(str) - 8)
                              configList.configIFSListSize = i

                           end

                        when (substr(str, 8, 1) = '6') then
                           do

                              i = configList.configRunListSize + 1
                              configList.configRunList.lineCurrentStatus.i = substr(str, 2, 5)
                              configList.configRunList.lineExistsFlag.i = 0
                              configList.configRunList.i = right(str, length(str) - 8)
                              configList.configRunListSize = i

                           end

                        when (substr(str, 8, 1) = '7') then
                           do

                              i = configList.configParmListSize + 1
                              configList.configParmList.lineCurrentStatus.i = substr(str, 2, 5)
                              configList.configParmList.lineExistsFlag.i = 0
                              str = right(str, length(str) - 8)
                              configList.configParmList.variableName.i = left(str, pos(',', str) - 1)
                              configList.configParmList.variableValue.i = right(str, length(str) - pos(',', str))
                              configList.configParmListSize = i

                           end

                        otherwise
                           do

                              errMsg = 'Invalid Config.Sys line type in the datatabase "' || databaseFileName || '".'
                              result = -1

                           end

                     end

                  end

               when (left(str, 1) = '2') then
                  do

                     push str
                     fileList.fileListSize = fileList.fileListSize + 1

                  end

               otherwise
                  do

                     errMsg = 'Unknown record type encountered in the database "' || databaseFileName || '".'
                     result = -1

                  end

            end  

         end

         /*

            Sort the file list that was in the database and place it into the fileList array only if no errors occurred during the 
            loading process.

         */

         if (result = 0) then
            do

               call heapSort fileList.fileListSize, 36, 0

               do i = 1 to fileList.fileListSize

                  parse pull str

                  if (length(str) > 35) then
                     do

                        fileList.fileName.i = substr(str, 36, length(str) - 35)
                        fileList.fileCurrentStatus.i = strip(substr(str, 2, 5))
                        fileList.fileExistsFlag.i = 0
                        fileList.fileModifiedDate.i = substr(str, 8, 8)
                        fileList.fileModifiedTime.i = substr(str, 16, 5)
                        fileList.fileSize.i = strip(substr(str, 21, 10))
                        fileList.fileAttributes.i = substr(str, 31, 5)

                     end

               end

            end

         /*

            Close the database.

         */

         errMsg = stream(databaseFileName, 'C', 'CLOSE')
 
         if (errMsg \= 'READY:') then
            do

               errMsg = 'Unable to load/close "' || databaseFileName || '".'
               result = -1

            end

      end

   if (result \= 0) then
      do

         errMsg = lineout(errorFileName, errMsg)

      end

return (result)

/*

   Function    : saveDatabase
   Description : Saves the specified database to disk.
   Inputs      : databaseFileName = The name of the database which contains information about each of the files on the local DASD
                                    of the workstation being queried.
                 errorFileName    = The name of the file in which to place error messages.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/07/93 DWP Initial coding.
   Notes       :

*/
 
saveDatabase: procedure expose fileList. newFileList. configList. newConfigList.

   parse arg databaseFileName, errorFileName

   /*

      Open the database in write-only mode.  If an error occurs, then exit.

   */

   errMsg = stream(databaseFileName, 'C', 'OPEN WRITE')

   if (errMsg \= 'READY:') then
      do

         errMsg = 'Unable to open in write mode the file "' || databaseFileName || '".'
         result = -1

      end
   else
      do

         /*

            Go to the beginning of the database.

         */

         errMsg = stream(databaseFileName, 'C', 'SEEK =1')

         if (errMsg \= 1) then
            do

               errMsg = 'Unable to position the file pointer for the file "' || databaseFileName || '".'
               result = -1

            end
         else
            do

               /*

                  Place the contents of the SET lists from the config and new config lists into the database.

               */

               result = 0

               do i = 1 to configList.configSetListSize while (result = 0)

                  str = '1' || left(configList.configSetList.lineCurrentStatus.i, 5) || configList.configSetList.lineExistsFlag.i || '1' || configList.configSetList.variableName.i || ',' || configList.configSetList.variableValue.i
                  result = lineout(databaseFileName, str)

               end

               do i = 1 to newConfigList.configSetListSize while (result = 0)

                  if (newConfigList.configSetList.lineExistsFlag.i = 0) then
                     do

                        str = '1' || left(NewConfigList.configSetList.lineCurrentStatus.i, 5) || newConfigList.configSetList.lineExistsFlag.i || '1' || newConfigList.configSetList.variableName.i || ',' || newConfigList.configSetList.variableValue.i
                        result = lineout(databaseFileName, str)

                     end

               end

               /*

                  Place the contents of the DEVICE lists from the config and new config lists into the database.

               */

               do i = 1 to configList.configDeviceListSize while (result = 0)

                  str = '1' || left(configList.configDeviceList.lineCurrentStatus.i, 5) || configList.configDeviceList.lineExistsFlag.i || '2' || configList.configDeviceList.i
                  result = lineout(databaseFileName, str)

               end

               do i = 1 to newConfigList.configDeviceListSize while (result = 0)

                  if (newConfigList.configDeviceList.lineExistsFlag.i = 0) then
                     do

                        str = '1' || left(NewConfigList.configDeviceList.lineCurrentStatus.i, 5) || newConfigList.configDeviceList.lineExistsFlag.i || '2' || newConfigList.configDeviceList.i
                        result = lineout(databaseFileName, str)

                     end

               end

               /*

                  Place the contents of the DEVINFO lists from the config and new config lists into the database.

               */

               do i = 1 to configList.configDevinfoListSize while (result = 0)

                  str = '1' || left(configList.configDevinfoList.lineCurrentStatus.i, 5) || configList.configDevinfoList.lineExistsFlag.i || '3' || configList.configDevinfoList.i
                  result = lineout(databaseFileName, str)

               end

               do i = 1 to newConfigList.configDevinfoListSize while (result = 0)

                  if (newConfigList.configDevinfoList.lineExistsFlag.i = 0) then
                     do

                        str = '1' || left(NewConfigList.configDevinfoList.lineCurrentStatus.i, 5) || newConfigList.configDevinfoList.lineExistsFlag.i || '3' || newConfigList.configDevinfoList.i
                        result = lineout(databaseFileName, str)

                     end

               end

               /*

                  Place the contents of the BASEDEV lists from the config and new config lists into the database.

               */

               do i = 1 to configList.configBasedevListSize while (result = 0)

                  str = '1' || left(configList.configBasedevList.lineCurrentStatus.i, 5) || configList.configBasedevList.lineExistsFlag.i || '4' || configList.configBasedevList.i
                  result = lineout(databaseFileName, str)

               end

               do i = 1 to newConfigList.configBasedevListSize while (result = 0)

                  if (newConfigList.configBasedevList.lineExistsFlag.i = 0) then
                     do

                        str = '1' || left(NewConfigList.configBasedevList.lineCurrentStatus.i, 5) || newConfigList.configBasedevList.lineExistsFlag.i || '4' || newConfigList.configBasedevList.i
                        result = lineout(databaseFileName, str)

                     end

               end

               /*

                  Place the contents of the IFS lists from the config and new config lists into the database.

               */

               do i = 1 to configList.configIFSListSize while (result = 0)

                  str = '1' || left(configList.configIFSList.lineCurrentStatus.i, 5) || configList.configIFSList.lineExistsFlag.i || '5' || configList.configIFSList.i
                  result = lineout(databaseFileName, str)

               end

               do i = 1 to newConfigList.configIFSListSize while (result = 0)

                  if (newConfigList.configIFSList.lineExistsFlag.i = 0) then
                     do

                        str = '1' || left(NewConfigList.configIFSList.lineCurrentStatus.i, 5) || newConfigList.configIFSList.lineExistsFlag.i || '5' || newConfigList.configIFSList.i
                        result = lineout(databaseFileName, str)

                     end

               end

               /*

                  Place the contents of the RUN lists from the config and new config lists into the database.

               */

               do i = 1 to configList.configRunListSize while (result = 0)

                  str = '1' || left(configList.configRunList.lineCurrentStatus.i, 5) || configList.configRunList.lineExistsFlag.i || '6' || configList.configRunList.i
                  result = lineout(databaseFileName, str)

               end

               do i = 1 to newConfigList.configRunListSize while (result = 0)

                  if (newConfigList.configRunList.lineExistsFlag.i = 0) then
                     do

                        str = '1' || left(NewConfigList.configRunList.lineCurrentStatus.i, 5) || newConfigList.configRunList.lineExistsFlag.i || '6' || newConfigList.configRunList.i
                        result = lineout(databaseFileName, str)

                     end

               end

               /*

                  Place the contents of the PARM lists from the config and new config lists into the database.

               */

               do i = 1 to configList.configParmListSize while (result = 0)

                  str = '1' || left(configList.configParmList.lineCurrentStatus.i, 5) || configList.configParmList.lineExistsFlag.i || '7' || configList.configParmList.variableName.i || ',' || configList.configParmList.variableValue.i
                  result = lineout(databaseFileName, str)

               end

               do i = 1 to newConfigList.configParmListSize while (result = 0)

                  if (newConfigList.configParmList.lineExistsFlag.i = 0) then
                     do

                        str = '1' || left(NewConfigList.configParmList.lineCurrentStatus.i, 5) || newConfigList.configParmList.lineExistsFlag.i || '7' || newConfigList.configParmList.variableName.i || ',' || newConfigList.configParmList.variableValue.i
                        result = lineout(databaseFileName, str)

                     end

               end

               /*

                  Place the contents of the file list into the database.

               */

               do i = 1 to fileList.fileListSize while (result = 0)

                  str = '2' || left(fileList.fileCurrentStatus.i, 5) || fileList.fileExistsFlag.i || fileList.fileModifiedDate.i || fileList.fileModifiedTime.i || right(fileList.fileSize.i, 10) || fileList.fileAttributes.i || fileList.fileName.i
                  result = lineout(databaseFileName, str)

               end

               do i = 1 to newFileList.fileListSize while (result = 0)

                  if (newFileList.fileExistsFlag.i = 0) then
                     do

                        str = '2' || left(newFileList.filecurrentStatus.i, 5) || newFileList.fileExistsFlag.i || newFileList.fileModifiedDate.i || newFileList.fileModifiedTime.i || right(newFileList.fileSize.i, 10) || newFileList.fileAttributes.i ||,
                           newFileList.fileName.i

                        result = lineout(databaseFileName, str)

                     end

               end

               if (result = 0) then
                  do

                     result = lineout(databaseFileName, d2c(26))

                  end

               if (result \= 0) then
                  do

                     errMsg = 'Unable to write information to the file "' || databaseFileName '".'

                  end

            end

         /*

            Close the database.

         */

         errMsg = stream(databaseFileName, 'C', 'CLOSE')

         if (errMsg \= 'READY:') then
            do

               errMsg = 'Unable to close the file "' || databaseFileName || '".'
               result = -1

            end

      end

   if (result \= 0) then
      do

         errMsg = lineout(errorFileName, errMsg)

      end

return (result)

/*

   Function    : loadNewConfigFile
   Description : Loads the current Config.Sys file into memory.
   Inputs      : configSysfileName = The name of the current Config.Sys file.
                 errorFileName    = The name of the file in which to place error messages.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/07/93 DWP Initial coding.
   Notes       :

*/

loadNewConfigFile: procedure expose newConfigList.

   parse arg configSysFileName, errorFileName

   /*

      Initialize the new configuration list structure, then open the new Config.Sys file.  If an error occurs, then exit.

   */

   newConfigList.configSetListSize = 0
   newConfigList.configParmListSize = 0
   newConfigList.configDeviceListSize = 0
   newConfigList.configDevinfoListSize = 0
   newConfigList.configBaseDevListSize = 0
   newConfigList.configIFSListSize = 0
   newConfigList.configRunListSize = 0

   errMsg = stream(configSysFileName, 'C', 'OPEN READ')

   if (errMsg \= 'READY:') then
      do

         errMsg = 'Unable to open in read mode the file "' || configSysFileName || '".'
         result = -1

      end
   else
      do

         result = 0

         /*

            Process all of the lines the file.

         */

         do while (lines(configSysFileName) > 0 & result = 0)

            /*

               Get the next line.  If it isn't blank, then process it.

            */

            str = strip(linein(configSysFileName))

            if (length(str) > 0) then
               do

                  /*

                     Locate the equals sign in the line.  If it exists, then separate the line into its variable and value  
                     components.

                  */

                  equalSignPos = pos('=', str)

                  if (equalSignPos > 0) then
                     do

                        variable = strip(left(str, equalSignPos - 1))
                        value = strip(right(str, length(str) - equalSignPos))

                     end

                  /*

                     Determine the line type, then add the line to the appropriate list.

                  */

                  select

                     when (translate(left(str, 3)) = 'REM') then
                        do
                        end

                     when (translate(left(variable, 3)) = 'SET') then
                        do

                           i = newConfigList.configSetListSize + 1
                           newConfigList.configSetList.lineCurrentStatus.i = 'N'
                           newConfigList.configSetList.lineExistsFlag.i = 0
                           newConfigList.configSetList.lineType.i = 1
                           newConfigList.configSetList.variableName.i = strip(right(variable, length(variable) - 3))
                           newConfigList.configSetList.variableValue.i = value
                           newConfigList.configSetListSize = i

                        end

                     when (translate(variable) = 'DEVICE') then
                        do

                           i = newConfigList.configDeviceListSize + 1
                           newConfigList.configDeviceList.lineCurrentStatus.i = 'N'
                           newConfigList.configDeviceList.lineExistsFlag.i = 0
                           newConfigList.configDeviceList.lineType.i = 2
                           newConfigList.configDeviceList.i = value
                           newConfigList.configDeviceListSize = i
      
                        end

                     when (translate(variable) = 'DEVINFO') then
                        do

                           i = newConfigList.configDevinfoListSize + 1
                           newConfigList.configDevinfoList.lineCurrentStatus.i = 'N'
                           newConfigList.configDevinfoList.lineExistsFlag.i = 0
                           newConfigList.configDevinfoList.lineType.i = 3
                           newConfigList.configDevinfoList.i = value
                           newConfigList.configDevinfoListSize = i

                        end

                     when (translate(variable) = 'BASEDEV') then
                        do

                           i = newConfigList.configBasedevListSize + 1
                           newConfigList.configBasedevList.lineCurrentStatus.i = 'N'
                           newConfigList.configBasedevList.lineExistsFlag.i = 0
                           newConfigList.configBasedevList.lineType.i = 4
                           newConfigList.configBasedevList.i = value
                           newConfigList.configBasedevListSize = i

                        end

                     when (translate(variable) = 'IFS') then
                        do

                           i = newConfigList.configIFSListSize + 1
                           newConfigList.configIFSList.lineCurrentStatus.i = 'N'
                           newConfigList.configIFSList.lineExistsFlag.i = 0
                           newConfigList.configIFSList.lineType.i = 5
                           newConfigList.configIFSList.i = value
                           newConfigList.configIFSListSize = i

                        end

                     when (translate(variable) = 'RUN') then
                        do

                           i = newConfigList.configRunListSize + 1
                           newConfigList.configRunList.lineCurrentStatus.i = 'N'
                           newConfigList.configRunList.lineExistsFlag.i = 0
                           newConfigList.configRunList.lineType.i = 6
                           newConfigList.configRunList.i = value
                           newConfigList.configRunListSize = i

                        end

                     otherwise
                        do

                           /*

                              If no equal sign exists in the line, then the line is unknown, otherwise, the line is a system 
                              parameter, so add it to the system parameter list.

                           */

                           if (equalSignPos = 0) then
                              do

                                 errMsg = 'Unknown line detected in "' || configSysFileName || '".'
                                 result = -1

                              end
                           else
                              do

                                 i = newConfigList.configParmListSize + 1
                                 newConfigList.configParmList.lineCurrentStatus.i = 'N'
                                 newConfigList.configParmList.lineExistsFlag.i = 0
                                 newConfigList.configParmList.lineType.i = 7
                                 newConfigList.configParmList.variableName.i = variable
                                 newConfigList.configParmList.variableValue.i = value
                                 newConfigList.configParmListSize = i

                              end

                        end

                  end

               end

         end

         errMsg = stream(configSysFileName, 'C', 'CLOSE')

         if (errMsg \= 'READY:') then
            do

               errMsg = 'Unable to close the file "' || configSysFileName || '".'
               result = -1

            end

      end

   if (result \= 0) then
      do

         errMsg = lineout(errorFileName, errMsg)

      end

return (result)

/*

   Function    : loadNewFileList
   Description : Retrieves information about all of the local files on a workstation.
   Inputs      : errorFileName = The name of the file in which to place error messages.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/07/93 DWP Initial coding.
   Notes       :

*/

loadNewFileList: procedure expose newFileList.

   parse arg errorFileName

   /*

      Initialize the newFileList structure, then get a list of the local drives on for the current workstation.  If there are no 
      local drives, then exit.

   */

   newFileList.fileListSize = 0
   driveMap = SysDriveMap('C:', 'LOCAL')
   totalDrives = argList(driveMap)

   if (totalDrives = 0) then
      do

         result = -1

      end
   else
      do

         result = 0

         /*

            Get information about each of the local files on the workstation.

         */

         do i = 1 to totalDrives while (result = 0)

            pull currentDrive

            /*

               Get the next list of files.  If an error occurs, then exit, otherwise, add the new list of files to the master list
               of files.

            */

            result = SysFileTree(currentDrive || '\*', 'tempList.', 'BST')

            if (result = 0) then
               do

                  k = newFileList.fileListSize
                  newFileList.fileListSize = newFileList.fileListSize + tempList.0

                  do j = 1 to tempList.0
 
                     k = k + 1
                     newFileList.fileName.k = right(tempList.j, length(tempList.j) - 35)
                     newFileList.fileCurrentStatus.k = 'N'
                     newFileList.fileExistsFlag.k = 0
                     newFileList.fileModifiedDate.k = left(tempList.j, 8)
                     newFileList.fileModifiedTime.k = translate(substr(tempList.j, 10, 5), ':', '/')
                     newFileList.fileSize.k = strip(substr(tempList.j, 17, 10))
                     newFileList.fileAttributes.k = substr(tempList.j, 29, 5)

                  end
 
            end

         end

      end

   if (result \= 0) then
      do

         errMsg = lineout(errorFileName, errMsg)

      end

return (result)

/*

   Function    : compareConfigLists
   Description : Compares two versions of the OS/2 Config.Sys file.
   Inputs      : resultsFileName = The name of the file in which to place results of the comparison.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/13/93 DWP Initial coding.
   Notes       :

*/

compareConfigLists:  procedure expose configList. newConfigList.

   parse arg resultsFileName

   /*

      Check each SET line to see if it exists in the database.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Modified SET Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newConfigList.configSetListSize

      do j = 1 to configList.configSetListSize

         if (configList.configSetList.variableName.j = newConfigList.configSetList.variableName.i) then
            do

               if (configList.configSetList.lineCurrentStatus.j \= 'D') then
                  do

                     configList.configSetList.lineCurrentStatus.j = ''

                  end
               else
                  do

                     str = 'Undeleted line      : SET ' || configList.configSetList.variableName.j || ' = ' || configList.configSetList.variableValue.j
                     call lineout resultsFileName, str
                     configList.configSetList.lineCurrentStatus.j = 'U'

                  end

               if (configList.configSetList.variableValue.j \= newConfigList.configSetList.variableValue.i) then
                  do

                     str = 'Modified line (Old) : SET ' || configList.configSetList.variableName.j || ' = ' || configList.configSetList.variableValue.j
                     call lineout resultsFileName, str
                     str = '              (New) : SET ' || newConfigList.configSetList.variableName.i || ' = ' || newConfigList.configSetList.variableValue.i
                     call lineout resultsFileName, str
                     configList.configSetList.variableValue.j = newConfigList.configSetList.variableValue.i
                     configList.configSetList.lineCurrentStatus.j = configList.configSetList.lineCurrentStatus.j || 'M'

                  end

               if (length(configList.configSetList.lineCurrentStatus.j) = 0) then
                  do

                     configList.configSetList.lineCurrentStatus.j = 'S'

                  end

               configList.configSetList.lineExistsFlag.j = 1
               newConfigList.configSetList.lineExistsFlag.i = 1
               leave

            end

      end 

   end

   /*

      Display all deleted SET lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Deleted SET Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to configList.configSetListSize

      if (configList.configSetList.lineExistsFlag.i = 0) then
         do

            str = 'SET ' || configList.configSetList.variableName.i || ' = ' || configList.configSetList.variableValue.i
            call lineout resultsFileName, str
            configList.configSetList.lineCurrentStatus.i = 'D'

         end

   end

   /*

      Display all new SET lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('New SET Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newConfigList.configSetListSize

      if (newConfigList.configSetList.lineExistsFlag.i = 0) then
         do

            str = 'SET ' || newConfigList.configSetList.variableName.i || ' = ' || newConfigList.configSetList.variableValue.i
            call lineout resultsFileName, str

         end

   end

   /*

      Display all deleted DEVICE lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Deleted DEVICE Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to configList.configDeviceListSize

      notFoundFlag = 1

      do j = 1 to newConfigList.configDeviceListSize
      
         if (configList.configDeviceList.i = newConfigList.configDeviceList.j) then
            do

               configList.configDeviceList.lineCurrentStatus.i = 'S'
               configList.configDeviceList.lineExistsFlag.i = 1
               newConfigList.configDeviceList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave
 
            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'DEVICE = ' || configList.configDeviceList.i
            call lineout resultsFileName, str
            configList.configDeviceList.lineCurrentStatus.i = 'D'

         end

   end

   /*

      Display all new DEVICE lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('New DEVICE Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''
  
   do i = 1 to newConfigList.configDeviceListSize

      if (newConfigList.configDeviceList.lineExistsFlag.i = 0) then
         do

            str = 'DEVICE = ' || newConfigList.configDeviceList.i
            call lineout resultsFileName, str

         end

   end

   /*

      Display all deleted DEVINFO lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Deleted DEVINFO Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to configList.configDevinfoListSize

      notFoundFlag = 1

      do j = 1 to newConfigList.configDevinfoListSize

         if (configList.configDevinfoList.i = newConfigList.configDevinfoList.j) then
            do

               configList.configDevinfoList.lineCurrentStatus.i = 'S'
               configList.configDevinfoList.lineExistsFlag.i = 1
               newConfigList.configDevinfoList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'DEVINFO = ' || configList.configDevinfoList.i
            call lineout resultsFileName, str
            configList.configDevinfoList.lineCurrentStatus.i = 'D'

         end

   end

   /*

      Display all new DEVINFO lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('New DEVINFO Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newConfigList.configDevinfoListSize

      if (newConfigList.configDevinfoList.lineExistsFlag.i = 0) then
         do

            str = 'DEVINFO = ' || newConfigList.configDevinfoList.i
            call lineout resultsFileName, str

         end

   end

   /*

      Display all deleted BASEDEV lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Deleted BASEDEV Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to configList.configBasedevListSize

      notFoundFlag = 1

      do j = 1 to newConfigList.configBasedevListSize

         if (configList.configBasedevList.i = newConfigList.configBasedevList.j) then
            do

               configList.configBasedevList.lineCurrentStatus.i = 'S'
               configList.configBasedevList.lineExistsFlag.i = 1
               newConfigList.configBasedevList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'BASEDEV = ' || configList.configBasedevList.i
            call lineout resultsFileName, str
            configList.configBasedevList.lineCurrentStatus.i = 'D'

         end

   end

   /*

      Display all new BASEDEV lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('New BASEDEV Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newConfigList.configBasedevListSize

      if (newConfigList.configBasedevList.lineExistsFlag.i = 0) then
         do

            str = 'BASEDEV = ' || newConfigList.configBasedevList.i
            call lineout resultsFileName, str

         end

   end

   /*

      Display all deleted IFS lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Deleted IFS Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to configList.configIFSListSize

      notFoundFlag = 1

      do j = 1 to newConfigList.configIFSListSize

         if (configList.configIFSList.i = newConfigList.configIFSList.j) then
            do

               configList.configIFSList.lineCurrentStatus.i = 'S'
               configList.configIFSList.lineExistsFlag.i = 1
               newConfigList.configIFSList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'IFS = ' || configList.configIFSList.i
            call lineout resultsFileName, str
            configList.configIFSList.lineCurrentStatus.i = 'D'

         end

   end

   /*

      Display all new IFS lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('New IFS Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newConfigList.configIFSListSize

      if (newConfigList.configIFSList.lineExistsFlag.i = 0) then
         do

            str = 'IFS = ' || newConfigList.configIFSList.i
            call lineout resultsFileName, str

         end

   end

   /*

      Display all deleted RUN lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Deleted RUN Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to configList.configRunListSize

      notFoundFlag = 1

      do j = 1 to newConfigList.configRunListSize

         if (configList.configRunList.i = newConfigList.configRunList.j) then
            do

               configList.configRunList.lineCurrentStatus.i = 'S'
               configList.configRunList.lineExistsFlag.i = 1
               newConfigList.configRunList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'RUN = ' || configList.configRunList.i
            call lineout resultsFileName, str
            configList.configRunList.lineCurrentStatus.i = 'D'

         end

   end

   /*

      Display all new RUN lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('New RUN Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newConfigList.configRunListSize

      if (newConfigList.configRunList.lineExistsFlag.i = 0) then
         do

            str = 'RUN = ' || newConfigList.configRunList.i
            call lineout resultsFileName, str

         end

   end

   /*

      Check each PARM line to see if it exists in the database.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Modified PARM Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newConfigList.configParmListSize

      do j = 1 to configList.configParmListSize

         if (configList.configParmList.variableName.j = newConfigList.configParmList.variableName.i) then
            do

               if (configList.configParmList.lineCurrentStatus.j \= 'D') then
                  do

                     configList.configParmList.lineCurrentStatus.j = ''

                  end
               else
                  do

                     str = 'Undeleted line      : ' || configList.configParmList.variableName.j || ' = ' || configList.configParmList.variableValue.j
                     call lineout resultsFileName, str
                     configList.configParmList.lineCurrentStatus.j = 'U'

                  end

               if (configList.configParmList.variableValue.j \= newConfigList.configParmList.variableValue.i) then
                  do

                     str = 'Modified line (Old) : ' || configList.configParmList.variableName.j || ' = ' || configList.configParmList.variableValue.j
                     call lineout resultsFileName, str
                     str = '              (New) : ' || newConfigList.configParmList.variableName.i || ' = ' || newConfigList.configParmList.variableValue.i
                     call lineout resultsFileName, str
                     configList.configParmList.variableValue.j = newConfigList.configParmList.variableValue.i
                     configList.configParmList.lineCurrentStatus.j = configList.configParmList.lineCurrentStatus.j || 'M'

                  end

               if (length(configList.configParmList.lineCurrentStatus.j) = 0) then
                  do

                     configList.configParmList.lineCurrentStatus.j = 'S'

                  end

               configList.configParmList.lineExistsFlag.j = 1
               newConfigList.configParmList.lineExistsFlag.i = 1
               leave

            end

      end

   end

   /*

      Display all deleted PARM lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Deleted PARM Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to configList.configParmListSize

      if (configList.configParmList.lineExistsFlag.i = 0) then
         do

            str = configList.configParmList.variableName.i || ' = ' || configList.configParmList.variableValue.i
            call lineout resultsFileName, str
            configList.configParmList.lineCurrentStatus.i = 'D'

         end

   end

   /*

      Display all new PARM lines.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('New PARM Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newConfigList.configParmListSize

      if (newConfigList.configParmList.lineExistsFlag.i = 0) then
         do

            str = newConfigList.configParmList.variableName.i || ' = ' || newConfigList.configParmList.variableValue.i
            call lineout resultsFileName, str

         end

   end

return (0)

/*

   Function    : searchFileList
   Description : Searches through the database for the specified file name.
   Inputs      : keyValue = The file name to search for in the database.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The position of the file name in the database, or a value of zero if the file name was not in the database.
   Modified    : 07/07/93 DWP Initial coding.
   Notes       :

*/

searchFileList: procedure expose fileList.

   parse arg keyValue

   result = 0
   min = 1
   max = fileList.fileListSize

   /*

      Search for the key in the sorted array.  Exit when the key is found or when no more progress can be made.

   */

   do while (min <= max & result = 0)

      mid = (max + min) % 2

      select

         when (keyValue > fileList.fileName.mid) then
            do

               min = mid + 1

            end

         when (keyValue < fileList.fileName.mid) then
            do

               max = mid - 1

            end

         otherwise
            do

               result = mid

            end

      end

   end

return (result)

/*

   Function    : compareFileLists
   Description : Compares the list obtained from the database with the list obtained from the local DASD of the workstation.
   Inputs      : resultsFileName = The name of the file in which to place the results of the comparison.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/07/93 DWP Initial coding.
   Notes       :

*/

compareFileLists:  procedure expose fileList. newFileList.

   parse arg resultsFileName

   /*

      Check each files on local DASD to see if it exists in the database.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Modified Files Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newFileList.fileListSize

      /*

         If the file names match, then check the file attributes, otherwise, go to the next local file.

      */

      j = searchFileList(newFileList.fileName.i)

      if (j \= 0) then
         do

            fileList.fileExistsFlag.j = 1
            newFileList.fileExistsFlag.i = 1

            /*

               If the file name entry exists in the database, but has been deleted at some point in the past, mark it as
               undeleted and display an informational message.

            */

            if (fileList.fileCurrentStatus.j \= 'D') then
               do

                  fileList.fileCurrentStatus.j = ''

               end
            else
               do

                  call lineout resultsFileName, 'Undeleted File    : ' || fileList.fileName.j
                  fileList.fileCurrentStatus.j = 'U'

               end

            /*
 
               If the modified date/time stamp database entry does not match the current modified date/time stamp, update the
               date/time stamp and display an informational message.

            */

            if (fileList.fileModifiedDate.j \= newFileList.fileModifiedDate.i | fileList.fileModifiedTime.j \= newFileList.fileModifiedTime.i) then
               do

                  call lineout resultsFileName, 'Modified Date/Time: Old = ' || left(fileList.fileModifiedDate.j || ' ' || fileList.fileModifiedTime.j, 14) || ', New = ' || left(newFileList.fileModifiedDate.i || ' ' ||,
                     newFileList.fileModifiedTime.i, 14) || ', ' || fileList.fileName.j

                  fileList.fileModifiedDate.j = newFileList.fileModifiedDate.i
                  fileList.fileModifiedTime.j = newFileList.fileModifiedTime.i
                  fileList.fileCurrentStatus.j = fileList.fileCurrentStatus.j || 'M'

               end 

            /*

               If the database entry file size does not match the current file size, update the file size and display an 
               informational message.

            */

            if (fileList.fileSize.j \= newFileList.fileSize.i) then
               do

                  call lineout resultsFileName, 'Size              : Old = ' || left(fileList.fileSize.j, 14) || ', New = ' || left(newFileList.fileSize.i, 14) || ', ' || fileList.fileName.j
                  fileList.fileSize.j = newFileList.fileSize.i
                  fileList.fileCurrentStatus.j = fileList.fileCurrentStatus.j || 'M'

               end

            /*

               If the database entry file attributes do not match the current file attributes, update the file attributes and 
               display an informational message.

            */

            if (fileList.fileAttributes.j \= newFileList.fileAttributes.i) then
               do

                  call lineout resultsFileName, 'Attributes        : Old = ' || left(fileList.fileAttributes.j, 14) || ', New = ' || left(newFileList.fileAttributes.i, 14) || ', ' || fileList.fileName.j
                  fileList.fileAttributes.j = newFileList.fileAttributes.i
                  fileList.fileCurrentStatus.j = fileList.fileCurrentStatus.j || 'M'

               end

            /*

               If no differences were detected, mark the file as unchanged.

            */

            if (length(fileList.fileCurrentStatus.j) = 0) then
               do

                  fileList.fileCurrentStatus.j = 'S'
   
               end

         end

   end

   /*

      Display informational messages indicating all of the database entries that have been deleted.  Also mark the file deleted in
      the database.

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Deleted Files Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to fileList.fileListSize

      if (fileList.fileExistsFlag.i = 0 & fileList.fileCurrentStatus.i \= 'D') then
         do

            call lineout resultsFileName, fileList.fileName.i
            fileList.fileCurrentStatus.i = 'D'

         end

   end

   /*

      Display informational messages indicating all of the new files.  

   */

   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('New Files Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to newFileList.fileListSize

      if (newFileList.fileExistsFlag.i = 0) then
         do

            call lineout resultsFileName, newFileList.fileName.i

         end

   end

return (0)

/*

   Function    : createReport
   Description : Generates the header of the report.
   Inputs      : reportFileName  = The name of the file in which to place the report.
                 errorFileName   = The name of the file in which to place error messages.
                 resultsFileName = The name of the file in which to place the results of the comparison.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/13/93 DWP Initial coding.
   Notes       :

*/

createReport: procedure

   parse arg reportFileName, errorFileName, resultsFileName

   /*

      Build the header of the report.

   */

   call lineout reportFileName, ''
   call lineout reportFileName, copies('=', 80)
   call lineout reportFileName, center('Post-Installation Report Of Machine Differences (PIROMD)', 80)
   call lineout reportFileName, center('Report Date: ' || date() || ' ' || time(), 80)
   call lineout reportFileName, copies('=', 80)
   call lineout reportFileName, ''

   call lineout reportFileName, ''
   call lineout reportFileName, copies('-', 80)
   call lineout reportFileName, center('Error Messages Section', 80)
   call lineout reportFileName, copies('-', 80)
   call lineout reportFileName, ''

   /*

      Copy the error messages to the report.

   */

   do while (lines(errorFileName) > 0)

      call lineout reportFileName, linein(errorFileName)

   end

   call lineout reportFileName, ''

   /*

      Copy the results to the report.

   */

   do while (lines(resultsFileName) > 0)

      call lineout reportFileName, linein(resultsFileName)

   end

   call stream reportFileName, 'C', 'CLOSE'
   call stream errorFileName, 'C', 'CLOSE'
   call stream resultsFileName, 'C', 'CLOSE'

return (0)

/*

   Function    : PiromdMain
   Description : The main entry point to the Piromd Main module.
   Inputs      : databaseFileName   = The name of the database which contains information about each of the files on the local DASD
                                      of the workstation being queried.
                 reportFileName     = The name of the file in which to place the report.
                 configSysFileName  = The name of the OS/2 Config.Sys file to use during processing.
                 updateDatabaseFlag = A flag indicating whether or not the database should be updated.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/06/93 DWP Initial coding.
   Notes       :

*/

PiromdMain: procedure

   parse arg databaseFileName, reportFileName, configSysFileName, updateDatabaseFlag

   errorFileName =  SysTempFileName('PIROMD??.ERR') 
   resultsFileName = SysTempFileName('PIROMD??.RES') 
   result = initializeWorkstation(databaseFileName, errorFileName)

   if (result = 0) then
      do

         result = loadDatabase(databaseFileName, errorFileName)

         if (result = 0) then
            do 

               result = loadNewConfigFile(configSysFileName, errorFileName)

               if (result = 0) then
                  do

                     result = loadNewFileList(errorFileName)

                     if (result = 0) then
                        do

                           call compareConfigLists resultsFileName

                           call compareFileLists resultsFileName
                           result = 0

                           if (updateDatabaseFlag = 1) then
                              do

                                 result = saveDatabase(databaseFileName, errorFileName)

                              end
                           
                        end

                  end

            end

      end

   errMsg = stream(errorFileName, 'C', 'CLOSE')
   errMsg = stream(resultsFileName, 'C', 'CLOSE')
   errNo = createReport(reportFileName, errorFileName, resultsFileName)
   errNo = SysFileDelete(errorFileName)
   errNo = SysFileDelete(resultsFileName)

return (result)

