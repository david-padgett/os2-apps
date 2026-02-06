/*

   File        : EA.Cmd
   Module      : Main
   System      : EA
   Description : Displays information about the extended attributes associated with a file or directory.
   Modified    : 09/01/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysFileDelete', 'RexxUtil', 'SysFileDelete'
   call RXFuncAdd 'SysGetEA', 'RexxUtil', 'SysGetEA'
   call RXFuncAdd 'SysTempFileName', 'RexxUtil', 'SysTempFileName'

/*

   Function    : main
   Description : The entry point to the EA program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/01/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   retVal = 0
   ttlArgs = ArgList(Parms)

   if (ttlArgs = 0) then
      do

         say ''
         say 'EA V1.0'
         say ''
         say '   Usage: EA [(- | /)]<Switch>] [<fileName>] [<extendedAttributeName>]'
         say ''
         say '      Switches:'
         say ''
         say '         D                 = Display a hex dump.'
         say '         F<outputFileName> = Specify an alternate output location.'
         say '         H<hexData>        = New EA data in hex format.'
         say '         C<characterData>  = New EA data in character format.'
         say '         R                 = Remove the specified EA.'
         say ''
         say '      Parameters:'
         say ''
         say '         fileName              = The name of the file or directory to query.'
         say '         extendedAttributeName = The name of the EA to retrieve.'
 
      end
   else
      do

         fileName = ''
         extendedAttributeName = ''
         displayDataFlag = 0
         outputFileName = ''
         newEAData = ''
         removeEAFlag = 0

         do i = 1 to ttlArgs

            parse pull str

            select
   
               when (pos(left(str, 1), '-/') = 1) then
                  do

                     select
   
                        when (translate(right(str, length(str) - 1)) = 'D') then
                           do

                              displayDataFlag = 1

                           end

                        when (translate(substr(str, 2, 1)) = 'F') then
                           do

                              outputFileName = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'H') then
                           do

                              newEAData = right(str, length(str) - 2)

                           end

                        when (translate(substr(str, 2, 1)) = 'C') then
                           do

                              newEAData = c2x(right(str, length(str) - 2))

                           end

                        when (translate(substr(str, 2, 1)) = 'R') then
                           do

                              removeEAFlag = 1

                           end

                        otherwise
                           do

                              say 'Error: EA: An invalid switch, "' || str || '" was encountered.'
                              retVal = -1

                           end

                     end  

                  end

               when (length(fileName) = 0) then
                  do

                     fileName = str

                  end

               when (length(extendedAttributeName) = 0) then
                  do

                     extendedAttributeName = str

                  end

               otherwise
                  do

                     say 'Error: EA: An invalid parameter "' || str || ' was encountered.'
                     retVal = -1

                  end

            end  

         end

         if (retVal = 0) then
            do

               retVal = eaMain(fileName, extendedAttributeName, newEAData, displayDataFlag, removeEAFlag, outputFileName)

            end

      end

return (retVal)

/*

   Function    : displayBlankLine
   Description : Displays a blank line to the appropriate output device.
   Inputs      : outputFileName  = The name of the optional output file.
   Updates     : Nothiing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 09/01/93 DWP Initial coding.
   Notes       :

*/

displayBlankLine: procedure

   parse arg outputFileName

   if (length(outputFileName) = 0) then
      do

         say ''

      end
   else
      do

         call lineout outputFileName, ''

      end

return (0)

/*

   Function    : displayEAList
   Description : Displays a list of the extended attribute names, and optional data, for a file or directory.
   Inputs      : fileName        = The name of the file whose extended attributes are being queried.
                 displayDataFlag = A flag indicating whether or not a data dump of the EA value should be displayed.
                 outputFileName  = The name of the optional output file.
   Updates     : Nothiing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/01/93 DWP Initial coding.
   Notes       :

*/

