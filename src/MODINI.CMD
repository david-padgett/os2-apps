/*

   File        : ModIni.Cmd
   Module      : ModIni
   System      : Install
   Description : Modifies Microsoft Windows INI files.
   Modified    : 09/07/93 DWP Created.
   Notes       :

*/

   call RxFuncAdd 'SysFileDelete', 'RexxUtil', 'SysFileDelete'
   call RxFuncAdd 'SysTempFileName', 'RexxUtil', 'SysTempFileName'

/*

   Function    : main
   Description : The entry point to the ModIni program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Nothing.
   Modified    : 09/07/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   retVal = 0
   ttlArgs = ArgList(Parms)

   if (ttlArgs = 0) then
      do

         say
         say 'ModIni V1.0'
         say
         say '   Usage:  ModIni {(- | /)<Switch>}'
         say
         say '   Switches:'
         say
         say '      A               = Add new line to Ini file.'
         say '      M               = Modify existing line in Ini file.'
         say '      R               = Remove existing line from Ini file.'
         say '      F<fileName>     = The name of the Ini file being modified.'
         say '      S<sectionName>  = The section of the Ini file being modified.'
         say '      C<dataValue>    = Current data line value (required by Modify/Remove).'
         say '      N<dataValue>    = New data line value (required by Add/Modify).'
         say '      L<dataPosition> = Location in section of new lines (B - beg., E - end).'
         say '      B               = Ignore blanks during comparisons.'
         say '      E               = Ignore case during comparisons.'
         say '      D               = Allow duplicates to be added/modified/removed.'

      end
   else
      do

         processType = ''
         iniFileName = ''
         iniFileSection = ''
         currentIniFileData = ''
         newIniFileData = ''
         dataPosition = 'E'
         ignoreBlanksFlag = 0
         ignoreCaseFlag = 0
         allowDuplicatesFlag = 0

         do i = 1 to ttlArgs

            parse pull str

            select

               when (pos(left(str, 1), '-/') \= 0) then
                  do

                     select

                        when (translate(substr(str, 2, 1)) = 'A') then
                           do

                              processType = 'A'

                           end

                        when (translate(substr(str, 2, 1)) = 'M') then
                           do

                              processType = 'M'

                           end

                        when (translate(substr(str, 2, 1)) = 'R') then
                           do

                              processType = 'R'

                           end

                        when (translate(substr(str, 2, 1)) = 'F') then
                           do

                              iniFileName = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'S') then
                           do

                              iniFileSection = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'C') then
                           do

                              currentIniFileData = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'N') then
                           do

                              newIniFileData = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'L') then
                           do

                              dataPosition = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'B') then
                           do

                              ignoreBlanksFlag = 1

                           end

                        when (translate(substr(str, 2, 1)) = 'E') then
                           do

                              ignoreCaseFlag = 1

                           end

                        when (translate(substr(str, 2, 1)) = 'D') then
                           do

                              allowDuplicatesFlag = 1

                           end

                        otherwise
                           do

                              say 'ModIni: Error: Invalid switch "' || translate(substr(str, 2, 1))) || '" encountered.'
                              result = -1

                           end

                     end

                  end

               otherwise
                  do

                     say 'ModIni: Error: Invalid parameter "' || str || '" encountered.'
                     result = -1

                  end

            end

         end

         retVal = modIniMain(processType, iniFileName, iniFileSection, currentIniFileData, newIniFileData, dataPosition, ignoreBlanksFlag, ignoreCaseFlag, allowDuplicatesFlag)

      end

return (retVal)

/*

   Function    : loadIniFile
   Description : Loads the specified Ini file into memory and places it onto the current REXX queue.
   Inputs      : iniFileName = The name of the Ini file being modified.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The total number of lines placed on the current REXX queue if no errors occurred, otherwise, a value of zero.
   Modified    : 09/08/93 DWP Initial coding.
   Notes       :

*/

loadIniFile: procedure

   parse arg iniFileName

   retVal = -1

   if (length(iniFileName) \= 0) then
      do

         errText = stream(iniFileName, 'C', 'QUERY EXISTS')

         if (length(errText) \= 0) then
            do

               errText = stream(iniFileName, 'C', 'OPEN READ')

               if (errText \= 'ERROR:') then
                  do

                     retVal = 0

                     do while (lines(iniFileName) \= 0)

                        retVal = retVal + 1
                        list.retVal = linein(iniFileName)

                     end

                     do i = retVal to 1 by -1

                        push list.i
      
                     end

                     call stream iniFileName, 'C', 'CLOSE'

                  end

            end

      end

