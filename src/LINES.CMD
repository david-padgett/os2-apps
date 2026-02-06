/*

   File        : Lines.Cmd
   Module      : Main
   System      : Lines
   Description : Displays the number of lines in one or more files.
   Modified    : 04/26/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'

/*

   Function    : main
   Description : The main entry point to the Lines program.
   Inputs      : Params = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/26/93 DWP Initial coding.
   Notes       :

*/

   parse arg Params

   ttl_args = ArgList(Params)

   if (ttl_args = 0) then
      do

         result = -1

      end
   else
      do

         result = 0
         i = 1

         do while (i <= ttl_args & result = 0)

            parse pull str
            result = Lines_Main(str)
            i = i + 1

         end 

      end

return (result)

/*

   Function    : Lines_Main
   Description : The entry point to the Lines Main module.
   Inputs      : File_Name   = The file to query.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/26/93 DWP Initial coding.
   Notes       :

*/

Lines_Main: procedure

   parse arg File_Name

   result = SysFileTree(File_Name, file_tree, 'FO')

   if (result = 0 & file_tree.0 > 0) then
      do

         say
         say 'Line Count for ' || File_Name
         say

         ttl_lines = 0

         do i = 1 to file_tree.0

            cur_ttl = 0

            do while (lines(file_tree.i) > 0)

               call linein file_tree.i
               cur_ttl = cur_ttl + 1

            end

            call stream file_tree.i, 'C', 'CLOSE'
            str = '          ' || cur_ttl
            say right(str, 10) || ' - ' || file_tree.i
            ttl_lines = ttl_lines + cur_ttl
 
         end

         say
         say '      Total Lines: ' || ttl_lines
         say '      Total Files: ' || file_tree.0
         say '   Avg Lines/File: ' || trunc(ttl_lines / file_tree.0)
         result = 0

      end

return (result)

