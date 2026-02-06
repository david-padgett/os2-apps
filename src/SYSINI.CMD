/* 

   File        : SysIni.Cmd
   Module      : Main
   System      : SysIni.Cmd
   Description : Modifies the OS/2 profile files.
   Modified    : 08/26/93 DWP Created.
   Notes       :

*/

   call RxFuncAdd 'SysIni', 'RexxUtil', 'SysIni'

/*

   Function    : main
   Description : The entry point to the SysIni program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Nothing.
   Modified    : 08/26/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   errNo = 0
   retVal = ''
   ttlArgs = ArgList(Parms)

   if (ttlArgs = 0) then
      do

         say
         say 'SysIni V1.0.0'
         say
         say '   Usage: SysIni {(- | \)<Switch>}'
         say
         say '   Switches:'
         say
         say '      H = Toggle hex entry mode for key value (default = off)'
         say '      I = Set the Ini file name (USER, SYSTEM, BOTH, or ini file name)'
         say '      A = Specify the application name'
         say '      K = Specify the key name'
         say '      V = Specify the key value (either character or hex, see H switch)'

      end
   else
      do

         hexModeFlag = 0
         iniFileType = 'BOTH'
         applicationName = ''
         keyName = ''
         keyValue = ''
         i = 1
         applicationModifiableFlag = 1
         keyModifiableFlag = 1
         keyValueModifiableFlag = 1
         getNextArgFlag = 1
         processRequestFlag = 0
         processCompletedFlag = 0

         /*

            Process the command line.

         */

         do while (i <= ttlArgs & length(retVal) = 0)

            if (getNextArgFlag = 1) then
               do

                  parse pull str
                  i = i + 1
 
               end

            getNextArgFlag = 1

            select

               when (pos(left(str, 1), '-\') > 0) then
                  do

                     select

                        when (translate(substr(str, 2, 1)) = 'H') then
                           do

                              if (hexModeFlag = 0) then
                                 do

                                    hexModeFlag = 1

                                 end
                              else
                                 do

                                    hexModeFlag = 0

                                 end

                           end

                        when (translate(substr(str, 2, 1)) = 'I') then
                           do
 
                              iniFileType = translate(right(str, length(str) - 2))

                           end

                        when (translate(substr(str, 2, 1)) = 'A') then
                           do

                              if (applicationModifiableFlag = 0) then
                                 do

                                    getNextArgFlag = 0
                                    processRequestFlag = 1

                                 end
                              else
                                 do

                                    applicationName = right(str, length(str) - 2)
                                    applicationModifiableFlag = 0

                                 end

                           end

                        when (translate(substr(str, 2, 1)) = 'K') then
                           do

                              if (keyModifiableFlag = 0) then
                                 do

                                    getNextArgFlag = 0
                                    processRequestFlag = 1

                                 end
                              else
                                 do

                                    keyName = right(str, length(str) - 2)
                                    keyModifiableFlag = 0

                                 end

                           end

                        when (translate(substr(str, 2, 1)) = 'V') then
                           do

                              if (keyValueModifiableFlag = 0) then
                                 do

                                    getNextArgFlag = 0
                                    processRequestFlag = 1

                                 end
                              else
                                 do

                                    keyValueModifiableFlag = 0

                                    if (hexModeFlag = 0) then
                                       do

                                          keyValue = c2x(right(str, length(str) - 2))

                                       end
                                    else
                                       do

                                          keyValue = space(translate(right(str, length(str) - 2)), 0)

                                       end

                                 end

                           end

                        otherwise
                           do

                              retVal = 'SysIni: Error: Invalid switch "' || right(str, length(str) - 1) || '".'

                           end

                     end  

                  end
 
               otherwise
                  do

                     retVal 'SysIni: Error: Invalid parameter "' || str || '".'

                  end

            end  

            if (processRequestFlag = 1 | i > ttlArgs) then
               do

                  retVal = sysIniMain(iniFileType, applicationName, keyName, keyValue)
                  processRequestFlag = 0
                  applicationModifiableFlag = 1
                  keyModifiableFlag = 1
                  keyValueModifiableFlag = 1

               end

         end

      end

   if (length(retVal) \= 0) then
      do

         say retVal
         errNo = -1

      end

return (errNo)

/*

   Function    : sysIniMain
   Description : The entry point for the SysIni Main module.
   Inputs      : iniFileType     = The type of ini file to manipulate.
                 applicationName = The name of the application to being added,  modified, or deleted.
                 keyName         = The name of the key being added,  modified, or deleted.
                 keyValue        = The value of the key being added or modified.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : A description of the last error that occurred.  A blank value indicates that no errors occurred.
   Modified    : 08/26/93 DWP Initial coding.
   Notes       :

*/

sysIniMain: procedure

   parse arg iniFileType, applicationName, keyName, keyValue

   retVal = ''

   /*

      Validate the iniFileType parameter.   Exit if it is not valid.

   */

   if (iniFileType = 'USER' | iniFileType = 'SYSTEM' | iniFileType = 'BOTH') then
      do

         iniFileName = iniFileType

      end
   else
      do

         iniFileName = stream(iniFileType, 'C', 'QUERY EXISTS')

      end

   if (length(iniFileName) = 0) then
      do

         retVal = 'SysIni: Error: Invalid OS/2 profile file "' || iniFileName || '".'

      end
   else
      do

         /*

            If no application name was specified, then exit.

         */

         if (length(applicationName) = 0) then
            do

               retVal = 'SysIni: Error: Missing application name.'

            end
         else
            do

               if (length(keyName) = 0) then
                  do

                     /*

                        If the key wasn't specified, but a key value was, then exit.

                     */

                     if (length(keyValue) \= 0) then
                        do

                           retVal = 'SysIni: Error: Missing key name.'

                        end
                     else
                        do

                           /*

                              Locate and then delete the specified application, including all of its keys.

                           */

                           if (SysIni(iniFileName, applicationName, 'ALL:', 'keyList.') \= applicationName) then
                              do

                                 retVal = 'SysIni: Error: Unable to locate the application "' || applicationName || '".'

                              end
                           else
                              do

                                 errText = SysIni(iniFileName, applicationName)

                                 if (length(errText) \= 0) then
                                    do

                                       retVal = 'SysIni: Error: Unable to delete the application "' || applicationName || '".'

                                    end

                              end

                        end

                  end
               else
                  do

                     /*

                        If a key value was not specified, then delete the application\key, otherwise, add the application\key to
                        the ini file.

                     */

                     if (length(keyValue) = 0) then
                        do
x = SysIni(iniFileName, applicationName, keyName)
say x
                           if (x \= applicationName) then
                              do

                                 retVal = 'SysIni: Error: Unable to locate the application\key "' || applicationName || '\' || keyName || '".'

                              end
                           else
                              do

                                 errText = SysIni(iniFileName, applicationName, keyName, 'DELETE:')

                                 if (length(errText) \= 0) then
                                    do

                                       retVal = 'SysIni: Error: Unable to delete the application\key "' || applicationName || '\' || keyName || '".'

                                    end

                              end

                        end
                     else
                        do

                           if (verify(keyValue, '0123456789ABCDEF') \= 0 | length(keyValue) // 2 \= 0) then
                              do

                                 retVal = 'SysIni: Error: Invalid keyValue format, must be hex string.'

                              end
                           else
                              do

                                 errText = SysIni(iniFileName, applicationName, keyName, x2c(keyValue))

                                 if (length(errText) \= 0) then
                                    do

                                       retVal = 'SysIni: Error: Unable to add the application\key "' || applicationName || '\' || keyName || '".'

                                    end

                              end

                        end

                  end

            end

      end

return (retVal)

