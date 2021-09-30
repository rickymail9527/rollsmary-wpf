
CREATE PROCEDURE [spq].[GetCustomerTelebetReservation_Telebet] (
	/*
	EXEC spq.GetCustomerTelebetReservation_Telebet 36, 'CAGE', ''
*/
	@pCompNo INT,
	@pOperateType VARCHAR(10),
	@pLineGrp NVARCHAR(10),
	@pShowAll CHAR(1)
	)
AS
DECLARE @sCutOffDateTime DATETIME2

IF (@pOperateType = 'CAGE')
BEGIN
	SET @sCutOffDateTime = DATEADD(hour, 1, GETDATE());
END
ELSE
BEGIN
	SET @sCutOffDateTime = DATEADD(minute, 15, GETDATE());
END

SELECT mctl.RowID,
	ma.wAgentCode_Display,
	mctl.wAgentCodeIn,
	mctl.wActivationDt,
	mctl.wRequestStatus,
	mc.wTelbCustomerID,
	mc.wCustCName,
	mc.wTelbCurrCode,
	mctl.wRolling,
	mctl.wTelSMS,
	mctl.wUpdby,
	mc.wStatus
FROM dbo.mCustomerTelebetLog mctl
INNER JOIN dbo.mCustomer mc
	ON mc.RowID = mctl.wCustomerRid
LEFT JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = mctl.wAgentCodeIn
WHERE mctl.wCompNo = @pCompNo
	AND mctl.wRequestStatus = 'I'
	AND mctl.wType = 'RESERVATION'
	AND (
		ma.wLineGrp = @pLineGrp
		OR @pLineGrp = ''
		)
	AND (
		mctl.wActivationDt < @sCutOffDateTime
		OR @pShowAll = 'Y'
		)
ORDER BY mctl.wCurDateTime DESC