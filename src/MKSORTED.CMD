/* */

call RxFuncAdd 'SysFileTree', 'RexxUtil', 'SysFileTree'
call RxFuncAdd 'SysGetEA', 'RexxUtil', 'SysGetEA'
call RxFuncAdd 'SysPutEA', 'RexxUtil', 'SysPutEA'

/* 

   Procedure   :
   Description :
   Inputs      :
   Updates     :
   Outputs     :
   Returns     :
   Modified    :
   Notes       :

*/

   parse arg Parms

   retVal = 1
   sortedFlagOffset = 99
   fileList.0 = 0

   if (length(Parms) = 0) then
      do

         say ''
         say 'MkSorted V1.0'
         say ''
         say '   Usage:  MkSorted <directoryName>'

      end
   else
      do

         if (SysFileTree(Parms, 'fileList.', 'DO') \= 0 | fileList.0 \= 1)  then
            do

               say 'Unable to find "' || Parms || '".'

            end
         else
            do

               if (SysGetEA(Parms, '.CLASSINFO', 'eaInfo') \= 0) then
                  do

                     say 'Unable to retrieve .CLASSINFO extended attribute from "' || Parms || '".'

                  end
               else
                  do

                     if (c2d(substr(eaInfo, sortedFlagOffset, 1)) \= 0) then
                        do

                           say 'Sorted flag for "' || Parms ||'" is already set.'

                        end
                     else
                        do

                           eaInfo = left(eaInfo, sortedFlagOffset - 1) || d2c(1) || right(eaInfo, length(eaInfo) - sortedFlagOffset)

                           if (SysPutEA(Parms, '.CLASSINFO', eaInfo) \= 0) then
                              do

                                 say 'Unable to save .CLASSINFO extended attribute for "' || Parms ||'".'

                              end
                           else
                              do

                                 retVal = 0

                              end

                        end

                  end

            end

      end

return (retVal)
