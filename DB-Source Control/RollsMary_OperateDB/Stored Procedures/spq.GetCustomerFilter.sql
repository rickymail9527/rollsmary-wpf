SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerFilter]
	/*
		版面:	運營客人管理

		EXEC  [spq].[GetCustomerFilter] '10000000010363','','', '','','','',1,20
	*/

	@pCustRowID AS BIGINT,
	@pAgentCodeIn AS VARCHAR(14),
	@pCustCName AS NVARCHAR(30),
	@pNickName AS NVARCHAR(30)=N'',
	@pStatus AS VARCHAR(2),
	@pIDNo AS VARCHAR(30),
	@pGroup AS VARCHAR(10),
	@pPageNum AS INT=1,
	@pPageSize AS INT=20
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

	SET @pPageSize	= ISNULL(@pPageSize, 0);
	SET @pPageNum	= ISNULL(@pPageNum, 1);

	/*FOR DEMO		
	DECLARE @sRtn AS TABLE
	(		
		RowID bigint,
		wCompNo int,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(15),
		wCustCName nvarchar(60),
		wCustName_Display	nvarchar(30),
		wHasPhoto	char(1),
		wCustEName nvarchar(80),
		wNickName nvarchar(80),
		wFeatureRemark nvarchar(400),
		wLikeRemark nvarchar(400),
		wAddress nvarchar(400),
		wOccupation nvarchar(100),
		wPost nvarchar(100),
		wSex char(1),
		wBirthDate date,
		wBirthNationality nvarchar(60),
		wIDType varchar(10),
		wIDNationality nvarchar(60),
		wStatus char(1),
		wType varchar(10),
		wUpdBy bigint,
		wUpdDt datetime2,
		wIDNo varchar(30),
		wEliteCodeIn varchar(14),
		wGroup varchar(10),
		wImportRid bigint,
		wGameOpUserId varchar(30),
		wCreateDateTime datetime2,
		wToUpdateRID bigint,
		wRemark nvarchar(400),
		wUpLvlCustomerRid BIGINT,
		wIsSetCustomerID CHAR(1),
		wIsSetPassword CHAR(1),
		wIsSetShadowPw CHAR(1),
		wAgentCode NVARCHAR(20) NOT NULL,
		wAgentCName NVARCHAR(30) NOT NULL,
		wAgentEName NVARCHAR(40) NOT NULL,
		wHavephoto CHAR(1),
		wCName NVARCHAR(30),
		wLineGrp NVARCHAR(10),
		wViewGrp NVARCHAR(10),
		wAgentCode_Display NVARCHAR(30),
		wAgentCode_Old NVARCHAR(20),
		wAgentCode_Src NVARCHAR(20),
		wIDCopy VARBINARY(max),
		wIsBlackList	CHAR(1),
		wBlackListRemark	 NVARCHAR(400),
		wCnt INT
	)

	SELECT* FROM @sRtn RETURN;
	*/

	SET @pCustRowID = ISNULL( @pCustRowID,0)
	SET @sAgentCodeIn = ISNULL(@pAgentCodeIn,'')
	SET @pGroup = ISNULL(@pGroup, '');
	SET @pCustCName = ISNULL(@pCustCName,'')
	SET @pNickName = ISNULL(@pNickName,'')	
	SET @pStatus = ISNULL(@pStatus ,'')
	SET @pIDNo = ISNULL(@pIDNo, '');

	INSERT INTO #tblCustomer
	        ( RowID )
	SELECT RowID  FROM dbo.mCustomer
	GROUP BY RowID

	SELECT @sDbName = db_name();
	SET @sSql = N'SELECT rt.wRank,rt.RowID,SUM(CASE WHEN doc.wType IN(''ID'',''PASSPORT'',''PHOTO'',''APPLICATION'')THEN 1 ELSE 0 END) AS wTypeCnt FROM #tblCustomer rt LEFT OUTER JOIN ' + @sDbName + '_Doc.dbo.eDocument doc ON doc.wRefRID = rt.RowID GROUP BY rt.wRank,rt.RowID'
	
	INSERT INTO @tblType (
		wRank,
		RowID,
		wTypeCnt
	)
	EXEC sp_executesql @sSql;

	--IF @pAgentCodeIn = ''
	--BEGIN
	--	SELECT @sAgentCodeIn = wAgentCodeIn
	--	FROM dbo.eRollTran ert
	--	WHERE @pRollTranNo = ert.wTranNo;
	--END
	;WITH cteCust AS (
		SELECT mc.RowID,
			mc.wCustCName,
			mc.wCustCName  AS wCustName_Display, --CASE WHEN (ISNULL(mc.wIsTelbet, 'N') = 'Y') THEN mc.wCustCName + '(' + ISNULL(mc.wTelbCustomerID, '') + ')' ELSE mc.wCustCName END AS wCustName_Display,
			mc.wIDNo,
			mc.wCustEName,
			--isnull(mc.wIsTelbet, 'N') AS wIsTelbet,
			CAST(NULL AS CHAR(1)) AS  wHasPhoto ,--CASE WHEN ISNULL(Doc.wStatus, 'N') = 'N' THEN 'N' ELSE 'Y' END AS wHasPhoto,
			mc.wRemark,
			mc.wCompNo,
			mc.wCageCodeIn,
			mc.wAgentCodeIn,
			mc.wNickName,
			mc.wFeatureRemark,
			mc.wLikeRemark,
			mc.wAddress,
			mc.wOccupation,
			mc.wPost,
			mc.wSex,
			mc.wBirthDate,
			mc.wBirthNationality,
			mc.wIDType,
			mc.wIDNationality,
			mc.wStatus,
			mc.wType,
			mc.wUpdBy,
			mc.wUpdDt,
			mc.wEliteCodeIn,
			mc.wGroup,
			mc.wImportRid,
			mc.wGameOpUserId,
			mc.wCreateDateTime,
			mc.wToUpdateRID,
			mc.wUpLvlCustomerRid,
			ISNULL(mc.wIsBlackList,'N') AS wIsBlackList,
			mc.wBlackListRemark,
			mcp.wIDCopy,
			'N' AS wIsSetCustomerID,
			'N' AS wIsSetPassword,
			'N' AS wIsSetShadowPw,
			--@sCount AS wCnt,
			CAST(NULL AS NVARCHAR(20)) AS wAgentCode,
			CAST(NULL AS NVARCHAR(30)) AS wAgentCName,
			CAST(NULL AS NVARCHAR(40))  AS wAgentEName,
			CAST(NULL AS NVARCHAR(10)) AS wLineGrp,
			CAST(NULL AS NVARCHAR(10)) AS wViewGrp,
			CAST(NULL AS NVARCHAR(30)) AS  wAgentCode_Display,
			CAST(NULL AS NVARCHAR(20)) AS  wAgentCode_Old,
			CAST(NULL AS NVARCHAR(20)) AS  wAgentCode_Src,
			CAST(NULL AS NVARCHAR(30)) AS wCName,
			(CASE WHEN p.wTypeCnt > 0 THEN 'Y' ELSE 'N' END) AS wHavephoto --'N'  wHavephoto
		FROM dbo.mCustomer AS mc WITH(NOLOCK)
			 LEFT JOIN  @tblType AS p ON mc.RowID = p.RowID
			 LEFT OUTER JOIN dbo.mCustomerPhoto AS mcp ON mc.RowID = mcp.wRefRid			
		WHERE   
			(@pCustRowID = 0 OR mc.RowID = @pCustRowID)
			AND  (@sAgentCodeIn = '' OR  mc.wAgentCodeIn = @sAgentCodeIn)
			AND (
				@pGroup = ''
				OR @pGroup = mc.wGroup
				)
			AND (@pCustCName = '' OR mc.wCustCName = @pCustCName)
			AND (@pNickName = '' OR mc.wNickName LIKE '%' + @pNickName + '%')
			AND (@pStatus = '' OR  mc.wStatus = @pStatus)
			AND (@pIDNo ='' OR mc.wIDNo = @pIDNo)
			AND mc.wCustCName IS NOT NULL

	),
	cteCount AS (
		SELECT COUNT(0) AS wCnt FROM cteCust 
	)
	SELECT cteCust.* ,cteCount.wCnt FROM cteCust , cteCount
	ORDER BY wUpdDt DESC
	OFFSET (@pPageNum-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

	
	IF OBJECT_ID('tempdb..#tblCustomer') IS NOT NULL
		DROP TABLE #tblCustomer


END












GO
