/*

   File        : HexD.Cmd
   Module      : Main
   System      : HexD
   Description : Lists files in hexidecimal format.
   Modified    : 04/30/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysGetKey', 'RexxUtil', 'SysGetKey'
   call RXFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'
   call RXFuncAdd 'SysCls', 'RexxUtil', 'SysCls'
   call RXFuncAdd 'SysCurPos', 'RexxUtil', 'SysCurPos'

/*

   Function    : main
   Description : The entry point to the HexD program.
   Inputs      : Params = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 06/08/93 DWP Initial coding.
   Notes       :

*/

   parse arg Params


      if (length(Params) = 0) then
         do

            result = 13

         end
      else
         do

            file_list = ''
            ttl_args = ArgList(Params)

            do i = 1 to ttl_args

               pull current_file_spec            
               result = SysFileTree(current_file_spec, file_tree, 'FO')

               if (result = 0 & file_tree.0 > 0) then
                  do
     
                     do j = 1 to file_tree.0

                        file_list = file_list || ' "' || file_tree.j || '"'

                     end

                  end

            end

            file_list = strip(file_list)

            if (length(file_list) > 0) then
               do

                  result = HexD_Main(file_list)

               end
            else
               do

                  result = 13

               end

         end

   return (result)

/*

   Function    : Display_Screen
   Description : Draws the HexD screen.
   Inputs      : Data_Rows  = The total number of lines of data displayed on the screen at one time.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 06/08/93 DWP Initial coding.
   Notes       :

*/

Display_Screen: procedure

   parse arg Data_Rows

   call SysCls

   cur_pos = SysCurPos(0, 0)
   say '_________________________________HexD_Vers_1.0__________________________________'
   cur_pos = SysCurPos(Data_Rows + 3, 0)
   say 'Command:_____________File:____________________________Sz:_____________Ln:______'

return (0)

/*

   Function    : Display_Help_Screen
   Description : Displays the HexD help screen.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 06/08/93 DWP Initial coding.
   Notes       :

*/

Display_Help_Screen: procedure

   call SysCls
   cur_pos = SysCurPos(0, 0)
   say center('HexD Vers 1.0 - Help Screen', 80)
   cur_pos = SysCurPos(3, 0)
   say '  F1          - Help (This screen)'
   say '  H           - Hex mode'
   say '  T           - Text mode'
   say '  W           - Toggle word wrap in text mode'
   say '  Up Arrow    - Previous line'
   say '  Down Arrow  - Next line'
   say '  Left Arrow  - Scroll left in text mode'
   say '  Right Arrow - Scroll right in text mode'
   say '  PgUp        - Previous page'
   say '  PgDn        - Next page'
   say '  Home        - Top of file'
   say '  End         - Bottom of file'
   say '  Ctrl-PgUp   - Previous file'
   say '  Ctrl-PgDn   - Next file'
   say '  Ctrl-Home   - First file'
   say '  Ctrl-End    - Last file'
   say '  Esc         - Exit'

   cur_pos = SysCurPos(23, 0)
   say center('Press ENTER to continue.', 79)
   cur_pos = SysCurPos(23, 54)
   key = 0

   do until (key = 13)

      key = c2d(SysGetKey('NOECHO'))

   end

return (0)

/*

   Function    : Open_File
   Description : Opens the specified file in read-only mode and returns its size, in bytes.
   Inputs      : File_Name   = The name of the file to be opened.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The size of the opened file, in bytes.  A value of -1 is returned if an error occurred.
   Modified    : 06/08/93 DWP Initial coding.
   Results     :

*/

Open_File: procedure

   parse arg File_Name

   result = -1

   stream_result = stream(File_Name, 'C', 'OPEN READ')

   if (stream_result = 'READY:') then
      do

         stream_result = stream(File_Name, 'C', 'QUERY SIZE')

         if (datatype(stream_result) = 'NUM') then
            do

               result = stream_result

            end

      end

