SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenaltyRtn]
	@pPenaltyRID BIGINT
AS
BEGIN

     WITH cteAllIOUPenalty AS 
     (
	   SELECT RowID, wRemark, wCurDateTime, wPeriodCodeIn FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wRemark, wCurDateTime, wPeriodCodeIn FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
     ),
	cteAllIOUPenaltySettle AS (
	   SELECT RowID, wAmount, wSettleRID, wPenaltyRID FROM dbo.eIOUPenaltySettle AS eips WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wAmount, wSettleRID, wPenaltyRID FROM arch.vwIOUPenaltySettle AS vips WITH (NOLOCK)
	)
	Select DISTINCT sd.RowID, sd.wAmount,s.wRemark,
		s.wCurDateTime as wSettleDateTime, (sp.wYear + sp.wMonth) as wSettleYearMth
	From cteAllIOUPenaltySettle sd
		Left Join cteAllIOUPenalty s on s.RowID = sd.wSettleRID
		Left Join mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn
	WHERE sd.wPenaltyRID = @pPenaltyRID
	ORDER BY s.wCurDateTime DESC 
END

GO
