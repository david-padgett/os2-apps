/* 

   File        : CharSet.Cmd
   Module      : Main
   System      : CharSet
   Description : Displays the ASCII and IBM extended character set on screen.
   Modified    : 07/26/93 DPW Created.
   Notes       :

*/

   call RXFuncAdd 'SysCls', 'RexxUtil', 'SysCls'
   call RXFuncAdd 'SysCurPos', 'RexxUtil', 'SysCurPos'
   call RXFuncAdd 'SysGetKey', 'RexxUtil', 'SysGetKey'

/*

   Function    : main
   Description : The entry point to the CharSet program.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/26/93 DWP Initial coding.
   Notes       :

*/

   call charSetMain

return (0)

/*

   Function    : displayMainScreen
   Description : Displays the main screen.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/26/93 DWP Initial coding.
   Notes       :

*/

displayMainScreen: procedure

   call SysCls
   say center('CharSet V1.0.0', 80)
   call SysCurPos 1, 3
   say 'Ú' || copies('ÄÄÄÄÄÄÄÄÄÄÄÂ', 5) || 'ÄÄÄÄÄÄÄÄÄÄÄ¿'
   call SysCurPos 2, 3
   say '³' || copies('Chr Dec Hex³', 6)
   call SysCurPos 3, 3
   say 'Ã' || copies('ÄÄÄÄÄÄÄÄÄÄÄÅ', 5) || 'ÄÄÄÄÄÄÄÄÄÄÄ´'

   /*

      Display the grid.

   */

   do i = 0 to 17

      if (i // 2 = 0) then
         do

            call SysCurPos 4 + i, 3
            say '³' || copies('           ³', 6)

         end
      else
         do

            if (i < 17) then
               do

                  call SysCurPos 4 + i, 3
                  say 'Ã' || copies('ÄÄÄÄÄÄÄÄÄÄÄÅ', 5) || 'ÄÄÄÄÄÄÄÄÄÄÄ´'

               end
            else
               do

                  call SysCurPos 4 + i, 3
                  say 'À' || copies('ÄÄÄÄÄÄÄÄÄÄÄÁ', 5) || 'ÄÄÄÄÄÄÄÄÄÄÄÙ'

               end

         end

   end
   
   call SysCurPos 23, 2
   say 'PgUp/Up - Up    PgDn/Down - Down    Home - Top    End - Bottom    ESC - Exit'

return (0)

/*

   Function    : displayLine
   Description : Displays one line of codes.
   Inputs      : codeValue  = The value of the ASCII code to display.
                 currentRow = The current cursor y-coordinate.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/26/93 DWP Initial coding.
   Notes       :

*/

displayLine: procedure

   arg codeValue, currentRow

   str = '³'

   /*

      Display the next 6 characters.

   */

   do i = codeValue to codeValue + 5

      /*

         Do not display the ASCII characters for codes 7, 8, 9, 10, 13, 27, or anything greater than 255.

      */

      if (i = 7 | i = 8 | i = 9 | i = 10 | i = 13 | i = 27 | i > 255) then
         do
 
            chr = ' '

         end
      else
         do

            chr = d2c(i)

         end

      if (i > 255) then
         do

            dec = '   '
            hex = '  '

         end
      else
         do

            dec = right('00' || i, 3)
            hex = right('0' || d2x(i), 2)

         end
      
      str = str || ' ' || chr || '  ' || dec || ' ' || hex || ' ³'

   end

   call SysCurPos (currentRow * 2) + 2, 3
   say str

return (0)

/*

   Function    : displayPage
   Description : Displays one screen of codes.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/26/93 DWP Initial coding.
   Notes       :

*/

displayPage: procedure

   arg codeValue

   /*

      Display the next 9 lines.

   */

   do i = 0 to 8

      call displayLine codeValue + (i * 6), i + 1

   end 

return (0)

/*

   Function    : charSetMain
   Description : The entry point to the CharSet Main module.
   Inputs      : Nothing.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : Always returns a value of zero.
   Modified    : 07/26/93 DWP Initial coding.
   Notes       :

*/

charSetMain: procedure

   call displayMainScreen
   codeValue = 0
   displayPageFlag = 1
   exitFlag = 0

   /*

      Loop until the ESC key is  pressed.

   */

   do while (exitFlag = 0)

      /*

         Update the screen.

      */

      if (displayPageFlag = 1) then
         do

            call displayPage codeValue

         end

      /*

         Process the next keystroke.

      */

      displayPageFlag = 1
      key = c2d(SysGetKey('NOECHO'))

      select

         when (key = 27) then
            do

               exitFlag = 1

            end

         when (key = 224) then
            do

               key = c2d(SysGetKey('NOECHO'))

               select

                  /*

                     Home.

                  */

                  when (key = 71) then
                     do

                        codeValue = 0

                     end

                  /*

                     Up Arrow.

                  */

                  when (key = 72) then
                     do

                        if (codeValue >= 6 ) then
                           do

                              codeValue = codeValue - 6

                           end

                     end

                  /*

                     Page Up.

                  */

                  when (key = 73) then
                     do


                        if (codeValue >= 54) then
                           do
 
                              codeValue = codeValue - 54

                           end
                        else
                           do

                              codeValue = 0

                           end

                     end

                  /*

                     End.

                  */

                  when (key = 79) then
                     do

                        codeValue = 204

                     end

                  /*

                     Down Arrow.

                  */

                  when (key = 80) then
                     do

                        if (codeValue < 204) then
                           do

                              codeValue = codeValue + 6

                           end

                     end

                  /*

                     Page Down.

                  */

                  when (key = 81) then
                     do

                        if (codeValue < 204) then
                           do
 
                              codeValue = codeValue + 54

                           end

                     end

                  otherwise
                     do

                        displayPageFlag = 0

                     end

               end  

            end

         otherwise
            do

               displayPageFlag = 0

            end

      end 

   end

return (0)

