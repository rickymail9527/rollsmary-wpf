
CREATE PROCEDURE [spq].[GetAgentLock_ByAgentAction] 
@pAgentCodeIn VARCHAR(14)
,@pActionCode VARCHAR(80)
AS
BEGIN
	SET NOCOUNT ON;

	/*
		Base Checking
	*/

	DECLARE @sLockTime int
	SELECT @sLockTime = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'AGENTLOCK_TIME'

	SELECT eal.RowID
		,eal.wCompNo
		,eal.wCageCodeIn
		,eal.wCurDateTime
		,eal.wAgentCodeIn
		,eal.wActionCode
		,eal.wToken
		,eal.wExt
		,eal.wFailCnt
		,eal.wStatus
		,eal.wReqLock
		,eal.wUpdBy
		,eal.wUpdDt
		,eal.wHasIVR
		,eal.wIVRInputPwd
		,eal.wIVRAgentCodeIn
		,eal.wMacAddr
		,eal.wExpireDateTime
		,eal.wAuthID
		,eal.wRemark
		,ma.wAgentCode_Display
		,eal.wMachineName
	FROM eAgentLock eal
	INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = eal.wAgentCodeIn
	WHERE eal.wAgentCodeIn = @pAgentCodeIn
	AND eal.wActionCode = @pActionCode
	AND eal.wCurDateTime > DATEADD(SECOND,@sLockTime * -1,dbo.fnUTC8Now())
	AND eal.wStatus = 'O'
	AND @sLockTime > 0

END