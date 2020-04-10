SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetQuestByAgentCodeIn]
	/* Get 客人滿意度及問卷調查 Data */
	@pAgentCodeIn varchar(14),
	@pVersion INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	WITH cteAllQuestionnaireResult AS (
	   SELECT eqr.RowID,
			eqr.wAgentCodeIn,
			eqr.wCompNo,
			eqr.wVersion,
			eqr.wQuestion,
			eqr.wValue,
			eqr.wOtherValue,
			eqr.wHandledBy,
			eqr.wApprovedBy,
			eqr.wUpdBy,
			eqr.wUpdDt FROM dbo.eQuestionnaireResult AS eqr
	  -- UNION ALL
	  -- SELECT vqr.RowID,
			--vqr.wAgentCodeIn,
			--vqr.wCompNo,
			--vqr.wVersion,
			--vqr.wQuestion,
			--vqr.wValue,
			--vqr.wOtherValue,
			--vqr.wHandledBy,
			--vqr.wApprovedBy,
			--vqr.wUpdBy,
			--vqr.wUpdDt FROM arch.vwQuestionnaireResult AS vqr
	)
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
	FROM cteAllQuestionnaireResult eqr
	WHERE 
		eqr.wAgentCodeIn = @pAgentCodeIn
		AND (@pVersion = 0 OR @pVersion = eqr.wVersion)
END



GO
