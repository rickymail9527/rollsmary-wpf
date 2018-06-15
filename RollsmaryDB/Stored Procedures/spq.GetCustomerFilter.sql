SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- Stored Procedure
CREATE PROCEDURE [spq].[GetCustomerFilter] (
	@pAgentCodeIn AS VARCHAR(14),
	@pCustCName AS NVARCHAR(30),
	@pStatus AS VARCHAR(2),
	@pIDNo AS VARCHAR(30),
	@pGroup AS VARCHAR(10),
	@pUserLineGrp AS VARCHAR(15),
	--@pSort			AS varchar(20),
	@pPageNum AS INT,
	@pPageSize AS INT,
	@pMsg AS VARCHAR(100) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	----dbml
	--DECLARE @RtnResult TABLE (
	--	RowID BIGINT NOT NULL,
	--	wCompNo INT NOT NULL,
	--	wCageCodeIn VARCHAR(14) NOT NULL,
	--	wAgentCode NVARCHAR(20) NOT NULL,
	--	wAgentCodeIn VARCHAR(14) NOT NULL,
	--	wAgentCName NVARCHAR(30) NOT NULL,
	--	wAgentEName NVARCHAR(40) NOT NULL,
	--	wCustCName NVARCHAR(30) NOT NULL,
	--	wCustEName NVARCHAR(40) NOT NULL,
	--	wIDNo VARCHAR(30),
	--	wNickName NVARCHAR(40),
	--	wFeatureRemark NVARCHAR(200),
	--	wAddress NVARCHAR(200),
	--	wOccupation NVARCHAR(50),
	--	wPost NVARCHAR(50),
	--	wSex CHAR(1),
	--	wBirthDate DATE,
	--	wBirthNationality NVARCHAR(30),
	--	wIDType VARCHAR(10),
	--	wIDNationality NVARCHAR(30),
	--	wHavephoto CHAR(1),
	--	wCName NVARCHAR(30),
	--	wStatus CHAR(1),
	--	wLikeRemark NVARCHAR(200),
	--	wUpdBy BIGINT,
	--	wUpdDt DATETIME2(7),
	--	wLineGrp NVARCHAR(10),
	--	wViewGrp NVARCHAR(10),
	--	wAgentCode_Display NVARCHAR(30),
	--	wAgentCode_Old NVARCHAR(20),
	--	wAgentCode_Src NVARCHAR(20),
	--	wIDCopy VARBINARY(max),
	--	wGroup VARCHAR(10),
	--	wImportRid BIGINT,
	--	wTelbCurrCode VARCHAR(3),
	--	wTelbWrittenLang VARCHAR(10),
	--	wIsTelbet CHAR(1),
	--	wTelbCustomerID VARCHAR(30),
	--	wTelbPw VARCHAR(64),
	--	wTelbSMS VARCHAR(200),
	--	wTelbCreditType VARCHAR(10),
	--	wTelbCredit NUMERIC(18,4),
	--	wTelbExpireDate DATE,
	--	wIsSetCustomerID CHAR(1),
	--	wIsSetPassword CHAR(1),
	--	wIsSetShadowPw CHAR(1),
	--	wTelBChip NUMERIC(18,6),
	--	wTelbBPlayRatio NUMERIC(18,4),
	--	wTelbCustomerNumID VARCHAR(30),
	--	wTelbShadowLoginID VARCHAR(30),
	--	wTelbShadowLoginPw VARCHAR(30),
	--	wCnt INT,
	--	wRemark NVARCHAR(200)
	--	);

	--SELECT *
	--FROM @RtnResult;

	--RETURN;

	DECLARE @sDbName AS VARCHAR(100),
		@sSql AS NVARCHAR(MAX),
		@sSort AS NVARCHAR(200),
		@sJoin AS NVARCHAR(200),
		@sWhere AS NVARCHAR(max),
		@sCount AS INT,
		@sOffSetNum AS INT;

	--因為後面的語句需要，用#tblCustomer而不用@tblCustomer
	CREATE TABLE #tblCustomer (
		wRank INT IDENTITY(1, 1),
		RowID BIGINT,
		);

	DECLARE @tblType AS TABLE (
		wRank INT,
		RowID BIGINT,
		wTypeCnt INT
		);

	SET @pPageSize = ISNULL(@pPageSize, 1);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @sOffSetNum = (@pPageNum - 1) * @pPageSize;

	/* 用到sp_executesql，是因為要從跨數據庫查詢RollsMary_Doc */
	SELECT @sDbName = db_name();

	SET @sJoin = ' INNER JOIN [dbo].[mAgent] AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn'
	SET @sWhere = ' ISNULL(rt.wIsTelbet,''N'') <> ''Y''';

	IF ISNULL(@pAgentCodeIn, '') <> ''
		SET @sWhere += ' AND rt.wAgentCodeIn = ''' + REPLACE(@pAgentCodeIn, '''', '''''') + '''';

	IF ISNULL(@pStatus, '') <> ''
		SET @sWhere += ' AND rt.wStatus = ''' + REPLACE(@pStatus, '''', '''''') + '''';

	IF ISNULL(@pCustCName, '') <> ''
		SET @sWhere += ' AND rt.wCustCName LIKE N''%' + REPLACE(@pCustCName, '''', '''''') + '%' + '''';

	IF ISNULL(@pIDNo, '') <> ''
		SET @sWhere += ' AND rt.wIDNo LIKE N''%' + REPLACE(@pIDNo, '''', '''''') + '%' + '''';
	SET @sWhere += ' AND((''' + REPLACE(@pGroup, '''', '''''') + '''= ''NORMAL''' + ' AND ISNULL(rt.wGroup,'''') NOT IN (''OP'',''ST'',''Rove''))' + ' OR (''' + REPLACE(@pGroup, '''', '''''') + '''<>''NORMAL''' + ' AND ''' + REPLACE(ISNULL(@pGroup, ''), '''', '''''') + '''='''' ' + ' OR rt.wGroup =''' + REPLACE(@pGroup, '''', '''''') + '''))'

	IF ISNULL(@pUserLineGrp, '') <> ''
		SET @sWhere += ' AND (a.wLineGrp=''' + REPLACE(@pUserLineGrp, '''', '''''') + '''' + ' OR a.wViewGrp=''' + REPLACE(@pUserLineGrp, '''', '''''') + ''')';
	--Order
	SET @sSort = ' ORDER BY rt.wCustCName';
	--查找Record Count
	SET @sSql = 'SELECT @sCount = COUNT(rt.RowID) FROM [dbo].[mCustomer] AS rt ' + @sJoin + ' WHERE' + @sWhere;

	EXEC sp_executesql @sSql,
		N'@sCount AS INT OUTPUT',
		@sCount = @sCount OUTPUT;

	SELECT @sSql = 'SELECT rt.RowID FROM [dbo].[mCustomer] AS rt ' + @sJoin + ' WHERE' + @sWhere + @sSort + ' OFFSET @sOffSetNum ROWS' + ' FETCH NEXT @pPageSize ROWS ONLY';

	--PRINT(@sSql);
	INSERT INTO #tblCustomer (RowID)
	EXEC sp_executesql @sSql,
		N'@sOffSetNum  AS INT, @pPageSize as INT',
		@sOffSetNum = @sOffSetNum,
		@pPageSize = @pPageSize;

	SET @sSql = N'SELECT rt.wRank,rt.RowID,SUM(CASE WHEN doc.wType IN(''ID'',''PASSPORT'',''PHOTO'',''APPLICATION'')THEN 1 ELSE 0 END) AS wTypeCnt FROM #tblCustomer rt LEFT OUTER JOIN ' + @sDbName + '_Doc.dbo.eDocument doc ON doc.wRefRID = rt.RowID GROUP BY rt.wRank,rt.RowID'

	INSERT INTO @tblType (
		wRank,
		RowID,
		wTypeCnt
		)
	EXEC sp_executesql @sSql;

	WITH cteCustomerRID
	AS (
		SELECT mcb.wCustomerRID,
			SUM(mcb.wTelBChip) AS wTelBChip
		FROM dbo.mCustomerBal mcb
		WHERE mcb.wCurrCode = 'CNY'
		GROUP BY mcb.wCustomerRID
		),
	cteAgent
	AS (
		SELECT ma.wAgentCode,
			ma.wLineGrp,
			ma.wCName AS wAgentCName,
			ma.wEName AS wAgentEName,
			ma.wViewGrp,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			ma.wAgentCode_Src
		FROM mAgent ma
		WHERE (
				ISNULL(@pUserLineGrp, '') = ''
				OR ma.wLineGrp = @pUserLineGrp
				OR ma.wViewGrp = @pUserLineGrp
				)
		),
	cteCustomer
	AS (
		SELECT p.wRank,
			mc.RowID,
			mc.wCompNo,
			mc.wCageCodeIn,
			mc.wAgentCodeIn,
			mc.wCustCName,
			mc.wCustEName,
			mc.wIDNo,
			mc.wNickName,
			mc.wFeatureRemark,
			mc.wAddress,
			mc.wOccupation,
			mc.wPost,
			mc.wSex,
			mc.wBirthDate,
			mc.wBirthNationality,
			mc.wIDType,
			mc.wIDNationality,
			mc.wStatus,
			mc.wLikeRemark,
			mc.wUpdBy,
			mc.wUpdDt,
			mc.wGroup,
			mc.wImportRid,
			mc.wTelbCurrCode,
			mc.wTelbWrittenLang,
			mc.wIsTelbet,
			mc.wTelbCustomerID,
			mc.wTelbPw,
			mc.wTelbSMS,
			mc.wTelbCreditType,
			mc.wTelbCredit,
			mc.wTelbExpireDate,
			mc.wTelbBPlayRatio,
			mc.wTelbCustomerNumID,
			mc.wTelbShadowLoginID,
			mc.wTelbShadowLoginPw,
			(CASE WHEN p.wTypeCnt > 0 THEN 'Y' ELSE 'N' END) AS wHavephoto,
			mc.wRemark
		FROM mCustomer mc
		INNER JOIN @tblType AS p
			ON mc.RowID = p.RowID
		)
	SELECT mc.RowID,
		mc.wCompNo,
		mc.wCageCodeIn,
		ma.wAgentCode,
		mc.wAgentCodeIn,
		ma.wCName AS wAgentCName,
		ma.wEName AS wAgentEName,
		mc.wCustCName,
		mc.wCustEName,
		mc.wIDNo,
		mc.wNickName,
		mc.wFeatureRemark,
		mc.wAddress,
		mc.wOccupation,
		mc.wPost,
		mc.wSex,
		mc.wBirthDate,
		mc.wBirthNationality,
		mc.wIDType,
		mc.wIDNationality,
		mc.wHavephoto,
		mu.wCName,
		mc.wStatus,
		mc.wLikeRemark,
		mc.wUpdBy,
		mc.wUpdDt,
		ma.wLineGrp,
		ma.wViewGrp,
		ma.wAgentCode_Display,
		ma.wAgentCode_Old,
		ma.wAgentCode_Src,
		NULL AS wIDCopy,
		mc.wGroup,
		mc.wImportRid,
		mc.wTelbCurrCode,
		mc.wTelbWrittenLang,
		mc.wIsTelbet,
		mc.wTelbCustomerID,
		mc.wTelbPw,
		mc.wTelbSMS,
		mc.wTelbCreditType,
		mc.wTelbCredit,
		mc.wTelbExpireDate,
		'N' AS wIsSetCustomerID,
		'N' AS wIsSetPassword,
		'N' AS wIsSetShadowPw,
		a.wTelBChip,
		mc.wTelbBPlayRatio,
		mc.wTelbCustomerNumID,
		mc.wTelbShadowLoginID,
		mc.wTelbShadowLoginPw,
		@sCount AS wCnt,
		mc.wRemark
	FROM cteCustomer AS mc
	LEFT JOIN cteCustomerRID AS a
		ON mc.RowID = a.wCustomerRID
	INNER JOIN dbo.mAgent AS ma
		ON mc.wAgentCodeIn = ma.wAgentCodeIn
	LEFT OUTER JOIN dbo.mUsr AS mu
		ON mc.wUpdBy = mu.RowID
	ORDER BY mc.wRank

	IF OBJECT_ID('tempdb..#tblCustomer') IS NOT NULL
		DROP TABLE #tblCustomer
END

GO
