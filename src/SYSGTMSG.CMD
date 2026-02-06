/* */

arg param

call RxFuncAdd 'SysGetMessage', 'RexxUtil', 'SysGetMessage'

if (length(param) > 0) then
   do

      err_msg = SysGetMessage(param)
      say err_msg

   end

return
