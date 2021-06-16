SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLevelSet]
(
	@pAgentLevel AS INT,
	@pMsg		 AS NVARCHAR(100) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pAgentLevel = ISNULL(@pAgentLevel, '');

	SELECT l.wAgentLevel, l.wCName, l.wEName, l.wRollUse, l.wMarkerUse, l.wStoreUse, l.wExpenseUse, l.wSettleItemSetUse, l.wHidden
		FROM dbo.mLevelSet AS l WHERE l.wAgentLevel = @pAgentLevel OR ISNULL(@pAgentLevel,'') = '';
	SET @pMsg = 'OK';
END TRY
BEGIN CATCH
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS NVARCHAR(4000), @ErrSeverity AS INT, @dRtnCode AS INT;
	SELECT @ErrMsg = ERROR_MESSAGE(),@ErrSeverity = ERROR_SEVERITY();

	EXEC [spa].[WriteErrorLog]
	--(
		@pMainCompNo = NULL
		,@pCompNo = NULL
		,@pLogCode = '[spq].[GetLevelSet]' -- Name of stored procedure or predined event code
		,@pLogInfo = @ErrMsg -- User define log message
		,@pRtnCode = @dRtnCode OUTPUT
		,@pErrMsg = @ErrMsg OUTPUT;
	--)
	RAISERROR (@ErrMsg, @ErrSeverity, 1);
END CATCH



GO
