SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentContactHistory]
(
    --EXEC spq.GetCreditControlAgentContactHistory 0, '1000010180','N', 1, 20
	@pRowID					BIGINT,
	@pAgentCodeIn			VARCHAR(14), -- necessary
	@pIncludeSubsidiary		CHAR(1) = 'N',
	@pPageNum				INT,
    @pPageSize				INT
	/*
	版面: 聯絡紀錄 - 聯絡記錄
	當詳細聯絡記錄選擇了時間後, 就會pass @pRowID, 若未選擇時間, @pRowID = 0, LIST會做Group BY Date
	e.g ContactDate 20/10 有10條record, 只拎20/10 最latest既record
	*/
)
AS
BEGIN
	SET NOCOUNT ON;


--DECLARE
--	@pRowID					BIGINT = 0,
--	@pAgentCodeIn			VARCHAR(14) = '1000010182', -- necessary
--	@pIncludeSubsidiary		CHAR(1) = 'N',
--	@pPageNum				INT = 1,
--    @pPageSize				INT = 20


/*
		CREATE @resultTable TABLE(
			RowID BIGINT
			,CompNo int
			,CageCodeIn varchar(14) 
			,CrtTimestampList varchar(500)
			,AgentCodeIn varchar(14) 
			,ContactType VARCHAR(10) --聯絡方式
			,ContactDate DATE -- 聯絡日期
			,Response NVARCHAR(1000)--回應
			,Solution NVARCHAR(1000) --方案
			,Remark NVARCHAR(1000) --備註
			,NextFollowDate DATE --下次跟進日期
			,RecStatus CHAR(1)
			,UpdBy BIGINT
			,UpdDT DATETIME2(7)
			,AppointmentStatus VARCHAR(10) --約見狀態
			,AppointmentContactDate DATE -- 開始通知約見日期
			,AppointmentDate DATE --約見日期
			,AppointmentCount INT --約見次數
			,SolutionExpDate DATE --方案到期日
			,SolutionStatus VARCHAR(15) -- 方案達標情況
			,ResponseStatus VARCHAR(30) --接聽狀態
			,CannotContactDate DATE
			,IsNotice CHAR(1)
			,IOUOutstandingTTL NUMERIC(18, 4) --總借貸
			,IOUOutstandingF NUMERIC(18, 4) -- 已過海外
			,IOUOutstandingY NUMERIC(18, 4) --已過營運
			,DayPassed INT -- 天期 
			,LitigateRemark NVARCHAR(3000) --訴訟情況
			,LitigateRecDate DATE --訴訟日期
			,AssetRemark NVARCHAR(2000) --資產處置情況
			,AssetRecDate DATE --資產處置日期
			,LastNoticeDate DATE --上次通報日期
			,IOUOverdue NUMERIC(18, 4) --已過 M
			,Penalty NUMERIC(18, 4) --總罰息
			,ContactCName nvarchar(50)
			,UpdByCName nvarchar(30)
			,AgentCodeDisplay nvarchar(30)
			,Label varchar(1000) --標籤
			,ActualSolutionExpDate  DATE --實際到期日 
			,StartDate			DATE -- 方案日期：FROM
			,EndDate				DATE -- 方案日期：TO
			,Postpone        INT -- 方案延期天數：
			,TargetRtnAmt		NUMERIC(18, 4) -- 方案回本金額
			,TargetPenaltyRtnAmt NUMERIC(18, 4) -- 方案回息金額
			,OverdueAmt			NUMERIC(18, 4) -- 方案定立時總借貸
			,RealRtnAmt			NUMERIC(18, 4) -- 已回本金額
			,RealPenaltyRtnAmt	NUMERIC(18, 4) -- 已回息金額
			,RecordCount INT
		)
*/

	DECLARE @sRowID BIGINT = @pRowID,
			@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
			@sIncludeSubsidiary		CHAR(1) = @pIncludeSubsidiary,
			@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
			@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	DECLARE @tAgentCodeIn TABLE (
    	wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
    )    

	CREATE TABLE #sAllContactLst (
	RowNum			INT, 
	RowID			BIGINT,
	ContactDate		DATE,
	CrtTimestamp	DATETIME2(7) 
	)

	CREATE TABLE #sTimeStampList(
	ContactDate DATE,
	TimeStampJson NVARCHAR(MAX)
	)

	CREATE TABLE #sRtn (
	RowID BIGINT
	,CompNo int
	,CageCodeIn varchar(14) 
	,CrtTimestampList NVARCHAR(MAX)
	,AgentCodeIn varchar(14) 
	,ContactType VARCHAR(10) --聯絡方式
	,ContactDate DATE -- 聯絡日期
	,Response NVARCHAR(1000)--回應
	,Solution NVARCHAR(1000) --方案
	,Remark NVARCHAR(1000) --備註
	,NextFollowDate DATE --下次跟進日期
	,RecStatus CHAR(1)
	,UpdBy BIGINT
	,UpdDT DATETIME2(7)
	,AppointmentStatus VARCHAR(10) --約見狀態
	,AppointmentContactDate DATE -- 開始通知約見日期
	,AppointmentDate DATE --約見日期
	,AppointmentCount INT --約見次數
	,SolutionExpDate DATE --方案到期日
	,SolutionStatus VARCHAR(15) -- 方案達標情況
	,ResponseStatus VARCHAR(30) --接聽狀態
	,CannotContactDate DATE
	,IsNotice CHAR(1)
	,IOUOutstandingTTL NUMERIC(18, 4) --總借貸
	,IOUOutstandingF NUMERIC(18, 4) -- 已過海外
	,IOUOutstandingY NUMERIC(18, 4) --已過營運
	,DayPassed INT -- 天期 
	,LitigateRemark NVARCHAR(3000) --訴訟情況
	,LitigateRecDate DATE --訴訟日期
	,AssetRemark NVARCHAR(2000) --資產處置情況
	,AssetRecDate DATE --資產處置日期
	,LastNoticeDate DATE --上次通報日期
	,IOUOverdue NUMERIC(18, 4) --已過 M
	,Penalty NUMERIC(18, 4) --總罰息
	,ContactCName nvarchar(50)
	,UpdByCName nvarchar(30)
	,AgentCodeDisplay nvarchar(30)
	,Label varchar(1000) --標籤
	,ActualSolutionExpDate  DATE --實際到期日 
	,StartDate			DATE -- 方案日期：FROM
	,EndDate				DATE -- 方案日期：TO
	,Postpone        INT -- 方案延期天數：
	,TargetRtnAmt		NUMERIC(18, 4) -- 方案回本金額
	,TargetPenaltyRtnAmt NUMERIC(18, 4) -- 方案回息金額
	,OverdueAmt			NUMERIC(18, 4) -- 方案定立時總借貸
	,RealRtnAmt			NUMERIC(18, 4) -- 已回本金額
	,RealPenaltyRtnAmt	NUMERIC(18, 4) -- 已回息金額
	,RecordCount INT
			)
    IF @sRowID = 0 BEGIN --有ROWID直接拎CREDITCONTORL
    IF @sIncludeSubsidiary = 'Y' BEGIN
    	-- 直接授信用Only
		WITH cteDirectCredit AS (
			SELECT wAgentCodeIn, wAgentLevel FROM RollsMary.dbo.mAgent WHERE wIsDirectCreditAcc = 'Y'
		), cteDirectCreditLevel AS (
		    SELECT 
				al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			FROM 
				RollsMary.dbo.mAgentLevel al 
			INNER JOIN
				cteDirectCredit dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			GROUP BY 
				al.wAgentCodeIn
		)

		INSERT @tAgentCodeIn (wAgentCodeIn)
		SELECT
			dcal.wAgentCodeIn--, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		FROM
			cteDirectCreditLevel dcal
		INNER JOIN
			RollsMary.dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		WHERE
			al.wExpireYearMth = '' AND al.wLvlAgentCodeIn = @sAgentCodeIn
    END
    ELSE
	INSERT INTO @tAgentCodeIn(wAgentCodeIn) SELECT @sAgentCodeIn
	END
	--GET CreditControl Data
	INSERT INTO #sAllContactLst ( RowNum ,
	                              RowID ,
	                              ContactDate ,
	                              CrtTimestamp )

	SELECT 
	ROW_NUMBER() OVER (PARTITION BY ccc.ContactDate ORDER BY ccc.CrtTimestamp DESC ) AS RowNum, ccc.RowID , ccc.ContactDate, ccc.CrtTimestamp
	FROM dbo.CreditControlContact ccc 
	INNER JOIN @tAgentCodeIn ta ON ccc.AgentCodeIn = ta.wAgentCodeIn


	;WITH cteContactList AS (
	SELECT 
    RowID
	FROM #sAllContactLst ccl
	WHERE RowNum = 1 AND @sRowID = 0
	UNION 
	SELECT @sRowID
	WHERE @sRowID != 0)
    , cteCreditControlAgentLastNotice AS (
		SELECT AgentCodeIn, 
			   MAX(NoticeDate) AS LastNoticeDate 
		FROM dbo.CreditControlNotice ccn
		WHERE ccn.RecType = 'CREDITCONTROL'
		GROUP BY ccn.AgentCodeIn
	)
	,cteCreditControlContact AS (
		SELECT 
		eccc.RowID,
		eccc.CompNo,
		eccc.CageCodeIn,
		'' AS CrtTimestampList,
		eccc.AgentCodeIn,
		eccc.ContactType,
		eccc.ContactDate,
		eccc.Response,
		ISNULL(ccs.Solution, N'') AS Solution,
		eccc.Remark,
		eccc.NextFollowDate,
		eccc.RecStatus,
		eccc.UpdBy,
		eccc.UpdDT,
		eccc.AppointmentStatus,
		eccc.AppointmentContactDate,
		eccc.AppointmentDate,
		eccc.AppointmentCount,
		ccs.EndDate AS SolutionExpDate, -- 
		ISNULL(ccs.SolutionStatus, '') AS SolutionStatus,
		eccc.ResponseStatus,
		eccc.CannotContactDate,
		eccc.IsNotice,
		eccc.IOUOutstanding,
		eccc.IOUOverdue,
		eccc.Penalty,
		eccc.IOUOutstandingF,
		eccc.IOUOutstandingY ,
		DayPassed,
		ccs.SolutionExpDate AS ActualSolutionExpDate, -- null
		ccs.StartDate,
		ccs.EndDate,
		ISNULL(ccs.Postpone, 0) AS Postpone,
		ISNULL(ccs.TargetRtnAmt, 0 ) AS TargetRtnAmt,
		ISNULL(ccs.TargetPenaltyRtnAmt , 0 ) AS TargetPenaltyRtnAmt,
		ISNULL(ccs.OverdueAmt, 0 ) AS OverdueAmt,
		ISNULL(ccs.RealRtnAmt, 0 ) AS RealRtnAmt,
		ISNULL(ccs.RealPenaltyRtnAmt, 0 ) AS RealPenaltyRtnAmt
		FROM dbo.CreditControlContact AS eccc WITH (nolock)
		INNER JOIN cteContactList ccl ON ccl.RowID = eccc.RowID
		LEFT JOIN dbo.CreditControlSolution ccs
			ON eccc.SolutionRID = ccs.RowID
	)
	, cteAllCreditControlContactDtl AS (	
		SELECT ROW_NUMBER() OVER (PARTITION BY cccd.RecType ORDER BY cccd.UpdDT desc) AS RowNum,
		cccd.RowID ,
        cccd.ContactRID ,
        cccd.RecType ,
        cccd.RecDate ,
        cccd.RecStartDate ,
        cccd.RecRemark ,
		cccd.UpdBy
		FROM dbo.CreditControlContactDtl cccd 
		INNER JOIN cteCreditControlContact ccc
		ON ccc.RowID = cccd.ContactRID
	)
	,
	cteCreditControlContactDtl AS (	
		SELECT caccd.RowNum ,
               caccd.RowID ,
               caccd.ContactRID ,
               caccd.RecType ,
               caccd.RecDate ,
               caccd.RecStartDate ,
               caccd.RecRemark ,
			   caccd.UpdBy
			   FROM cteAllCreditControlContactDtl caccd WHERE caccd.RowNum = 1
	)
	, cteCreditControlContactAsset AS (
		SELECT		
		cccd.ContactRID, 
		cccd.RecRemark,
		cccd.RecStartDate
		FROM cteCreditControlContactDtl cccd
		LEFT JOIN
    		RollsMary.dbo.mUsr mu ON cccd.UpdBy = mu.RowID
		WHERE
			cccd.RecType = 'ASSET'
	)
	, cteCreditLitigateDtl AS (
		SELECT ROW_NUMBER() OVER ( PARTITION BY ccld.CreditLitigateRID 
							   ORDER BY ccld.CrtTimestamp desc, ccld.RecDate  DESC ) AS RowNum ,
		ccl.RowID, ccld.RecDate, ccld.RecRemark , ccl.CaseRefNo, ccl.LitigateStartDate, ccl.AgentCodeIn
		FROM dbo.CreditControlLitigate AS ccl	
		LEFT JOIN dbo.CreditControlLitigateDtl AS ccld
		ON ccl.RowID = ccld.CreditLitigateRID
		AND ccld.RecStatus = 'A'	
		WHERE  ccl.AgentCodeIn = @sAgentCodeIn
		AND ccl.RecStatus = 'A'
		
	)
	, cteLitigateRemark AS (
	SELECT ccld.CaseRefNo + ' (' +CAST(ccld.LitigateStartDate AS VARCHAR(10)) + ') ' + CASE WHEN ccld.RecDate IS NULL THEN '' ELSE N'更新日期:' + CAST(ccld.RecDate AS VARCHAR(10)) END + CASE WHEN ccld.RecRemark IS NULL THEN '' ELSE  N' 內容:' + ccld.RecRemark END AS LitigateRemark , 
	AgentCodeIn
	FROM cteCreditLitigateDtl ccld
	WHERE ccld.RowNum = 1
	)
	,cteStringAggLitigateRemark AS (
	SELECT STRING_AGG(clr.LitigateRemark, '\n') AS LitigateRemark,
	clr.AgentCodeIn
	FROM cteLitigateRemark clr
	GROUP BY clr.AgentCodeIn
	)
	,cteLitigate AS ( --出最早果個開始訴訟日期 (個條有結束日期就吾睇) --OP38413
	SELECT TOP 1
	ccl.AgentCodeIn,
	ccl.LitigateStartDate
	FROM dbo.CreditControlLitigate AS ccl
	WHERE 
	 ccl.AgentCodeIn = @sAgentCodeIn
	 AND ccl.LitigateEndDate IS NULL
	 AND ccl.RecStatus = 'A'
	 ORDER BY ccl.LitigateStartDate
	)

	,  cteContacts AS (
	    SELECT 
			ccc.RowID
			,ccc.CompNo
			,ccc.CageCodeIn
			,ccc.CrtTimestampList
			,ccc.AgentCodeIn
			,cccaln.LastNoticeDate
			,ccc.ContactType
			,ccc.ContactDate
			,ccc.Response
			,ccc.Solution
			,ccc.Remark
			,ccc.NextFollowDate
			,ccc.RecStatus
			,ccc.UpdBy
			,ccc.UpdDT
			,ccc.AppointmentStatus
			,ccc.AppointmentContactDate
			,ccc.AppointmentDate
			,ccc.AppointmentCount
			,ccc.SolutionExpDate -- 
			,ccc.SolutionStatus
			,ccc.ResponseStatus
			,ccc.CannotContactDate
			,ccc.IsNotice
			,IOUOutstandingTTL = ccc.IOUOutstanding + IOUOutstandingF + IOUOutstandingY
			,ccc.IOUOverdue
			,ccc.IOUOutstandingF
			,ccc.IOUOutstandingY
			,ccc.DayPassed
			,ISNULL(csalr.LitigateRemark, '') As LitigateRemark
			--,ISNULL(ccccl.RecRemark, '') AS LitigateRemark
			,cl.LitigateStartDate AS LitigateRecDate
			,ISNULL(cccca.RecRemark, '') AS AssetRemark
			,cccca.RecStartDate AS AssetRecDate
			,ccc.Penalty
			,ag.wCName AS ContactCName
	        ,ISNULL(s.wCName, '') AS UpdByCName
			,ag.wAgentCode_Display AS AgentCode_Display
			,SUBSTRING((SELECT DISTINCT ',' + cccl.LabelCode
			FROM cteCreditControlContactDtl cccd 
			INNER JOIN dbo.CreditControlContactLabel cccl
			ON cccl.ContactRID = cccd.ContactRID
			WHERE cccd.ContactRID = ccc.RowID
			/*ORDER BY cccd.wSeqNo SELECT * FROM CreditControlContactLabel*/
			FOR XML PATH('')),2,1000) AS Label
			,ccc.ActualSolutionExpDate
			,ccc.StartDate
			,ccc.EndDate
			,ccc.Postpone
			,ccc.TargetRtnAmt
			,ccc.TargetPenaltyRtnAmt
			,ccc.OverdueAmt
			,ccc.RealRtnAmt
			,ccc.RealPenaltyRtnAmt
    	FROM 
    		cteCreditControlContact ccc 	
		LEFT JOIN
    		RollsMary.dbo.mAgent ag ON ccc.AgentCodeIn = ag.wAgentCodeIn			
		LEFT JOIN cteCreditControlAgentLastNotice cccaln
			ON cccaln.AgentCodeIn = ccc.AgentCodeIn
	    LEFT JOIN
    		RollsMary.dbo.mUsr s ON ccc.UpdBy = s.RowID
		LEFT JOIN 
			cteCreditControlContactAsset cccca ON cccca.ContactRID = ccc.RowID
		LEFT JOIN 
			cteStringAggLitigateRemark csalr ON csalr.AgentCodeIn = ccc.AgentCodeIn
		LEFT JOIN 
			cteLitigate cl ON cl.AgentCodeIn = ccc.AgentCodeIn
	)
	, rCount AS (SELECT
		COUNT(*) AS RecordCount FROM cteContacts 
	)
	INSERT INTO #sRtn ( RowID ,
	                    CompNo ,
	                    CageCodeIn ,
	                    CrtTimestampList ,
	                    AgentCodeIn ,
	                    ContactType ,
	                    ContactDate ,
	                    Response ,
	                    Solution ,
	                    Remark ,
	                    NextFollowDate ,
	                    RecStatus ,
	                    UpdBy ,
	                    UpdDT ,
	                    AppointmentStatus ,
	                    AppointmentContactDate ,
	                    AppointmentDate ,
	                    AppointmentCount ,
	                    SolutionExpDate ,
	                    SolutionStatus ,
	                    ResponseStatus ,
	                    CannotContactDate ,
	                    IsNotice ,
	                    IOUOutstandingTTL ,
	                    IOUOutstandingF ,
	                    IOUOutstandingY ,
	                    DayPassed ,
	                    LitigateRemark ,
	                    LitigateRecDate ,
	                    AssetRemark ,
	                    AssetRecDate ,
	                    LastNoticeDate ,
	                    IOUOverdue ,
	                    Penalty ,
	                    ContactCName ,
	                    UpdByCName ,
	                    AgentCodeDisplay ,
	                    Label ,
						ActualSolutionExpDate,
						StartDate,
						EndDate,
						Postpone,
						TargetRtnAmt,
						TargetPenaltyRtnAmt,
						OverdueAmt,
						RealRtnAmt,
						RealPenaltyRtnAmt,
	                    RecordCount )
	 SELECT
   		RowID
		,CompNo
		,CageCodeIn
		,''
		,AgentCodeIn
		,ContactType--聯絡方式
		,ContactDate-- 聯絡日期
		,Response--回應
		,Solution--方案
		,Remark--備註
		,NextFollowDate--下次跟進日期
		,RecStatus
		,UpdBy
		,UpdDT
		,AppointmentStatus--約見狀態
		,AppointmentContactDate-- 開始通知約見日期
		,AppointmentDate--約見日期
		,AppointmentCount --約見次數
		,SolutionExpDate--方案到期日
		,SolutionStatus -- 方案達標情況
		,ResponseStatus--接聽狀態
		,CannotContactDate
		,IsNotice
		,IOUOutstandingTTL--總借貸
		,IOUOutstandingF-- 已過海外
		,IOUOutstandingY-- 已過營運
		,DayPassed-- 天期 		
		,LitigateRemark--訴訟情況
		,LitigateRecDate--訴訟日期
		,AssetRemark --資產處置情況
		,AssetRecDate --資產處置日期
		,LastNoticeDate--上次通報日期
		,IOUOverdue--已過 M
		,Penalty--總罰息
		,ContactCName
		,UpdByCName
		,ISNULL(AgentCode_Display, '') AS AgentCodeDisplay
		,ISNULL(Label, '') AS Label--標籤
		,ActualSolutionExpDate
		,StartDate
		,EndDate
		,Postpone
		,TargetRtnAmt
		,TargetPenaltyRtnAmt
		,OverdueAmt
		,RealRtnAmt
		,RealPenaltyRtnAmt
		,rCount.RecordCount
    FROM
    	cteContacts c, rCount



	INSERT INTO #sTimeStampList (
	ContactDate ,
	TimeStampJson 
	)
	SELECT 
	sacl.ContactDate ,
	(SELECT * FROM #sAllContactLst sacl2 WHERE sacl2.ContactDate = sacl.ContactDate ORDER BY sacl2.RowNum FOR JSON AUTO) AS TimeStampJson
	FROM #sAllContactLst sacl
	GROUP BY sacl.ContactDate



	
	UPDATE stn
	SET stn.CrtTimestampList = ISNULL(stsl.TimeStampJson, '') FROM #sRtn stn
	LEFT JOIN #sTimeStampList stsl ON stsl.ContactDate = stn.ContactDate

	SELECT RowID ,
           CompNo ,
           CageCodeIn ,
           CrtTimestampList ,
           AgentCodeIn ,
           ContactType ,
           ContactDate ,
           Response ,
           Solution ,
           Remark ,
           NextFollowDate ,
           RecStatus ,
           UpdBy ,
           UpdDT ,
           AppointmentStatus ,
           AppointmentContactDate ,
           AppointmentDate ,
           AppointmentCount ,
           SolutionExpDate ,
           SolutionStatus ,
           ResponseStatus ,
           CannotContactDate ,
           IsNotice ,
           IOUOutstandingTTL ,
           IOUOutstandingF ,
           IOUOutstandingY ,
           DayPassed ,
           LitigateRemark ,
           LitigateRecDate ,
           AssetRemark ,
           AssetRecDate ,
           LastNoticeDate ,
           IOUOverdue ,
           Penalty ,
           ContactCName ,
           UpdByCName ,
           AgentCodeDisplay ,
           Label ,
		   ActualSolutionExpDate,
		   StartDate,
		   EndDate,
		   Postpone,
		   TargetRtnAmt,
		   TargetPenaltyRtnAmt,
		   OverdueAmt,
		   RealRtnAmt,
		   RealPenaltyRtnAmt,

           RecordCount FROM #sRtn
	ORDER BY
    RecStatus, ContactDate DESC	
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
	FETCH NEXT @sPageSize ROWS ONLY;

    IF OBJECT_ID('tempdb..#sAllContactLst') IS NOT NULL
        DROP TABLE #sAllContactLst;

	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;

	IF OBJECT_ID('tempdb..#sTimeStampList') IS NOT NULL
        DROP TABLE #sTimeStampList;
END

GO
