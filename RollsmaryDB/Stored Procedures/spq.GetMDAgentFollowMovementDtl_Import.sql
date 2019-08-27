SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetMDAgentFollowMovementDtl_Import] (
/*
	版面:新代理跟進管理Dtl
	EXEC [spq].[GetMDAgentFollowMovementDtl_Import] @pXML, 0, ''
*/
	@pImportXML	XML,	-- Import From Excel
    @pUsrRid	BIGINT,	 --預留, 用於Check是否有權限
    @pLineGrp	NVARCHAR(10),  --預留, 用於Check是否有權限Get
	@pErrCode	INT = 0 OUTPUT,
	@pErrMsg	NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle INT

	/* for dbml
	--戶口編號,  戶口名稱,  跟進組別(現), 跟進員工(現),  主/副跟進(現)  改/新/刪,  跟進組別(新), 跟進員工(新),  主/副跟進(新) 
	DECLARE @sRtnFollowMovementDtl AS TABLE(
		wIndex  INT IDENTITY( 1,1 ),--自增,不會保存到Db,因為RowID不一定有值,所以加了 wIndex 用於方便處理.
		wFromTable  VARCHAR(30),--eAgentFollowMovementDtl/mAgentFollowDtl/mAgent
		RowID  BIGINT,--eAgentFollowMovementDtl.RowID,默認為0
		wAgentCode_Display  NVARCHAR(30), --戶口編號 *Join Later*
		wAgentCName  NVARCHAR(50),--戶口名稱   *Join Later*
		wTeamName_org NVARCHAR(40),-- 跟進組別(現) *Join Later*
		wUsrCName_org NVARCHAR(30),--跟進員工(現), *Join Later*
		wIsMainInCharge_org CHAR(1),-- 主/副跟進(現)  
		wAction CHAR(1),-- U/I/D =改/新/刪,
		wTeamName NVARCHAR(40),-- 跟進組別(新)  *Join Later*
		wUsrCName NVARCHAR(30),--跟進員工(新), *Join Later*
		wIsMainInCharge CHAR(1),-- 主/副跟進(新),
		wAgentFollowMovementRid BIGINT,--eAgentFollowMovement.RowID
		wAgentFollowDtlRid BIGINT NULL,
		wAgentCodeIn VARCHAR(14),
		wTeamRid_org  BIGINT NULL,
		wUsrRid_org BIGINT NULL,
		wTeamRid  BIGINT NULL,
		wUsrRid BIGINT NULL,
		wCheckingStatus VARCHAR(1), -- Y/N
		wCheckingRemark NVARCHAR(50), -- 找不到AGENT
		wUpdDt  DATETIME2(7),
		wUpdBy  BIGINT,
		wIsCommOrg CHAR(1),
		wIsCommNew CHAR(1)
	);
	SELECT * FROM @sRtnFollowMovementDtl
	--*/

	--戶口編號,  戶口名稱,  跟進組別(現), 跟進員工(現),  主/副跟進(現)  改/新/刪,  跟進組別(新), 跟進員工(新),  主/副跟進(新) 
	CREATE TABLE #TmpMDAgentFollowMovementDtl (
		wIndex  INT IDENTITY( 1,1 ),--自增,不會保存到Db,因為RowID不一定有值,所以加了 wIndex 用於方便處理.
		wFromTable  VARCHAR(30),--eAgentFollowMovementDtl/mAgentFollowDtl/mAgent
		RowID  BIGINT,--eAgentFollowMovementDtl.RowID,默認為0
		wAgentCode_Display  NVARCHAR(30), --戶口編號 *Join Later*
		wAgentCName  NVARCHAR(50),--戶口名稱   *Join Later*
		wTeamName_org NVARCHAR(40),-- 跟進組別(現) *Join Later*
		wUsrCName_org NVARCHAR(30),--跟進員工(現), *Join Later*
		wIsMainInCharge_org CHAR(1),-- 主/副跟進(現)  
		wAction CHAR(1),-- U/I/D =改/新/刪,
		wTeamName NVARCHAR(40),-- 跟進組別(新)  *Join Later*
		wUsrCName NVARCHAR(30),--跟進員工(新), *Join Later*
		wIsMainInCharge CHAR(1),-- 主/副跟進(新),
		wAgentFollowMovementRid BIGINT,--eAgentFollowMovement.RowID
		wAgentFollowDtlRid BIGINT NULL,
		wAgentCodeIn VARCHAR(14),
		wTeamRid_org  BIGINT NULL,
		wUsrRid_org BIGINT NULL,
		wTeamRid  BIGINT NULL,
		wUsrRid BIGINT NULL,
		wCheckingStatus VARCHAR(1), -- Y/N
		wCheckingRemark NVARCHAR(200), -- 找不到AGENT
		wUpdDt  DATETIME2(7),
		wUpdBy  BIGINT,
		wIsCommOrg CHAR(1),
		wIsCommNew CHAR(1)
	);
			
	SELECT @pErrCode = 0, @pErrMsg = '';

	--  Import XML to Temp Table    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pImportXML	    
	
	SELECT
	    *
	INTO
	    #sTmpImportMDAGentMovement
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn NVARCHAR(20), wAgentCode NVARCHAR(20), wAgentName NVARCHAR(30), wTeamName_Org NVARCHAR(40), wUsrId_Org VARCHAR(15), wUsrCName_Org NVARCHAR(30), wTeamName_New NVARCHAR(40), wUsrId_New VARCHAR(15), wUsrCName_New NVARCHAR(30), wIsMainInCharge_New CHAR(1),
		wIsCommOrg CHAR(1), wIsCommNew CHAR(1)
	)

	/* for testing
	INSERT INTO #sTmpImportMDAGentMovement 
			(wAgentCode, wAgentName, wTeamName_Org, wUsrId_Org, wUsrCName_Org, wTeamName_New, wUsrId_New, wUsrCName_New, wIsMainInCharge_New)
		SELECT N'AA9999', N'戶口姓名AA9999', N'T44', N'mark.yau', N'mark.yau', 'test1', 'lego', '', 'Y'
		UNION all
		SELECT N'AA0109', N'戶口姓名AA0109', N'CageIII', N'lego', N'lego', '', '', '', ''
	*/
