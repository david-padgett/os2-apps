/* 

   File        : ZapQ.Cmd
   Module      : Main
   System      : ZapQ
   Description : Removes all data from REXX queue(s).
   Modified    : 08/25/93 DWP Created.
   Notes       :
*/

/*

   Function    : main
   Description : The entry point to the ZapQ program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 08/25/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   retVal = 0
   displayQueueContentsFlag = 0
   ttlArgs = ArgList(Parms)
   queueList.0 = 0

   if (ttlArgs > 0) then
      do

         do i = 1 to ttlArgs

            parse pull str

            select

               when (pos(left(str, 1), '-\') > 0) then
                  do

                     select

                        when (translate(right(str, length(str) - 1)) = 'D') then
                           do

                              if (displayQueueContentsFlag = 0) then
                                 do

                                    displayQueueContentsFlag = 1

                                 end
                              else
                                 do

                                    displayQueueContentsFlag = 0

                                 end

                           end

                        otherwise
                           do

                           end

                     end

                  end

               otherwise
                  do

                     j = queueList.0 + 1
                     queueList.j = str
                     queueList.0 = j

                  end

            end

         end

      end

   if (queueList.0 = 0) then
      do

         queueList.0 = 1
         queueList.1 = ''

      end

   do i = 1 to queueList.0

      retVal = zapQMain(queueList.i, displayQueueContentsFlag)

   end

return (retVal)

/*

   Function    : zapQMain
   Description : The entry point to the ZapQ Main module.
   Inputs      : queueName                = The name of the queue to zap.  If no queue is specified, the current REXX queue will be zapped.
                 displayQueueContentsFlag = A flag indicating whether or not the contents of the REXX queue should be displayed as it is zapped.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 08/25/93 DWP Initial coding.
   Notes       :

*/

zapQMain: procedure

   parse arg queueName, displayQueueContentsFlag

   /*

      Switch to the specified queue.

   */

   if (length(queueName) > 0) then
      do

         currentQueue = rxqueue('SET', queueName)

      end

   if (queued() = 0) then
      do

         say 'The REXX queue ' || rxqueue('GET') || ' is empty.'

      end
   else
      do

         ttlEntries = 0

         do while (queued() > 0)

            parse pull str
            ttlEntries = ttlEntries + 1

            if (displayQueueContentsFlag = 1) then
               do

                  say 'Entry #' || right(ttlEntries, 5) || ' = ' || str

               end

         end

      end

   if (length(queueName) > 0) then
      do

         currentQueue = rxqueue('SET', currentQueue)

      end

return (0)
