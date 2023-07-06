SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[RS_APP_SetAgentLoginUnlock]
(
	
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20)

)
	
	
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE @sIsSuccess	BIT,
			@sMsg nvarchar(80),
			@supdateTime DATETIME2

	SET @supdateTime = (SELECT dbo.fnUTC8Now())
    
	IF EXISTS(SELECT TOP(1) * FROM dbo.AgentAppUser
		WHERE DialCode = @pDialCode AND Tel = @pTel	AND Status = 'L')
		BEGIN
			UPDATE [dbo].[AgentAppUser]
			   SET 
				  [Status] = 'A',
				  [LoginFailCount] = 0 ,
				  [UpdDT] = @supdateTime
      
			 WHERE DialCode = @pDialCode AND Tel = @pTel 
				AND Status = 'L'

			 SET @sIsSuccess = 1
			SET @sMsg = N'IS_UNLOCKED'
		END
	ELSE 
		BEGIN
		    SET @sIsSuccess = 0
			SET @sMsg = N'無此帳號'
		END
	
	SELECT @sIsSuccess AS IsSuccess, @sMsg AS Msg

	
END
GO
