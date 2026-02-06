/*

   File        : LibInfo.CMD
   Module      : Main
   System      : LibInf
   Description : Displays a report of the information contained in an OS/2 .LIB file.
   Modified    : 07/13/94 DWP Created.
   Notes       :

*/

/*

   Function    : main
   Description : The main entry point to the LibInfo program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/13/94 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   retVal = 0
   ttlArgs = ArgList(Parms)

   do ttlArgs while (retVal = 0)

      parse pull str
      retVal = libInfoMain(str)

   end

return (retVal)

/*

   Function    : libInfoMain
   Description : The entry point to the Main module of the LibInfo system.
   Inputs      : libFileName = The name of the OS/2 .LIB file to query.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 07/13/94 DWP Initial coding.
   Notes       :

*/

libInfoMain: procedure

   parse arg libFileName

   retVal = 0

   if (stream(libFileName, 'C', 'OPEN READ') = 'ERROR:')  then
      do

         retVal = 1

      end
   else
      do

         call displayLibInfo libFileName
         call stream libFileName, 'C', 'CLOSE'

      end

return (retVal)

/*

   Procedure   : displayLibInfo
   Description : Displays the data contained in the specified OS/2 .LIB file in a readable format.
   Inputs      : libFileName = The name of the OS/2 .LIB file to query.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Nothing.
   Modified    : 07/13/94 DWP Initial coding.
   Notes       :

*/

displayLibInfo: procedure

   parse arg libFileName

   retVal = 0
   header = charin(libFileName, 1, 16)
   ttlRecs = DToC(substr(header, 5, 2))
   i = 0

   do while (1)

      i = i + 1
      borChar = charin(libFileName,, 1)

      if (borChar \= d2c(128)) then
         do

            say 'invalid beginning of record character ' || c2d(borChar) borChar
            leave

         end

      apiHeader = charin(libFileName,, 2)
      apiNameLength1 = DToC(charin(libFileName,, 1))
      apiName1 = charin(libFileName,, apiNameLength1)
      unknown1_8 = charin(libFileName,, 8)
      apiNameLength2 = DToC(charin(libFileName,, 1))
      apiName2 = charin(libFileName,, apiNameLength2)
      libNameLength = DToC(charin(libFileName,, 1))
      libName = charin(libFileName,, libNameLength)
      apiOrdinalValue = DToC(charin(libFileName,, 2))
      unknown2_4 = charin(libFileName,, 5)

      ch = charin(libFileName,, 16 - ((stream(libFileName, 'C', 'SEEK +0') - 1) // 16))
      say right(i, 5) || ' ' || left(apiName1, 40) || ' ' || left(libName, 8) || ' ' || right(apiOrdinalValue, 5)

   end

return

