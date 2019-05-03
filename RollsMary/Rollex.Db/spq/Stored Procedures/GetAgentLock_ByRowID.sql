
CREATE PROCEDURE [spq].[GetAgentLock_ByRowID] @pRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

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
		,eal.wFinalAuthID
	FROM eAgentLock eal
	INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = eal.wAgentCodeIn
	WHERE eal.RowID = @pRowID
END