return (result)

/*

   Function    : Display_Hex_Panel
   Description : Displays one hex dump panel on the screen.
   Inputs      : File_Name     = The name of the file being listed.
                 File_Offset   = The position, or offset, from which to start file activity.
                 File_Size     = The size of the file, in bytes.
                 Data_Rows     = The total number of lines of data displayed on the screen at one time.
                 Bytes_Per_Row = the total number of bytes displayed on each row.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 06/08/93 DWP Initial coding.
   Notes       :

*/

Display_Hex_Panel: procedure

   parse arg File_Name, File_Offset, File_Size, Data_Rows, Bytes_Per_Row

   /*

      Determine the current position of the file pointer.  If an error occurs, then exit.

   */

   result = 0
   stream_result = stream(File_Name, 'C', 'SEEK =' || File_Offset)

   if (datatype(stream_result) \= 'NUM') then
      do

         result = -1

      end
   else
      do

         current_offset = stream_result

         /*

            Load the next screen into memory.

         */

         do i = 1 to Data_Rows

            display_line.i = ''
            hex_str = ''
            text_str = ''
            chars_remaining = chars(File_Name)

            if (chars_remaining > 0) then
               do

                  if (chars_remaining >= Bytes_Per_Row) then
                     do

                        chars_remaining = Bytes_Per_Row

                     end

                  data_str = charin(File_Name,, chars_remaining)

                  do j = 1 to chars_remaining

                     ch = substr(data_str, j, 1)
                     hex_str = hex_str || c2x(ch) || ' '

                     /*

                        Do not display control characters.

                     */

                     if (c2d(ch) >= 32)  then
                        do

                           text_str = text_str || ch

                        end
                     else
                        do

                           text_str = text_str || ' '

                        end

                  end

               end

            if (length(hex_str) > 0) then
               do

                  display_line.i = right(stream_result  + ((i - 1) * Bytes_Per_Row), 11) || ': ' || left(hex_str, 48) || '  ' || left(text_str, Bytes_Per_Row)

               end

         end

         cur_pos = SysCurPos(Data_Rows + 3, 27)
         say translate(left(strip(right(File_Name, 25)), 25), '_', ' ')
         cur_pos = SysCurPos(Data_Rows + 3, 58)
         say translate(left(File_Size, 10), '_', ' ')

         /*

            Display the data lines.

         */

         do i = 1 to Data_Rows

            cur_pos = SysCurPos(i + 1, 0)
            say left(display_line.i, 80)

         end 

      end

return (result)

/*

   Function    : Display_Text_Panel
   Description : Displays one text panel on the screen.
   Inputs      : File_Name          = The name of the file being listed.
                 File_Offset        = The position, or offset, from which to start file activity.
                 Line_Offset        = The relative position of the first line of the screen.
                 File_Size          = The size of the file, in bytes.
                 Data_Rows          = The total number of lines of data displayed on the screen at one time.
                 Characters_Per_Row = the total number of bytes displayed on each row.
                 Starting_Character = The first character to display in each row.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 06/08/93 DWP Initial coding.
   Notes       :

*/

Display_Text_Panel: procedure

   parse arg File_Name, File_Offset, Line_Offset, File_Size, Data_Rows, Characters_Per_Row, Starting_Character

   /*

      Move to the beginning of the current line.

   */

   do while (File_Offset > 1)

      ch = charin(File_Name, File_Offset, 2)
 
      if (ch = '0D0A'x) then
         do

            leave

         end

      File_Offset = File_Offset - 1

   end

   /*

      Move the correct line.

   */

   select

      when (Line_Offset = 'BOF') then
         do

            File_Offset = 1

         end

      when (Line_Offset = 'EOF') then
         do

            File_Offset = File_Size

         end

      when (Line_Offset \= 0) then
         do

            lines_to_go = abs(Line_Offset)

            if (Line_Offset > 0) then
               do

                  displacement = 1

               end
            else
               do

                  displacement = -1

               end

            do while (lines_to_go > 0)
