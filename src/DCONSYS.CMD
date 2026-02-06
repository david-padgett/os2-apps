/*

   File        : DConSys.Cmd
   Module      : Main
   System      : DConSys
   Description : This program compares the contents of a workstation over a period of time.
   Modified    : 07/06/93 DWP Created.
   Notes       :

*/

   call RxFuncAdd 'SysTempFileName', 'RexxUtil', 'SysTempFileName'
   call RxFuncAdd 'SysFileDelete', 'RexxUtil', 'SysFileDelete'

/*

   Function    : main
   Description : The main entry point to the DConSys program.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/06/93 DWP Initial coding.
   Notes       : 

*/

   parse arg Parms

   errMsg = ''
   ttlArgs = ArgList(Parms)

   if (ttlArgs < 2) then
      do

         say ''
         say 'DConSys 1.0.0'
         say ''
         say '   Usage: DConSys {(- | /) <Switch>} [<cfgFile1> <cfgFile2> [<rptFileName>]]'
         say ''
         say '   Parameters:'
         say ''
         say '      configFile1    = The name of the 1st config file to compare.'
         say '      configFile2    = The name of the 2nd config file to compare.'
         say '      reportFileName = The name of the report file (default = screen).'
         say ''
         say '   Switches:'
         say ''
         say '      EPM = Place report into EPM Editor.'
         result = -1

      end
   else
      do

         configFile1 = ''
         configFile2 = ''
         reportFileName = SysTempFileName('DCS?????.Rpt')
         reportFileNameIsTemporaryFlag = 1
         startEPMEditorFlag = 0
 
         do i = 1 to ttlArgs

            parse pull str

            select

               when (pos(left(str, 1), '/-') > 0) then
                  do

                     if (translate(right(str, length(str) - 1)) = 'EPM') then
                        do

                           startEPMEditorFlag = 1

                        end


                  end

               when (length(configFile1) = 0) then
                  do
   
                     configFile1 = str
 
                  end

               when (length(configFile2) = 0) then
                  do

                     configFile2 = str

                  end

               otherwise
                  do
 
                     reportFileName = str
                     reportFileNameIsTemporaryFlag = 0

                  end

            end

         end

         /*

            Compare the two configuration files.

         */

         result = dConSysMain(configFile1, configFile2, reportFileName)

         if (result = 0) then
            do

               errMsg = 'The files "' || configFile1 || '" and "' || configFile2 || '" are identical.'

            end
         else
            do

               /*

                  Display the report in EPM, if the -EPM switch was included on the command line.

               */

               if (startEPMEditorFlag = 1) then
                  do

                     "@EPM " || reportFileName

                  end
               else
                  do

                     /*

                        If no report file was specified on the command line, then display the report on the screen.

                     */

                     if (reportFileNameIsTemporaryFlag = 1) then
                        do

                           tempStr = stream(reportFileName, 'C', 'OPEN READ')

                           if (tempStr \= 'READY:') then
                              do
                     
                                 errMsg = 'Unable to open in read-only mode the report file "' || reportFileName || '".'
                                 result = -1

                              end
                           else
                              do

                                 do while (lines(reportFileName) > 0)

                                    say linein(reportFileName)

                                 end

                                 tempStr = stream(reportFileName, 'C', 'CLOSE')

                                 if (tempStr \= 'READY:') then
                                    do

                                       errMsg = 'Unable to close the report file "' || reportFileName ||
                                       result = -1

                                    end

                              end
      
                        end

                  end

            end

         /*

            Delete the report file, if it is temporary.

         */

         if (reportFileNameIsTemporaryFlag = 1) then
            do

               errNo = SysFileDelete(reportFileName)
 
               if (errNo \= 0) then
                  do

                     errMsg = 'Unable to delete the temporary report file "' || reportFileName || '".'
                     result = -1

                  end

            end

      end

   if (length(errMsg) > 0) then
      do

         say errMsg

      end

return (result)

