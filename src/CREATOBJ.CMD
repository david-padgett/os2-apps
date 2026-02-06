/*

   File        : CreatObj.Cmd
   Module      : Main
   System      : CreatObj
   Description : Creates OS/2 Workplace Shell objects.
   Modified    : 04/26/93 DWP Created.
   Notes       :

*/

   call RxFuncAdd 'SysCreateObject', 'RexxUtil', 'SysCreateObject'

/*

   Function    : main
   Description : The main entry point to the CreatObj program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/26/93 DWP Initial coding.
                 09/05/93 DWP Recoded for version 1.1.
   Notes       :

*/

   parse arg Parms

   retVal = 0
   ttlArgs = ArgList(Parms)

   if (ttlArgs = 0) then
      do

         say
         say 'CreatObj V1.1'
         say
         say '   Usage:'
         say
         say '      CreatObj [(- | \)<Switch>]'
         say
         say '   Switches:'
         say
         say '      C = Class name of new object (default is WPFolder).'
         say '      T = Title of new object.'
         say '      L = Location or parent object (default is <WP_DESKTOP>).'
         say '      O = Object Id of new object.'
         say '      P = Options of new object (default is no options).'
         say '      D = Duplicate flag, F - fail, U - update, or R - replace (U is default).'
         say '      I = Display informational messages.'
         say
         say '   Note:  Only those switches without default values must be specified.'

      end
   else
      do

         className = 'WPFolder'
         objectTitle = ''
         objectLocation = '<WP_DESKTOP>'
         objectId = ''
         objectOptions = ''
         duplicateFlag = 'U'
         displayStatusFlag = 0

         do i = 1 to ttlArgs

            parse pull str

            select

               when (pos(left(str, 1), '-\') <> 0) then
                  do

                     select

                        when (translate(substr(str, 2, 1)) = 'C') then
                           do

                              className = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'T') then
                           do

                              objectTitle = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'L') then
                           do

                              objectLocation = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'O') then
                           do

                              objectId = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'P') then
                           do

                              objectOptions = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'D') then
                           do

                              duplicateFlag = right(str, length(str) - 2)

                           end

                        when (translate(right(str, length(str) - 1)) = 'I') then
                           do

                              displayStatusFlag = 1

                           end

                        otherwise
                           do

                              say 'CreatObj: Error: Invalid switch "' || translate(substr(str, 2, 1)) || '" encountered.'
                              retVal = -1

                           end

                     end  

                  end

               otherwise
                  do

                     say 'CreatObj: Error: Invalid paramater "' || str || '" encountered.'
                     retVal = -1

                  end

            end  

         end

         if (retVal = 0) then
            do

               retVal = creatObjMain(className, objectTitle, objectLocation, objectId, objectOptions, duplicateFlag, displayStatusFlag)

            end

      end

return (retVal)

/*

   Procedure   : addAngleBrackets
   Description : Adds the '<' and '>' characters to the specified string if they aren't already there.
   Inputs      : Str = The string to modify.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the parameter Str.
   Modified    : 04/26/93 DWP Initial coding.
   Notes       :

*/

addAngleBrackets: procedure

   parse arg Str

   if (left(Str, 1) <> '<') then
      do

         Str = '<' || Str

      end

   if (right(Str, 1) <> '>') then
      do

         Str = Str || '>'

      end

   retVal = Str

return (retVal)

/*

   Function    : creatObjMain
   Description : The entry point to the CreatObj main module.
   Inputs      : 
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The total number of errors that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/26/93 DWP Initial coding.
                 09/05/93 DWP Recoded for version 1.1, added error checking.
   Notes       :

*/

creatObjMain: procedure

   parse arg className, objectTitle, objectLocation, objectId, objectOptions, duplicateFlag, displayStatusFlag

   retVal = 0

   if (length(className) = 0) then
      do

         if (displayStatusFlag = 1) then
            do

               say 'CreatObj: Error: Invalid class name.'

            end

         retVal = retVal + 1

      end

   if (length(objectTitle) = 0) then
      do

         if (displayStatusFlag = 1) then
            do

               say 'CreatObj: Error: Invalid object title.'

            end

         retVal = retVal + 1

      end

   if (length(objectLocation) = 0) then
      do

         if (displayStatusFlag = 1) then
            do

               say 'CreatObj: Error: Invalid object location.'

            end

         retVal = retVal + 1

      end

   if (length(objectId) = 0) then
      do

         if (displayStatusFlag = 1) then
            do

               say 'CreatObj: Error: Invalid object id.'

            end

         retVal = retVal + 1

      end
   else
      do

         objectId = addAngleBrackets(objectId)

      end

   if (length(duplicateFlag) = 0 | pos(duplicateFlag, 'FUR') = 0) then
      do

         if (displayStatusFlag = 1) then
            do

               say 'CreatObj: Error: Invalid duplicate flag.'

            end

         retVal = retVal + 1

      end

   if (retVal = 0) then
      do

         setupString = 'OBJECTID=' || objectId || ';' || objectOptions

         if (displayStatusFlag = 1) then
            do

               say 'CreatObj: SysCreatObject parameters: ' || className || ', ' || objectTitle || ', ' || objectLocation || ', ' || setupString || ', ' || duplicateFlag

            end

         errNo = SysCreateObject(className, objectTitle, objectLocation, setupString, duplicateFlag)


         if (errNo <> 1) then
            do

               if (displayStatusFlag = 1) then
                  do

                     say 'CreatObj: Error: Unable to create object.'

                  end

               retVal = retVal + 1

            end

      end

   if (displayStatusFlag = 1) then
      do

         say 'CreatObj: A total of ' || retVal || ' errors occurred.'

      end

return (retVal)

