SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTranOutstanding_ByAgentCodeIn]
       /*
		版面：信貸-->信貸監控V2-->欠消費poup

		EXEC [spq].[GetBFTranOutstanding_ByAgentCodeIn] '1000010180',1,20
		*/
	@pAgentCodeIn VARCHAR(14),
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @pPageSize = -1 BEGIN
    	SET @pPageSize = 9999999;
    END

	;WITH cteAllBFTran AS
     (
	   SELECT RowID,wAgentCodeIn, wCurDateTime,wItemGrp,wActionType,wCurrCode,wInAmt,wTotSetAmt,wInAmtHKD,wTotSetAmtHKD,wPeriodCodeIn,wLastSettleDate FROM dbo.eBFTran AS ebt WITH (nolock)
	   UNION ALL
	   SELECT RowID,wAgentCodeIn,  wCurDateTime,wItemGrp,wActionType,wCurrCode,wInAmt,wTotSetAmt,wInAmtHKD,wTotSetAmtHKD,wPeriodCodeIn,wLastSettleDate FROM arch.vwBFTran AS vbt WITH (nolock)
     )
	 SELECT s.wItemGrp as wMType, s.wAgentCodeIn ,a.wCName,a.wAgentCode_Display, s.wCurrCode,(ISNULL(s.wInAmt,0) - ISNULL(s.wTotSetAmt,0)) AS wOutstandAmt, 
	        (ISNULL(s.wInAmtHKD,0) - ISNULL(s.wTotSetAmtHKD,0)) AS wOutstandAmtHKD, SUBSTRING(s.wPeriodCodeIn, 4, 6) AS wYearMth,s.wLastSettleDate
	 FROM cteAllBFTran s 
	 LEFT JOIN dbo.mAgent a ON a.wAgentCodeIn = s.wAgentCodeIn AND UPPER(a.wType) = 'AGENT'
	 WHERE s.wItemGrp = 'BFEXP' AND s.wActionType= '' AND s.wAgentCodeIn  = @pAgentCodeIn AND (ISNULL(s.wInAmt,0) - ISNULL(s.wTotSetAmt,0))<> 0
	 ORDER BY s.wAgentCodeIn
	 OFFSET(@pPageNum - 1) * @pPageSize ROWS
	 FETCH NEXT @pPageSize ROWS ONLY;
END

GO
