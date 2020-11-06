SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerTranRecStage]
	(
		@pLanguage VARCHAR(10) = 'zh-TW'
    )
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    SELECT RecCode AS RecStage, 
			Title
	FROM dbo.LookUpLang
	WHERE Lang = @pLanguage OR ISNULL(@pLanguage, '') = '' AND RecType = 'POKER_TRAN_RECSTAGE'
END
GO
