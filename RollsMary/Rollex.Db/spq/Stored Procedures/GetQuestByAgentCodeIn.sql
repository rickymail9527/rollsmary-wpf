
create PROCEDURE [spq].[GetQuestByAgentCodeIn]
	/* Get 客人滿意度及問卷調查 Data */
	@pAgentCodeIn varchar(14),
	@pVersion INT = 0
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	SELECT 
        eqr.wAgentCodeIn ,
        eqr.wCompNo ,
        eqr.wVersion ,
        eqr.wQuestion ,
        eqr.wValue ,
        eqr.wHandledBy ,
        eqr.wApprovedBy ,
        eqr.wUpdBy ,
        eqr.wUpdDt 
	FROM dbo.eQuestionnaireResult eqr
	WHERE 
		eqr.wAgentCodeIn = @pAgentCodeIn
		AND (@pVersion = 0 OR @pVersion = eqr.wVersion)
END