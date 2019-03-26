SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMPayMethodHistory]
(
	@pAgentCodeIn	AS VARCHAR(14),
	@pFDate			AS datetime,
	@pTDate			AS datetime
)
AS
BEGIN
	SET NOCOUNT ON;    

	;With cteAllCreditControl AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wLocation, wTaskName, wTaskDesc, wUserLineGrp, wFollowDate
		,wDelayCount, wRemind, wPaymentMethod, wPaymentRemark, wIOUHistory, wHoldCommission, wType, wRemark, wResponse, wStatus, wCrtBy, wUpdBy, wUpdDt
		FROM dbo.eCreditControl AS ecc WITH (nolock)
		-- UNION ALL
		-- SELECT  RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wLocation, wTaskName, wTaskDesc, wUserLineGrp, wFollowDate
		-- ,wDelayCount, wRemind, wPaymentMethod, wPaymentRemark, wIOUHistory, wHoldCommission, wType, wRemark, wResponse, wStatus, wCrtBy, wUpdBy, wUpdDt 
		-- FROM arch.vwCreditControl AS vcc WITH (nolock)
	)
	SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wLocation, wTaskName, wTaskDesc, wUserLineGrp, wRemark, wResponse, wStatus, wCrtBy, wUpdBy, wUpdDt, wFollowDate
		,wDelayCount, wRemind, wPaymentMethod, wPaymentRemark, wIOUHistory, wHoldCommission, wType
		FROM cteAllCreditControl
		WHERE wAgentCodeIn = @pAgentCodeIn
		AND wCurDateTime >= @pFDate
		AND wCurDateTime <= @pTDate
		AND ISNULL(wPaymentMethod, '') <> ''
END
GO
