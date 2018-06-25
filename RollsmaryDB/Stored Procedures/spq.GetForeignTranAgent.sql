SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetForeignTranAgent] (@pForeignTranRID BIGINT)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllForeignTranAgent AS (
	   SELECT efta.RowID,
			efta.wForeignTranRID,
			efta.wAgentCodeIn,
			efta.wParticipantName,
			efta.wParticipantType,
			efta.wRatio,
			efta.wCommRate,
			efta.wUpdBy,
			efta.wUpdDt FROM dbo.eForeignTranAgent AS efta
	   UNION ALL
	   SELECT vfta.RowID,
			vfta.wForeignTranRID,
			vfta.wAgentCodeIn,
			vfta.wParticipantName,
			vfta.wParticipantType,
			vfta.wRatio,
			vfta.wCommRate,
			vfta.wUpdBy,
			vfta.wUpdDt FROM arch.vwForeignTranAgent AS vfta
	)
	SELECT eft.RowID
		,eft.wForeignTranRID
		,eft.wAgentCodeIn
		,eft.wRatio
		,eft.wCommRate
		,eft.wUpdBy
		,eft.wUpdDt
		,(CASE WHEN eft.wParticipantName != '' THEN eft.wParticipantName ELSE m.wCName END) AS wCName
		,eft.wParticipantType
		,eft.wParticipantName
		,m.wAgentCode
		,m.wAgentCode_Display
		
	FROM cteAllForeignTranAgent AS eft
	LEFT OUTER JOIN dbo.mAgent AS m
		ON eft.wAgentCodeIn = m.wAgentCodeIn
	WHERE eft.wForeignTranRID = @pForeignTranRID


END

GO