/*

   Function    : loadConfigFile
   Description : Loads the current Config.Sys file into memory.
   Inputs      : configSysfileName = The name of the current Config.Sys file.
                 errorFileName    = The name of the file in which to place error messages.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/07/93 DWP Initial coding.
   Notes       :

*/

loadConfigFile: procedure expose configList.

   parse arg configSysFileName, errorFileName

   configList.configSetListSize = 0
   configList.configParmListSize = 0
   configList.configDeviceListSize = 0
   configList.configDevinfoListSize = 0
   configList.configBaseDevListSize = 0
   configList.configIFSListSize = 0
   configList.configRunListSize = 0

   errMsg = stream(configSysFileName, 'C', 'OPEN READ')

   if (errMsg \= 'READY:') then
      do

         errMsg = 'Unable to open in read mode the file "' || configSysFileName || '".'
         result = -1

      end
   else
      do

         result = 0

         do while (lines(configSysFileName) > 0 & result = 0)

            str = strip(linein(configSysFileName))

            if (length(str) > 0) then
               do

                  equalSignPos = pos('=', str)

                  if (equalSignPos > 0) then
                     do

                        variable = strip(left(str, equalSignPos - 1))
                        value = strip(right(str, length(str) - equalSignPos))

                     end

                  select

                     when (translate(left(str, 3)) = 'REM') then
                        do
                        end

                     when (translate(left(variable, 3)) = 'SET') then
                        do

                           i = configList.configSetListSize + 1
                           configList.configSetList.lineCurrentStatus.i = 'N'
                           configList.configSetList.lineExistsFlag.i = 0
                           configList.configSetList.lineType.i = 1
                           configList.configSetList.variableName.i = strip(right(variable, length(variable) - 3))
                           configList.configSetList.variableValue.i = value
                           configList.configSetListSize = i

                        end

                     when (translate(variable) = 'DEVICE') then
                        do

                           i = configList.configDeviceListSize + 1
                           configList.configDeviceList.lineCurrentStatus.i = 'N'
                           configList.configDeviceList.lineExistsFlag.i = 0
                           configList.configDeviceList.lineType.i = 2
                           configList.configDeviceList.i = value
                           configList.configDeviceListSize = i

                        end

                     when (translate(variable) = 'DEVINFO') then
                        do

                           i = configList.configDevinfoListSize + 1
                           configList.configDevinfoList.lineCurrentStatus.i = 'N'
                           configList.configDevinfoList.lineExistsFlag.i = 0
                           configList.configDevinfoList.lineType.i = 3
                           configList.configDevinfoList.i = value
                           configList.configDevinfoListSize = i

                        end

                     when (translate(variable) = 'BASEDEV') then
                        do

                           i = configList.configBasedevListSize + 1
                           configList.configBasedevList.lineCurrentStatus.i = 'N'
                           configList.configBasedevList.lineExistsFlag.i = 0
                           configList.configBasedevList.lineType.i = 4
                           configList.configBasedevList.i = value
                           configList.configBasedevListSize = i

                        end

                     when (translate(variable) = 'IFS') then
                        do

                           i = configList.configIFSListSize + 1
                           configList.configIFSList.lineCurrentStatus.i = 'N'
                           configList.configIFSList.lineExistsFlag.i = 0
                           configList.configIFSList.lineType.i = 5
                           configList.configIFSList.i = value
                           configList.configIFSListSize = i

                        end

                     when (translate(variable) = 'RUN') then
                        do

                           i = configList.configRunListSize + 1
                           configList.configRunList.lineCurrentStatus.i = 'N'
                           configList.configRunList.lineExistsFlag.i = 0
                           configList.configRunList.lineType.i = 6
                           configList.configRunList.i = value
                           configList.configRunListSize = i

                        end

                     otherwise
                        do

                           if (equalSignPos = 0) then
                              do

                                 errMsg = 'Unknown line detected in "' || configSysFileName || '".'
                                 result = -1

                              end
                           else
                              do

                                 i = configList.configParmListSize + 1
                                 configList.configParmList.lineCurrentStatus.i = 'N'
                                 configList.configParmList.lineExistsFlag.i = 0
                                 configList.configParmList.lineType.i = 7
                                 configList.configParmList.variableName.i = variable
                                 configList.configParmList.variableValue.i = value
                                 configList.configParmListSize = i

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

   Procedure   : initializeConfigList1
   Description : Places the contents of configList. into configList1.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/21/93 DWP Initial coding.
   Notes       :

