SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetMCustomerTelbLogBySessionID] (
	@pSessionID BIGINT,
	@pRollTranRid BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON

	SELECT RowID,
		wDate,
		wShift,
		wCurDateTime,
		wAgentCodeIn,
		wCustomerID,
		wSessionID,
		wRollTranID,
		wType,
		wRequestStatus,
		wRollingStatus,
		wResponse,
		wUpdDt,
		wRolling,
		wExtNo,
		wCompNo,
		wOperateType,
		wCallBackStatus,
		wCreditType,
		wCustomerRid,
		wTelSMS,
		wCurrCode,
		wUpdby,
		wInProgress
	FROM RollsMary.dbo.mCustomerTelebetLog mctl
	WHERE mctl.wSessionID = @pSessionID
		AND mctl.wRollTranID = @pRollTranRid
		AND mctl.wType = 'CUSTLOG'
		AND mctl.wRollingStatus <> '9'
	ORDER BY mctl.wCurDateTime DESC
END
GO