return (retVal)

/*

   Function    : saveIniFile
   Description : Saves to the specified Ini file the contents of the current REXX queue.  The Ini file is over-written.
   Inputs      : iniFileName = The name of the Ini file being modified.
                 ttlLines    = The total number of lines on the current REXX queue that should be placed into the Ini file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/08/93 DWP Initial coding.
   Notes       :

*/

saveIniFile: procedure

   parse arg iniFileName, ttlLines

   retVal = -1

   do i = 1 to ttlLines

      parse pull tempList.i

   end

   if (length(iniFileName) \= 0) then
      do

         tempFileName = filespec('DRIVE', iniFileName) || filespec('PATH', iniFileName) || SysTempFileName('ModIni.???')
         errText = stream(tempFileName, 'C', 'OPEN WRITE')

         if (errText \= 'ERROR:') then
            do

               retVal = 0

               do i = 1 to ttlLines

                  call lineout tempFileName, tempList.i

               end

               call stream tempFileName, 'C', 'CLOSE'
               errNo = SysFileDelete(iniFileName)

               if (errNo \= 0) then
                  do

                     say 'ModIni: Error: Unable to delete the file "' || iniFileName || '".'
                     retVal = -1

                  end
               else
                  do

                     "@REN " || tempFileName || " " || filespec('NAME', iniFileName) || " >NUL 2>NUL"

                     if (rc \= 0) then
                        do

                           say 'ModIni: Error: Unable to rename the file "' || tempFileName || '" to "' || filespec('NAME', iniFileName) || '".'
                           retVal = -1

                        end

                  end

            end

      end

return (retVal)

/*

   Function    : addSquareBrackets
   Description : Encloses a string in square brackets, if necessary.
   Inputs      : workStr = The string to query and possibly modify.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the parameter workStr.
   Modified    : 09/08/93 DWP Initial coding.
   Notes       :

*/

addSquareBrackets: procedure

   parse arg workStr

   retVal = strip(workStr)

   if (left(retVal, 1) \= '[') then
      do

         retVal = '[' || retVal

      end

   if (right(retVal, 1) \= ']') then
      do

         retVal = retVal || ']'

      end

return (retVal)

/*

   Function    : removeCommentsFromDataLine
   Description : Removes comments from a string.  Comments begin with a semi-colon and end at the end of the line.
   Inputs      : workStr = The string to query and possibly modify.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the parameter workStr, without comments.
   Modified    : 09/08/93 DWP Initial coding.
   Notes       :

*/

removeCommentsFromDataLine: procedure

   parse arg workStr

   if (pos(';', workStr) \= 0) then
      do

         retVal = strip(left(workStr, pos(';', workStr) - 1))

      end
   else
      do

         retVal = workStr

      end

return (retVal)

/*

   Function    : reformatDataLine
   Description : Removes blanks from and capitalizes a data line, if necessary.
   Inputs      : dataLine         = The line to modify.
                 ignoreBlanksFlag = A flag indicating whether or not to ignore blank spaces in the data line.
                 ignoreCaseFlag   = A flag indicating whether or not to ignore the case of the data line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the parameter dataLine, if no changes were made, otherwise, a capitalized version of the parameter
                 dataLine without blanks.
   Modified    : 09/09/93 DWP Initial coding.
   Notes       :

*/

reformatDataLine: procedure

   parse arg dataLine, ignoreBlanksFlag, ignoreCaseFlag

   retVal = dataLine

   if (ignoreBlanksFlag = 1) then
      do

         retVal = space(retVal, 0)

      end

   if (ignoreCaseFlag = 1) then
      do

         retVal = translate(retVal)

      end

return (retVal)

/*

   Function    : isCorrectSection
   Description : Determines the current section, if possible.
   Inputs      : iniFileSection     = The section being searched for.
                 dataLine           = The current Ini file data line.
                 sectionLocatedFlag = A flag indicating whether or not the section being searched for has been located.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The new value of the parameter sectionLocatedFlag.
   Modified    : 09/09/93 DWP Initial coding.
   Notes       :

*/

isCorrectSection: procedure

   parse arg iniFileSection, dataLine, sectionLocatedFlag

   retVal = sectionLocatedFlag
   str = reformatDataLine(removeCommentsFromDataLine(dataLine), 1, 1)

   if (left(str, 1) = '[' & right(str, 1) = ']') then
      do

         if (dataLine = iniFileSection) then
            do

               retVal = 1

            end
         else
            do

               retVal = 0

            end

      end

return (retVal)

