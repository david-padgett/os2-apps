/*

   File        : WaitToDie.Cmd
   Module      : Main
   System      : WaitToDie
   Description : Destroys an object on the OS/2 desktop after a delayed period of time.
   Modified    : 04/26/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysSleep', 'RexxUtil', 'SysSleep'
   call RXFuncAdd 'SysDestroyObject', 'RexxUtil', 'SysDestroyObject'

/*

   Function    : main
   Description : The main entry point to the WaitToDie program.
   Inputs      : Params = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/26/93 DWP Initial coding.
   Notes       :

*/

   parse arg Params
 
   exit_flag = 'N'
   result = 0

   /*

      Proceed only if arguments were entered on the command line.

   */

   if (length(Params) = 0) then
      do

         say
         say 'Wait2Die 1.0.0'
         say
         say '   Usage:'
         say
         say '      Wait2Die <WaitTime> <ObjectIDToKill>'
         say
         say '   Parameters:'
         say
         say '      WaitTime       = The time to wait before killing the object'
         say '      ObjectIDToKill = The OBJECTID of the object to be deleted'
         result = -1

      end
   else
      do

         /*

            Split the command line into an argument list.  If at least two arguments were not provided, then exit.

         */

         ttl_args = ArgList(Params)

         if (ttl_args = 2) then
            do

               parse pull wait_time
               parse pull soon_to_be_dead

               /*

                  Add leading and trailing angle brackets, if necessary.

               */

               if (left(soon_to_be_dead, 1) \= '<') then
                  do

                     soon_to_be_dead = '<' || soon_to_be_dead

                  end

               if (right(soon_to_be_dead, 1) \= '>') then
                  do

                     soon_to_be_dead = soon_to_be_dead || '>'

                  end

               /*

                  Sleep for the specified number of seconds, then delete the object.

               */

               call SysSleep wait_time
               call SysDestroyObject Soon_to_be_dead

            end

      end

return (result)
