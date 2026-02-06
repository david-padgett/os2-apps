/*

   File        : DoIt2It.Cmd
   Module      : Main
   System      : DoIt2It
   Description : Performs actions on file and directory objects.
   Modified    : 04/27/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'

/*

   Function    : main
   Description : The main entry point to the DoIt2It program.
   Inputs      : Params = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/27/93 DWP Initial coding.
   Notes       :

*/

   parse arg Params

   ttl_args = ArgList(Params)

   if (ttl_args = 0) then
      do

         say
         say 'DoIt2It V1.0.0'
         say 
         say '   Usage:'
         say 
         say '      DoIt2It [(/ | -) {C | O | R | S}] <File_Spec> {<Command>}'
         say 
         say '   Switches:'
         say 
         say '      C = Display commands as they are executed'
         say '      O = Do not display output of command(s)'
         say '      R = Do not display current activity report'
         say '      S = Search subdirectories as well as current directory'
         say 
         say '   Symbols:'
         say
         say '      File_Spec = The file specification of the file(s) to'
         say '                  perform actions on.'
         say '      Command   = A list of commands to perform on the files'
         say '                  matching the file specification.  All occurrences'
         say '                  of the percent sign, %, in the command are replaced'
         say '                  with the name of the file being processed.'
         say
         result = -1

      end
   else
      do

         display_command_flag = 0
         display_output_flag = 1
         display_report_flag = 1
         include_subdirectories_flag = 0
 
         file_spec = ''

         /*

            Extract the command line switches and the file specification.

         */

         do while (length(file_spec) = 0)

            parse pull str
            str = translate(str)

            select

               /*

                  Command line switches begin with either a slash or a dash.

               */

               when (left(str, 1) = '/' | left(str, 1) = '-') then
                  do

                     select
                       
                        /*

                           Display the commands as they are executed.

                        */

                        when (right(str, length(str) - 1) = 'C') then
                           do

                              display_command_flag = 1
                              ttl_args = ttl_args - 1

                           end

                        /*

                           Do not display the output of the commands.

                        */

                        when (right(str, length(str) - 1) = 'O') then
                           do

                              display_output_flag = 0
                              ttl_args = ttl_args - 1

                           end

                        /*

                           Do not display the status report.
 
                        */

                        when (right(str, length(str) - 1) = 'R') then
                           do

                              display_report_flag = 0
                              ttl_args = ttl_args - 1

                           end

                        /*
 
                           Include subdirectories in the file search.

                        */

                        when (right(str, length(str) - 1) = 'S') then
                           do

                              include_subdirectories_flag = 1
                              ttl_args = ttl_args - 1

                           end

                        otherwise
                           do

                           end

                     end 

                  end

               /*

                  The first non-command line switch is the file specification.

               */

               otherwise
                  do

                     file_spec = str
                     ttl_args = ttl_args - 1

                  end

            end

         end

         result = DoIt2It_Main(file_spec, ttl_args, display_command_flag, display_output_flag, display_report_flag, include_subdirectories_flag)

      end

return (result)

/*

   Function    : DoIt2It_Main
   Description : The entry point to the DoIt2It Main module.
   Inputs      : File_Spec                   = The files or directories to manipulate.
                 Total_Commands              = The total number of actions in the current REXX queue to perform on each file or 
                                               directory.
                 Display_Command_Flag        = A flag indicating whether or not the command being executed should be displayed.
                 Display_Output_Flag         = A flag indicating whether or not the output from the command being executed should 
                                               be displayed.
                 Display_Status_Flag         = A flag indicating whether or not status information should be displayed.
                 Include_Subdirectories_Flag = A flag indicating whether or not subdirectories should be searched in addition to 
                                               the current directory.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/27/93 DWP Initial coding.
   Notes       :

*/

DoIt2It_Main: procedure

   parse arg File_Spec, Total_Commands, Display_Command_Flag, Display_Output_Flag, Display_Status_Flag, Include_Subdirectories_Flag

   /*

      Initialize the search criteria, then perform the file search.  If no errors occurred and if at least on file was found,
      perform the action(s) on the file(s).

   */

   search_criteria = 'BO'

   if (Include_Subdirectories_Flag = 1) then
      do

         search_criteria = search_criteria || 'S'

      end

   result = SysFileTree(File_Spec, file_list, search_criteria)

   /*

      If SysFileTree() failed, then exit.

   */

   if (result = 0) then
      do

         /*

            If no files matched the file specification, then exit.

         */

         if (file_list.0 = 0) then
            do

               result = 2

            end
         else
            do

               /*

                  Build the list of actions.

               */

               action.0 = Total_Commands

               do i = 1 to action.0

                  parse pull action.i

               end

               /*

                  Process all of the matching files.

               */

               do i = 1 to file_list.0
 
                  /*

                     Perform all of the actions on the current file.

                  */

                  do j = 1 to action.0

                     /*

                        Build the command.  If the percent sign is not in the command, then place the file name at the end of the
                        command, otherwise, replace all occurrences of the percent sign with the file name.

                     */

                     if (pos('%', action.j) = 0 & pos('#', action.j) = 0) then
                        do

                           command = action.j || ' ' || file_list.i

                        end
                     else
                        do

                           command = action.j
                           percent_pos = pos('%', command)

                           do while (percent_pos \= 0)

                              command = insert(file_list.i, delstr(command, percent_pos, 1), percent_pos - 1)
                              percent_pos = pos('%', command)

                           end

                           percent_pos = pos('#', command)

                           do while (percent_pos \= 0)

                              command = insert(filespec('NAME', file_list.i), delstr(command, percent_pos, 1), percent_pos - 1)
                              percent_pos = pos('#', command)

                           end

                     end

                     /*

                        If the display command flag is false, then place an at sign '@' in front of the command so it is not 
                        displayed when it is executed.

                     */

                     if (Display_Command_Flag = 0) then
                        do
 
                           command = "@" || command

                        end

                     /*

                        If the display output flag is false, then redirect the standard input and standard error streams to the 
                        nul device.

                     */

                     if (Display_Output_Flag = 0) then
                        do

                           command = command || ' 2>nul >nul'

                        end

                     /*

                        If the display status flag is true, then display a message that says what is currently about to happen.

                     */

                     if (Display_Status_Flag = 1) then
                        do

                           say 'Doing "' || action.j || '" to "' || file_list.i || '".'

                        end

                     /*

                        Perform the action.

                     */

                     command

                  end 

               end

            end

      end

return (result)

