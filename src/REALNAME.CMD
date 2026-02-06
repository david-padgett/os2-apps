/* */
parse arg Param

if (length(Param)) > 0 then
   do

      say 'Real Name = ' || FullName(Param)

   end

return

