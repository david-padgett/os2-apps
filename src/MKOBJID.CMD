/*

   File        : MkObjId.Cmd
   Module      : Main
   System      : MkObjId
   Description : Assigns an object id to an object without one.
   Modified    : 09/01/93 DWP Created.
   Notes       :

*/

/*

   Function    : main
   Description : The entry point to the MkObjId program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/01/93 DWP Initial coding.
   Notes       :

*/

   parse arg Parms

   retVal = mkObjIdMain()

return (retVal)

/*

   Function    : main
   Description : The entry point to the MkObjId program.
   Inputs      : Parms = The command line.
   Updates     : Nothing.
   Outputs     : Nothing.
   Returns     : The value of the last error that occurred.  A value of zero indicates that no errors occurred.
   Modified    : 09/01/93 DWP Initial coding.
   Notes       :

*/

mkObjIdMain: procedure

   parse arg parentObjectIdName


return (retVal)

