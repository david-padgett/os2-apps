/*

   File        : HD.Cmd
   Module      : HD
   System      : HD
   Description : Performs a hex dump of a file.
   Modified    : 10/11/93 DWP Created.
   Notes       :
 
*/

/*

   Function    : main
   Description : The entry point to the program HD.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 10/11/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   if (length(Parms) > 0) then
      do

         call hdMain(Parms)

      end

return (0)


/*

   Function    : hdMain
   Description : The entry point to the main module for the program HD.
   Inputs      : fileName = The name of the file to dump.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 10/11/93 DWP Initial coding.
   Notes       :

*/

hdMain: procedure

   parse arg fileName

   size = stream(fileName, 'C', 'QUERY SIZE')

   if (size > 0) then
      do

         str = charin(fileName, 1, size)
         call HexDump str, d2c(0) || d2c(7) || d2c(8) || d2c(9) || d2c(10) || d2c(12) || d2c(13) || d2c(26) || d2c(27), 1, 4, ''

      end

return (0)

