/*

   File        : MoveD.Cmd
   Module      : Main
   System      : MoveD
   Description : Moves the contents of one directory to another directory.
   Modified    : 09/15/93 DWP Created.
   Notes       :

*/

/*

   Function    : main
   Description : The entry point to the MoveD program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The total number of errors that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/15/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   ttlArgs = ArgList(Parms)

   if (ttlArgs < 1 | ttlArgs > 2) then
      do

         retVal = 1

      end
   else
      do

         parse pull sourceDirectory

         if (ttlArgs = 2) then
            do

               parse pull targetDirectory

            end
         else
            do

               str = filespec('PATH', directory() || '\.')
               targetDirectory = left(str, length(str) - 1)

            end

         retVal = MoveDir(sourceDirectory, targetDirectory)

      end

return (retVal)