*/

initializeConfigList1:  procedure expose configList. configList1.

   /*

      Place the contents of the Config.Sys file into first configuration list.

   */

   configList1.configSetListSize = configList.configSetListSize
   configList1.configParmListSize = configList.configParmListSize
   configList1.configDeviceListSize = configList.configDeviceListSize
   configList1.configDevinfoListSize = configList.configDevinfoListSize
   configList1.configBaseDevListSize = configList.configBaseDevListSize
   configList1.configIFSListSize = configList.configIFSListSize
   configList1.configRunListSize = configList.configRunListSize

   do i = 1 to configList1.configSetListSize

      configList1.configSetList.variableName.i = configList.configSetList.variableName.i
      configList1.configSetList.variableValue.i = configList.configSetList.variableValue.i
      configList1.configSetList.lineExistsFlag.i = configList.configSetList.lineExistsFlag.i

   end

   do i = 1 to configList1.configParmListSize

      configList1.configParmList.variableName.i = configList.configParmList.variableName.i
      configList1.configParmList.variableValue.i = configList.configParmList.variableValue.i
      configList1.configParmList.lineExistsFlag.i = configList.configParmList.lineExistsFlag.i

   end

   do i = 1 to configList1.configDeviceListSize

      configList1.configDeviceList.i = configList.configDeviceList.i
      configList1.configDeviceList.lineExistsFlag.i = configList.configDeviceList.lineExistsFlag.i

   end

   do i = 1 to configList1.configDevinfoListSize

      configList1.configDevinfoList.i = configList.configDevinfoList.i
      configList1.configDevinfoList.lineExistsFlag.i = configList.configDevinfoList.lineExistsFlag.i

   end

   do i = 1 to configList1.configBasedevListSize

      configList1.configBasedevList.i = configList.configBasedevList.i
      configList1.configBasedevList.lineExistsFlag.i = configList.configBasedevList.lineExistsFlag.i

   end

   do i = 1 to configList1.configIFSListSize

      configList1.configIFSList.i = configList.configIFSList.i
      configList1.configIFSList.lineExistsFlag.i = configList.configIFSList.lineExistsFlag.i

   end

   do i = 1 to configList1.configRunListSize

      configList1.configRunList.i = configList.configRunList.i
      configList1.configRunList.lineExistsFlag.i = configList.configRunList.lineExistsFlag.i

   end

return (0)

/*

   Procedure   : initializeConfigList2
   Description : Places the contents of configList. into configList2.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/21/93 DWP Initial coding.
   Notes       :

*/

