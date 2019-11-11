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
			@sError	   NVARCHAR(100);
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;
	SELECT @sRowID = RowID, @sStatus = wStatus FROM [dbo].[eQueProcs] WITH (ROWLOCK,UPDLOCK) WHERE RowID = @pQueRowId; --加上ROWLOCK和UPDLOCK防止死鎖

	IF (@sRowID IS NULL)
	BEGIN
		SET @sError = 'eQueProcs.RowID Not Exist.RowId='+ CAST(@pQueRowId AS varchar(15));
		RAISERROR(@sError, 16 , 1)
	END
	ELSE IF(@sStatus = 'C')
	BEGIN
		SET @sError = 'eQueProcs.RowID Status=C RowId='+ CAST(@pQueRowId AS varchar(15));
		RAISERROR(@sError, 16 , 1)
	END

	UPDATE dbo.eQueProcs SET wResponse = @pResponse,  wUpdDt = dbo.fnUTC8Now(),wStatus = CASE WHEN wStatus IN('C','F') OR @pStatus IS  NULL THEN wStatus  ELSE @pStatus END
		WHERE RowID = @pQueRowId;

	COMMIT
END
GO
