/* */

   call RXFuncAdd 'SysGetKey', 'RexxUtil', 'SysGetKey'

   key = 0

   do while (key \= 27)

      key = c2d(SysGetKey('NOECHO'))
      say key

   end
