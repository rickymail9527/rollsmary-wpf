SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetReportGrpList] 
(
	@pUsrId AS VARCHAR(15),
	@pMsg   AS NVARCHAR(100) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @dRoleRid	AS bigint,
			@dRoleCd	AS varchar(15);

	SET @pUsrId = ISNULL(@pUsrId,'');
	SELECT @dRoleCd = wRoleCd FROM [dbo].[mUsr] WHERE wUsrId = @pUsrId;

	SELECT @dRoleRid =  RowID FROM [dbo].[mRole] WHERE wRoleCd = @dRoleCd;

	SELECT mf.wFunctionCd, mf.wParentCd,mf.wSort, mp.wSort AS wParentSort
		FROM dbo.mFunction AS mf
		  LEFT JOIN dbo.mRoleFunction mrf
			ON mf.wFunctionCd = mrf.wFunctionCd
			AND mf.wActionType = mrf.wActionType AND mrf.wRoleRid = @dRoleRid
	LEFT JOIN dbo.mUsr mu
		ON mu.wRoleCd = mrf.wRoleCd
			 LEFT OUTER JOIN dbo.mFunction AS mp ON mp.wFunctionCd = mf.wParentCd
		WHERE mf.wStatus = 'A'
			  AND mf.wActionType = 'REPORTGRP' 
			AND mrf.wStatus = 'A'
		AND (
			mu.wUsrId = @pUsrId
			OR @pUsrId = ''
			)
		AND mu.wStatus = 'ACTIVE'
		GROUP BY mf.wFunctionCd, mf.wParentCd, mf.wSort, mrf.wRoleRid, mp.wSort
		ORDER BY mp.wSort, mf.wSort;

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
		,@pLogCode = '[spq].[GetReportList]' -- Name of stored procedure or predined event code
		,@pLogInfo = @ErrMsg -- User define log message
		,@pRtnCode = @dRtnCode OUTPUT
		,@pErrMsg = @ErrMsg OUTPUT;
	--)
	RAISERROR (@ErrMsg, @ErrSeverity, 1);
END CATCH
GO
