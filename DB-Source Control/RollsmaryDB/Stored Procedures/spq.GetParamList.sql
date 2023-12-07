SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetParamList]
(
	@pFunctionCd AS VARCHAR(40),
	@pMsg		 AS NVARCHAR(100) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SELECT mp.RowID, mp.wFunctionCd, mp.wParamName, mp.wLabelName, mp.wParamType, mp.wDesc, mp.wSourceType, mp.wSource, mp.wInputValidation, mp.wIsNull, mp.wHasAllOption
		FROM dbo.mParam AS mp WHERE @pFunctionCd = mp.wFunctionCd
		ORDER BY mp.wSort;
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
		,@pLogCode = '[spq].[GetParamList]' -- Name of stored procedure or predined event code
		,@pLogInfo = @ErrMsg -- User define log message
		,@pRtnCode = @dRtnCode OUTPUT
		,@pErrMsg = @ErrMsg OUTPUT;
	--)
	RAISERROR (@ErrMsg, @ErrSeverity, 1);
END CATCH


GO
