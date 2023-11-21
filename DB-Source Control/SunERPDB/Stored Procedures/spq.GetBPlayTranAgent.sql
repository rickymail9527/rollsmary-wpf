SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetBPlayTranAgent] (@pBPlayTranRID BIGINT)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllBPlayTranAgent AS (
	   SELECT RowID, wBPlayTranRID, wAgentCodeIn, wRatio, wShareRatio, wCommRate, wUpdBy, wUpdDt, wParticipantName, wParticipantType
	   FROM RollsMary.dbo.eBPlayTranAgent AS ebpta WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wBPlayTranRID, wAgentCodeIn, wRatio, wShareRatio, wCommRate, wUpdBy, wUpdDt, wParticipantName, wParticipantType 
	   FROM RollsMary.arch.vwBPlayTranAgent AS vbpta WITH (NOLOCK)
	)
	SELECT eft.RowID
		,eft.wBPlayTranRID
		,eft.wAgentCodeIn
		,eft.wRatio
		,ISNULL(eft.wShareRatio, 0) AS wShareRatio
		,eft.wCommRate
		,eft.wUpdBy
		,eft.wUpdDt
		,(CASE WHEN eft.wParticipantName != '' THEN eft.wParticipantName ELSE m.wCName END) AS wCName
		,eft.wParticipantType
		,eft.wParticipantName
		,m.wAgentCode
		,m.wAgentCode_Display
		
		
	FROM cteAllBPlayTranAgent AS eft
	LEFT OUTER JOIN  RollsMary.dbo.mAgent AS m
		ON eft.wAgentCodeIn = m.wAgentCodeIn
	WHERE eft.wBPlayTranRID = @pBPlayTranRID


END

GO
