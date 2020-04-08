SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnRptCanPrintOrExport]
(
	@pFunctionCd AS varchar(40),
	@pActionType AS varchar(10),
	@pRoleRid	 AS bigint
)
RETURNS VARCHAR(2)
AS
BEGIN
	DECLARE @dReturn	AS varchar(2) = 'N',
			@dCnt		AS int = -1;

	SELECT @dCnt = COUNT(1)
		FROM dbo.mFunction AS mf
			 INNER JOIN dbo.mRoleFunction AS mrf ON mf.wFunctionCd = mrf.wFunctionCd AND mf.wActionType = mrf.wActionType AND mrf.wRoleRid = @pRoleRid
		WHERE mrf.wFunctionCd = @pFunctionCd AND mrf.wActionType = @pActionType AND mf.wStatus = 'A';

	IF @dCnt > 0 SET @dReturn = 'Y';

	RETURN @dReturn;
END


GO
