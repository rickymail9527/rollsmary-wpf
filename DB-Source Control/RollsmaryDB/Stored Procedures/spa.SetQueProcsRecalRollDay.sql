SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsRecalRollDay]
--2019-12-11 OP#34846, 加參數 @pCallAccountTypeJson  用於 Call 會籍升降級
    @pAgentCodeIn VARCHAR(14) = '',
    @pFmDate	   DATE		= NULL,
    @pToDate	   DATE		= NULL,
    @pCompNo	   INT		= 0,
    @pCageCodeIn  VARCHAR(14) = '',
	@pCallAccountTypeJson NVARCHAR(MAX) = ''  -- Call 會籍升降級參數
AS
BEGIN

    SET NOCOUNT ON;

    DECLARE
	   @sRowID   BIGINT		 = 0,
	   @sSpParam NVARCHAR(MAX),
	   @sNow	   DATETIME2	 = dbo.fnUTC8Now(),
	   @sCompNo  INT,
	   @sFmDate  VARCHAR(10),
	   @sToDate  VARCHAR(10);

    SET @sCompNo = CASE WHEN ISNULL(@pCompNo, 0) = 0 THEN 99 ELSE @pCompNo END;
    SET @sFmDate = CASE WHEN ISNULL(@pFmDate, '') = '' THEN '' ELSE CAST(ISNULL(@pFmDate, '') AS VARCHAR(10)) END;
    SET @sToDate = CASE WHEN ISNULL(@pToDate, '') = '' THEN '' ELSE CAST(ISNULL(@pToDate, '') AS VARCHAR(10)) END;

    EXEC spa.GetRowID @sCompNo, 'eQueProcs', @sRowID OUTPUT;

    SET @sSpParam
	   = '@pAgentCodeIn=''' + @pAgentCodeIn + ''', @pFmDate=''' + @sFmDate + ''', @pToDate=''' + @sToDate + ''', @pCompNo='
		+ CAST(@pCompNo AS VARCHAR(10)) + ', @pCageCodeIn=''' + @pCageCodeIn + ''', @pCallAccountTypeJson=N''' + ISNULL(@pCallAccountTypeJson,'') + ''', @pPreview=''N'', @pUpdate=''Y''';

	IF (
			SELECT COUNT(1)
			FROM dbo.eQueProcs AS eqp(NOLOCK)
			WHERE eqp.wProcsType = 'RECALROLLDAY'
				AND eqp.wSpName = 'util.RecalAgentBalRollingDay'
				AND eqp.wSpParam = @sSpParam
				AND eqp.wStatus = 'O'
			) = 0
	BEGIN
		INSERT INTO dbo.eQueProcs (
			RowID,
			wCompNo,
			wProcsType,
			wSpName,
			wSpParam,
			wStatus,
			wCrtDt,
			wCrtBy,
			wUpdDt,
			wUpdBy,
			wResponse,
			wPriority
			)
		VALUES (
			@sRowID, -- RowID - bigint
			@sCompNo, -- wCompNo - int
			'RECALROLLDAY', -- wProcsType - varchar(50)
			'util.RecalAgentBalRollingDay', -- wSpName - varchar(50)
			@sSpParam, -- wSpParam - nvarchar(max)
			'O', -- wStatus - varchar(1)
			@sNow, -- wCrtDt - datetime2(7)
			1000000000, -- wCrtBy - bigint
			@sNow, -- wUpdDt - datetime2(7)
			1000000000, -- wUpdBy - bigint
			N'', -- wResponse - nvarchar(max)
			5 -- wPriority - int
			);
	END;
END;


GO
