SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[FinApp_SetAcceptAppAggreement]
(
	
	@pDialCode 			VARCHAR(5) = '',
	@pTel	  			VARCHAR(20) = '',
	@pIsAgree			NVARCHAR(1) = '',
	@pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
	
	/*
	   Finance App V2
	   1.19 Set Accept App Agreement 設置戶口接受Apps協議

	   EXEC [apiSet].[FinApp_SetAcceptAppAggreement]  '852' , '91118888', 'Y', 0, '1'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	SET @pErrCode = 0
	SET @pErrMsg = ''

	/****** Script for SelectTopNRows command from SSMS  ******/


	IF(SELECT COUNT(*) FROM SUNERP.dbo.FinanceAppsLoginInfo falid 
		WHERE falid.DialCode = @pDialCode AND falid.Tel = @pTel) <= 0
	BEGIN
		SET @pErrCode = 8004;
		SET @pErrMsg = 'ERR_TEL_NOT_EXISTS';
		RAISERROR(@pErrMsg,16,1);
	END
	ELSE IF(@pIsAgree <> 'Y' AND @pIsAgree <> 'N') 
	BEGIN
		SET @pErrCode = 7018;
		SET @pErrMsg = 'ERR_INVALID_INPUT';
		RAISERROR(@pErrMsg,16,1);
	END
	
	UPDATE [SUNERP].[dbo].[FinAppLoginInfo]
	SET AcceptAgreement = @pIsAgree
	WHERE DialCode = @pDialCode AND Tel = @pTel AND IsActive = 'Y'

	SELECT * FROM [SUNERP].[dbo].[FinAppLoginInfo]
	WHERE DialCode = @pDialCode AND Tel = @pTel AND IsActive = 'Y'

END

GO
