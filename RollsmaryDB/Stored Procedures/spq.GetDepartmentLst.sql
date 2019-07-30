SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDepartmentLst](
	@pCode varchar(30) = '',
	@pCName NVARCHAR(50) = '',
	@pUserLineGrp NVARCHAR(50) = '',
	@pPageSize INT = 999,
	@pPageNum INT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	WITH tResult AS (
	SELECT 
		md.RowID, md.wCode, md.wCName, md.wEName, md.wDescr, md.wCreateDate, md.wActive, md.wUpdBy, md.wUpdDt, md.wUserLineGrp, md.wSeqNo, md.wIsForAgentRemark, md.wIsRealDept, md.wDeptCode_CRM, p.wCName AS wUpdCName
	FROM 
		dbo.mDepartment md
	LEFT OUTER JOIN
		dbo.mUsr AS p ON p.RowID = md.wUpdBy
	WHERE 
		(@pCode = '' OR @pCode = md.wCode)
	AND
		(@pCName = '' OR @pCName = md.wCName)
	AND
		(@pUserLineGrp = md.wUserLineGrp)
	),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY tResult.wCode
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END

GO
