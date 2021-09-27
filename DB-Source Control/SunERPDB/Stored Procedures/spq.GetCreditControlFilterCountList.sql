SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlFilterCountList]

	/*
		EXEC spq.GetCreditControlFilterCountList @pFunctionCd = 'SUNERP_CEFCREDITCONTRLV4', @pLineGrp = '', @pDeptCode = 'CENTRALCREDIT', @pTagDate = '2019-09-13'
		
	*/
	@pFunctionCd		varchar(50),
	@pLineGrp			NVARCHAR(10),
	@pDeptCode			varchar(30),
	@pTagDate			Date
	
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sFunctionCd		varchar(50) = @pFunctionCd,
			@sLineGrp			NVARCHAR(10) = @pLineGrp,
			@sDeptCode			varchar(30) = @pDeptCode,
			@sTagDate			date = @pTagDate
	/*
		CREATE TABLE #rtn(
				RowID	BIGINT,
				FilterName  nvarchar(100),
				FilterCount int
			
		)
	*/
	
	IF @sTagDate IS NULL OR @sTagDate = '' BEGIN
		SELECT @sTagDate = MAX(TagDate) FROM dbo.CreditControlTagSnapshot
	END
	;WITH cteFilterSnapshot AS (
		SELECT DISTINCT AgentCodeIn, TagDate, FunctionFilterRid FROM dbo.CreditControlTagSnapshot WHERE TagDate = @sTagDate GROUP BY FunctionFilterRid,  AgentCodeIn, TagDate
	)
	,cteFilterCount AS (
		SELECT COUNT(*) AS FilterCount, FunctionFilterRid FROM cteFilterSnapshot  GROUP BY FunctionFilterRid
	)
	SELECT  
		ff.RowID,
		ff.FilterName,
		ISNULL(cfc.FilterCount, 0) AS FilterCount
	FROM dbo.FunctionFilter ff
	LEFT JOIN cteFilterCount cfc
		ON cfc.FunctionFilterRid = ff.RowID 
	WHERE 
		ff.RecStatus = 'A'
		AND ff.FunctionCd = @sFunctionCd
		AND ff.LineGrp = @sLineGrp
		AND ff.IsGenTag = 'Y'
	ORDER BY ff.SeqNo
END
GO
