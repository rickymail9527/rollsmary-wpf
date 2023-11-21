SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[GetSupremeContactUsList] (
	@pLangCode		VARCHAR(30),
	@pErrCode		int = 0 OUTPUT,
	@pErrMsg		nvarchar(200) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
		/*
		DECLARE 
		@pErrCode INT,
        @pErrMsg NVARCHAR(200);
		EXEC apiGet.GetSupremeContactUsList @pLangCode = 'ko-KR',              -- varchar(30)
                                  @pErrCode = @pErrCode OUTPUT, -- int
                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		SELECT @pErrCode, @pErrMsg
		
	*/

	BEGIN 
		CREATE TABLE #sTempTable_ContactUs(
			RowID BIGINT ,
			DialCode varchar(5) ,
			Tel varchar(50) ,
			DialCodeSMS varchar(5),
			TelSMS varchar(50) ,
			ContactName nvarchar(100),
			SeqNo int 
		)

		INSERT #sTempTable_ContactUs
		(
			RowID,
			DialCode,
			Tel,
			DialCodeSMS,
			TelSMS,
			ContactName,
			SeqNo
		)
	
		(
			SELECT 
			scu.RowID ,
			scu.DialCode,
			scu.Tel,
			scu.DialCodeSMS,
			scu.TelSMS,
			scud.ContactName,
			scu.SeqNo
			FROM dbo.SupremeContactUs scu
			INNER JOIN dbo.SupremeContactUsDtl scud
			ON scu.RowID = scud.ContactRid
			WHERE 
			scu.RecStatus = 'A' 
			AND scud.RecStatus = 'A'
			AND	(@pLangCode = '' OR @pLangCode = scud.LangCode)
			)	

		IF NOT EXISTS (SELECT 1 FROM #sTempTable_ContactUs)
		
		INSERT #sTempTable_ContactUs
		(
			RowID,
			DialCode,
			Tel,
			DialCodeSMS,
			TelSMS,
			ContactName,
			SeqNo
		)
			SELECT 
			scu.RowID ,
			scu.DialCode,
			scu.Tel,
			scu.DialCodeSMS,
			scu.TelSMS,
			scud.ContactName,
			scu.SeqNo
			FROM dbo.SupremeContactUs scu
			INNER JOIN dbo.SupremeContactUsDtl scud
			ON scu.RowID = scud.ContactRid
			WHERE 
			scu.RecStatus = 'A' 
			AND scud.RecStatus = 'A'
			AND scud.LangCode = 'en-US'	


		SELECT 	    
			RowID,
			DialCode,
			Tel,
			DialCodeSMS,
			TelSMS,
			ContactName
			FROM #sTempTable_ContactUs ORDER BY SeqNo

	END 

END
			
GO
