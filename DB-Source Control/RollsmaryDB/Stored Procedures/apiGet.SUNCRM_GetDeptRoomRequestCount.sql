SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetDeptRoomRequestCount]
	/*

	Description:
	************
	OP#44456
	1. show 5個部門狀態的Status Filter, 而且Status 旁要show 該狀態數量



	Remarks: 
	********	
	RecStatusKeys
	- CS未跟進(數量)=跟進人空白
	- 待助理確認(數量)=部門狀態是CS更正&CS確認&CS直批
	- 排房中(數量)=部門狀態是CS排隊
	- 完成(數量)=需求狀態是完成
	- 取消(數量)=需求狀態是取消

	** 只係要e 5個, 其他都唔洗出
	
	-- 暫時出埋其他STATUS
	CS_NOT_FOLLOWED			CS未跟進 *
	-- DEPT PROCESS Status
	CB						客人自訂
	CL						取消行程
	CL2						行程取消(2)
	CL3						行程取消(3)
	CS_AH					確認派房
	CS_ASSISTANT_CONFIRM	待助理確認  (部門狀態是CS更正&CS確認&CS直批) *
	CS_MM				輸入錯誤
	CS_RJ				CS拒絕
	CS_RQ				排房中 *
	CS_ST				CS轉介太旅
	CS_UQ				CS不達標
	RA					需求申请
	RC					需求確定
	RQ					排隊
	RU					需求更正
	TK					已取匙
	--- Dept Response Status
	C					完成 *
	CL					取消 *
	NEW					新增中
	P					處理中
	RJ					已拒絕
	

	-- todo:  tReqStatus tmp table 完成狀態（計算得出）
	

	Example Execution:
	******************
	exec apiGet.SUNCRM_GetDeptRoomRequestCount 0 , 10000000015318 , N'' 
	exec apiGet.SUNCRM_GetDeptRoomRequestCount 0 , 10000000015318 , N'001組 9999' 
	exec apiGet.SUNCRM_GetDeptRoomRequestCount 0 , 10000000015318 , N'P00015075' 


	*/
	@pEventRID    BIGINT, -- NULL
	@pFollowStaff   BIGINT, -- NULL
    @pKeywords NVARCHAR(MAX)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	/*
	DECLARE @sResult TABLE (
		RecType		VARCHAR(30),
		Title			NVARCHAR(50),
		RecCount	INT
	)

	SELECT * from @sResult;
	RETURN;
	--*/

	DECLARE 
	@sToday DATE = CONVERT(DATE, dbo.fnUTC8Now()),
	@sEventRID BIGINT = @pEventRID,
	@sFollowStaff BIGINT = IIF(@pFollowStaff <= 0, NULL, @pFollowStaff),
	@sKeywords NVARCHAR(MAX) =  ISNULL(@pKeywords, N''),
	@sKeywordsForLikeOp NVARCHAR(MAX);

	
	CREATE TABLE #sRecStatusData(
		RecType			VARCHAR(30),
		RecStatusKey	VARCHAR(50),
		Title			NVARCHAR(50)
	)

	CREATE TABLE #sRecStatusesCount(
		RecType			VARCHAR(30),
		RecStatusKey	VARCHAR(50),
		Title			NVARCHAR(50),
		RecCount		INT
	);






	CREATE TABLE #sDeptRoomRaw(
		RequestRid		BIGINT,
		RequestNo		VARCHAR(14),
		StaffFollowedRid	BIGINT,
		LatestDeptStatus	VARCHAR(20),
		LatestRepStatus		VARCHAR(20)
	);

	CREATE TABLE #sTReqStatus (
		wDeptReqRoomRid		BIGINT,
		wRepStatus			VARCHAR(20)
	);


	CREATE TABLE #sDeptRoom(
        RequestRid		BIGINT,
        RequestNo		VARCHAR(14),
		RecStatus		VARCHAR(20),
		StaffFollowedRid	BIGINT,
		RepStatus		VARCHAR(20)
    );

	CREATE TABLE #sDeptRoomFiltered(
		RequestRid		BIGINT,
        RequestNo		VARCHAR(14),
		RecStatus		VARCHAR(20)
	)

	-------------------------------------------------------------------------
    DECLARE @vStatusMap AS TABLE(
        wStatus VARCHAR(20),
        wMapValue INT,
        wStatusName NVARCHAR(50)
        PRIMARY KEY(wStatus, wMapValue)
    );
    INSERT INTO @vStatusMap(
        wStatus,
        wMapValue,
        wStatusName
    )
    SELECT  wStatus     = wCode,

            wMapValue   = wSeqNo,
            wStatusName = wTitle
    FROM CRM.dbo.mLookUp
    WHERE wType = 'DEPTROOM_RESPONSE_STATUS' AND wLangCd = 'zh-TW'
	AND wCode IN ('C','CL')
	;
    -------------------------------------------------------------------------

	INSERT INTO #sRecStatusData
	(
	    
		RecType,
		RecStatusKey,
	    Title
	)
	SELECT
	'DEPT_RESP' AS RecType,
	wStatus AS RecStatusKey,
	wStatusName AS Title
	FROM @vStatusMap AS vsm
	
	INSERT INTO #sRecStatusData
	(
	    RecType,
	    RecStatusKey,
	    Title
	)
	VALUES
	(   'CS_NOT_FOLLOWED', -- RecType - varchar(30)
	    'CS_NOT_FOLLOWED', -- RecStatusKey - varchar(50)
	    N'CS未跟進' -- Title - nvarchar(50)
	)
	
	INSERT INTO #sRecStatusData
	(
	    RecType,
	    RecStatusKey,
	    Title
	)
	SELECT 
	'DEPT_PROCESS' AS RecType,
	CASE 
		WHEN wCode = 'CS_RU' OR wCode = 'CS_RC' OR wCode = 'CS_RA' 
			THEN 'CS_ASSISTANT_CONFIRM'
		ELSE wCode
	END AS RecStatusKey, 
	CASE 
		WHEN wCode = 'CS_RU' OR wCode = 'CS_RC' OR wCode = 'CS_RA' 
			THEN N'待助理確認'
		WHEN wCode = 'CS_RQ' 
			THEN N'排房中'
		ELSE wTitle
	END AS Title
    FROM CRM.dbo.mLookUp 
    WHERE wType = 'DEPTROOM_PROCESS_STATUS'AND wLangCd = 'zh-TW'
	AND wCode IN ('CS_RU','CS_RC','CS_RA', 'CS_RQ');

	INSERT INTO #sRecStatusesCount
	(
	    RecType,
		RecStatusKey,
		Title,
	    RecCount
	)
	SELECT DISTINCT
	srsd.RecType,
	srsd.RecStatusKey,
	srsd.Title,
	0 AS RecCount
	FROM #sRecStatusData srsd

	-- SELECT * FROM #sRecStatusesCount

	-- keyword variable
	IF @sKeywords <> ''
	BEGIN
		SET @sKeywordsForLikeOp = '%' + @sKeywords + '%'
	END



	-- add back 
	INSERT INTO #sDeptRoomRaw
	(
		RequestRid,
		RequestNo,
		StaffFollowedRid,
		LatestDeptStatus,
		LatestRepStatus
	)
	SELECT
	req.RowID,
	req.wRequestNo AS RequestNo,
	req.wStaffFollowedRid AS StaffFollowedRid,
	rep.wLatestDeptStatus AS LatestDeptStatus,
	rep.wLatestRepStatus AS LatestRepStatus
	FROM CRM.dbo.eDeptReqRoom AS req
	INNER JOIN CRM.dbo.eDeptRespRoom AS rep
		ON rep.wDeptReqRoomRid = req.RowID
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = req.wAgentCodeIn
	LEFT JOIN CRM.dbo.mHotel h 
		ON h.RowID = req.wHotelRid
	WHERE
	req.wStatus = 'A' AND rep.wStatus = 'A'
	AND (@sEventRID IS NULL OR @sEventRID = req.wEventRid)
    AND (@sFollowStaff IS NULL OR @sFollowStaff = req.wApplyStaffRid)
	AND (@sKeywords = '' 
		OR 
		(ma.wAgentCode = @sKeywords Or ma.wAgentCode_Old = @sKeywords Or ma.wAgentCode_Src = @sKeywords OR ma.wCName LIKE @sKeywordsForLikeOp OR ma.wNickName LIKE @sKeywordsForLikeOp OR req.wRequestNo LIKE @sKeywordsForLikeOp OR h.wName LIKE @sKeywordsForLikeOp))
	AND (DATEADD(DAY, 7, req.wEndDate) > @sToday ) -- CheckOut Date + 7 > Current Date 就需要顯示

	-- 
	-- SELECT * FROM #sDeptRoomRaw

	INSERT INTO #sTReqStatus
	(
		wDeptReqRoomRid,
		wRepStatus
	)
	SELECT  
	dr.RequestRid AS wDeptReqRoomRid,
	wRepStatus = ( SELECT TOP(1) wStatus FROM @vStatusMap WHERE wMapValue = MIN(map.wMapValue))
    FROM #sDeptRoomRaw AS dr
    INNER JOIN @vStatusMap AS map ON dr.LatestRepStatus = map.wStatus
    --WHERE dr.wDeptReqRoomRid > 0 AND dr.wStatus = 'A'
    GROUP BY dr.RequestRid

	--

	INSERT INTO #sDeptRoom
	(
	    RequestRid,
	    RequestNo,
	    RecStatus,
		StaffFollowedRid,
		RepStatus
	)
	SELECT
    req.RequestRid, 
	req.RequestNo,
	CASE 
		WHEN (req.LatestDeptStatus = 'CS_RU' OR  req.LatestDeptStatus = 'CS_RC' OR req.LatestDeptStatus = 'CS_RA' ) THEN 'CS_ASSISTANT_CONFIRM'
		ELSE req.LatestDeptStatus
	END AS RecStatus,
	req.StaffFollowedRid,
	strs.wRepStatus AS RepStatus
	FROM #sDeptRoomRaw req
	LEFT JOIN #sTReqStatus strs
		ON strs.wDeptReqRoomRid = req.RequestRid


	-- SELECT * FROM #sDeptRoom AS sdr

	INSERT INTO #sDeptRoomFiltered
	(
	    RequestRid,
	    RequestNo,
	    RecStatus
	)
	SELECT 
	sdr.RequestRid,
    sdr.RequestNo,
    sdr.RecStatus
	FROM #sDeptRoom AS sdr
	GROUP BY sdr.RequestRid, sdr.RequestNo, sdr.RecStatus
	
	-- SELECT * FROM #sDeptRoomFiltered

	


	;WITH cteTmp AS (
		SELECT
		sdr.RecStatus,
		COUNT(1) AS RecCount
		FROM #sDeptRoomFiltered AS sdr
		
		GROUP BY sdr.RecStatus

	)
	UPDATE srsc
	SET srsc.RecCount = ISNULL(ct.RecCount, 0)
	FROM #sRecStatusesCount AS srsc
	LEFT JOIN cteTmp AS ct
		ON srsc.RecStatusKey = ct.RecStatus
	WHERE srsc.RecType = 'DEPT_PROCESS'


	;WITH cteTmpFollow AS (
		SELECT
		sdr.RequestRid,
		sdr.RequestNo,
		sdr.StaffFollowedRid
		FROM #sDeptRoom sdr
		WHERE sdr.StaffFollowedRid = 0
		GROUP BY sdr.RequestRid ,sdr.RequestNo, sdr.StaffFollowedRid
	), cteTmpCount AS (
		SELECT 
		COUNT(1) AS RecCount
		FROM cteTmpFollow
	)
	
	UPDATE srsc
	SET srsc.RecCount = ctc.RecCount
	FROM #sRecStatusesCount AS srsc, cteTmpCount ctc
	WHERE 
	srsc.RecStatusKey = 'CS_NOT_FOLLOWED' 
	AND srsc.RecType = 'CS_NOT_FOLLOWED'

	-- SELECT * FROM #sRecStatusesCount

	;WITH cteTmpRepStatus AS (
		SELECT
		sdr.RequestRid,
		sdr.RequestNo,
		sdr.RepStatus
		FROM #sDeptRoom sdr
		GROUP BY sdr.RequestRid ,sdr.RequestNo, sdr.RepStatus
		
	), cteTmpRepStatusCount AS (
		SELECT 
		ctrs.RepStatus,
		COUNT(1) AS RecCount
		FROM cteTmpRepStatus ctrs
		GROUP BY ctrs.RepStatus
	)
	UPDATE srsc
	SET srsc.RecCount = ISNULL(ct.RecCount, 0)
	FROM #sRecStatusesCount AS srsc
	LEFT JOIN cteTmpRepStatusCount AS ct
		ON srsc.RecStatusKey = ct.RepStatus -- AND srsc.RecType = 'DEPT_RESP'
	WHERE 
	srsc.RecType = 'DEPT_RESP'
	-- SELECT * FROM #sRecStatusesCount

	SELECT
	RecStatusKey,
	Title,
    RecCount 
	FROM #sRecStatusesCount




	
	IF OBJECT_ID('tempdb..#sRecStatusData') IS NOT NULL
		DROP TABLE #sRecStatusData
	IF OBJECT_ID('tempdb..#sRecStatusesCount') IS NOT NULL
		DROP TABLE #sRecStatusesCount
	IF OBJECT_ID('tempdb..#sDeptRoomRaw') IS NOT NULL
		DROP TABLE #sDeptRoomRaw
	IF OBJECT_ID('tempdb..#sTReqStatus') IS NOT NULL
		DROP TABLE #sTReqStatus
	IF OBJECT_ID('tempdb.#s #sDeptRoom') IS NOT NULL
		DROP TABLE #sDeptRoom
	IF OBJECT_ID('tempdb.#s #sDeptRoomFiltered') IS NOT NULL
		DROP TABLE #sDeptRoomFiltered
END
GO