-- SELECT * FROM #sTmpImportMDAGentMovement

	---------------------------------------------
	/*************************************
	主要Logic:
	Relate: mAgentFollow, mAgentFollowDtl, mAgent, mUsr, mTeam
	Step 1: Find Relate AgentCodeIn, TeamRId, UserID And update Checking Status
	Step 2: Find Relate magentFollowDtl Record
	Step 3: Insert record to #TmpMDAgentFollowMovementDtl
	**********************************************/
	
	-- Step 1: Find Relate AgentCodeIn, TeamRId, UserID And update Checking Status
	SELECT 
		--a.wAgentCodeIn AS wAgentCodeIn, 
		am.wAgentCodeIn, 
		Case When a.wAgentCode != am.wAgentCode THEN a.wAgentCode ELSE NULL END AS wAgentCode, 
		a.wAgentCode_Display AS wAgentCode_Display, a.wCName AS wAgentCName
		,CAST(NULL AS BIGINT) AS wAgentFollowRid_Org
		,CAST(NULL AS BIGINT) AS wAgentFollowDtlRid_Org			
		,t1.RowID AS wTeamRid_Org, am.wTeamName_Org, u1.RowID AS wUsrRid_Org, u1.wCName AS wUsrCName_Org, am.wUsrId_Org, CAST(' ' AS CHAR(1)) AS wIsMainInCharge_Org
		,t2.RowID AS wTeamRid_New, am.wTeamName_New, u2.RowID AS wUsrRid_New, u2.wCName AS wUsrCName_New, am.wUsrId_New, ISNULL(am.wIsMainInCharge_New, 'Y') AS wIsMainInCharge_New
		,CAST('Y' AS VARCHAR(1)) AS wCheckingStatus, CAST('' AS NVARCHAR(200)) AS wCheckingRemark, ISNULL(am.wIsCommOrg, 'Y') AS wIsCommOrg, ISNULL(am.wIsCommNew, 'N') AS wIsCommNew
	INTO 
		#sTmpImportMDAGentMovement_CHECK
	FROM #sTmpImportMDAGentMovement am
		LEFT JOIN dbo.mAgent a ON a.wType = 'AGENT' AND am.wAgentCodeIn = a.wAgentCodeIn --AND am.wAgentCode = a.wAgentCode_Old
		LEFT JOIN dbo.mTeam t1 ON t1.wStatus='A' AND t1.wYearMth='' AND am.wTeamName_Org = t1.wName 
		LEFT JOIN dbo.mTeam t2 ON t2.wStatus='A' AND t2.wYearMth='' AND am.wTeamName_New = t2.wName
		LEFT JOIN dbo.mUsr u1 ON u1.wStatus='ACTIVE' AND u1.wUsrId != '' AND am.wUsrId_Org = u1.wUsrId
		LEFT JOIN dbo.mUsr u2 ON u2.wStatus='ACTIVE' AND u2.wUsrId != '' AND am.wUsrId_New = u2.wUsrId		
		
