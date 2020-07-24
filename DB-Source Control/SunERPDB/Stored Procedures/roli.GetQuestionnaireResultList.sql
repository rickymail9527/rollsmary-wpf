SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetQuestionnaireResultList]
	@pAgentCodeIn	VARCHAR(14),
	--@pCompNo		INT = 0,
	@pVersion		INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE (
		RowID				BIGINT,
		wAgentCodeIn		VARCHAR(14) ,
		wCompNo				INT,
		wVersion			INT,
		wQuestion			VARCHAR(5),
		wValue				VARCHAR(100),
		wOtherValue			NVARCHAR(200),
		wHandledBy			BIGINT,
		wApprovedBy			BIGINT,
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2(7)
	)
	--*/

	DECLARE 
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	--@sCompNo		INT = @pCompNo,
	@sVersion		INT = @pVersion

	SELECT 
		qr.RowID,
		qr.wAgentCodeIn,
		qr.wCompNo,
		qr.wVersion,
		qr.wQuestion,
		qr.wValue,
		qr.wOtherValue,
		qr.wHandledBy,
		qr.wApprovedBy,
		qr.wUpdBy,
		qr.wUpdDt
	FROM RollsMary.dbo.eQuestionnaireResult qr
	WHERE
		(@sAgentCodeIn = '' OR qr.wAgentCodeIn = @sAgentCodeIn)
		--AND
		--(@sCompNo = 0 OR qr.wCompNo = @sCompNo)
		AND
		(@sVersion = 0 OR qr.wVersion = @sVersion)

END
GO
