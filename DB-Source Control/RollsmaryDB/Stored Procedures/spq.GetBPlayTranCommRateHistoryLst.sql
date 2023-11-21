SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBPlayTranCommRateHistoryLst]
    @pRefNo VARCHAR(20),
    @pPageNum INT = 1,
    @pPageSize INT = 999
AS
BEGIN
    SET NOCOUNT ON;

    SET @pRefNo = ISNULL(@pRefNo, '');

	--DECLARE @rtn TABLE
	--(
	--	[RowID] BIGINT,
	--	[wRefNo] VARCHAR(20),
	--	[wCommRateFrom] DECIMAL(18, 4),
	--	[wCommRateTo] DECIMAL(18, 4),
	--	[wDrinkRateFrom] DECIMAL(18, 4),
	--	[wDrinkRateTo] DECIMAL(18, 4),
	--	[wRewardCommRateFrom] DECIMAL(18, 4),
	--	[wRewardCommRateTo] DECIMAL(18, 4),
	--	[wUpdBy] BIGINT,
	--	[wUpdDt] DATETIME2(7),
	--	[RecordState] VARCHAR(1),
	--	[wRecordCount] INT
	--);

	--SELECT * FROM @rtn
	--RETURN;

    WITH cteData
    AS (SELECT bptcrh_t.RowID,
               bptcrh_t.wRefNo,
               bptcrh_t.wCommRateFrom,
               bptcrh_t.wCommRateTo,
               bptcrh_t.wDrinkRateFrom,
               bptcrh_t.wDrinkRateTo,
			   bptcrh_t.wRewardCommRateFrom,
			   bptcrh_t.wRewardCommRateTo,
               bptcrh_t.wUpdBy,
               bptcrh_t.wUpdDt,
               'N' AS RecordState
        FROM dbo.eBPlayTranCommRateHistory bptcrh_t
        WHERE bptcrh_t.wRefNo = @pRefNo),
         cteCount
    AS (SELECT wRecordCount = COUNT(*)
        FROM cteData)
    SELECT d.*,
           c.wRecordCount
    FROM cteData d,
         cteCount c
    ORDER BY d.wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);
END;


GO