displayEAList: procedure

   parse arg fileName, displayDataFlag, outputFileName

   /*

      Get the extended attribute data.  Exit if an error occurs.

   */

   retVal = 0
   tempFileName = SysTempFileName('EA.???')
   "@EAUTIL /P /S """ || fileName || """ " || tempFileName || " >NUL 2>NUL"

   if (rc \= 0) then
      do

         say 'Error: EA: Unable to obtain the extended attributes of the file\directory "' || fileName || '".'
         retVal = -1

      end
   else
      do

         errText = stream(tempFileName, 'C', 'OPEN READ')

         if (errText = 'ERROR:') then
            do

               say 'Error: EA: Unable to open the temporary file "' || tempFileName || '".'
               retVal = -1

            end
         else
            do

               call displayBlankLine outputFileName

               if (length(outputFileName) = 0) then
                  do

                     
                     say '??  EA Data Size  EA Name Size  EA Name'
                     say '--  ------------  ------------  -------'

                  end
               else
                  do

                     call lineout outputFileName, '??  EA Data Size  EA Name Size  EA Name'
                     call lineout outputFileName, '--  ------------  ------------  -------'

                  end

               call displayBlankLine outputFileName
               firstPassFlag = 1

               /*

                  Process the contents of the temporary file.

               */

               do while (chars(tempFileName) > 0 & retVal = 0)

                  /*

                     Retrieve the size field stored in the temporary file.

                  */

                  if (firstPassFlag) then
                     do

                        firstPassFlag = 0
                        str = charin(tempFileName,, 4)

                        if (length(str) = 4) then
                           do

                              totalEASize = DToC(str)

                           end
                        else
                           do

                              say 'Error: EA: Unable to load the EA length field in the file "' || tempFileName || '".'
                              retVal = -1

                           end

                     end

                  /*

                     Load the unknown field.  Exit if an error occurs.

                  */

                  unknownData = charin(tempFileName,, 1)

                  if (length(unknownData) \= 1) then
                     do

                        say 'Error: EA: Unable to load the unknown field in the file "' || tempFileName || '".'
                        retVal = -1

                     end
                  else
                     do

                        /*

                           Load the EA name size field.  Exit if an error occurs.

                        */

                        str = charin(tempFileName,, 1)

                        if (length(str) \= 1) then
                           do

                              say 'Error: EA: Unable to load the EA name size field in the file "' || tempFileName || '".'
                              retVal = -1

                           end
                        else
                           do

                              eaNameSize = DToC(str)

                              /*

                                 Load the size of the next EA.  Exit if an error occurs.

                              */

                              str = charin(tempFileName,, 2)

                              if (length(str) \= 2) then
                                 do

                                    say 'Error: EA: Unable to load the attribute length field in the file "' || tempFileName || '".'
                                    retVal = -1

                                 end
                              else
                                 do

                                    eaDataSize = DToC(str)

                                    /*

                                       Load the EA name field.  Exit if an error occurs.

                                    */

                                    eaName = charin(tempFileName,, eaNameSize + 1)

                                    if (length(eaName) \= eaNameSize + 1) then
                                       do

                                          say 'Error: EA: Unable to load the attribute length field in the file "' || tempFileName || '".'
                                          retVal = -1

                                       end
                                    else
                                       do

                                          /*

                                             Load the EA data.  

                                          */

                                          eaData = charin(tempFileName,, eaDataSize)
                                             
                                          /*

                                             Display the EA information.

                                          */
                                                
                                          str = c2x(unknownData) || '     ' || right(eaDataSize, 5) || '          ' || right(eaNameSize, 3) || '       ' || eaName

                                          if (length(outputFileName) = 0) then
                                             do

                                                say str

                                             end
                                          else
                                             do

                                                call lineout outputFileName, str

                                             end

                                          if (displayDataFlag = 1) then
                                             do

                                                call displayBlankLine outputFileName
                                                call hexDump eaData, d2c(0) || d2c(7) || d2c(8) || d2c(9) || d2c(10) || d2c(12) || d2c(13) || d2c(26) || d2c(27), 1, 4, outputFileName
                                                call displayBlankLine outputFileName

                                             end

                                          /*

                                             If the EA data size doesn't match the size of the data retrieved, then exit.
                                             else

                                          */

                                          if (length(eaData) \= eaDataSize) then
                                             do

                                                retVal = -1
                                                say 'Error: EA: Invalid EA data size detected.'

                                             end

                                       end

                                 end

                           end

                     end

               end

               /*

                  Close the temporary file.

               */

               errText = stream(tempFileName, 'C', 'CLOSE')

               if (errText = 'ERROR:') then
                  do

                     say 'Error: EA: Unable to close the temporary file "' || tempFileName || '".'
                     retVal = -1

                  end

            end

         call SysFileDelete(tempFileName)

      end

return (retVal)

/*

   Function    : displayEAValue
   Description : Displays the value of a single EA.
   Inputs      : fileName              = The name of the file being queried.
                 extendedAttributeName = The name of the EA to display.
                 outputFileName        = The name of the optional output file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/01/93 DWP Initial coding.
   Notes       :

*/

displayEAValue: procedure

   parse arg fileName, extendedAttributeName, outputFileName

   errNo = SysGetEA(fileName, extendedAttributeName, 'data')

   if (errNo \= 0) then
      do

         say 'Error: EA: Unable to retrieve data for the extended attribute "' || extendedAttributeName || '".'
         retVal = -1

      end
   else
      do

         call displayBlankLine outputFileName

         if (length(outputFileName) = 0) then
            do

               say '                   File : ' || fileName
               say 'Extended Attribute Name : ' || extendedAttributeName
               say '                   Data : '

            end
         else
            do

               call lineout outputFileName, '                   File : ' || fileName
               call lineout outputFileName, 'Extended Attribute Name : ' || extendedAttributeName
               call lineout outputFileName, '                   Data : '

            end

         call displayBlankLine outputFileName
         call hexDump data, d2c(0) || d2c(7) || d2c(8) || d2c(9) || d2c(10) || d2c(12) || d2c(13) || d2c(26) || d2c(27), 1, 4, outputFileName

      end

return (retVal)

/*

   Function    : updateEAValue
   Description : Adds a new extended attribute or changes the value of an existing extended attribute.
   Inputs      : fileName              = The name of the file being queried.
                 extendedAttributeName = The name of the EA to display.
                 newEAData             = The new value of the EA being added or modified, in hexidecimal format.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/01/93 DWP Initial coding.
   Notes       :

*/

updateEAValue: procedure

   parse arg fileName, extendedAttributeName, newEAData

   retVal = 0

   if (verify(translate(newEAData), '0123456789ABCDEF') \= 0 | length(newEAData) // 2 \= 0) then
      do

         say 'Error: EA: Invalid hex string "' || newEAData || '".'
         result = - 1

      end
   else
      do

         if (SysPutEA(fileName, extendedAttributeName, x2c(newEAData)) \= 0) then
            do

               say 'Error: EA: Unable to add/modify the EA "' || extendedAttributeName || '" in the file "' || fileName || '".'
               result = -1

            end

      end

return (retVal)

/*

*/

deleteEAFromFile: procedure
 
   parse arg fileName, extendedAttributeName

   if (SysPutEA(fileName, extendedAttributeName, '') = 0) then
      do

         retVal = 0

      end
   else
      do

         say 'Error: EA: Unable to remove the EA "' || extendedAttributeName || '" from the file "' || fileName || '".'
         result  = -1

      end

return (retVal)

/*

   Function    : eaMain
   Description : The entry point to the Main module of the EA program.
   Inputs      : fileName              = The name of the file being queried.
                 extendedAttributeName = The name of the EA to display.
                 newEAData             = The optional new value of the extended attribute.
                 displayDataFlag       = A flag indicating whether or not a data dump of the EA value should be displayed.
                 removeEAFlag          = A flag indicating whether or not the EA should be deleted.
                 outputFileName        = The name of the optional output file.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/01/93 DPW Initial coding.
   Notes       :

*/

eaMain: procedure

   parse arg fileName, extendedAttributeName, newEAData, displayDataFlag, removeEAFlag, outputFileName

   if (length(fileName) = 0) then
      do

         say 'Error: EA: Missing file name.'
         result = -1

      end
   else
      do

         if (length(extendedAttributeName) = 0) then
            do

               retVal = displayEAList(fileName, displayDataFlag, outputFileName)

            end
         else
            do

               if (removeEAFlag = 1) then
                  do

                     retVal = deleteEAFromFile(fileName, extendedAttributeName)

                  end
               else
                  do

                     if (length(newEAData) = 0) then
                        do

                           retVal = displayEAValue(fileName, extendedAttributeName, outputFileName)

                        end
                     else
                        do

                           retVal = updateEAValue(fileName, extendedAttributeName, newEAData)

                        end

                  end

            end

      end

return (retVal)