cur_pos = SysCurPos(23, 74)
say translate(left(lines_to_go, 5), '_', ' ')
               File_Offset = File_Offset + displacement

               if (File_Offset < 1 | File_Offset > File_Size) then
                  do

                     leave

                  end

               ch = charin(File_Name, File_Offset, 1)

               if (ch = '0D'x) then
                  do

                     lines_to_go = lines_to_go - 1

                  end

            end

         end

      otherwise
         do

         end

   end

   /*

      Determine the current position of the file pointer.  If an error occurs, then exit.

   */

   result = 0
   stream_result = stream(File_Name, 'C', 'SEEK =' || File_Offset)

   if (datatype(stream_result) \= 'NUM') then
      do

         result = -1

      end
   else
      do

         str = ''

         /*

            Load the next screen into memory.

         */

         do i = 1 to Data_Rows

            display_line.i = ''

            if (lines(File_Name) \= 0) then
               do

                  if (length(str) = 0) then
                     do

                        str = linein(File_Name)

                     end
 
                  if (Characters_Per_Row = -1) then
                     do

                        display_line.i = substr(str, Starting_Character, 80)
                        str = ''

                     end
                  else
                     do

                        display_line.i = substr(str, Starting_Character, Characters_Per_Row)

                        if (length(str) <= Characters_Per_Row + Starting_Character - 1) then
                           do
 
                              str = ''

                           end
                        else
                           do

                              str = right(str, length(str) - (Characters_Per_Row + Starting_Character) + 1)

                           end

                     end

               end

         end

         cur_pos = SysCurPos(Data_Rows + 3, 27)
         say translate(left(strip(right(File_Name, 25)), 25), '_', ' ')
         cur_pos = SysCurPos(Data_Rows + 3, 58)
         say translate(left(File_Size, 10), '_', ' ')

         do i = 1 to Data_Rows
   
            cur_pos = SysCurPos(i + 1, 0)
            say left(display_line.i, 80)

         end

      end

return (result)

/*

   Function    : HexD_Main
   Description : The entry point to the HexD Main module.
   Inputs      : File_Name_List = A list of the files to be viewed.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 06/08/93 DWP Initial coding.
   Notes       :

*/

