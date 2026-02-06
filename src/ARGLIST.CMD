/*

   File        : ArgList.Cmd
   Module      : Utility
   System      : REXX
   Description : Splits a string containing a list of arguments into a list.
   Modified    : 04/26/93 DWP Created.
   Results     :

*/

/*
   Function    : argList
   Description : Splits a string containing a list of arguments into a list.  The arguments may be separated by white space,
                 single quote marks, or double quote marks.
   Inputs      : argumentList = The string which contains the arguments to separate.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The total number of arguments located in the argument list.  This is the total number of items placed in the
                 current REXX queue.
   Modified    : 04/26/93 DWP Initial coding.
   Notes       : The current REXX queue contains the separated argument list.

*/

argList: 

   parse arg argumentList

   str = strip(argumentList)
   strOffset = 0
   curArg = 0
   newArgFlag = 1
   exitFlag = 0
   firstPassFlag = 1

   /*

      Process the entire argument string.

   */

   do while (exitFlag = 0)

      /*

         Exit the loop if the end of the argument string has been encountered.

      */

      strOffset = strOffset + 1

      if (strOffset > length(str)) then
         do

            exitFlag = 1

         end
      else
         do

            /*

               If a new argument has been detected, then re-initialize the loop variables.

            */

            if (newArgFlag) then
               do

                  /*

                     Do not increment the argument counter during the first pass.

                  */

                  if (firstPassFlag = 1) then
                     do

                        curArg = 1
                        firstPassFlag = 0

                     end
                  else
                     do

                        curArg = curArg + 1

                     end

                  args.curArg = ''
                  argDetectedFlag = 0
                  singleQuoteArgDetectedFlag = 0
                  doubleQuotesArgDetectedFlag = 0
                  newArgFlag = 0

               end

            /*

               Determine what to do with the current character in the argument list.

            */

            select

               /*

                  The current character is a single quote.  If the single quote is the first character in the current argument,
                  then use it as the delimiter for the current argument.  Otherwise, treat it as a part of the argument.

               */

               when (substr(str, strOffset, 1) = "'") then
                  do

                     if (argDetectedFlag = 0) then
                        do

                           argDetectedFlag = 1
                           singleQuoteArgDetectedFlag = 1

                        end
                     else
                        do

                           if (singleQuoteArgDetectedFlag = 0) then
                              do

                                 args.curArg = args.curArg || substr(str, strOffset, 1)

                              end
                           else
                              do

                                 newArgFlag = 1

                              end

                        end

                  end

               /*

                  The current character is a double quote.  If the double quote is the first character in the current argument,
                  then use it as the delimiter for the current argument.  Otherwise, treat it as a part of the argument.

               */

               when (substr(str, strOffset, 1) = '"') then
                  do

                     if (argDetectedFlag = 0) then
                        do

                           argDetectedFlag = 1
                           doubleQuotesArgDetectedFlag = 1

                        end
                     else
                        do

                           if (doubleQuotesArgDetectedFlag = 0) then
                              do

                                 args.curArg = args.curArg || substr(str, strOffset, 1)

                              end
                           else
                              do

                                 newArgFlag = 1

                              end

                        end

                  end

               /*

                  The current character is a space.  If the current argument is delimited by single or double quotes, then treat
                  the space as part of the current argument.  Otherwise, treat the space as an argument delimiter.

               */

               when (substr(str, strOffset, 1) = ' ') then
                  do

                     if (singleQuoteArgDetectedFlag = 1 | doubleQuotesArgDetectedFlag = 1) then
                        do

                           args.curArg = args.curArg || substr(str, strOffset, 1)

                        end
                     else
                        do

                           if (argDetectedFlag = 1) then
                              do

                                 newArgFlag = 1

                              end

                        end

                  end

               /*

                  The current character is not a special delimiter character.  Treat it as part of the current argument.

               */

               otherwise
                  do

                     args.curArg = args.curArg || substr(str, strOffset, 1)
                     argDetectedFlag = 1

                  end

            end

         end

   end

   /*

      Place the argument list into the current REXX queue.

   */

   do i = 1 to curArg

      j = curArg - i + 1
      push args.j

   end


   /*

      Initialize the size of the list and the return value.

   */

   result = curArg

return (result)

