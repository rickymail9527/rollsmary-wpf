SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[UpdateQueProcs]
(
  -- 當ExecuteQueProcs出現Error, e.g. Timeout時，會產生Record沒有更新的情況，而下次也漏掉這條Record,
  -- 這個sp是為了Fix這個Bug.(因為之前異常更新會寫到ExecuteQueProcs裏面)
	@pQueRowId		BIGINT = 0,
    @pResponse		NVARCHAR(MAX),
    @pStatus		VARCHAR(1) --這個Field暫時不用，預留，Queue Update eQueProcs，目前僅Update wUpdDt & wResponse
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sStatus   VARCHAR(1),
			@sRowID	   BIGINT,
			@sFailCount INT,
			@sError	   NVARCHAR(100);
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;
	SELECT @sRowID = RowID, @sStatus = RecStatus, @sFailCount = FailCount FROM dbo.SMSQueProcs WHERE RowID = @pQueRowId;

	IF (@sRowID IS NULL)
	BEGIN
		SET @sError = 'SMSQueProcs.RowID Not Exist.RowId='+ CAST(@pQueRowId AS varchar(15));
		RAISERROR(@sError, 16 , 1)
	END
	ELSE IF(@sStatus = 'C')
	BEGIN
		SET @sError = 'SMSQueProcs.RowID Status=C RowId='+ CAST(@pQueRowId AS varchar(15));
		RAISERROR(@sError, 16 , 1)
	END

	UPDATE dbo.SMSQueProcs SET Response = @pResponse,  
		UpdDt = dbo.fnUTC8Now(), 
		RecStatus = CASE WHEN RecStatus = 'C' OR @pStatus IS  NULL THEN RecStatus 
						WHEN @pStatus = 'F' AND FailCount < 9 THEN 'O' ELSE @pStatus END,
		FailCount = CASE WHEN @pStatus = 'F' THEN FailCount + 1 ELSE FailCount END
	WHERE RowID = @pQueRowId;

	COMMIT
END
GO
