SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTranOutStanding]
    @pCompNo	   INT,
    @pCageCodeIn  VARCHAR(14),
    @pYearMth	   VARCHAR(6),
    @pAgentCodeIn VARCHAR(14),
    @pItemGrp	   VARCHAR(15),
    @pCurrCode	   VARCHAR(3),
    @pPointType   VARCHAR(20)
AS
BEGIN
	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

    ;WITH cteAllBFTran AS
    (
	   SELECT RowID, wInAmt, wTotSetAmt, wInAmtHKD, wTotSetAmtHKD, wCompNo, wCageCodeIn, wAgentCodeIn, wItemGrp,
	   wPeriodCodeIn_Process, wExpirePeriod, wCurrCode, wPointType
	   FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT RowID, wInAmt, wTotSetAmt, wInAmtHKD, wTotSetAmtHKD, wCompNo, wCageCodeIn, wAgentCodeIn, wItemGrp,
	   wPeriodCodeIn_Process, wExpirePeriod, wCurrCode, wPointType 
	   FROM arch.vwBFTran AS vbt WHERE @sUseArch = 'Y'
    )
    SELECT
	   SUM(bf.wInAmt - bf.wTotSetAmt) AS wOutstandAmt,
	   SUM(bf.wInAmtHKD - bf.wTotSetAmtHKD) AS wOutstandAmtHKD
    FROM cteAllBFTran bf
    WHERE (   @pCompNo = 0
		    OR bf.wCompNo = @pCompNo
		)
		AND (   @pCageCodeIn = ''
			   OR bf.wCageCodeIn = @pCageCodeIn
		    )
		AND bf.wAgentCodeIn = @pAgentCodeIn
		AND bf.wItemGrp = @pItemGrp
		AND (bf.wInAmt - bf.wTotSetAmt) > 0
		AND SUBSTRING(bf.wPeriodCodeIn_Process, 4, 6) <= @pYearMth
		AND (   bf.wExpirePeriod = ''
			   OR bf.wExpirePeriod >= @pYearMth
		    )
		AND (   @pCurrCode = ''
			   OR bf.wCurrCode = @pCurrCode
		    )
		AND (   ISNULL(@pPointType, '') = ''
			   OR bf.wPointType = @pPointType
		    );
END;
GO
