SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[WriteOperateTranLog]
	/*Example
		Select * from Rollex_Sync.dbo.eOperateTranLog order by wCurDateTime desc
		EXEC [spa].[WriteOperateTranLog] 'Test SP', 'YTA000123', 'CTR000001', N'{HIHI:HIHI}', 'N', N''
    */
	@pOperation VARCHAR(50),
	@pRefNo NVARCHAR(20),
	@pRefNoOutside NVARCHAR(20),
	@pDataObj NVARCHAR(max),
	@pIsError VARCHAR(1),
	@pErrorMsg NVARCHAR(max),
	@pRtnCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(2000) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDbName AS VARCHAR(100),
		@sTableName AS VARCHAR(100),
		@sSql AS NVARCHAR(MAX)

	SELECT @sDbName = DB_NAME();
	SET @sTableName = 'eOperateTranLog';
	SET @sSql = 
   			'INSERT INTO ' + @sDbName + '_Sync.dbo.' + @sTableName + ' (wCurDateTime, wOperation, wRefNo, wRefNoOutside, wDataObj, wIsError, wErrorMsg) 
	   		 VALUES (' + 
				'GETDATE(), ' + 
   	    	    'N'+'''' + REPLACE(ISNULL(@pOperation,''), '''', '''''') + ''', ' +
   	    	    'N'+'''' + REPLACE(ISNULL(@pRefNo,''), '''', '''''') + ''', ' +
   	    	    'N'+'''' + REPLACE(ISNULL(@pRefNoOutside,''), '''', '''''') + ''', ' +
   	    	    'N'+'''' + REPLACE(ISNULL(@pDataObj,''), '''', '''''') + ''', ' +
   	    	    '''' + REPLACE(ISNULL(@pIsError,''), '''', '''''') + ''', ' +
   	    	    'N'+'''' + REPLACE(ISNULL(@pErrorMsg,''), '''', '''''') + '''' +
	            ')'
	--PRINT @sSql;
	--return;
	SET @pRtnCode = 0;

	BEGIN TRY
		EXECUTE (@sSql)

		RETURN ISNULL(@@IDENTITY, 0)
	END TRY

	BEGIN CATCH
		SET @pRtnCode = - 1

		RAISERROR (
				@pErrMsg,
				10,
				1
				)
		WITH NOWAIT;-- Write The Error Message in The Windows Application Event Log
	END CATCH
END



GO
