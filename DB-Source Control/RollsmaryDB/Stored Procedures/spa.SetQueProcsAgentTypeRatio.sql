SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsAgentTypeRatio]
    @pAgentCodeIn VARCHAR(14) = '',
    @pDate				DATE,
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14)
AS
BEGIN

    SET NOCOUNT ON;

    DECLARE
	   @sRowID   BIGINT		 = 0,
	   @sSpParam NVARCHAR(MAX),
	   @sNow	   DATETIME2	 = dbo.fnUTC8Now(),
	   @sDate  VARCHAR(10)

    SET @pCompNo = CASE WHEN ISNULL(@pCompNo, 0) = 0 THEN 10 ELSE @pCompNo END;
	SET @pCageCodeIn = CASE WHEN ISNULL(@pCageCodeIn, '') = '' THEN '1000000001' ELSE @pCageCodeIn END;
    SET @sDate = CASE WHEN ISNULL(@pDate, '') = '' THEN CAST(ISNULL(@sNow, '') AS VARCHAR(10)) ELSE CAST(ISNULL(@pDate, '') AS VARCHAR(10)) END;

    EXEC spa.GetRowID @pCompNo, 'eQueProcs', @sRowID OUTPUT;

    SET @sSpParam
	   = '@pAgentCodeIn=''' + @pAgentCodeIn + ''', @pYear='''', @pMonth='''', @pDate=''' + @sDate + ''', @pCompNo='
		+ CAST(@pCompNo AS VARCHAR(10)) + ', @pCageCodeIn=''' + @pCageCodeIn + ''', @pMainCompNo='
		+ CAST(@pCompNo AS VARCHAR(10)) + ', @pMainCageCodeIn=''' + @pCageCodeIn + ''', @pErrCode='''', @pErrMsg=''''';

	IF (
			SELECT COUNT(1)
			FROM dbo.eQueProcs AS eqp(NOLOCK)
			WHERE eqp.wProcsType = 'AGENTTYPERATIO'
				AND eqp.wSpName = 'spa.UpdateAgentTypeRatio'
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
			@pCompNo, -- wCompNo - int
			'AGENTTYPERATIO', -- wProcsType - varchar(50)
			'spa.UpdateAgentTypeRatio', -- wSpName - varchar(50)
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
