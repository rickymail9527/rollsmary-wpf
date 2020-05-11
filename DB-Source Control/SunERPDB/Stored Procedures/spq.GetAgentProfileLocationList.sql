SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentProfileLocationList]
/*
版面：個人化設定->地區列表

EXEC [spq].[GetAgentProfileLocationList]
*/
AS
BEGIN
	SET NOCOUNT ON;

	SELECT  wCode AS LocationGrp,
	        wTitle AS LocationGrpName,
			wSeqNo AS SeqNo,
			wDescr AS Descr
	FROM  RollsMary.dbo.mLookUp
	WHERE wType = 'PROFILE_LOC' AND wActive = 'Y'
	ORDER BY wSeqNo
END
GO
