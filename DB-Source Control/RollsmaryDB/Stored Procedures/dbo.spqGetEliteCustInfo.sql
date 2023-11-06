SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetEliteCustInfo] 	
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  

DECLARE @vStoredProcedure nvarchar(max) 
DECLARE @vDBName AS nvarchar(50)
DECLARE @v AS nvarchar(50)
		
BEGIN TRY    
	
	SET @vDBName = 'EliteCard'
	
	IF (NOT EXISTS (SELECT name 
		FROM master.dbo.sysdatabases 
		WHERE name = @vDBName))
	BEGIN
		SET @pErrMessage = 'Invalid Database Name'
		return -1
	END
	
	SET @vStoredProcedure = 'SELECT * FROM [' + @vDBName + '].[dbo].[vwEliteCustInfo]'
	Exec (@vStoredProcedure)
        
    SET @pErrMessage = 'OK'
    
    RETURN 0  
END TRY
BEGIN CATCH         
    set @pErrMessage = error_message()
    RETURN -1
END CATCH






GO
