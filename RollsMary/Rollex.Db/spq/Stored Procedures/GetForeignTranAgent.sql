
CREATE PROCEDURE [spq].[GetForeignTranAgent] (@pForeignTranRID BIGINT)
AS
BEGIN
	SET NOCOUNT ON;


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
		
		
	FROM dbo.eForeignTranAgent AS eft
	LEFT OUTER JOIN dbo.mAgent AS m
		ON eft.wAgentCodeIn = m.wAgentCodeIn
	WHERE eft.wForeignTranRID = @pForeignTranRID


END