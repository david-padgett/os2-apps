/* */

   arg newPriority

   call RxFuncAdd 'SysIni', 'RexxUtil', 'SysIni'

   select

      when (newPriority < 64) then
         do

            keyValue = '1,' || newPriority - 32 || ';.'

         end

      when (newPriority < 127) then
         do

            keyValue = '2,' || newPriority - 95 || ';.'

         end
  
      otherwise
         do

            keyValue = '4,' || newPriority - 158 || ';.'

         end

   end

   errTxt = SysIni('SYSTEM', 'PM_SPOOLER', 'PRIORITY', keyValue)

   if (errTxt \= '') then
      do

         say 'Unable to modify the System Spool Print Priority'
         say 'Error Text = ' || errTxt

      end

