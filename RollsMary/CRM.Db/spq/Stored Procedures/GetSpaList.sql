CREATE PROCEDURE [spq].[GetSpaList]   
	@pStatus  varchar (1) =''  
AS  
BEGIN  

 SELECT DISTINCT  
         MS.RowID,  
         MS.wName  
FROM    dbo.mSpa MS WITH (NOLOCK) 
        
    WHERE     
  ( @pStatus = ''  
    OR @pStatus IS NULL  
    OR @pStatus = MS.wStatus  
  )    
   
  
END