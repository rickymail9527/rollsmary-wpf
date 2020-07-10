SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanSuggestedNotice]
	@pAgentCodeIn			VARCHAR(14)
AS
BEGIN
	
	SET NOCOUNT ON;
	/*
		Create @result Table(
			SuggestedTitle VARCHAR(30),
			SuggestedGrp VARCHAR(30)
		)

		CREDIT_NOTICE_TITLE
		CREDIT_NOTICE_GRP

		EXEC spq.GetCashLoanSuggestedNotice @pAgentCodeIn = '1000010021' -- varchar(14)
	*/
	

	
	

	--DECLARE @pAgentCodeIn		VARCHAR(14) = '1000010021'
	
	--DECLARE
	--	@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
	--	@sSuggestedGrp			VARCHAR(30) = '',
	--	@sSuggestedTitle		VARCHAR(30) = '',
	--	@sSuggestedTitleCN		NVARCHAR(30) = ''

	
	
	------------------------------------------------------------------
	--caseOutput:
	--SELECT @sSuggestedTitle AS SuggestedTitle, @sSuggestedGrp AS SuggestedGrp, @sSuggestedTitleCN AS SuggestedTitleCN
	SELECT '' AS SuggestedTitle, '' AS SuggestedGrp

	
	
END				
GO
