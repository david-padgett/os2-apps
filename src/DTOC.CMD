/*

   File        : DToC.Cmd
   Module      : Utility
   System      : REXX
   Description : Converts a decimal number to a character string.
   Modified    : 04/02/93 DWP Created.
   Notes       :

*/

/*

   Function    : dToC
   Description : Converts the specified string to an integer.
   Inputs      : str = The string to convert.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The integer value of the speicifed string.
   Modified    : 04/02/93 DWP Initial coding.
   Notes       :

*/

dToC:

   parse arg str

   strLength = length(str)
   answer = 0

   do i = 1 to strLength

      answer = answer * 256 + c2d(substr(str, strLength - i + 1, 1))

   end

return (answer)