initializeConfigList2:  procedure expose configList. configList2.

   /*

      Place the contents of the Config.Sys file into first configuration list.

   */

   configList2.configSetListSize = configList.configSetListSize
   configList2.configParmListSize = configList.configParmListSize
   configList2.configDeviceListSize = configList.configDeviceListSize
   configList2.configDevinfoListSize = configList.configDevinfoListSize
   configList2.configBaseDevListSize = configList.configBaseDevListSize
   configList2.configIFSListSize = configList.configIFSListSize
   configList2.configRunListSize = configList.configRunListSize

   do i = 1 to configList2.configSetListSize

      configList2.configSetList.variableName.i = configList.configSetList.variableName.i
      configList2.configSetList.variableValue.i = configList.configSetList.variableValue.i
      configList2.configSetList.lineExistsFlag.i = configList.configSetList.lineExistsFlag.i

   end

   do i = 1 to configList2.configParmListSize

      configList2.configParmList.variableName.i = configList.configParmList.variableName.i
      configList2.configParmList.variableValue.i = configList.configParmList.variableValue.i
      configList2.configParmList.lineExistsFlag.i = configList.configParmList.lineExistsFlag.i

   end

   do i = 1 to configList2.configDeviceListSize

      configList2.configDeviceList.i = configList.configDeviceList.i
      configList2.configDeviceList.lineExistsFlag.i = configList.configDeviceList.lineExistsFlag.i

   end

   do i = 1 to configList2.configDevinfoListSize

      configList2.configDevinfoList.i = configList.configDevinfoList.i
      configList2.configDevinfoList.lineExistsFlag.i = configList.configDevinfoList.lineExistsFlag.i

   end

   do i = 1 to configList2.configBasedevListSize

      configList2.configBasedevList.i = configList.configBasedevList.i
      configList2.configBasedevList.lineExistsFlag.i = configList.configBasedevList.lineExistsFlag.i

   end

   do i = 1 to configList2.configIFSListSize

      configList2.configIFSList.i = configList.configIFSList.i
      configList2.configIFSList.lineExistsFlag.i = configList.configIFSList.lineExistsFlag.i

   end

   do i = 1 to configList2.configRunListSize

      configList2.configRunList.i = configList.configRunList.i
      configList2.configRunList.lineExistsFlag.i = configList.configRunList.lineExistsFlag.i

   end

return (0)

/*

   Function    : compareConfigLists
   Description : Compares two versions of the OS/2 Config.Sys file.
   Inputs      : resultsFileName = The name of the file in which to place results of the comparison.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The total number of differences encountered.  A value of zero indicates that no differences were encountered.
   Modified    : 07/13/93 DWP Initial coding.
   Notes       :

*/