/*

   Function    : addIniFileLine
   Description : Adds a line to the specified Ini file.  If the section doesn't exist, it is created.
   Inputs      : iniFileName         = The name of the Ini file being modified.
                 iniFileSection      = The section of the Ini file being modified.
                 newIniFileData      = The line of the Ini file being added.
                 dataPosition        = The position of the line in the section, either B (beginning of section) or E (end of 
                                       section).
                 ignoreBlanksFlag    = A flag indicating whether or not to ignore blank spaces in the data line.
                 ignoreCaseFlag      = A flag indicating whether or not to ignore the case of the data line.
                 allowDuplicatesFlag = A flag indicating whether or not duplicates may be added to a section of an Ini file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/08/93 DWP Initial coding.
   Notes       :

*/

addIniFileLine: procedure

   parse arg iniFileName, iniFileSection, newIniFileData, dataPosition, ignoreBlanksFlag, ignoreCaseFlag, allowDuplicatesFlag

   retVal = 0

   /*

      Validate the parameters.

   */

   ttlLines = loadIniFile(iniFileName)

   if (ttlLines = -1) then
      do

         say 'ModIni: Error: Unable to load the Ini file "' || iniFileName || '".'
         retVal = -1

      end
   else
      do

         /*

            Retrieve the Ini file lines from the current REXX queue.

         */

         do tempListPos = 1 to ttlLines

            parse pull tempList.tempListPos

         end

      end

   if (pos(translate(dataPosition), 'BE') = 0) then
      do

         say 'ModIni: Error: Invalid data position.'
         retVal = -1

      end

   if (length(iniFileSection) \= 0) then
      do

         iniFileSection = addSquareBrackets(reformatDataLine(iniFileSection, ignoreBlanksFlag, ignoreCaseFlag))

      end
   else
      do

         say 'ModIni: Error: Invalid section name.'
         retVal = -1

      end

   if (retVal = 0) then
      do

         iniListPos = 0
         sectionListPos = 0
         sectionLocatedFlag = 0
         dataAddedFlag = 0
         duplicateDataLineDetectedFlag = 0
         
         /*

            Process all the lines in the Ini file.

         */

         do tempListPos = 1 to ttlLines

            str = reformatDataLine(removeCommentsFromDataLine(tempList.tempListPos), ignoreBlanksFlag, ignoreCaseFlag)
            sectionLocatedFlag = isCorrectSection(iniFileSection, str, sectionLocatedFlag)

            if (sectionLocatedFlag = 1) then
               do

                  sectionListPos = sectionListPos + 1
                  sectionList.sectionListPos = tempList.tempListPos

                  if (str = reformatDataLine(removeCommentsFromDataLine(newIniFileData), ignoreBlanksFlag, ignoreCaseFlag)) then
                     do

                        duplicateDataLineDetectedFlag = 1

                     end

               end
            else
               do

                  if (sectionListPos \= 0) then
                     do 

                        /*

                           Add the section header to the Ini list, then remove it from the section list.

                        */

                        if (length(iniList.iniListPos) \= 0) then
                           do

                              iniListPos = iniListPos + 1
                              iniList.iniListPos = ''

                           end

                        iniListPos = iniListPos + 1
                        iniList.iniListPos = sectionList.1
                        sectionList.1 = ''
                        sectionListStartPos = 2

                        /*

                           Add the new data line to the section list in the appropriate region of the section.

                        */

                        if (duplicateDataLineDetectedFlag = 0 | allowDuplicatesFlag = 1) then
                           do

                              if (translate(dataPosition) = 'E') then
                                 do

                                    if (length(sectionList.sectionListPos) \= 0) then
                                       do

                                          sectionListPos = sectionListPos + 1

                                       end

                                    sectionList.sectionListPos = newIniFileData
                                    sectionListPos = sectionListPos + 1
                                    sectionList.sectionListPos = ''

                                 end
                              else
                                 do

                                    if (length(sectionList.2) = 0) then
                                       do

                                          sectionList.2 = newIniFileData

                                       end
                                    else
                                       do

                                          sectionList.1 = newIniFileData
                                          sectionListStartPos = 1
                                          iniListPos = iniListPos + 1
                                          iniList.iniListPos = ''

                                       end

                                 end

                           end

                        /*

                           Add the section list to the Ini list.

                        */

                        do i = sectionListStartPos to sectionListPos

                           iniListPos = iniListPos + 1
                           iniList.iniListPos = sectionList.i

                        end

                        dataAddedFlag = 1
                        sectionListPos = 0

                     end

                  iniListPos = iniListPos + 1
                  iniList.iniListPos = tempList.tempListPos

               end

         end

         /*

            If the data line has not been added yet, then the section does not currently exist in the Ini file.  Added the section,
            and then add the data line. 

         */

         if (dataAddedFlag = 0) then
            do

               /*

                  Put a blank line between the last line of the Ini file and the new section line, if necesary.

               */

               if (length(iniList.iniListPos) \= 0) then
                  do

                     iniListPos = iniListPos + 1
                     iniList.iniListPos = ''

                  end

               iniListPos = iniListPos + 1
               iniList.iniListPos = iniFileSection
               iniListPos = iniListPos + 1
               iniList.iniListPos = ''
               iniListPos =  iniListPos + 1
               iniList.iniListPos = newIniFileData

            end

         do i = iniListPos to 1 by -1

            push iniList.i

         end

         retVal = saveIniFile(iniFileName, iniListPos)

      end

