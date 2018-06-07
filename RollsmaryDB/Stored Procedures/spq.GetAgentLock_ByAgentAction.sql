SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLock_ByAgentAction]
    @pAgentCodeIn VARCHAR(14),
    @pActionCode  VARCHAR(80)
AS
BEGIN
    SET NOCOUNT ON;

    /*
		Base Checking
	*/
    DECLARE @sLockTime INT;
    SELECT @sLockTime = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'AGENTLOCK_TIME';

	DECLARE @sUTC8Now DATETIME2(7)
	SET @sUTC8Now = DATEADD(SECOND, @sLockTime * -1, dbo.fnUTC8Now())

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@sUTC8Now)

    ;WITH cteAllAgentLock AS
    (
	   SELECT
		  eal.RowID,
		  eal.wCompNo,
		  eal.wCageCodeIn,
		  eal.wCurDateTime,
		  eal.wAgentCodeIn,
		  eal.wActionCode,
		  eal.wToken,
		  eal.wExt,
		  eal.wFailCnt,
		  eal.wStatus,
		  eal.wReqLock,
		  eal.wUpdBy,
		  eal.wUpdDt,
		  eal.wHasIVR,
		  eal.wIVRInputPwd,
		  eal.wIVRAgentCodeIn,
		  eal.wMacAddr,
		  eal.wExpireDateTime,
		  eal.wAuthID,
		  eal.wRemark,
		  eal.wMachineName
	   FROM dbo.eAgentLock AS eal
	   UNION ALL
	   SELECT
		  val.RowID,
		  val.wCompNo,
		  val.wCageCodeIn,
		  val.wCurDateTime,
		  val.wAgentCodeIn,
		  val.wActionCode,
		  val.wToken,
		  val.wExt,
		  val.wFailCnt,
		  val.wStatus,
		  val.wReqLock,
		  val.wUpdBy,
		  val.wUpdDt,
		  val.wHasIVR,
		  val.wIVRInputPwd,
		  val.wIVRAgentCodeIn,
		  val.wMacAddr,
		  val.wExpireDateTime,
		  val.wAuthID,
		  val.wRemark,
		  val.wMachineName
	   FROM arch.vwAgentLock AS val WHERE @sUseArch = 'Y'
    )
    SELECT
	   eal.RowID,
	   eal.wCompNo,
	   eal.wCageCodeIn,
	   eal.wCurDateTime,
	   eal.wAgentCodeIn,
	   eal.wActionCode,
	   eal.wToken,
	   eal.wExt,
	   eal.wFailCnt,
	   eal.wStatus,
	   eal.wReqLock,
	   eal.wUpdBy,
	   eal.wUpdDt,
	   eal.wHasIVR,
	   eal.wIVRInputPwd,
	   eal.wIVRAgentCodeIn,
	   eal.wMacAddr,
	   eal.wExpireDateTime,
	   eal.wAuthID,
	   eal.wRemark,
	   ma.wAgentCode_Display,
	   eal.wMachineName
    FROM cteAllAgentLock eal
    INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eal.wAgentCodeIn
    WHERE eal.wAgentCodeIn = @pAgentCodeIn
		AND eal.wActionCode = @pActionCode
		AND eal.wCurDateTime > @sUTC8Now
		AND eal.wStatus = 'O'
		AND @sLockTime > 0;
END;
GO
