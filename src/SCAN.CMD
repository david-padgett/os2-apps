/*

   File        : Scan.Cmd
   Module      : Main
   System      : Scan
   Description : Scans a file for text strings.
   Modified    : 04/30/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'

/*

   Function    : main
   Description : The main entry point to the Scan program.
   Inputs      : Params = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/30/93 DWP Initial coding.
   Notes       :

*/

   parse arg Params

   minimum_word_length = 5
   status_flag = 1
   ttl_args = ArgList(Params)
   result = 0

   if (ttl_args = 0) then
      do

         say
         say 'SCAN V1.0.0'
         say
         say '   Usage:'
         say
         say '      Scan {{(- | /) [S | W#]} <File_Name>}'
         say
         say '   Flags:'
         say 
         say '      S  = Toggle status display'
         say '      W# = Alter minimum word length, where # equals the minimum word length'         
         result = -1

      end
   else
      do

         /*

            Process the command line.

         */

         do ttl_args while (result = 0)

            parse pull str

            select

               when (pos(left(str, 1), '-/') > 0 & length(str) >= 2) then
                  do

                     select

                        /*

                           Toggle the status flag.

                        */

                        when (length(str) = 2 & right(translate(str), 1) = 'S') then
                           do

                              if (status_flag = 1) then
                                 do

                                    status_flag = 0

                                 end
                              else
                                 do

                                    status_flag = 1

                                 end

                           end

                        /*

                           Adjust the minimum word length.

                        */

                        when (substr(translate(str), 2, 1) = 'W') then
                           do

                              temp_word_length = right(str, length(str) - 2)

                              if (datatype(temp_word_length, 'N') = 1) then
                                 do

                                    minimum_word_length = temp_word_length

                                 end

                           end

                        /*

                           An invalid switch was specified.

                        */

                        otherwise
                           do

                              result = 13

                           end

                     end

                  end

               otherwise
                  do

                     result = Scan_Main(str, minimum_word_length, status_flag)

                  end

            end

         end

      end

return (result)

/*

   Function    : Scan_Main
   Description : The entry point to the Scan Main module.
   Inputs      : File_Name   = The name of the file to scan.
                 Word_Length = The minimum length of a word in the specified file.
                 Status_Flag = A flag indicating whether or not status information should be displayed.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/30/93 DWP Initial coding.
   Notes       :

*/

Scan_Main: procedure

   parse arg File_Name, Word_Length, Status_Flag

   result = SysFileTree(File_Name, file_tree, 'FO')

   if (result = 0) then
      do

         if (file_tree.0 = 0) then
            do

               result = 2

            end
         else
            do

               if (Status_Flag = 1) then
                  do

                     say
                     say 'Scanning ' || File_Name
                     say

                  end

               current_word = ''

               do while (chars(File_Name) > 0)

                  ch = charin(File_Name)

                  if (ch >= ' ' & ch <= '~') then
                     do

                        current_word = current_word || ch
 
                     end
                  else
                     do

                        if (length(current_word) >= Word_Length) then
                           do

                              say current_word

                           end

                        current_word = ''

                     end

               end

            end

      end
   
return (result)

