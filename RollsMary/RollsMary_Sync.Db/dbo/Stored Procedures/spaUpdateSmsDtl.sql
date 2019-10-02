CREATE PROCEDURE [dbo].[spaUpdateSmsDtl]
	@pRowId BIGINT,
	@pTranID		VARCHAR(500),
    @pStatus		VARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE 
    	@sApiName			NVARCHAR(50),
        @sReferRID			BIGINT,
    	@sDbName			NVARCHAR(100),
        @sTableName			NVARCHAR(100),
        @sSql				NVARCHAR(1000)

	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	SELECT @sDbName = DB_NAME();
    SET @sDbName = REPLACE(@sDbName, '_Sync', '');
   	SET @sTableName = 'eSmsDtl';
   	SET @sSql = 
   		'UPDATE ' + @sDbName + '.dbo.' + @sTableName +  
        ' SET wTranID = ''' + ISNULL(@pTranID,'') + ''',' +  
        ' wStatus=''' + ISNULL(@pStatus,'') + '''' + 
	   	' WHERE RowID = ' + CAST(@pRowId AS NVARCHAR(100))
	PRINT @sSql;
    EXECUTE(@sSql); 

	COMMIT
END
