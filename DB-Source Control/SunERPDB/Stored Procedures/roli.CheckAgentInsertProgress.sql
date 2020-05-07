SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[CheckAgentInsertProgress]
/*
	Description:
	************
	This SP is used to check the progress of inserting agent, photo and signature and that of it's auth agents (if any)

	Remarks: 
	********

	
	Example Execution:
	******************
	-- e.g.: FormNumber: MM10000000010511 / AgentCodeOld: DD2186
	exec [roli].[CheckAgentInsertProgress] MM10000000010511, ''
	exec [roli].[CheckAgentInsertProgress] '', 'DD2466' -- e.g.: FormNumber: MM10000000010511, AgentCodeOld: DD2186
	*/
    @pFormNumber	VARCHAR(20) = '',
	@pAgentCodeOld		NVARCHAR(20) = ''
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		FormNumber VARCHAR(20),
		AgentCodeIn VARCHAR(14),
		AgentCodeOld NVARCHAR(20),
		AccFormTranAgentCode VARCHAR(20),
		AgentType VARCHAR(10), <- AGENT/AUTH
		IsAgentReady CHAR(1), flag for AGENT/AUTH
		IsPhotoReady CHAR(1),
		IsSignReady CHAR(1),
		SeqNo		INT
	)
	*/

	DECLARE
	@sFormNumber			VARCHAR(20) = @pFormNumber,
	@sAgentCodeOld		    NVARCHAR(20) = @pAgentCodeOld,
	@sAgentFormNumber       VARCHAR(20);

	SELECT TOP 1 
	@sAgentFormNumber = ma.wFormNumber -- get wFormNumber from dbo.mAgent
	FROM RollsMary.dbo.mAgent ma
	WHERE ma.wAgentCode_Old = @sAgentCodeOld

	;WITH cteAgentProgress AS(
		SELECT
		ROW_NUMBER() OVER (PARTITION BY acct.AgentType ORDER BY acct.SeqNo) AS RowNum,
		acct.FormNumber,
		ISNULL(ma.wAgentCodeIn, '') AS AgentCodeIn,
		ISNULL(ma.wAgentCode_Old, N'') AS AgentCodeOld,
		acct.AgentType,
		CASE WHEN ma.wAgentCodeIn IS NOT NULL THEN 'Y' ELSE 'N' END AS IsAgentReady,
		CASE WHEN edpho.wRefRID IS NOT NULL THEN 'Y' ELSE 'N' END AS IsPhotoReady,
		CASE WHEN edsign.wRefRID IS NOT NULL THEN 'Y' ELSE 'N' END AS IsSignReady,
		acct.SeqNo
		FROM dbo.AgentAccFormTran acct
		LEFT JOIN
		RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = acct.AgentCodeIn AND ma.wStatus = 'A'
		LEFT JOIN 
		RollsMary_Doc.dbo.eDocument edpho
		ON edpho.wRefRID = ma.RowID 
		AND edpho.wType = 'PHOTO' AND edpho.wCategory ='AGENT'
		AND edpho.wStatus = 'A' AND edpho.wSizeType = 'O'
		LEFT JOIN 
		RollsMary_Doc.dbo.eDocument edsign
		ON edsign.wRefRID = ma.RowID 
		AND edsign.wType = 'SIGNATURE' AND edsign.wCategory ='AGENT' 
		AND edsign.wStatus = 'A' AND edsign.wSizeType = 'O'

		WHERE 
		 -- this <> '' case is added to avoid search all
		( (@sFormNumber = '' AND @sAgentCodeOld <> '' ) OR acct.FormNumber = @sFormNumber)
		AND 
		( (@sAgentCodeOld = '' AND @sFormNumber <> '') OR acct.FormNumber = @sAgentFormNumber)
	
	)
	SELECT 
	cap.FormNumber,
    cap.AgentCodeIn,
    cap.AgentCodeOld,
	CASE WHEN cap.AgentType = 'AGENT' THEN '.' ELSE cap.AgentType + CAST(cap.RowNum AS VARCHAR(10)) END AS AccFormTranAgentCode,
    cap.AgentType,
    cap.IsAgentReady,
    cap.IsPhotoReady,
    cap.IsSignReady,
    cap.SeqNo
	FROM cteAgentProgress cap
	ORDER BY cap.SeqNo
	
END
GO