return (retVal)

/*

   Function    : modifyIniFileLine
   Description : Modifies a line in the specified Ini file.
   Inputs      : iniFileName         = The name of the Ini file being modified.
                 iniFileSection      = The section of the Ini file being modified.
                 currentIniFileData  = The line of the Ini file being changed.
                 newIniFileData      = The line of the Ini file being added.
                 ignoreBlanksFlag    = A flag indicating whether or not to ignore blank spaces in the data line.
                 ignoreCaseFlag      = A flag indicating whether or not to ignore the case of the data line.
                 allowDuplicatesFlag = A flag indicating whether or not duplicates may be added to a section of an Ini file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/08/93 DWP Initial coding.
   Notes       :

*/

modifyIniFileLine:  procedure

   parse arg iniFileName, iniFileSection, currentIniFileData, newIniFileData, ignoreBlanksFlag, ignoreCaseFlag, allowDuplicatesFlag

   retVal = 0

   /*

      Validate the parameters.

   */

   ttlLines = loadIniFile(iniFileName)

   if (ttlLines = -1) then
      do

         say 'ModIni: Error: Unable to load the Ini file "' || iniFileName || '".'
         retVal = -1

      end
   else
      do

         /*

            Retrieve the Ini file lines from the current REXX queue.

         */

         do tempListPos = 1 to ttlLines

            parse pull tempList.tempListPos

         end

      end

   if (length(iniFileSection) \= 0) then
      do

         iniFileSection = addSquareBrackets(reformatDataLine(iniFileSection, ignoreBlanksFlag, ignoreCaseFlag))

      end
   else
      do

         say 'ModIni: Error: Invalid section name.'
         retVal = -1

      end

   if (retVal = 0) then
      do

         currentIniFileData = reformatDataLine(removeCommentsFromDataLine(currentIniFileData), ignoreBlanksFlag, ignoreCaseFlag)
         iniListPos = 0
         sectionLocatedFlag = 0
         dataModifiedFlag = 0

         /*

            Process all the lines in the Ini file.

         */

         do tempListPos = 1 to ttlLines

            str = reformatDataLine(removeCommentsFromDataLine(tempList.tempListPos), ignoreBlanksFlag, ignoreCaseFlag)
            sectionLocatedFlag = isCorrectSection(iniFileSection, str, sectionLocatedFlag)

            if (sectionLocatedFlag = 1 & str = currentIniFileData & (dataModifiedFlag = 0 | allowDuplicatesFlag = 1)) then
               do

                  tempList.tempListPos = newIniFileData
                  dataModifiedFlag = 1

               end

            iniListPos = iniListPos + 1
            iniList.iniListPos = tempList.tempListPos

         end

         /*

            If the data line has not been found, display an error message.

         */

         if (dataModifiedFlag = 0) then
            do

               say 'ModIni: Error: Unable to find the line "' || currentIniFileData || '" in the section "' || iniFileSection || '".'
               retVal = -1

            end
         else
            do

               do i = iniListPos to 1 by -1

                  push iniList.i

               end

               retVal = saveIniFile(iniFileName, iniListPos)

            end

      end

return (retVal)

/*

   Function    : removeIniFileLine
   Description : Removes a line from the specified Ini file.
   Inputs      : iniFileName         = The name of the Ini file being modified.
                 iniFileSection      = The section of the Ini file being modified.
                 currentIniFileData  = The line of the Ini file being deleted.
                 ignoreBlanksFlag    = A flag indicating whether or not to ignore blank spaces in the data line.
                 ignoreCaseFlag      = A flag indicating whether or not to ignore the case of the data line.
                 allowDuplicatesFlag = A flag indicating whether or not duplicates may be added to a section of an Ini file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/08/93 DWP Initial coding.
   Notes       :

*/

