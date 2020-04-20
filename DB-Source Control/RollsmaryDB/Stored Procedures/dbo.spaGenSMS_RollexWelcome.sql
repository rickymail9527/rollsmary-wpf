SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaGenSMS_RollexWelcome](
	@pAgentCodeIn VARCHAR(14)
	/*
		版面：R#47842,Rollex 開戶SMS 轉用寫落Queue 由MARY 去GEN

		exec [dbo].[spaGenSMS_RollexWelcome] 1000049898
	*/
)
AS
BEGIN
	DECLARE @sXML XML;
	
	IF EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SMS_ROLLEX_WELCOME' AND wValue = 'Y')
	BEGIN
		IF EXISTS(SELECT 1 FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn)
		BEGIN
			SELECT @sXML = (SELECT @pAgentCodeIn AS wAgentCodeIn
						FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[SetQueProcs] 'ROLLEX_WELCOMESMS', @sXML, 0, '';
		END
	END
END 
GO
