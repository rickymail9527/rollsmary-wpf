SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[UpdateSysRetryProcess](
	/*
		版面:RollsMary.SysRetryProcess
		備註：用於RollsMary_Operate 在RollsMary.SysRetryProcess Retry的時候，不管成功與否更新eSysRetryProcess
	*/
	@pRowId		    BIGINT = 0,
    @pResponse		NVARCHAR(MAX),
    @pFailCnt		INT,
    @pStatus		CHAR(1),
	@pPostData		NVARCHAR(MAX)
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sStatus   VARCHAR(50),
			@sRowID	   BIGINT,
			@sError	   NVARCHAR(100);
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;
	SELECT @sRowID = RowID, @sStatus = wStatus FROM [dbo].[eSysRetryProcess] WHERE RowID = @pRowId;

	IF (@sRowID IS NULL)
	BEGIN
		SET @sError = 'eSysRetryProcess.RowID Not Exist.RowId='+ CAST(@pRowId AS varchar(15));
		RAISERROR(@sError, 16 , 1)
	END
	ELSE IF(@sStatus = 'C')
	BEGIN
		SET @sError = 'eSysRetryProcess.RowID Status=C RowId='+ CAST(@pRowId AS varchar(15));
		RAISERROR(@sError, 16 , 1)
	END

	UPDATE dbo.eSysRetryProcess SET wResponse = @pResponse, wFailCnt = @pFailCnt, wStatus = @pStatus, wUpdDt = GETDATE(),wPostData = @pPostData 
	WHERE RowID = @pRowId

	COMMIT
END
GO
