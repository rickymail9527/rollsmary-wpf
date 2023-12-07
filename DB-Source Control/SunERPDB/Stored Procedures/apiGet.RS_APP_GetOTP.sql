SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetOTP]
	
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pProcessType VARCHAR(50)
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
	@sNow DATETIME2,
	@sInvalidSecond INT = 300, -- 有效秒數 300秒
	@sOTP VARCHAR(8),
	@pIsSuccess	BIT,
	@pMsg nvarchar(80)

    SET @sNow = (SELECT dbo.fnUTC8Now())


	SELECT @sOTP= aaat.OneTimePassword FROM dbo.AgentAppAuthTran aaat				
						WHERE aaat.DialCode = @pDialCode  ANd 
								aaat.Tel = @pTel AND								
								aaat.Status = 'O' AND
								aaat.ProcessType = @pProcessType AND
								DATEADD(SECOND, @sInvalidSecond, aaat.CrtdDT) > @sNow -- 檢查建立時間欄位						
						ORDER BY aaat.CrtdDT DESC

	IF(@sOTP IS NOT NULL)
		BEGIN
			SET @pIsSuccess	= 1
			SET @pMsg = N''
		END
		
	ELSE
		BEGIN
			SET @pIsSuccess	= 0
			
		END
	
	SELECT @pIsSuccess AS IsSuccess,@pMsg AS Msg, @pDialCode AS DialCode, @pTel AS Tel, @sOTP AS OTP
END
GO
