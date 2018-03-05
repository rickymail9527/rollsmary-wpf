CREATE PROCEDURE [spq].[GetCRMPayMethodHistory]
(
	@pAgentCodeIn	AS VARCHAR(14),
	@pFDate			AS datetime,
	@pTDate			AS datetime
)
AS
BEGIN
	SET NOCOUNT ON;    
	SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wLocation, wTaskName, wTaskDesc, wUserLineGrp, wRemark, wResponse, wStatus, wCrtBy, wUpdBy, wUpdDt, wFollowDate
		,wDelayCount, wRemind, wPaymentMethod, wPaymentRemark, wIOUHistory, wHoldCommission, wType
		FROM dbo.eCreditControl
		WHERE wAgentCodeIn = @pAgentCodeIn AND wCurDateTime >= @pFDate AND wCurDateTime <= @pTDate AND ISNULL(wPaymentMethod, '') <> ''
END