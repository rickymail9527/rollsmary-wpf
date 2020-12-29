SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustBlackList]
	/*
		版面:	#39821 營運客人Api
		Remark: 
		exec [spq].[GetCustBlackList] '',''

	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pCust AS NVARCHAR(30)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn	VARCHAR(14),	
			@sDbName		VARCHAR(100),
			@sSql			NVARCHAR(MAX)

	CREATE TABLE #tblCustomer (
		wRank INT IDENTITY(1, 1),
		RowID BIGINT,
	);

	DECLARE @tblType AS TABLE (
		wRank INT,
		RowID BIGINT,
		wTypeCnt INT
	);


	/*FOR DEMO	
	DECLARE @sRtn AS TABLE
	(		
		RowID bigint,		
		wAgentCodeIn varchar(15),
		wCustCName nvarchar(60),
		wCustName_Display	nvarchar(30),	
		wNickName nvarchar(80),		
		wAgentCName NVARCHAR(30) NOT NULL,
		wAgentCode_Display NVARCHAR(30),
		wIsBlackList	CHAR(1),
		wHavephoto	CHAR(1),
		wCnt INT
	)

	SELECT* FROM @sRtn RETURN;	
	*/	

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'')
	SET @pCust = ISNULL(@pCust,'');
	

	INSERT INTO #tblCustomer
	        ( RowID )
	SELECT RowID  FROM dbo.mCustomer
	GROUP BY RowID

	SELECT @sDbName = db_name();
	SET @sSql = N'SELECT rt.wRank,rt.RowID,SUM(CASE WHEN doc.wType IN(''PHOTO'')THEN 1 ELSE 0 END) AS wTypeCnt FROM #tblCustomer rt LEFT OUTER JOIN ' + @sDbName + '_Doc.dbo.eDocument doc ON doc.wRefRID = rt.RowID GROUP BY rt.wRank,rt.RowID'
	
	INSERT INTO @tblType (
		wRank,
		RowID,
		wTypeCnt
	)
	EXEC sp_executesql @sSql;



	;WITH cteCust AS (
		SELECT mc.RowID,
			mc.wCustCName,
			mc.wAgentCodeIn,
			mc.wNickName,
			ISNULL(mc.wIsBlackList,'N') AS wIsBlackList,
			CAST(NULL AS NVARCHAR(30)) AS wAgentCName,
			CAST(NULL AS NVARCHAR(30)) AS  wAgentCode_Display,
			(CASE WHEN p.wTypeCnt > 0 THEN 'Y' ELSE 'N' END) AS wHavephoto --'N'  wHavephoto
		FROM dbo.mCustomer AS mc WITH(NOLOCK)
			 LEFT JOIN  @tblType AS p ON mc.RowID = p.RowID
		WHERE   
			(@pAgentCodeIn = '' OR mc.wAgentCodeIn = @pAgentCodeIn )
			AND (@pCust = '' OR (mc.wCustCName LIKE N'%'+ @pCust +'%' OR mc.wNickName LIKE N'%'+ @pCust +'%' ))
			--AND mc.wIsBlackList = 'Y'
			AND mc.wCustCName IS NOT NULL

	),
	cteCount AS (
		SELECT COUNT(0) AS wCnt FROM cteCust 
	)
	SELECT cteCust.* ,cteCount.wCnt FROM cteCust , cteCount

	
	IF OBJECT_ID('tempdb..#tblCustomer') IS NOT NULL
		DROP TABLE #tblCustomer


END















GO