--SELECT * FROM #sTmpImportMDAGentMovement_CHECK
	-- 
	UPDATE mac SET 
			wCheckingStatus = (CASE WHEN 
									--(wAgentCode !='' AND wAgentCodeIn IS NULL) 
									(wAgentCodeIn !='' AND wAgentCode IS NULL) 
									OR (wTeamName_Org != '' AND wTeamRid_Org IS NULL)
									OR (wUsrId_Org !='' AND wUsrRid_Org IS NULL)
									OR (wTeamName_New != '' AND wTeamRid_New IS NULL)
									OR (wusrId_New !='' AND wUsrRid_New IS NULL)
									OR (wTeamName_Org != '' AND wUsrId_Org = '')
									OR (wTeamName_Org = '' AND wUsrId_Org != '')
									OR (wTeamName_New != '' AND wUsrId_New = '')
									OR (wTeamName_New = '' AND wUsrId_New != '')
								THEN 'N' ELSE 'Y' END)
			, mac.wCheckingRemark = (CASE WHEN wAgentCode IS NULL THEN N'戶口不存在, ' ELSE N'' END) 
										+ (CASE WHEN wTeamRid_Org IS NULL AND ISNULL(wTeamName_Org,'') != ''  THEN N'跟進組(原)不存在, ' ELSE N'' END) 
										+ (CASE WHEN wUsrRid_Org IS NULL AND ISNULL(wUsrId_Org,'') != '' THEN N'跟進員工(原)不存在, ' ELSE N'' END) 
										+ (CASE WHEN wTeamRid_New IS NULL AND ISNULL(wTeamName_New,'') != '' THEN N'跟進組(新)不存在, ' ELSE N'' END) 
										+ (CASE WHEN wUsrRid_New IS NULL AND ISNULL(wusrId_New,'') != '' THEN N'跟進員工(新)不存在, ' ELSE N'' END) 
										+ (CASE WHEN (wTeamName_Org != '' AND wUsrId_Org = '') OR (wTeamName_Org = '' AND wUsrId_Org != '') THEN N'更改(原)不完整, ' ELSE N'' END)
										+ (CASE WHEN (wTeamName_New != '' AND wUsrId_New = '') OR (wTeamName_New = '' AND wUsrId_New != '') THEN N'更改(新)不完整, ' ELSE N'' END) 
		FROM #sTmpImportMDAGentMovement_CHECK mac

	-- Step 2: Find Relate magentFollowDtl Record
	;WITH cteAgentFollowDtl AS (
		SELECT maf.RowID as wAgentFollowRid, mafd.RowID AS wAgentFollowDtlRid, maf.wAgentCodeIn, maf.wTeamRid, mafd.wUsrRid,
			mafd.wIsMainInCharge AS wIsMainInCharge
		FROM dbo.mAgentFollowDtl mafd
			INNER JOIN dbo.mAgentFollow maf ON mafd.wAgentFollowRid = maf.RowID AND ISNULL(maf.wYearMth, '') = '' AND ISNULL(mafd.wYearMth, '') = ''
		WHERE mafd.wStatus = 'A'
			AND maf.wStatus = 'A'
	)
	UPDATE mac SET
			wAgentFollowRid_Org = af.wAgentFollowRid
			, wAgentFollowDtlRid_Org = af.wAgentFollowDtlRid
			, wIsMainInCharge_Org = af.wIsMainInCharge
			, wCheckingStatus = (CASE 
									WHEN ISNULL(mac.wTeamRid_New,'') = '' AND af.wAgentFollowDtlRid IS NULL THEN 'N' 
								ELSE wCheckingStatus END)	-- Delete record but can't find mAgentFollowDtl record
			, wCheckingRemark = wCheckingRemark + 
								(CASE 
									WHEN ISNULL(mac.wTeamRid_New,'') = '' AND af.wAgentFollowDtlRid IS NULL THEN N'跟進記錄不存在, '  -- Delete record but can't find mAgentFollowDtl record
								ELSE '' END)
		FROM #sTmpImportMDAGentMovement_CHECK mac
		LEFT JOIN cteAgentFollowDtl af ON mac.wAgentCodeIn = af.wAgentCodeIn AND mac.wTeamRid_Org = af.wTeamRid AND mac.wUsrRid_Org = af.wUsrRid

	-- when Insert new record, need to check the agent exit or not at mAgentFollow
	;WITH cteAgentFollowDtl AS (
		SELECT maf.RowID as wAgentFollowRid, mafd.RowID AS wAgentFollowDtlRid, maf.wAgentCodeIn, maf.wTeamRid, mafd.wUsrRid,
			mafd.wIsMainInCharge AS wIsMainInCharge, mu.wUsrId
		FROM dbo.mAgentFollowDtl mafd
			INNER JOIN dbo.mAgentFollow maf ON mafd.wAgentFollowRid = maf.RowID AND ISNULL(maf.wYearMth, '') = '' AND ISNULL(mafd.wYearMth, '') = ''
			INNER JOIN dbo.mUsr mu ON mafd.wUsrRid = mu.RowID
		WHERE mafd.wStatus = 'A'
			AND maf.wStatus = 'A'
	)
	UPDATE mac SET
			wCheckingStatus = 'N'
			, wCheckingRemark = wCheckingRemark + N'跟進員工(新)已存在'
		FROM #sTmpImportMDAGentMovement_CHECK mac
		INNER JOIN cteAgentFollowDtl af ON mac.wAgentCodeIn = af.wAgentCodeIn AND af.wUsrId = mac.wUsrId_New
		WHERE mac.wTeamName_Org ='' AND mac.wUsrId_Org = '' AND mac.wTeamName_New !='' AND mac.wUsrId_New != ''	

	--;WITH cteAgentFollow AS (
	--	SELECT DISTINCT maf.wAgentCodeIn
	--	FROM dbo.mAgentFollow maf
	--	WHERE maf.wStatus = 'A' AND ISNULL(maf.wYearMth, '') = '' 
	--)
	--UPDATE mac SET
	--		wCheckingStatus = 'N'
	--		, wCheckingRemark = wCheckingRemark + N'戶口已有跟進組別'
	--	FROM #sTmpImportMDAGentMovement_CHECK mac
	--	INNER JOIN cteAgentFollow af ON mac.wAgentCodeIn = af.wAgentCodeIn
	--	WHERE mac.wTeamName_Org ='' AND mac.wUsrId_Org = '' AND mac.wTeamName_New !='' AND mac.wUsrId_New != ''	

	-- Step 3: Insert record to #TmpMDAgentFollowMovementDtl
	DECLARE @sNow DATETIME2 = GETDATE();
	INSERT INTO #TmpMDAgentFollowMovementDtl
			(wFromTable, RowID, wAgentCode_Display, wAgentCName, wTeamName_org, wUsrCName_org, wIsMainInCharge_org, wAction, wTeamName, wUsrCName, wIsMainInCharge,
			 wAgentFollowMovementRid, wAgentFollowDtlRid, wAgentCodeIn, wTeamRid_org, wUsrRid_org, wTeamRid, wUsrRid, wCheckingStatus, wCheckingRemark, wUpdDt, wUpdBy, wIsCommOrg, wIsCommNew)
		SELECT
			'eAgentFollowMovementDtl' AS wFromTable, 0 AS RowID, mac.wAgentCode_Display, mac.wAgentCName, mac.wTeamName_Org, mac.wUsrCName_Org, mac.wIsMainInCharge_Org
			,(CASE WHEN ISNULL(mac.wTeamName_New,'') ='' THEN 'D'
					WHEN mac.wAgentFollowDtlRid_Org IS NOT NULL THEN 'U'					
					ELSE 'I' END) AS wAction
			,mac.wTeamName_New, mac.wUsrCName_New, (CASE WHEN ISNULL(mac.wIsMainInCharge_New,'')='' THEN 'Y' ELSE mac.wIsMainInCharge_New END) AS wIsMainInCharge
			,0 AS wAgentFollowMovementRid, mac.wAgentFollowDtlRid_Org, mac.wAgentCodeIn
			,mac.wTeamRid_Org, mac.wUsrRid_Org, mac.wTeamRid_New, mac.wUsrRid_New, mac.wCheckingStatus, mac.wCheckingRemark, @sNow AS wUpdDt, @pUsrRid AS wUpdBy,
			wIsCommOrg, wIsCommNew					
		FROM #sTmpImportMDAGentMovement_CHECK mac

	---------------------------------------------
	EXEC sp_xml_removedocument @sDocHandle

	SELECT *  
	FROM #TmpMDAgentFollowMovementDtl 
	ORDER BY wAgentCode_Display, wTeamName_org, wUsrCName_org,wTeamName,wUsrCName  ;

	IF OBJECT_ID('tempdb..#TmpMDAgentFollowMovementDtl') IS NOT NULL 
		DROP TABLE #TmpMDAgentFollowMovementDtl

	IF OBJECT_ID('tempdb..#sTmpImportMDAGentMovement') IS NOT NULL 
		DROP TABLE #sTmpImportMDAGentMovement

	IF OBJECT_ID('tempdb..#sTmpImportMDAGentMovement_CHECK') IS NOT NULL 
		DROP TABLE #sTmpImportMDAGentMovement_CHECK

END

	


GO
