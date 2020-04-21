SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNVIP_GetVIPLiveCompStageList] (
	@pUsrRowID BIGINT

	/*
		EXEC [apiGet].[SUNVIP_GetVIPLiveCompStageList] 1000000251

		select * from dbo.eVIPInTouchAgentIdentity
		select * from musr

	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	DECLARE @sReturn TABLE(
		[wCompNo] int, 
		[wCompCName] nvarchar(30), 
		[wLocation] varchar(30), 
		[wLocationCName] nvarchar(30), 
		[wRegion] varchar(30), 
		[wRegionCName] nvarchar(30), 
		[wCountByPerson] int,
		[wCountByTeam] int
	);
	--SELECT * FROM @sReturn; RETURN

	CREATE TABLE #NotContactCompAgent_tmp (
		[wCompNo] INT,
		[wAgentCodeIn] varchar(14),
	);

	CREATE TABLE #NotContactCompAgent (
		[wCompNo] INT,
		[wAgentCodeIn] varchar(14),
	);

	CREATE TABLE #UsrAgentCodeIn (
		[wAgentCodeIn] varchar(14)
	);

	CREATE TABLE #TeamAgentCodeIn (
		[wAgentCodeIn] varchar(14)
	);

	CREATE TABLE #TeamUsrLst (
		[wUsrRID] bigint
	);

	CREATE TABLE #UsrResult (
		[wCompNo] INT,
		[wUsrCount] int,
	);

	CREATE TABLE #TeamResult (
		[wCompNo] INT,
		[wTeamCount] int,
	);

	CREATE TABLE #CompLocation (
		[wCompNo] int, 
		[wLocation] varchar(50), 
		[wLocationGrp] varchar(15), 
		[wCode] nvarchar(50), 
		[wTitle] nvarchar(50)
	);
	INSERT INTO #CompLocation
	SELECT
		mc.wCompNo,
		mc.wLocation,
		mc.wLocationGrp,
		clu.wCode,
		clu.wTitle
	FROM dbo.mCompany AS mc
	LEFT JOIN dbo.mLookUp AS mlu ON mlu.wTitle = mc.wLocationGrp
							  AND mlu.wType = 'CRM_REGION_MAP'
	LEFT JOIN CRM.dbo.mLookUp AS clu ON clu.wCode = mlu.wCode
								 AND clu.wType = 'REGION'
								 AND clu.wLangCd = 'zh-tw'
	LEFT JOIN CRM.dbo.mLookUp AS eclu ON eclu.wCode = mlu.wCode
								  AND eclu.wType = 'REGION'
								  AND eclu.wLangCd = 'en-GB'
								  AND mc.wLocationGrp = 'aust01'
								  AND eclu.wTitle = mc.wCity
	WHERE mc.wStatus = 'A'
		 AND (eclu.wCode IS NOT NULL OR mc.wLocationGrp <> 'aust01')
	ORDER BY mc.wLocationGrp;


	--not contact agent list
	WITH cteIntouchAgentNotContact AS(
		SELECT  rt.wAgentCodeIn,touch.rowid,touch.wCompNo,touch.wRecordDatetime
		FROM 
			dbo.eVIPRollTranInTouch touch INNER JOIN dbo.eRollTran rt ON touch.wRollTranNo = rt.wTranNo
		WHERE 
			touch.wStatus = 'N' --N 未接觸 
	),
	cteIntouchAgentNotContactLatestAgent AS (
		SELECT wAgentCodeIn,wCompNo,wRecordDatetime, ROW_NUMBER() over (partition by wAgentCodeIn order by wRecordDatetime desc) AS RecordDTSeq FROM cteIntouchAgentNotContact
	),
	cteIntouchAgentNotContactLatestAgentFilter AS (
		SELECT wAgentCodeIn,wCompNo,wRecordDatetime,RecordDTSeq FROM cteIntouchAgentNotContactLatestAgent WHERE RecordDTSeq = 1
	)
	INSERT INTO #NotContactCompAgent_tmp SELECT wCompNo,wAgentCodeIn FROM cteIntouchAgentNotContactLatestAgentFilter;

	--roll tran active agent record
	INSERT INTO #NotContactCompAgent_tmp([wAgentCodeIn],[wCompNo]) SELECT DISTINCT wAgentCodeIn, wCompNo FROM dbo.eRollTran where wStatus = 'O';

	INSERT INTO #NotContactCompAgent SELECT [wCompNo],[wAgentCodeIn] FROM #NotContactCompAgent_tmp GROUP BY [wCompNo],[wAgentCodeIn]

	--SELECT * FROM #NotContactCompAgent
	
	--usr
	INSERT INTO #UsrAgentCodeIn
	SELECT DISTINCT af.wAgentCodeIn 
	FROM 
		dbo.mAgentFollow af INNER JOIN mAgentFollowDtl afDtl ON 
			af.wStatus = 'A'  AND af.wYearMth = '' AND 
			af.RowID = afDtl.wAgentFollowRid
	WHERE
		afdtl.wUsrRid = @pUsrRowID;

	--teammember list
	WITH cteUsrTeamMember AS (
	SELECT DISTINCT t.wUsrRID
	FROM 
		dbo.mAgentFollow af INNER JOIN mAgentFollowDtl afDtl ON 
			af.wStatus = 'A'  AND af.wYearMth = '' AND 
			af.RowID = afDtl.wAgentFollowRid
			INNER JOIN eTeamMembers t ON af.wTeamRid = t.wTeamRID
	WHERE
		afdtl.wUsrRid = @pUsrRowID
	)
	INSERT INTO #TeamUsrLst SELECT wUsrRID FROM cteUsrTeamMember

	--teamMemberFollowAgent
	INSERT INTO #TeamAgentCodeIn
	SELECT DISTINCT af.wAgentCodeIn 
	FROM 
		dbo.mAgentFollow af INNER JOIN mAgentFollowDtl afDtl ON 
			af.wStatus = 'A'  AND af.wYearMth = '' AND 
			af.RowID = afDtl.wAgentFollowRid
	WHERE
		afdtl.wUsrRid in (SELECT [wUsrRID] FROM #TeamUsrLst);

	
	WITH cteOriginalData AS (
		SELECT compAgent.wCompNo, COUNT(*) AS wUsrCount 
		FROM #NotContactCompAgent compAgent 
		INNER JOIN #UsrAgentCodeIn a ON compAgent.wAgentCodeIn = a.wAgentCodeIn
		GROUP BY compAgent.wCompNo
	),
	cteFixedData AS (
		SELECT c.wCompNo,ISNULL(cteO.wUsrCount,0) AS wUsrCount 
		FROM dbo.mCompany c LEFT JOIN cteOriginalData cteO ON c.wCompNo = cteO.wCompNo
	)
	INSERT INTO #UsrResult SELECT wCompNo,wUsrCount FROM cteFixedData;

	WITH cteOriginalData AS (
		SELECT compAgent.wCompNo, COUNT(*) AS wTeamCount 
		FROM #NotContactCompAgent compAgent 
		INNER JOIN #TeamAgentCodeIn t ON compAgent.wAgentCodeIn = t.wAgentCodeIn
		GROUP BY compAgent.wCompNo
	),
	cteFixedData AS (
		SELECT c.wCompNo,ISNULL(cteO.wTeamCount,0) AS wUsrCount 
		FROM dbo.mCompany c LEFT JOIN cteOriginalData cteO ON c.wCompNo = cteO.wCompNo
	)
	INSERT INTO #TeamResult SELECT wCompNo,wUsrCount FROM cteFixedData;

	--SELECT * FROM #UsrResult;
	--SELECT * FROM #TeamResult;
	
	WITH cteRegionLst as(
		SELECT mlu.wCode AS wCompNo, mlu1.wCode,mlu1.wTitle
		FROM 
			crm.dbo.mLookUp AS mlu INNER JOIN crm.dbo.mLookUp AS mlu1 ON mlu.wParentCode = mlu1.wCode
		WHERE 
			mlu.wType = 'SUBREGIONCOMP' AND mlu.wLangCd = 'zh-tw' AND
            mlu1.wType = 'SUBREGION' AND mlu1.wLangCd = 'zh-tw'
	)
	SELECT 
		u.wCompNo,
		c.wCName AS wCompCName,
		cl.wCode AS wLocation,
		cl.wTitle AS wLocationCName,
		rl.wCode AS wRegion,
		rl.wTitle AS wRegionCName,
		u.wUsrCount AS wCountByPerson,
		t.wTeamCount AS wCountByTeam
	FROM 
		#UsrResult u INNER JOIN #TeamResult t ON u.wCompNo = t.wCompNo
		INNER JOIN dbo.mCompany c ON u.wCompNo = c.wCompNo AND c.wStatus = 'A'
		INNER JOIN #CompLocation cl ON cl.wCompNo = u.wCompNo
		INNER JOIN cteRegionLst rl ON rl.wCompNo = u.wCompNo

	IF OBJECT_ID('tempdb..#NotContactCompAgent_tmp') IS NOT NULL
			DROP TABLE #NotContactCompAgent_tmp
	IF OBJECT_ID('tempdb..#NotContactCompAgent') IS NOT NULL
			DROP TABLE #NotContactCompAgent
	IF OBJECT_ID('tempdb..#UsrAgentCodeIn') IS NOT NULL
			DROP TABLE #UsrAgentCodeIn
	IF OBJECT_ID('tempdb..#TeamAgentCodeIn') IS NOT NULL
			DROP TABLE #TeamAgentCodeIn
	IF OBJECT_ID('tempdb..#TeamUsrLst') IS NOT NULL
			DROP TABLE #TeamUsrLst
	IF OBJECT_ID('tempdb..#UsrResult') IS NOT NULL
			DROP TABLE #UsrResult
	IF OBJECT_ID('tempdb..#TeamResult') IS NOT NULL
			DROP TABLE #TeamResult
	IF OBJECT_ID('tempdb..#CompLocation') IS NOT NULL
			DROP TABLE #CompLocation

END
GO
