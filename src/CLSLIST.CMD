/* Classlist.CMD */

call RXFuncAdd 'SysQueryClassList', 'RexxUtil', 'SysQueryClassList'

call SysQueryClassList("list.")

do i = 1 to list.0

   say "Class " i " = " list.i

end
