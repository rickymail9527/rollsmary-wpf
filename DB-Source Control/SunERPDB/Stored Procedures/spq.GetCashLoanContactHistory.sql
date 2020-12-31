SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanContactHistory]
(
    --EXEC spq.GetCashLoanContactHistory 0, 'A146156', 1, 20
	@pRowID					BIGINT,
	@pRefNo					VARCHAR(15), -- necessary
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
--	@pRefNo					VARCHAR(15) = 'A146156', -- necessary
--	@pPageNum				INT = 1,
--    @pPageSize				INT = 20


/*
		CREATE @resultTable TABLE(
			RowID BIGINT
			,RefNo		VARCHAR(15)
			,CrtTimestampList varchar(500)
			,ContactType VARCHAR(10) --聯絡方式
			,ContactDate DATE -- 聯絡日期
			,Response NVARCHAR(2000)--回應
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
			,LitigateRemark NVARCHAR(3000) --訴訟情況
			,LitigateRecDate DATE --訴訟日期
			,AssetRemark NVARCHAR(2000) --資產處置情況
			,AssetRecDate DATE --資產處置日期
			,LastNoticeDate DATE --上次通報日期
			,UpdByCName nvarchar(30)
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
			@sRefNo VARCHAR(14) = @pRefNo,
			@sPageSize	INT = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
			@sPageNum	INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
 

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
	,RefNo	VARCHAR(15)
	,CrtTimestampList NVARCHAR(MAX)
	,ContactType VARCHAR(10) --聯絡方式
	,ContactDate DATE -- 聯絡日期
	,Response NVARCHAR(2000)--回應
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
	,LitigateRemark NVARCHAR(3000) --訴訟情況
	,LitigateRecDate DATE --訴訟日期
	,AssetRemark NVARCHAR(2000) --資產處置情況
	,AssetRecDate DATE --資產處置日期
	,LastNoticeDate DATE --上次通報日期
	,UpdByCName nvarchar(30)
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

	--GET CreditControl Data
	INSERT INTO #sAllContactLst 
	( 
		RowNum,
		RowID,
		ContactDate,
		CrtTimestamp 
	)

	SELECT 
	ROW_NUMBER() OVER (PARTITION BY clc.ContactDate ORDER BY clc.CrtTimestamp DESC ) AS RowNum,
	clc.RowID,
	clc.ContactDate,
	clc.CrtTimestamp
	FROM dbo.CashLoanContact clc 
	WHERE 
	clc.RefNo = @sRefNo
	

	-- progress placeholder

	;WITH cteContactList AS (
		SELECT 
		RowID
		FROM #sAllContactLst ccl
		WHERE RowNum = 1 AND @sRowID = 0
		UNION 
		SELECT @sRowID
		WHERE @sRowID != 0
	), 
	cteCashLoanLastNotice AS (
		SELECT 
		eit.wRefNo AS RefNo, MAX(eccn.NoticeDate) AS LastNoticeDate
		FROM RollsMary.dbo.eIOUTran AS eit
		INNER JOIN dbo.CreditControlNotice AS eccn
			ON eit.wAgentCodeIn = eccn.AgentCodeIn
		 
		WHERE 
		eit.wRefNo = @sRefNo
		AND
        eit.wIOUType = 'CH'
		AND 
		RIGHT(eit.wTranType, 1) = 'O'
		AND
        eccn.RecType = 'CASHLOAN'
		GROUP BY eit.wRefNo

	)
	,cteCashLoanContact AS (
		SELECT 
		eccc.RowID,
		eccc.RefNo,
		'' AS CrtTimestampList,
		eccc.ContactType,
		eccc.ContactDate,
		clcd.RecRemark AS Response,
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
		ccs.SolutionExpDate AS ActualSolutionExpDate, -- null
		ccs.StartDate,
		ccs.EndDate,
		ISNULL(ccs.Postpone, 0) AS Postpone,
		ISNULL(ccs.TargetRtnAmt, 0 ) AS TargetRtnAmt,
		ISNULL(ccs.TargetPenaltyRtnAmt , 0 ) AS TargetPenaltyRtnAmt,
		ISNULL(ccs.OverdueAmt, 0 ) AS OverdueAmt,
		ISNULL(ccs.RealRtnAmt, 0 ) AS RealRtnAmt,
		ISNULL(ccs.RealPenaltyRtnAmt, 0 ) AS RealPenaltyRtnAmt
		FROM dbo.CashLoanContact AS eccc WITH (nolock)
		INNER JOIN cteContactList ccl ON ccl.RowID = eccc.RowID
		INNER JOIN dbo.CashLoanContactDtl AS clcd
			ON clcd.ContactRID = eccc.RowID
		LEFT JOIN dbo.CashLoanSolution AS ccs
			ON eccc.SolutionRID = ccs.RowID
		WHERE 
		clcd.RecType = 'RESPONSE'
		
	)
	, cteCashLoanContactAsset AS (
		SELECT		
		cccd.ContactRID, 
		cccd.RecRemark,
		cccd.RecStartDate
		FROM dbo.CashLoanContactDtl cccd 
		INNER JOIN cteCashLoanContact ccc
		ON ccc.RowID = cccd.ContactRID
		WHERE
		cccd.RecType = 'ASSET'

	)
	, cteLitigateDtl AS (
		SELECT ROW_NUMBER() OVER ( PARTITION BY ccld.LitigateRID 
							   ORDER BY ccld.CrtTimestamp desc, ccld.RecDate  DESC ) AS RowNum ,
		ccl.RowID, ccld.RecDate, ccld.RecRemark , ccl.CaseRefNo, ccl.LitigateStartDate, ccl.RefNo
		FROM dbo.CashLoanLitigate AS ccl	
		LEFT JOIN dbo.CashLoanLitigateDtl AS ccld
		ON ccl.RowID = ccld.LitigateRID
		AND ccld.RecStatus = 'A'	
		WHERE  ccl.RefNo = @sRefNo
		AND ccl.RecStatus = 'A'
		
	)
	, cteLitigateRemark AS (
	SELECT ccld.CaseRefNo + ' (' +CAST(ccld.LitigateStartDate AS VARCHAR(10)) + ') ' + CASE WHEN ccld.RecDate IS NULL THEN '' ELSE N'更新日期:' + CAST(ccld.RecDate AS VARCHAR(10)) END + CASE WHEN ccld.RecRemark IS NULL THEN '' ELSE  N' 內容:' + ccld.RecRemark END AS LitigateRemark , 
	RefNo
	FROM cteLitigateDtl ccld
	WHERE ccld.RowNum = 1
	)
	,cteStringAggLitigateRemark AS (
	SELECT STRING_AGG(clr.LitigateRemark, '\n') AS LitigateRemark,
	clr.RefNo
	FROM cteLitigateRemark clr
	GROUP BY clr.RefNo
	)
	,cteLitigate AS ( --出最早果個開始訴訟日期 (個條有結束日期就吾睇) --OP38413
	SELECT TOP 1
	ccl.RefNo,
	ccl.LitigateStartDate
	FROM dbo.CashLoanLitigate AS ccl
	WHERE 
	 ccl.RefNo = @sRefNo
	 AND ccl.LitigateEndDate IS NULL
	 AND ccl.RecStatus = 'A'
	 ORDER BY ccl.LitigateStartDate
	)

	,  cteContacts AS (
	    SELECT 
			ccc.RowID
			,ccc.RefNo
			,ccc.CrtTimestampList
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
			,ISNULL(csalr.LitigateRemark, '') As LitigateRemark
			,cl.LitigateStartDate AS LitigateRecDate
			,ISNULL(cccca.RecRemark, '') AS AssetRemark
			,cccca.RecStartDate AS AssetRecDate
	        ,ISNULL(s.wCName, '') AS UpdByCName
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
    		cteCashLoanContact ccc			
		LEFT JOIN cteCashLoanLastNotice cccaln
			ON cccaln.RefNo = ccc.RefNo
	    LEFT JOIN
    		RollsMary.dbo.mUsr s ON ccc.UpdBy = s.RowID
		LEFT JOIN 
			cteCashLoanContactAsset cccca ON cccca.ContactRID = ccc.RowID
		LEFT JOIN 
			cteStringAggLitigateRemark csalr ON csalr.RefNo = ccc.RefNo
		LEFT JOIN 
			cteLitigate cl ON cl.RefNo = ccc.RefNo
	)
	, rCount AS (SELECT
		COUNT(*) AS RecordCount FROM cteContacts 
	)
	INSERT INTO #sRtn ( RowID ,
						RefNo,
	                    CrtTimestampList ,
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
	                    LitigateRemark ,
	                    LitigateRecDate ,
	                    AssetRemark ,
	                    AssetRecDate ,
	                    LastNoticeDate ,
	                    UpdByCName ,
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
		,RefNo
		,''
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
		,LitigateRemark--訴訟情況
		,LitigateRecDate--訴訟日期
		,AssetRemark --資產處置情況
		,AssetRecDate --資產處置日期
		,LastNoticeDate--上次通報日期
		,UpdByCName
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
           RefNo,
		   CrtTimestampList ,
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
           LitigateRemark ,
           LitigateRecDate ,
           AssetRemark ,
           AssetRecDate ,
           LastNoticeDate ,
           UpdByCName ,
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
