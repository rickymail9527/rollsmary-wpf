SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentAccountType_G]
(
	/*
		版面：R#63450,OP#31167,[新會籍] 尊悅客戶升級/降級時需發SMS

		用途：獲取SMS的內容

		exec [spq].[GetSMSAgentAccountType_G] 10000000015522
	*/
	@pAgentAccountTypeTranV2RowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sMDFollowStaffCName NVARCHAR(500),
			@sVIPFollowStaffCName NVARCHAR(500)

	DECLARE @sRtn TABLE(
		wAccountCard VARCHAR(1) NOT NULL, --G/A/S
		wUpDownType VARCHAR(5) NOT NULL, --升級：UP,降級：DOWN
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(50),
		wAgentNickName NVARCHAR(40),
		wAccountSubTypeFmName NVARCHAR(50),
		wAccountSubTypeToName NVARCHAR(50),
		wMDFollowStaffCName NVARCHAR(500),
		wVIPFollowStaffCName NVARCHAR(500),
		wUpdDt DATETIME2(7) NOT NULL
	)

	DECLARE @sFollowStaff TABLE(
		wRowNum BIGINT,
		wDept VARCHAR(15),
		wFollowStaffCName NVARCHAR(100)
	)

	INSERT INTO @sRtn
	(
		wAccountCard,
		wUpDownType,
	    wAgentCodeIn,
	    wAgentCode_Display,
	    wAgentCName,
	    wAgentNickName,
	    wAccountSubTypeFmName,
	    wAccountSubTypeToName,
	    wMDFollowStaffCName,
		wVIPFollowStaffCName,
	    wUpdDt
	)
	SELECT IIF(LEFT(aattv.wAccountTypeFm,1) IN ('G','A','S'),LEFT(aattv.wAccountTypeFm,1),LEFT(aattv.wAccountTypeTo,1)),
		   IIF(((LEFT(aattv.wAccountTypeFm,1) = LEFT(aattv.wAccountTypeTo,1) AND aattv.wAccountTypeFm < aattv.wAccountTypeTo)) OR aattv.wAccountTypeFm = 'N01','UP','DOWN'),
		   aattv.wAgentCodeIn, 
		   ma.wAgentCode_Display,
		   ma.wCName,
		   ma.wNickName,
		   CASE WHEN CHARINDEX('-',mlufm.wTitle) = 0 THEN '' ELSE RIGHT(mlufm.wTitle, LEN(mlufm.wTitle) - CHARINDEX('-',mlufm.wTitle)) END AS wAccountSubTypeFmName,
		   CASE WHEN CHARINDEX('-',mluto.wTitle) = 0 THEN '' ELSE RIGHT(mluto.wTitle, LEN(mluto.wTitle) - CHARINDEX('-',mluto.wTitle)) END AS wAccountSubTypeToName,
		   '',
		   '',
		   aattv.wUpdDt
	FROM dbo.eAgentAccountTypeTranV2 aattv
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = aattv.wAgentCodeIn
	LEFT JOIN dbo.mLookUp mlufm ON mlufm.wType = 'AGENT_ACCT_TYPE' AND mlufm.wCode = aattv.wAccountTypeFm
	LEFT JOIN dbo.mLookUp mluto ON mluto.wType = 'AGENT_ACCT_TYPE' AND mluto.wCode = aattv.wAccountTypeTo
	WHERE aattv.RowID = @pAgentAccountTypeTranV2RowID;

	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers etm WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers vtm WITH (NOLOCK)
	),cteAgentFollow AS(
		SELECT ROW_NUMBER() OVER(PARTITION BY mu.wDept ORDER BY mt.wName,mu.wCName) AS wRowNum,mu.wDept,CONCAT(mt.wName,'-',mu.wCName) AS wFollowStaffCName
		FROM @sRtn sr
		INNER JOIN RollsMary.dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wAgentCodeIn = sr.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN cteAllTeamMembers etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		WHERE maf.wStatus = 'A' AND
			  mafd.wStatus = 'A'  AND		
			  mu.wDept IN ('DEVELOP','HOUSEKEEPER') AND
			  mafd.wIsMainInCharge = 'Y' AND
			  maf.wYearMth = '' AND
			  mafd.wYearMth = ''
	)
	INSERT INTO @sFollowStaff
	(
	    wRowNum,
	    wDept,
	    wFollowStaffCName
	)
	SELECT caf.wRowNum, caf.wDept, caf.wFollowStaffCName
	FROM cteAgentFollow caf

	SET @sMDFollowStaffCName = STUFF((SELECT  '/' + ISNULL(cra.wFollowStaffCName, '')  
									  FROM @sFollowStaff cra
									  WHERE cra.wDept = 'DEVELOP'
									  ORDER BY cra.wRowNum
									  FOR XML PATH('')), 1, 1, '')

	SET @sVIPFollowStaffCName = STUFF((SELECT  '/' + ISNULL(cra.wFollowStaffCName, '')  
									   FROM @sFollowStaff cra
									   WHERE cra.wDept = 'HOUSEKEEPER'
									   ORDER BY cra.wRowNum
									   FOR XML PATH('')), 1, 1, '')

	UPDATE @sRtn
	SET wMDFollowStaffCName = ISNULL(@sMDFollowStaffCName,''), wVIPFollowStaffCName = ISNULL(@sVIPFollowStaffCName,'')

	SELECT *
	FROM @sRtn
END
GO
