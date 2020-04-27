SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEvent]
(
	@pName NVARCHAR(200),
	@pDeptRid BIGINT,
	@pEventDate DATETIME2,
	@pStatus VARCHAR(1),
	@pPageSize INT = 20,
	@pPageNum INT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pEventDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheEvent VARCHAR(1);

	SET @sTable = 'eEvent';
	SET @sDateTime = @pEventDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheEvent OUTPUT;

	;WITH cteAllEvent AS (
	   SELECT ee.RowID,
			ee.wName,
			ee.wCurDateTime,
			ee.wDeptRid,
			ee.wStartDate,
			ee.wEndDate,
			ee.wGiftExpireDt,
			ee.wStatus,
			ee.wUpdBy,
			ee.wUpdDt FROM dbo.eEvent AS ee
	   UNION ALL
	   SELECT ve.RowID,
			ve.wName,
			ve.wCurDateTime,
			ve.wDeptRid,
			ve.wStartDate,
			ve.wEndDate,
			ve.wGiftExpireDt,
			ve.wStatus,
			ve.wUpdBy,
			ve.wUpdDt FROM arch.vwEvent AS ve WHERE @sUseArcheEvent = 'Y'
	),
	tResult AS (
			SELECT ee.RowID, ee.wName, ee.wCurDateTime, ee.wDeptRid, ee.wStartDate, ee.wEndDate, ee.wGiftExpireDt, ee.wStatus, ee.wUpdBy, ee.wUpdDt , mu.wCName AS wUpdByCName
			FROM cteAllEvent ee
			LEFT JOIN dbo.mUsr mu
			ON ee.wUpdBy = mu.RowID
			WHERE (ISNULL(@pDeptRid,'') = '' OR ee.wDeptRid = @pDeptRid) AND
			      (ISNULL(@pName,'') = '' OR ee.wName LIKE '%'+@pName+'%') AND
				  (ISNULL(@pStatus,'') = '' OR ee.wStatus = @pStatus) AND
				  (@pEventDate IS NULL OR (ee.wStartDate <= @pEventDate AND ee.wEndDate >= @pEventDate))
	),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wCurDateTime desc
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END
GO
