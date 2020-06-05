SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBPlayTranCommRateHistory] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;


    SELECT bptcrh_t.RowID,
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
    WHERE @pRowID = bptcrh_t.RowID;
END;

GO
