SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetErrorLogList] (
	/*
		exec spq.spqGetErrorLogList 10, ''
	*/
	@pSize  AS int,
	@pMsg	AS varchar(100) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE	@sDbName	AS NVARCHAR(100),
			@sSql		AS NVARCHAR(MAX);
	SET @pMsg = 'OK';

	SET @pSize = ISNULL(@pSize,10);
	IF  @pSize > 1000
		SET @pSize = 1000;
	
	/*
	DECLARE @tbl table(
		RowID     bigint,
		wMainCompNo INT,
		wCompNo    INT,
		wCurDateTime datetime,
		wFormID   nvarchar(50),
		wError    nvarchar(max)
	) ;

	SELECT * FROM @tbl;
	*/
	SELECT @sDbName = DB_NAME();

    SET @sSql = N'SELECT TOP '+ CAST(@pSize AS VARCHAR)  +' RowID,wMainCompNo, wCompNo, wCurDateTime, wFormID, wError FROM ' + @sDbName + '_Sync.dbo.eErrorLog2
			ORDER BY wCurDateTime DESC';
	PRINT(@sSql);

	EXECUTE(@sSql);
	
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();
	EXEC [spa].[WriteErrorLog]
	--(
		@pMainCompNo	= NULL,
		@pCompNo		= NULL,
		@pLogCode		= N'[dbo].[spqGetErrorLogList]',  -- Name of stored procedure or predined event code
		@pLogInfo		= @ErrMsg, -- User define log message
		@pRtnCode		= @dRtnCode OUTPUT,
		@pErrMsg		= @ErrMsg OUTPUT;
	--)
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH


GO