removeIniFileLine:  procedure

   parse arg iniFileName, iniFileSection, currentIniFileData, ignoreBlanksFlag, ignoreCaseFlag, allowDuplicatesFlag

   retVal = 0

   /*

      Validate the parameters.

   */

   ttlLines = loadIniFile(iniFileName)

   if (ttlLines = -1) then
      do

         say 'ModIni: Error: Unable to load the Ini file "' || iniFileName || '".'
         retVal = -1

      end
   else
      do

         /*

            Retrieve the Ini file lines from the current REXX queue.

         */

         do tempListPos = 1 to ttlLines

            parse pull tempList.tempListPos

         end

      end

   if (length(iniFileSection) \= 0) then
      do

         iniFileSection = addSquareBrackets(reformatDataLine(iniFileSection, ignoreBlanksFlag, ignoreCaseFlag))

      end
   else
      do

         say 'ModIni: Error: Invalid section name.'
         retVal = -1

      end

   if (retVal = 0) then
      do

         currentIniFileData = reformatDataLine(removeCommentsFromDataLine(currentIniFileData), ignoreBlanksFlag, ignoreCaseFlag)
         iniListPos = 0
         sectionLocatedFlag = 0
         dataRemovedFlag = 0

         if (length(currentIniFileData) = 0) then
            do
 
               allowDuplicatesFlag = 1

            end

         /*

            Process all the lines in the Ini file.

         */

         do tempListPos = 1 to ttlLines

            str = reformatDataLine(removeCommentsFromDataLine(templist.tempListPos), ignoreBlanksFlag, ignoreCaseFlag)
            sectionLocatedFlag = isCorrectSection(iniFileSection, str, sectionLocatedFlag)

            if (sectionLocatedFlag = 1 & (str = currentIniFileData | length(currentIniFileData) = 0) & (dataRemovedFlag = 0 | allowDuplicatesFlag = 1)) then
               do

                  dataRemovedFlag = 1

               end
            else
               do

                  iniListPos = iniListPos + 1
                  iniList.iniListPos = templist.tempListPos

               end

         end

         /*

            If the data line has not been found, display an error message.

         */

         if (dataRemovedFlag = 0) then
            do

               say 'ModIni: Error: Unable to find the line "' || currentIniFileData || '" in the section "' || iniFileSection || '".'
               retVal = -1

            end
         else
            do

               do i = iniListPos to 1 by -1

                  push iniList.i

               end

               retVal = saveIniFile(iniFileName, iniListPos)

            end

      end

return (retVal)

/*

   Function    : modIniMain
   Description : The entry point to the ModIni main module.
   Inputs      : processType         = The type of action to perform on the Ini file, either A, M, or R.
                 iniFileName         = The name of the Ini file being modified.
                 iniFileSection      = The section of the Ini file being modified.
                 currentIniFileData  = The line of the Ini file being changed or deleted.
                 newIniFileData      = The line of the Ini file being added or used to replace an existing line.
                 dataPosition        = The position of the line in the section, either B (beginning of section) or E (end of 
                                       section).
                 ignoreBlanksFlag    = A flag indicating whether or not to ignore blank spaces in the data line.
                 ignoreCaseFlag      = A flag indicating whether or not to ignore the case of the data line.
                 allowDuplicatesFlag = A flag indicating whether or not duplicates may be added to a section of an Ini file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/08/93 DWP Initial coding.
   Notes       :

*/

modIniMain: procedure

   parse arg processType, iniFileName, iniFileSection, currentIniFileData, newIniFileData, dataPosition, ignoreBlanksFlag, ignoreCaseFlag, allowDuplicatesFlag

   select

      when (translate(processType) = 'A') then
         do

            retVal = addIniFileLine(iniFileName, iniFileSection, newIniFileData, dataPosition, ignoreBlanksFlag, ignoreCaseFlag, allowDuplicatesFlag)

         end

      when (translate(processType) = 'M') then
         do

            retVal = modifyIniFileLine(iniFileName, iniFileSection, currentIniFileData, newIniFileData, ignoreBlanksFlag, ignoreCaseFlag, allowDuplicatesFlag)

         end

      when (translate(processType) = 'R') then
         do

            retVal = removeIniFileLine(iniFileName, iniFileSection, currentIniFileData, ignoreBlanksFlag, ignoreCaseFlag, allowDuplicatesFlag)

         end

   otherwise
      do

         say 'ModIni: Error: Invalid process type.  Must be "A", "M", or "R".'
         retVal = -1

      end

   end  

return (retVal)

