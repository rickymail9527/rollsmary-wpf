SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTranRtn_ByBFRID]
	@pBFRID bigint
AS
BEGIN
	--RowID,wYearMth,wSettleDateTime,wCurrCode,wAmount,wType,wRemark
	WITH cteAllBFTran AS
     (
	   SELECT RowID, wCurDateTime, wRemark, wPeriodCodeIn FROM dbo.eBFTran AS ebt WITH (nolock)
	   UNION ALL
	   SELECT RowID, wCurDateTime, wRemark, wPeriodCodeIn FROM arch.vwBFTran AS vbt WITH (nolock)
     ),
	cteAllBFTranSettle AS (
	   SELECT RowID, wBFRID, wAmount, wSettleRID, wCurrCode, wUpdBy, wUpdDt FROM dbo.eBFTranSettle AS ebts WITH (nolock)
	   UNION ALL
	   SELECT RowID, wBFRID, wAmount, wSettleRID, wCurrCode, wUpdBy, wUpdDt FROM arch.vwBFTranSettle AS vbts WITH (nolock)
     )
	Select  DISTINCT(sd.RowID), sd.wBFRID, sd.wSettleRID, sd.wAmount, sd.wUpdBy, sd.wUpdDt,(sp.wYear + sp.wMonth) as wYearMth,
			sd.wCurrCode,s.wCurDateTime as wSettleDateTime,s.wRemark			
	From cteAllBFTranSettle sd
	Left Join cteAllBFTran s on s.RowID = sd.wSettleRID
	Left Join dbo.mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn
	WHERE sd.wBFRID = @pBFRID
		  ORDER BY wSettleDateTime DESC;
END

GO
