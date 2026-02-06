/* */

   call RXFuncAdd 'SysDestroyObject', 'RexxUtil', 'SysDestroyObject'

   parse arg object

   if (length(object) > 0) then
      do

         result = SysDestroyObject(object)
         say 'SysDestroyObject' result object

      end

return
