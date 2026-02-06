/*

   File        : DumpIni.Cmd
   Module      : DumpIni
   System      : Utility
   Description : Displays the user and system OS/2 ini files.
   Modified    : 08/17/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysIni', 'RexxUtil', 'SysIni'

/*

   Function    : main
   Description : The main entry point to the DumpIni program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 08/17/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   /*

      Initialize the control variables, then process the command line.

   */

   result = 0
   hideDataFlag = 0
   hideKeysFlag = 0
   displayHelpScreen = 1
   ttlArgs = ArgList(Parms)

   /*

      Determine if any command line parameters were specified, if none were, then display the help screen.

   */

   if (ttlArgs > 0) then
      do

         /*

            Examine each of the command line parameters.

         */

         do i = 1 to ttlArgs

            pull str

            select

               /*

                  Process command line switches.

               */

               when (pos(left(str, 1), '-/') > 0) then
                  do

                     select

                        /*

                           Do not display the application/key data.

                        */

                        when (right(str, length(str) - 1) = 'D') then
                           do

                              hideDataFlag = 1

                           end
 
                        /*

                           Do not display the application keys.

                        */

                        when (right(str, length(str) - 1) = 'K') then
                           do

                              hideKeysFlag = 1

                           end

                        otherwise
                           do

                              result = -1

                           end

                     end  

                  end

               otherwise
                  do

                     if (str = 'USER' | str = 'SYSTEM' | str = 'BOTH' | length(stream(str, 'C', 'QUERY EXISTS')) > 0) then
                        do

                           iniType = str

                        end
                     else
                        do

                           result = -1

                        end

                  end

            end  

         end

         /*

            Display the OS/2 Ini file(s).

         */

         if (result = 0) then
            do

               displayHelpScreen = 0
               result = dumpIniMain(hideDataFlag, hideKeysFlag, iniType)

            end

      end

   /*

      Display the help screen.

   */

   if (displayHelpScreen = 1) then
      do

         say 'DumpIni V1.0'
         say
         say '   Purpose: Displays the contents of the OS/2 INI files.'
         say
         say '   Usage  : DumpIni [(- | /)<processSwitch>] [<iniType>]'
         say
         say '      Process Switches:'
         say
         say '         D - Do not display application/key data.'
         say '         K - Do not display application keys.'
         say
         say '      Ini Type:'
         say
         say '         USER     - The User Ini file, usually OS2.INI.'
         say '         SYSTEM   - The System Ini file, usually OS2SYS.INI.'
         say '         BOTH     - Both the USER and SYSTEM Ini files.'
         say '         fileName - Any valid file name that refers to an Ini file.'
         say

      end

return (result)

/*

   Function    : displayKeyData
   Description : Displays the data associated with a key.
   Inputs      : iniType         = The type of OS/2 Ini file being viewed.
                 applicationName = The name of the application being queried.
                 keyValue        = The value of the key being queried.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 08/17/93 DWP Initial coding.
   Notes       :

*/

displayKeyData: procedure

   parse arg iniType, applicationName, keyValue

   /*

      Get the key data.  Exit if an error occurs.

   */

   data = SysIni(iniType, applicationName, keyValue)

   if (data = 'ERROR:') then
      do

         errMsg = 'Unable to retrieve data for the application "' || applicationName || '" and key "' || keyValue || '".'
         say errMsg

      end
   else
      do

         /*

            Display the key data.

         */

         errMsg = ''
         call HexDump data, d2c(0) || d2c(7) || d2c(8) || d2c(9) || d2c(10) || d2c(12) || d2c(13) || d2c(26) || d2c(27), 1, 4, ''

      end

   result = errMsg

return (result)

/*

   Function    : displayKeys
   Description : Displays the keys associated with an application.
   Inputs      : iniType         = The type of OS/2 Ini file being viewed.
                 applicationName = The name of the application being queried.
                 hideDataFlag    = A flag indicating whether or not the application/key data is to be displayed.                 
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 08/17/93 DWP Initial coding.
   Notes       :

*/

displayKeys: procedure

   parse arg iniType, applicationName, hideDataFlag

   /*

      Get the keys associated with the current application.  Exit if an error occurs.

   */

   if (SysIni(iniType, applicationName, 'ALL:', 'keyList.') = 'ERROR:') then
      do

         errMsg = 'Unable to retrieve a list of keys for the application "' || applicationName || '".'
         say errMsg

      end
   else
      do

         errMsg = ''

         /*

            Process each of the keys.

         */

         do i = 1 to keyList.0

            /*

               Display the current key name.  Continue with the current key only if the key data is to be displayed.

            */

            say '     ' || keyList.i

            if (hideDataFlag = 0) then
               do

                  say
                  result = displayKeyData(iniType, applicationName, keyList.i)
                  say

               end

         end

      end

   result = errMsg

return (result)

/*

   Function    : dumpIniMain
   Description : The main entry point to the DumpIni module.
   Inputs      : hideDataFlag = A flag indicating whether or not the application/key data is to be displayed.
                 hideKeysFlag = A flag indicating whether or not the application keys are to be displayed.
                 iniType      = The type of OS/2 Ini file being viewed.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 08/17/93 DWP Initial coding.
   Notes       :

*/

dumpIniMain: procedure

   arg hideDataFlag, hideKeysFlag, iniType

   /*

      Attempt to retrieve a list of the applications in the OS/2 Ini files.

   */

   if (SysIni(iniType, 'ALL:', 'appList.') = 'ERROR:') then
      do

         errMsg = 'Unable to retrieve a list of applications in the OS/2 Ini file.'
         say errMsg

      end
   else
      do

         say
         errMsg = ''

         /*

            Process the list of application names.

         */

         do i = 1 to appList.0

            /*

               Display the next application name, along with its key names and values, if necessary.

            */

            if (hideKeysFlag = 1) then
               do

                  say appList.i 

               end
            else
               do

                  say appList.i || ' ' || copies('-', 78 - length(appList.i))
                  say
                  errMsg = displayKeys(iniType, appList.i, hideDataFlag)
                  say

               end

         end

      end

   /*

      Display an error message, if there is one.

   */

   if (length(errMsg) = 0) then
      do

         result = 0

      end
   else
      do

         say errMsg
         result = -1

      end

return (result)