compareConfigLists:  procedure expose configList1. configList2.

   parse arg resultsFileName

   /*

      Check each SET line to see if it exists in the database.

   */

   totalMismatches = 0
   call lineout resultsFileName, ''
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, center('Modified SET Lines Section', 80)
   call lineout resultsFileName, copies('-', 80)
   call lineout resultsFileName, ''

   do i = 1 to configList2.configSetListSize

      do j = 1 to configList1.configSetListSize

         if (configList1.configSetList.variableName.j = configList2.configSetList.variableName.i) then
            do

               if (configList1.configSetList.lineCurrentStatus.j \= 'D') then
                  do

                     configList1.configSetList.lineCurrentStatus.j = ''

                  end
               else
                  do

                     str = 'Undeleted line      : SET ' || configList1.configSetList.variableName.j || ' = ' || configList1.configSetList.variableValue.j
                     call lineout resultsFileName, str
                     configList1.configSetList.lineCurrentStatus.j = 'U'
                     totalMismatches = totalMismatches + 1

                  end

               if (configList1.configSetList.variableValue.j \= configList2.configSetList.variableValue.i) then
                  do

                     str = 'Modified line (Old) : SET ' || configList1.configSetList.variableName.j || ' = ' || configList1.configSetList.variableValue.j
                     call lineout resultsFileName, str
                     str = '              (New) : SET ' || configList2.configSetList.variableName.i || ' = ' || configList2.configSetList.variableValue.i
                     call lineout resultsFileName, str
                     configList1.configSetList.variableValue.j = configList2.configSetList.variableValue.i
                     configList1.configSetList.lineCurrentStatus.j = configList1.configSetList.lineCurrentStatus.j || 'M'
                     totalMismatches = totalMismatches + 1

                  end

               if (length(configList1.configSetList.lineCurrentStatus.j) = 0) then
                  do

                     configList1.configSetList.lineCurrentStatus.j = 'S'

                  end

               configList1.configSetList.lineExistsFlag.j = 1
               configList2.configSetList.lineExistsFlag.i = 1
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

   do i = 1 to configList1.configSetListSize

      if (configList1.configSetList.lineExistsFlag.i = 0) then
         do

            str = 'SET ' || configList1.configSetList.variableName.i || ' = ' || configList1.configSetList.variableValue.i
            call lineout resultsFileName, str
            configList1.configSetList.lineCurrentStatus.i = 'D'
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList2.configSetListSize

      if (configList2.configSetList.lineExistsFlag.i = 0) then
         do

            str = 'SET ' || configList2.configSetList.variableName.i || ' = ' || configList2.configSetList.variableValue.i
            call lineout resultsFileName, str
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList1.configDeviceListSize

      notFoundFlag = 1

      do j = 1 to configList2.configDeviceListSize

         if (configList1.configDeviceList.i = configList2.configDeviceList.j) then
            do

               configList1.configDeviceList.lineCurrentStatus.i = 'S'
               configList1.configDeviceList.lineExistsFlag.i = 1
               configList2.configDeviceList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'DEVICE = ' || configList1.configDeviceList.i
            call lineout resultsFileName, str
            configList1.configDeviceList.lineCurrentStatus.i = 'D'
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList2.configDeviceListSize

      if (configList2.configDeviceList.lineExistsFlag.i = 0) then
         do

            str = 'DEVICE = ' || configList2.configDeviceList.i
            call lineout resultsFileName, str
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList1.configDevinfoListSize

      notFoundFlag = 1

      do j = 1 to configList2.configDevinfoListSize

         if (configList1.configDevinfoList.i = configList2.configDevinfoList.j) then
            do

               configList1.configDevinfoList.lineCurrentStatus.i = 'S'
               configList1.configDevinfoList.lineExistsFlag.i = 1
               configList2.configDevinfoList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'DEVINFO = ' || configList1.configDevinfoList.i
            call lineout resultsFileName, str
            configList1.configDevinfoList.lineCurrentStatus.i = 'D'
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList2.configDevinfoListSize

      if (configList2.configDevinfoList.lineExistsFlag.i = 0) then
         do

            str = 'DEVINFO = ' || configList2.configDevinfoList.i
            call lineout resultsFileName, str
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList1.configBasedevListSize

      notFoundFlag = 1

      do j = 1 to configList2.configBasedevListSize

         if (configList1.configBasedevList.i = configList2.configBasedevList.j) then
            do

               configList1.configBasedevList.lineCurrentStatus.i = 'S'
               configList1.configBasedevList.lineExistsFlag.i = 1
               configList2.configBasedevList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'BASEDEV = ' || configList1.configBasedevList.i
            call lineout resultsFileName, str
            configList1.configBasedevList.lineCurrentStatus.i = 'D'
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList2.configBasedevListSize

      if (configList2.configBasedevList.lineExistsFlag.i = 0) then
         do

            str = 'BASEDEV = ' || configList2.configBasedevList.i
            call lineout resultsFileName, str
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList1.configIFSListSize

      notFoundFlag = 1

      do j = 1 to configList2.configIFSListSize

         if (configList1.configIFSList.i = configList2.configIFSList.j) then
            do

               configList1.configIFSList.lineCurrentStatus.i = 'S'
               configList1.configIFSList.lineExistsFlag.i = 1
               configList2.configIFSList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'IFS = ' || configList1.configIFSList.i
            call lineout resultsFileName, str
            configList1.configIFSList.lineCurrentStatus.i = 'D'
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList2.configIFSListSize

      if (configList2.configIFSList.lineExistsFlag.i = 0) then
         do

            str = 'IFS = ' || configList2.configIFSList.i
            call lineout resultsFileName, str
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList1.configRunListSize

      notFoundFlag = 1

      do j = 1 to configList2.configRunListSize

         if (configList1.configRunList.i = configList2.configRunList.j) then
            do

               configList1.configRunList.lineCurrentStatus.i = 'S'
               configList1.configRunList.lineExistsFlag.i = 1
               configList2.configRunList.lineExistsFlag.j = 1
               notFoundFlag = 0
               leave

            end

      end

      if (notFoundFlag = 1) then
         do

            str = 'RUN = ' || configList1.configRunList.i
            call lineout resultsFileName, str
            configList1.configRunList.lineCurrentStatus.i = 'D'
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList2.configRunListSize

      if (configList2.configRunList.lineExistsFlag.i = 0) then
         do

            str = 'RUN = ' || configList2.configRunList.i
            call lineout resultsFileName, str
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList2.configParmListSize

      do j = 1 to configList1.configParmListSize

         if (configList1.configParmList.variableName.j = configList2.configParmList.variableName.i) then
            do

               if (configList1.configParmList.lineCurrentStatus.j \= 'D') then
                  do

                     configList1.configParmList.lineCurrentStatus.j = ''

                  end
               else
                  do

                     str = 'Undeleted line      : ' || configList1.configParmList.variableName.j || ' = ' || configList1.configParmList.variableValue.j
                     call lineout resultsFileName, str
                     configList1.configParmList.lineCurrentStatus.j = 'U'
                     totalMismatches = totalMismatches + 1

                  end

               if (configList1.configParmList.variableValue.j \= configList2.configParmList.variableValue.i) then
                  do

                     str = 'Modified line (Old) : ' || configList1.configParmList.variableName.j || ' = ' || configList1.configParmList.variableValue.j
                     call lineout resultsFileName, str
                     str = '              (New) : ' || configList2.configParmList.variableName.i || ' = ' || configList2.configParmList.variableValue.i
                     call lineout resultsFileName, str
                     configList1.configParmList.variableValue.j = configList2.configParmList.variableValue.i
                     configList1.configParmList.lineCurrentStatus.j = configList1.configParmList.lineCurrentStatus.j || 'M'
                     totalMismatches = totalMismatches + 1

                  end

               if (length(configList1.configParmList.lineCurrentStatus.j) = 0) then
                  do

                     configList1.configParmList.lineCurrentStatus.j = 'S'

                  end

               configList1.configParmList.lineExistsFlag.j = 1
               configList2.configParmList.lineExistsFlag.i = 1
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

   do i = 1 to configList1.configParmListSize

      if (configList1.configParmList.lineExistsFlag.i = 0) then
         do

            str = configList1.configParmList.variableName.i || ' = ' || configList1.configParmList.variableValue.i
            call lineout resultsFileName, str
            configList1.configParmList.lineCurrentStatus.i = 'D'
            totalMismatches = totalMismatches + 1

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

   do i = 1 to configList2.configParmListSize

      if (configList2.configParmList.lineExistsFlag.i = 0) then
         do

            str = configList2.configParmList.variableName.i || ' = ' || configList2.configParmList.variableValue.i
            call lineout resultsFileName, str
            totalMismatches = totalMismatches + 1

         end

   end

   result = totalMismatches

return (result)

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
   call lineout reportFileName, center('DConSys Report', 80)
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

   Function    : dConSysMain
   Description : The entry point to the DConSys Main module.
   Inputs      : configFile1    = The name of the first of two configuration files to compare.
                 configFile2    = The name of the second of two configuration files to compare.
                 reportFileName = The name of the file in which to place the report.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/21/93 DWP Initial coding.
   Notes       :

*/

dConSysMain: procedure

   parse arg configFile1, configFile2, reportFileName

   errorFileName = SysTempFileName('DCS?????.Err')
   resultsFileName = SysTempFileName('DCS?????.Res')
   result = loadConfigFile(configFile1, errorFileName)

   if (result = 0) then
      do

         call initializeConfigList1
         result = loadConfigFile(configFile2, errorFileName)

         if (result = 0) then
            do

               call initializeConfigList2
               result = compareConfigLists(resultsFileName)
               tempStr = stream(errorFileName, 'C', 'CLOSE')
               tempStr = stream(resultsFileName, 'C', 'CLOSE')
               tempNo = createReport(reportFileName, errorFileName, resultsFileName)

            end

      end

   errNo = SysFileDelete(errFileName)
   errNo = SysFileDelete(resultsFileName)

return (result)
