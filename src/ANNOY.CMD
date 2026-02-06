/* Annoy.CMD */

call RXFuncAdd 'SysSleep', 'RexxUtil', 'SysSleep'

parse arg LANId LoopCount SleepTime Message

if (length(LANId) > 0 & length(LoopCount) > 0 & length(SleepTime) > 0 & length(Message) > 0) then
   do

      do loopcount

         "@net send " lanid message
         call SysSleep(sleeptime)

      end

   end

return
