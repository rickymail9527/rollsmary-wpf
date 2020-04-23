SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUseAccessToken]
(
	@pToken		AS varchar(64),
	@pRemove	AS varchar(1),--Y/N
	@pCurDate	AS datetime,
	@pUsrId		AS varchar(15),
	@pIp		AS varchar(64),
	--@pParam		AS nvarchar(4000) OUTPUT,
	@pParam		AS nvarchar(max) OUTPUT,
	@pMsg		AS varchar(100)	OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @dDtLstUsed AS DATETIME,
			--@dParam		AS nvarchar(4000);
			@dParam		AS nvarchar(max);

	SET @pRemove = ISNULL(@pRemove,'N');
	
	SELECT @dParam = wParam,@dDtLstUsed = wDtLstUsed FROM [dbo].[zToken] WHERE wToken = @pToken AND wValid <> 'N';

	SET @pMsg = 'OK';
	SET @pParam = @dParam;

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
		@pLogCode		='[spq].[GetUseAccessToken]',  -- Name of stored procedure or predined event code
		@pLogInfo		= @pMsg, -- User define log message
		@pRtnCode		= @dRtnCode OUTPUT,
		@pErrMsg		= @ErrMsg OUTPUT;
	--)
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH


GO
