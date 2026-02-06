/* Compares two strings. */

   parse arg Params

   ttlArgs = ArgList(Params)
   say 'Total parms detected : ' || ttlArgs

   hexStringFlag = 0
   decimalStringFlag = 0
   word1 = ''
   word2 = ''

   do i = 1 to ttlArgs

      parse pull str
      say 'Parm #' || i || ' = ' || str

      select

         when (pos(left(str, 1), '-/') > 0) then
            do
          
               select 

                  when (translate(right(str, length(str) - 1)) = 'H') then
                     do
  
                        hexStringFlag = 1
                        decimalStringFlag = 0

                     end

                  when (translate(right(str, length(str) - 1)) = 'D') then
                     do
  
                        decimalStringFlag = 1
                        hexStringFlag = 0

                     end

                  otherwise
                     do

                     end

               end

            end

         otherwise
            do

               select

                  when (length(word1) = 0) then
                     do

                        word1 = convertString(str, hexStringFlag, decimalStringFlag)

                     end

                  when (length(word2) = 0) then
                     do

                        word2 = convertString(str, hexStringFlag, decimalStringFlag)

                     end

                  otherwise
                     do

                     end

               end

            end

      end

   end


   word1Length = length(word1)
   word2Length = length(word2)
   maxLength = max(length(word1Length), length(word2Length))

   if (word1Length > 0 | word2Length > 0) then
      do

         say 'String 1 length : ' || right(word1Length, maxLength) || ', value: ' || word1
         say 'String 2 length : ' || right(word2Length, maxLength) || ', value: ' || word2
   
         select

            when (word1 < word2) then
               do

                  say 'The first string is less than the second string'

               end

            when (word1 = word2) then
               do

                  say 'The first string is equal to the second string'

               end

            when (word1 > word2) then
               do

                  say 'The first string is greater than the second string'

               end

            otherwise
               do

               end
 
         end

      end

return (0)

convertString: procedure

   parse arg strValue, hexStringFlag, decimalStringFlag

   select

      when (hexStringFlag = 1) then
         do
   
            result = x2c(strValue)

         end

      when (decimalStringFlag = 1) then
         do

            result = d2c(strValue)

         end

      otherwise
         do

            result = strValue

         end

   end

return (result)
