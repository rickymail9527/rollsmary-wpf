SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetFunctionFilter] @pFunctionCd VARCHAR(30)
	,@pLineGrp NVARCHAR(10)
	,@pDept VARCHAR(15)
	,@pStatus CHAR(1)			--A/T/B = BOTH

AS
BEGIN
	SET NOCOUNT ON;

	SELECT ff.RowID
		,ff.wFunctionCd
		,ff.wCurDateTime
		,ff.wLineGrp
		,ff.wDept
		,ff.wFilterGrp
		,ff.wSeq
		,ff.wName
		,ff.wFilter
		,ff.wStatus
		,ff.wUpdBy
		,ff.wUpdDt
		,usr.wCName AS wUpdByCName
	FROM mFunctionFilter ff
	LEFT JOIN
		mUsr usr
	ON ff.wUpdBy = usr.RowID
	WHERE ff.wFunctionCd = @pFunctionCd
		AND ff.wDept = @pDept
		AND ff.wLineGrp = @pLineGrp
		AND (ff.wStatus = @pStatus OR ISNULL(@pStatus,'B') = 'B')
	ORDER BY ff.wStatus,ff.wFilterGrp,ff.wSeq
END
GO
