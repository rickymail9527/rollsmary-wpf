SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetTableViewData] 	
	@pDBName varchar(30),
	@pSchemaName varchar(30),
	@pTableViewName varchar(30),
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  

DECLARE @vStoredProcedure nvarchar(max) 
		
BEGIN TRY    
	IF (NOT EXISTS (SELECT name 
		FROM master.dbo.sysdatabases 
		WHERE ('[' + name + ']' = @pDBName 
		OR name = @pDBName)))
	BEGIN
		SET @pErrMessage = 'Invalid Database Name'
		return -1
	END
	
	SET @vStoredProcedure = 'SELECT * FROM ' + quotename(@pDBName) + '.' + quotename(@pSchemaName) + '.' + quotename(@pTableViewName)
	Exec (@vStoredProcedure)
        
    SET @pErrMessage = 'OK'
    
    RETURN 0  
END TRY
BEGIN CATCH         
    set @pErrMessage = error_message()
    RETURN -1
END CATCH






GO
