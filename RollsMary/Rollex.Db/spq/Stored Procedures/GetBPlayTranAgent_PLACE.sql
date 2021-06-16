
CREATE PROCEDURE [spq].[GetBPlayTranAgent_PLACE] (
	@pAgentCodeIn VARCHAR(14),
	@pBPlayTranRID BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;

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
	FROM dbo.eBPlayTranAgent AS eft
	LEFT OUTER JOIN dbo.mAgent AS m
		ON eft.wAgentCodeIn = m.wAgentCodeIn
	WHERE eft.wBPlayTranRID = @pBPlayTranRID
	AND eft.wAgentCodeIn = @pAgentCodeIn
END