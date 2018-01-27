CREATE PROCEDURE [dbo].[GetSmsDtl]
	@pReferRID bigint
AS
BEGIN
	DECLARE 
    	@sApiName			NVARCHAR(50),
        @sReferRID			BIGINT,
    	@sDbName			NVARCHAR(100),
        @sTableName			NVARCHAR(100),
        @sSql				NVARCHAR;
	
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	SELECT @sDbName = DB_NAME();
    SET @sDbName = REPLACE(@sDbName, '_Sync', '');
   	SET @sTableName = 'eSmsDtl';
   	SET @sSql = 
   		'SELECT * FROM ' + @sDbName + '.dbo.' + @sTableName + 
	   	' WHERE RowID = ' + CAST(@pReferRID AS NVARCHAR(100))

	PRINT @sSql;
    EXECUTE(@sSql); 

	COMMIT
END
