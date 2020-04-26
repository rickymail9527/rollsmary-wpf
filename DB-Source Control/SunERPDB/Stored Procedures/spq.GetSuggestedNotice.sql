SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSuggestedNotice]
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
	*/
	
	DECLARE
		@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
		@sSuggestedGrp			VARCHAR(30) = '',
		@sSuggestedTitle		VARCHAR(30) = ''



	SELECT @sSuggestedTitle AS SuggestedTitle, @sSuggestedGrp AS SuggestedGrp
END



				
GO
