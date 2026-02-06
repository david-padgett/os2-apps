/*

   File        : MakePath.Cmd
   Module      : Main
   System      : MakePath
   Description : Creates a path, even if all or part of it does not currently exist.
   Modified    : 04/21/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'
   call RXFuncAdd 'SysMkDir', 'RexxUtil', 'SysMkDir'

/*

   Function    : main
   Description : The main entry point to the MakePath program.
   Inputs      : Params = The command-line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/21/93 DWP Initial coding.
   Notes       :

*/

   parse arg Params

   new_path = strip(translate(Params, '"', ''))

   if (length(new_path) > 0) then
      do

         result = MakePath_Main(new_path)

      end

return (result)

/*

   Function    : Create_Path
   Description : Creates the specified path at the specified location.
   Inputs      : Location = The location (drive or network resource) of the path that will be created.
                 Path     = The path to create.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/21/93 DWP Initial coding.
   Notes       :

*/

Create_Path: procedure
 
   parse arg Location, Path

   result = 0
   new_path = Location
   work_path = Path

   do while (length(work_path) > 0 & result = 0)

      end_of_directory_pos = pos('\', right(work_path, length(work_path) - 1))

      if (end_of_directory_pos = 0) then
         do

            new_path = new_path || work_path
            work_path = ''

         end
      else
         do

            new_path = new_path || left(work_path, end_of_directory_pos)
            work_path = delstr(work_path, 1, end_of_directory_pos)

         end

      result = SysFileTree(new_path, file_tree, 'D')

      if (result <> 0) then
         do

            result = 8

         end
      else
         do

            if (file_tree.0 = 0) then
               do

                  result = SysMkDir(new_path)

               end
         end

   end

return (result)

/*

   Function    : MakePath_Main
   Description : The main entry point to the MakePath module.
   Inputs      : Path = The path to create.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 04/21/93 DWP Initial coding.
   Notes       :

*/

MakePath_Main: procedure

   parse arg Path

   result = 0
   full_path = FullName(Path)

   if (length(full_path) = 0) then
      do

         result = 1

      end
   else
      do

         if (left(full_path, 2) = '\\') then
            do

               i = 1
               backslash_count = 0

               do while (i <= length(full_path) & backslash_count \= 4)

                  if (substr(full_path, i, 1) = '\') then
                     do

                        backslash_count = backslash_count + 1

                     end

                  i = i + 1

               end

               if (backslash_count \= 4) then
                  do

                     result = 1

                  end
               else
                  do

                     location = left(full_path, i - 2)
                     path = right(full_path, length(full_path) - i + 2)

                  end
 
            end
         else
            do
 
               location = left(full_path, 2)
               path = right(full_path, length(full_path) - 2)

            end

         if (result = 0) then
            do

              result = Create_Path(location, path)

            end

      end

return (result)

