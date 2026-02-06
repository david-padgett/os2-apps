/*

   File        : DiskInfo.Cmd
   Module      : Main
   System      : DiskInfo
   Description : Displays information about the local disk drives on an SFW.
   Modified    : 09/15/93 DWP Created.
   Notes       :

*/

   call RXFuncAdd 'SysDriveInfo', 'RexxUtil', 'SysDriveInfo'
   call RXFuncAdd 'SysDriveMap', 'RexxUtil', 'SysDriveMap'

/*

   Function    : main
   Description : The entry point to the DiskInfo program.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 09/15/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   ttlArgs = ArgList(Parms)
   call diskInfoMain(ttlArgs)

return (0)

/*

   Function    : diskInfoMain
   Description : The entry point to the DiskInfo main module.
   Inputs      : directoryListSize = The total number of directory entries in the current REXX queue.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 09/15/93 DWP Initial coding.
   Notes       :

*/

diskInfoMain: procedure

   parse arg directoryListSize

   say ''
   say 'FDISK /QUERY Results:'

   "@FDISK /QUERY 2>NUL"

   driveList = SysDriveMap('C:', 'LOCAL')

   say ''
   say 'Available local drives:'
   say ''

   do i = 1 to words(driveList)

      driveInfo = SysDriveInfo(word(driveList, i))

      say 'Drive = ' || word(driveInfo, 1) || ', Name = ' || word(driveInfo, 4) || ', Free = ' || word(driveInfo, 2) || ', Total = ' || word(driveInfo, 3)

   end

   say ''
   say 'Directory Usage Report:'
   say ''

   do i = 1 to directoryListSize

      parse pull str
      errNo = SysFileTree(str || '\*', 'fileList', 'BST')

      if (errNo \= 0) then
         do

            say 'Error processing ' || word(directoryList, i)

         end
      else
         do

            totalFiles = 0
            totalDirectories = 0
            totalBytesUsed = 0

            do j = 1 to fileList.0

               say fileList.j


               if (substr(fileList.j, 30, 1) = '-') then
                  do

                     totalFiles = totalFiles + 1

                  end

               if (substr(fileList.j, 30, 1) = 'D') then
                  do

                     totalDirectories = totalDirectories + 1

                  end

               totalBytesUsed = totalBytesUsed + substr(fileList.j, 17, 10)

            end

            say
            say 'Path = ' || str || ', Files = ' || totalFiles || ', Directories = ' || totalDirectories || ', Used = ' || totalBytesUsed

         end

   end
 
return (0)

