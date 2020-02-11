SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTokenInsert]
(
	@pToken		AS VARCHAR (64),
	@pDtCrt		AS DATETIME,
	@pValid		AS VARCHAR(5),
	@pUsrId		AS varchar(15),
	--@pParam		AS NVARCHAR(4000),
	@pParam		AS NVARCHAR(max),
	@pIp		AS varchar(64),
	@pMsg		AS varchar(100)	OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;

	SET @pMsg = 'OK';
	
	INSERT INTO [dbo].[zToken](wToken, wDtCrt, wValid, wUsrId, wParam)
		VALUES(@pToken, @pDtCrt, @pValid, @pUsrId, @pParam);
END TRY
BEGIN CATCH
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();
	EXEC [spa].[WriteErrorLog]
	--(
		@pMainCompNo	= NULL,
		@pCompNo		= NULL,
		@pLogCode		='[spa].[SetTokenInsert]',  -- Name of stored procedure or predined event code
		@pLogInfo		= @pMsg, -- User define log message
		@pRtnCode		= @dRtnCode OUTPUT,
		@pErrMsg		= @ErrMsg OUTPUT;
	--)
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH


GO
