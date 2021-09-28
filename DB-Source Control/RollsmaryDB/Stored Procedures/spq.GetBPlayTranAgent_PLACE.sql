SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBPlayTranAgent_PLACE] (
	@pAgentCodeIn VARCHAR(14),
	@pBPlayTranRID BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllBPlayTranAgent AS (
	   SELECT RowID, wBPlayTranRID, wAgentCodeIn, wRatio, wShareRatio, wCommRate, wUpdBy, wUpdDt, wParticipantName, wParticipantType 
	   FROM dbo.eBPlayTranAgent AS ebpta WITH (nolock)
	   UNION ALL
	   SELECT RowID, wBPlayTranRID, wAgentCodeIn, wRatio, wShareRatio, wCommRate, wUpdBy, wUpdDt, wParticipantName, wParticipantType  
	   FROM arch.vwBPlayTranAgent AS vbpta WITH (nolock)
	)
	SELECT eft.RowID,
		eft.wBPlayTranRID,
		eft.wAgentCodeIn,
		eft.wRatio,
		ISNULL(eft.wShareRatio, 0) AS wShareRatio,
		eft.wCommRate,
		eft.wUpdBy,
		eft.wUpdDt,
		(CASE WHEN eft.wParticipantName != '' THEN eft.wParticipantName ELSE m.wCName END) AS 
		wCName,
		eft.wParticipantType,
		eft.wParticipantName,
		m.wAgentCode,
		m.wAgentCode_Display
	FROM cteAllBPlayTranAgent AS eft
	LEFT OUTER JOIN dbo.mAgent AS m
		ON eft.wAgentCodeIn = m.wAgentCodeIn
	WHERE eft.wBPlayTranRID = @pBPlayTranRID
	AND eft.wAgentCodeIn = @pAgentCodeIn
END
GO
