SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFunctionFilterList](
	/*
		exec [spq].[GetFunctionFilterList] 'CENTRALCREDIT','', 'SUNERP_CEFCREDITCONTRLV4'
	*/
	@pDeptCode			varchar(30),
	@pLineGrp			nvarchar(10),
	@pFunctionCd		varchar(50)
)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	@sDeptCode			varchar(30) = @pDeptCode,
	@sLineGrp			nvarchar(10) = @pLineGrp,
	@sFunctionCd		varchar(50) = @pFunctionCd

/*
	DECLARE @sResult TABLE (
		RowID		BIGINT,
		FilterName  nvarchar(100),
		RecStatus	char(1)
	)	
	--*/
	
	
	SELECT 
		RowID,
		FilterName,
		RecStatus
	FROM dbo.FunctionFilter
	WHERE
		FunctionCd = @sFunctionCd
		AND LineGrp = @sLineGrp  
		AND DeptCode = @sDeptCode
		AND RecStatus IN ('A', 'T')
		AND IsGenTag = 'Y'
		AND SeqNo > 0
	ORDER BY SeqNo ASC

END



GO
