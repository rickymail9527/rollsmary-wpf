SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentProfileLocationList]
/*
  版面:個人化設定API-地區列表
  EXEC [apiGet].[SUN_GetAgentProfileLocationList]
*/
AS
BEGIN
	SET NOCOUNT ON;
	SELECT * FROM (
		SELECT cast( 'all' AS varchar) AS LocationGrp, CAST( N'全部' AS nvarchar) AS LocationGrpName,cast(0 as smallint) AS SeqNo,CAST( 'all' AS nvarchar) AS Descr
		UNION ALL
		SELECT  wCode AS LocationGrp,
				wTitle AS LocationGrpName,
				wSeqNo AS SeqNo,
				wDescr AS Descr
		FROM  RollsMary.dbo.mLookUp
		WHERE wType = 'PROFILE_LOC' AND wActive = 'Y'
	) lo
	ORDER BY SeqNo
END
GO
