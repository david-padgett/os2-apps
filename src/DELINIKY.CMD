/* 

   File        : DelIniKy.Cmd
   Module      : Main
   System      : DelIniKy.Cmd
   Description : Deletes the specified key from the OS/2 user.ini (OS2.INI) file.
   Modified    : 04/26/93 DWP Created.
   Notes       :

*/

/*

   Function    : main
   Description : The main entry point to the DelIniKey program.
   Inputs      : Key = The key to delete.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Nothing.
   Modified    : 04/26/93 DWP Initial coding.
   Notes       :

*/

   parse arg Key

   str = strip(Key)

   if (length(str) > 0) then
      do

         if (left(str, 1) = '"') then
            do

               str = delstr(str, 1, 1)
               str = delstr(str, length(str), 1)

            end

         app = left(param, pos(',', param) - 1)
         key = substr(param, length(app) + 2, length(param))
         say '   App = ' || app
         say '   Key = ' || key
         call SysIni 'USER', app, key, 'DELETE:'
         say 'Result = ' || result

      end

return