HexD_Main: procedure

   parse arg File_Name_List
 
   ttl_args = ArgList(File_Name_List)

   do i = 1 to ttl_args

      parse pull file_name.i
      file_size.i = 0
      byte_offset.i = 1  

   end

   mode = 'H'
   data_rows = 20
   bytes_per_row = 16
   bytes_per_screen = data_rows * bytes_per_row
   characters_per_row = -1
   starting_character = 1
   new_byte_offset = 1
   new_line_offset = 0
   current_file_no = 0
   new_file_no = 1
   refresh_screen_flag = 1
   exit_flag = 0
   result = 0

   call Display_Screen data_rows

   do while (exit_flag = 0 & result = 0)

      /*

         Open a new file, if necessary.

      */

      if (current_file_no \= new_file_no) then
         do

            if (current_file_no > 0) then
               do

                  call stream file_name.current_file_no, 'C', 'CLOSE'

               end

            current_file_no = new_file_no
            result = Open_File(file_name.current_file_no, byte_offset.current_file_no)

            if (result < 0) then
               do

                  leave

               end

            file_size.current_file_no = result
            new_byte_offset = byte_offset.current_file_no
            new_line_offset = 0
            refresh_screen_flag = 1

         end

      /*

         Update the screen, if necessary.

      */

      if (refresh_screen_flag = 0) then
         do

            refresh_screen_flag = 1

         end
      else
         do

            if (mode = 'T') then
               do

                  result = Display_Text_Panel(file_name.current_file_no, byte_offset.current_file_no, new_line_offset, file_size.current_file_no, data_rows, characters_per_row, starting_character)

               end
            else
               do

                  if (new_byte_offset > file_size.current_file_no) then
                     do

                        new_byte_offset = ((file_size.current_file_no % bytes_per_screen) * bytes_per_screen) + 1

                     end

                  if (new_byte_offset < 1) then
                     do

                        new_byte_offset = 1

                     end

                  byte_offset.current_file_no = new_byte_offset
                  result = Display_Hex_Panel(file_name.current_file_no, byte_offset.current_file_no, file_size.current_file_no, data_rows, bytes_per_row)

               end

         end

      cur_pos = SysCurPos(Data_Rows + 3, 9)
      key = c2d(SysGetKey('NOECHO'))

      select

         /*

            Function keys and numeric keypad cursor movement keys.  This type of key requires two calls to SysGetKey().

         */

         when (key = 0) then
            do
 
               key = c2d(SysGetKey('NOECHO'))

               select

                  when (key = 59) then
                     do

                        call Display_Help_Screen
                        call Display_Screen data_rows

                     end

                  otherwise
                     do

                     end

               end

            end

         /*

            Escape.

         */

         when (key = 27) then
            do

               exit_flag = 1

            end

         /*

            'H' or 'h'.

         */

         when (key = 72 | key = 104) then
            do

               mode = 'H'

            end

         /*

            'T' or 't'.

         */

         when (key = 84 | key = 116) then
            do

               mode = 'T'

            end

         /*

            'W' or 'w'.

         */

         when (key = 87 | key = 119) then
            do

               if (characters_per_row = -1) then
                  do

                     Characters_Per_Row = 80

                  end
               else
                  do

                     Characters_Per_Row = -1

                  end

            end

         /*

            Gray key.  This type of key requires two calls to SysGetKey().

         */

         when (key = 224) then
            do

               key = c2d(SysGetKey('NOECHO'))

               select

                  /*

                     Home.

                  */

                  when (key = 71) then
                     do

                        new_byte_offset = 1
                        new_line_offset = 'BOF'

                     end

                  /*

                     Up arrow.

                  */

                  when (key = 72) then
                     do

                        new_byte_offset = byte_offset.current_file_no - bytes_per_row
                        new_line_offset = -1

                     end

                  /*

                     Page up.

                  */

                  when (key = 73) then
                     do

                        new_byte_offset = byte_offset.current_file_no - bytes_per_screen
                        new_line_offset = -data_rows

                     end

                  /*

                     End.

                  */

                  when (key = 79) then
                     do

                        new_byte_offset = ((file_size.current_file_no % bytes_per_screen) * bytes_per_screen) + 1
                        new_line_offset = 'EOF'

                     end

                  /*

                     Down arrow.

                  */

                  when (key = 80) then
                     do

                        new_byte_offset = byte_offset.current_file_no + bytes_per_row
                        new_line_offset = 1

                     end

                  /*

                     Page down.

                  */

                  when (key = 81) then
                     do

                        new_byte_offset = byte_offset.current_file_no + bytes_per_screen
                        new_line_offset = data_rows

                     end


                  /*

                     Control - End.

                  */

                  when (key = 117) then
                     do

                        new_file_no = ttl_args

                     end

                  /*

                     Control - Page Down.

                  */

                  when (key = 118) then
                     do

                        new_file_no = current_file_no + 1
 
                        if (new_file_no > ttl_args) then
                           do

                              new_file_no = ttl_args

                           end

                     end

                  /*

                     Control - Home.

                  */

                  when (key = 119) then
                     do

                        new_file_no = 1

                     end

                  /*

                     Control - Page Up.

                  */

                  when (key = 132) then
                     do

                        new_file_no = current_file_no - 1

                        if (new_file_no < 1) then
                           do

                              new_file_no = 1

                           end

                     end

                  otherwise
                     do

                     end

               end

            end

         otherwise
            do

            end

      end

   end

return (result)

