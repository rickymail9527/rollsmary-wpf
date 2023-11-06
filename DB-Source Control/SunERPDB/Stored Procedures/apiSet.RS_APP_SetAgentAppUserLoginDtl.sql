SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiSet].[RS_APP_SetAgentAppUserLoginDtl]
	-- Add the parameters for the stored procedure here
	@pAppId VARCHAR(80),
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pLoginStatus VARCHAR(1),
	@pApiName VARCHAR(50),
	@pApiRequestStr NVARCHAR(MAX),
	@pSystatus VARCHAR(1),
	@pErrCode INT,
	@pErrMsg NVARCHAR(2000)

	
AS
	BEGIN
		
		SET NOCOUNT ON;
		DECLARE
		@pIsSuccess BIT, 	
		@pMsg NVARCHAR(80),
		@pcrtTimestamp DATETIME2

		SET @pcrtTimestamp = (SELECT dbo.fnUTC8Now())

		BEGIN TRY
			-- 寫入資料
			INSERT INTO [dbo].[AgentAppUserLoginDtl]
				   ([CrtTimestamp],[AppId],[DialCode],[Tel],[LoginStatus],[ApiName],[ApiRequestStr],[SysStatus],[ErrCode],[ErrMsg])
			 VALUES
				   (@pcrtTimestamp, @pAppId, @pDialCode, @pTel, @pLoginStatus,@pApiName,@pApiRequestStr, @pSystatus, @pErrCode, @pErrMsg)


		END TRY

		BEGIN CATCH
			SELECT ERROR_MESSAGE()

			SET @pMsg = ERROR_MESSAGE()	
			

		END CATCH

		IF(@pMsg = '')
			BEGIN
				SET @pIsSuccess = 1;
			END
		ELSE
			BEGIN
				SET @pIsSuccess = 0
			END

		SELECT @pIsSuccess AS IsSuccess, @pMsg AS Msg

		
		
	END
GO
