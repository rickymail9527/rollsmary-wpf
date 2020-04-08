SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLock_ByRowID]
	@pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteAllAgentLock AS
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
		  eal.wMachineName,
		  eal.wFinalAuthID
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
		  val.wMachineName,
		  val.wFinalAuthID
	   FROM arch.vwAgentLock AS val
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
	   eal.wMachineName,
	   eal.wFinalAuthID
    FROM cteAllAgentLock eal
    INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eal.wAgentCodeIn
    WHERE eal.RowID = @pRowID;
END;


GO
