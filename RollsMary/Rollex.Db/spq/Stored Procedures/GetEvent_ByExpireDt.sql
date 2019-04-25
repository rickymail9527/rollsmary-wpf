CREATE PROCEDURE [spq].[GetEvent_ByExpireDt]
(
	@pName NVARCHAR(200),
	--@pDeptRid BIGINT,
	@pCheckDate DATETIME2(7),
	@pStatus VARCHAR(1),
	@pShowExpired varchar(1),
	@pPageSize INT = 20,
	@pPageNum INT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH tResult AS (
			SELECT ee.RowID, ee.wName, ee.wCurDateTime, ee.wDeptRid, ee.wStartDate, ee.wEndDate, ee.wGiftExpireDt, ee.wStatus, ee.wUpdBy, ee.wUpdDt , mu.wCName AS wUpdByCName
			FROM dbo.eEvent ee
			LEFT JOIN dbo.mUsr mu
			ON ee.wUpdBy = mu.RowID
			WHERE (ISNULL(@pName,'') = '' OR ee.wName LIKE '%'+@pName+'%') AND
				  (ISNULL(@pStatus,'') = '' OR ee.wStatus = @pStatus) AND
				  --(@pEventDate IS NULL OR (ee.wStartDate <= @pEventDate AND ee.wEndDate >= @pEventDate)) AND 
				  (ee.wGiftExpireDt <= @pCheckDate OR @pShowExpired = 'Y')

	),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wCurDateTime desc
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END