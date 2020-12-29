SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetHasActivityAgentCountByDate] (
    /*
		Sun MD Api 3.0 GetHasActivityAgentCountByDate
	   
	    Remark: 參考了 sp [apiGet].[SUNMD_GetAgentActivityByDate]  根據API : GetAgentActivityByDate, 現需要一個API 做前置的取出Agent的動作, 把當日有 activity內容的戶口先get一次出來.

		EXEC [apiGet].[SUNMD_GetHasActivityAgentCountByDate] '<DataSet>
		<Record wAgentCodeIn="4000029818" />
		<Record wAgentCodeIn="1000024823" />
		<Record wAgentCodeIn="1000010182" />
		</DataSet>', '2017-03-01', '2017-04-30'
	*/
	@pAgentListXML		XML,
	@pFmDate			DATETIME2(7),
	@pToDate			DATETIME2(7)
)
AS

BEGIN
	
	 --DBML
	/*
	DECLARE @sTmpRtn AS TABLE (
		

		wDataType					VARCHAR(30),--Group/AgentList
		wDate						Date,
		wHasActivityAgentCount		INT,
		wAgentCodeIn				VARCHAR(14)
	)

	SELECT * FROM @sTmpRtn RETURN;
	*/
	--------------------------------------------------------------------------
	CREATE TABLE #sHasRtnTable (
		wDataType					VARCHAR(30),--Group/AgentList
		wDate						Date,
		wHasActivityAgentCount		INT,
		wAgentCodeIn				VARCHAR(14)
    );


	CREATE TABLE #sRtnTable (
        wTableRid                   BIGINT,
        wTableName                  VARCHAR(100),
        wAgentCodeIn				VARCHAR(14), 
        wCategoryType				VARCHAR(20),
        wDate						Date,
        wStartDateTime				DATETIME2(2),
        wEndDateTime				DATETIME2(2)
    );

	CREATE TABLE #sTmpAgentList (
        wAgentCodeIn VARCHAR(14) NOT NULL
    );
    --------------------------------------------------------------------------
    DECLARE @sTmpDateList AS TABLE (wDate DATE);
    INSERT INTO @sTmpDateList (wDate)
    SELECT DATEADD(DAY, nbr - 1, @pFmDate)
    FROM ( SELECT ROW_NUMBER() OVER ( ORDER BY c.object_id ) AS Nbr FROM sys.columns c ) nbrs
    WHERE nbr - 1 <= DATEDIFF(DAY, @pFmDate, @pToDate);
	
    --------------------------------------------------------------------------
    --DECLARE @sTmpAgentList AS TABLE (wAgentCodeIn VARCHAR(14));
    DECLARE @sDocHandle INT;
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML;

    INSERT INTO #sTmpAgentList(wAgentCodeIn)
    SELECT DISTINCT * FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH ( wAgentCodeIn VARCHAR(14) ); -- 戶口去重

    --------------------------------------------------------------------------
    DECLARE @sIsFloor CHAR(1) = 'N';
    DECLARE @count INT = 0

    SET @pFmDate = FORMAT(@pFmDate, 'yyyy-MM-dd 00:00:00');
    SET @pToDate = FORMAT(@pToDate, 'yyyy-MM-dd 23:59:59');

    ---------------------------------------------------------------------------
		-- GAMING
	CREATE TABLE #tempRollTran (
		wAgentCodeIn			VARCHAR(14),
		wRollTranNo				VARCHAR(14),
		wCategoryType			VARCHAR(20),
		wDate					Date,
		wStartDateTime			DATETIME2(2),
        wEndDateTime			DATETIME2(2),	
		wBookingRid				BIGINT
	)

	SELECT 0 AS wRelateCustWLTranRID
	INTO #sRelateCustWLTranRidList
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN dbo.PitTran pt
		ON ert.wTranNo = pt.RollTranNo
	WHERE --2018-02-02修改日期范圍, 條數同當天有關都要show(需求from Terry)
		(((CAST(pt.CheckInDT AS DATE) >= @pFmDate AND CAST(pt.CheckInDT AS DATE) <= @pToDate) OR (CAST(pt.CheckOutDT AS DATE) >= @pFmDate AND CAST(pt.CheckOutDT AS DATE) <= @pToDate))) 
		AND pt.RecStatus <> 'D'
		--CAST(ecwlt.wRealStartTime AS DATE) >= @pFmDate
		--AND CAST(ISNULL(ecwlt.wRealEndTime, GETDATE()) AS DATE) <= @pToDate
--	GROUP BY ecwlt.wRelateCustWLTranRID

	SELECT 
		cal.wAgentCodeIn,
		pt.RowID  AS wRelateCustWLTranRID,
		MAX(pt.CompNo) AS wCompNo,
		stdl.wDate AS wDate,
		MIN(pt.CheckInDT) AS wRealStartTime,
		MAX(pt.CheckOutDT) AS wRealEndTime,
		MAX(pt.RollTranNo) AS wRollTranNo,
		MAX(pt.CurrCode) AS wCurrCode,
		MAX((CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END)) AS wCustName,
		MAX(pt.AgentType) AS wAgentType
	INTO #sTempCustWinLossList
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN dbo.PitTran pt ON ert.wTranNo = pt.RollTranNo
	--LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
	LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
	LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
	LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
	LEFT JOIN RollsMary.dbo.mCustomer AS mcust ON ptc.ReferRID = mcust.RowID AND ptc.CustType = 'TELBCUST'
	--	INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
		
	INNER JOIN @sTmpDateList stdl
		ON stdl.wDate BETWEEN CAST(pt.CheckInDT AS DATE) AND CAST(ISNULL(pt.CheckOutDT, GETDATE()) AS DATE)
	INNER JOIN #sTmpAgentList cal
		ON cal.wAgentCodeIn = ert.wAgentCodeIn
	LEFT JOIN #sRelateCustWLTranRidList rcwltrl
		ON pt.RowID = rcwltrl.wRelateCustWLTranRID
	WHERE --2018-02-02修改日期范圍, 條數同當天有關都要show(需求from Terry)
		(((CAST(pt.CheckInDT AS DATE) >= @pFmDate AND CAST(pt.CheckInDT AS DATE) <= @pToDate) OR (CAST(pt.CheckOutDT AS DATE) >= @pFmDate AND CAST(pt.CheckOutDT AS DATE) <= @pToDate))) 
	   --CAST(ecwlt.wRealStartTime AS DATE) >= @pFmDate AND CAST(ISNULL(ecwlt.wRealEndTime, GETDATE()) AS DATE) <= @pToDate
		AND rcwltrl.wRelateCustWLTranRID IS NULL
		AND pt.RecStatus <>'D'
	GROUP BY cal.wAgentCodeIn,
		pt.RowID,
		stdl.wDate

	;WITH cteCustWinLossTotalSum
	AS (
		SELECT ecwlt.wRelateCustWLTranRID,
			MAX(ecwlt.wDate) AS wLastDate
		FROM #sTempCustWinLossList ecwlt
		GROUP BY ecwlt.wRelateCustWLTranRID
	), cteCustList
	AS (
		SELECT ccwlds.wRelateCustWLTranRID
		FROM #sTempCustWinLossList ccwlds
		GROUP BY ccwlds.wRelateCustWLTranRID
	), cteCustWinLoss AS (
		SELECT ccl.wRelateCustWLTranRID, MAX(CASE WHEN pt.PitDate = ccwlts.wLastDate THEN pt.RowID ELSE ccl.wRelateCustWLTranRID END) AS 
			wLastRowID
		FROM dbo.PitTran pt
		INNER JOIN cteCustList ccl
			ON  pt.RowID  = ccl.wRelateCustWLTranRID
		INNER JOIN cteCustWinLossTotalSum ccwlts
			ON ccwlts.wRelateCustWLTranRID = ccl.wRelateCustWLTranRID
		WHERE pt.RecStatus <>'D'
		GROUP BY ccl.wRelateCustWLTranRID
	)
	SELECT ccwl.wRelateCustWLTranRID,
		ptc.SeqNo AS wSeqNo,
		ptc.RecType AS wRemarkType,
		ISNULL(ptc.LeaveAction, '') AS wAction,
		ISNULL(ptc.AmtType, '') AS wAmtType,
		SUM(ptc.Amt) AS wAmt
	INTO #sCustWinLossRemark
	FROM dbo.PitTranCapital ptc
	INNER JOIN cteCustWinLoss ccwl
		ON ccwl.wLastRowID = ptc.PitTranRID
	WHERE (
			(
				ptc.RecType = 'CAPITAL'
				AND ptc.IsAddCapital = 'Y'
				AND ptc.RecStatus = 'A'
				)
			OR (ptc.RecType = 'LEAVE'
			AND ptc.RecStatus = 'A'
			)
			)
	GROUP BY ccwl.wRelateCustWLTranRID,
		ptc.SeqNo,
		ptc.RecType,
		ptc.AmtType,
		ptc.LeaveAction

	SELECT cte.wRelateCustWLTranRID, 
		wCapitalStr = STUFF((SELECT ' + ' + CAST(CAST(ccwlr.wAmt as decimal(18,2)) AS varchar(30)) + ISNULL(mlu.wTitle,'')
			FROM #sCustWinLossRemark ccwlr
			LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'STAGE_CAP_TYPE' AND mlu.wCode = ccwlr.wAmtType
			WHERE ccwlr.wRemarkType = 'CAPITAL' AND ccwlr.wRelateCustWLTranRID = cte.wRelateCustWLTranRID
			ORDER BY ccwlr.wSeqNo,ccwlr.wAmtType
			--GROUP BY ccwlr.wRelateCustWLTranRID
			FOR XML PATH('')), 1, 2, '')
	INTO #sCustWinLossRemarkCapital
	FROM #sCustWinLossRemark cte
	GROUP BY cte.wRelateCustWLTranRID

	SELECT cte.wRelateCustWLTranRID, 
	wLeaveStr = STUFF((SELECT ' + ' + ISNULL(mlua.wTitle,'') + CAST(CAST(ccwlr.wAmt as decimal(18,2)) AS varchar(30)) + ISNULL(mlu.wTitle,'')
		FROM #sCustWinLossRemark ccwlr
		LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'STAGE_LEV_TYPE' AND mlu.wCode = ccwlr.wAmtType
		LEFT JOIN RollsMary.dbo.mLookUp mlua ON mlua.wType = 'STAGE_ACT_TYPE' AND mlua.wCode = ccwlr.wAction
		WHERE ccwlr.wRemarkType = 'LEAVE' AND ccwlr.wRelateCustWLTranRID = cte.wRelateCustWLTranRID
		--GROUP BY ccwlr.wRelateCustWLTranRID
		ORDER BY ccwlr.wSeqNo,ccwlr.wAmtType
		FOR XML PATH('')), 1, 2, '')
	INTO #sCustWinLossRemarkLeave
	FROM #sCustWinLossRemark cte
	GROUP BY cte.wRelateCustWLTranRID

	;WITH cteCustWinLossTotalSum AS (
		SELECT 
			ecwlt.wRelateCustWLTranRID,
			MAX(ecwlt.wDate) AS wLastDate
		FROM #sTempCustWinLossList ecwlt
		INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = ecwlt.wRollTranNo
		INNER JOIN dbo.PitTran pt ON pt.RollTranNo = ert.wTranNo
		WHERE pt.RecStatus <>'D'
		--INNER JOIN RollsMary.dbo.eCustWinLossTran cwlt ON cwlt.wRollTranNo = ert.wTranNo
		GROUP BY ecwlt.wRelateCustWLTranRID
	), cteCustList AS (
		SELECT ccwlds.wRelateCustWLTranRID 
		FROM #sTempCustWinLossList ccwlds
		GROUP BY ccwlds.wRelateCustWLTranRID
	),  ctePitTranCapitalAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
   ),
	ctePitTranLevelAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
   ),
	cteCustWinLoss AS (
		SELECT ccl.wRelateCustWLTranRID,
			SUM(ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) AS wWinLoss,
			SUM(CASE WHEN pt.PitDate = ccwlts.wLastDate THEN ptr.Rolling ELSE 0 END) AS wRollingAmt
		FROM cteCustList ccl
		INNER JOIN cteCustWinLossTotalSum ccwlts
			ON ccwlts.wRelateCustWLTranRID = ccl.wRelateCustWLTranRID
		INNER JOIN  dbo.PitTran pt	ON pt.RowID  = ccl.wRelateCustWLTranRID
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID 
		LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <>'D'
		GROUP BY ccl.wRelateCustWLTranRID
	), cteCustCapital AS (
		SELECT scwlr.wRelateCustWLTranRID, SUM(scwlr.wAmt) AS wCapital
		FROM #sCustWinLossRemark scwlr
		WHERE scwlr.wRemarkType = 'CAPITAL'
		GROUP BY scwlr.wRelateCustWLTranRID
	)
	INSERT INTO #tempRollTran
	        ( wAgentCodeIn,
			  wRollTranNo ,
	          wCategoryType ,
	          wDate ,
	          wStartDateTime ,
	          wEndDateTime ,
			  wBookingRid
	        )
	SELECT 
		ert.wAgentCodeIn,
		ert.wTranNo,
		'GAMING',
		ecwlt.wDate AS wDate,
		ecwlt.wRealStartTime,
		ecwlt.wRealEndTime,
		ecwlt.wRelateCustWLTranRID
	FROM #sTempCustWinLossList ecwlt
	INNER JOIN cteCustWinLoss ccwl
		ON ccwl.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
	INNER JOIN RollsMary.dbo.eRollTran ert 
		ON ert.wTranNo = ecwlt.wRollTranNo
	INNER JOIN RollsMary.dbo.mCompany mc
		--ON mc.wCompNo = ert.wCompNo
		ON mc.wCompNo = ecwlt.wCompNo
	INNER JOIN cteCustWinLossTotalSum cwlts ON ecwlt.wRelateCustWLTranRID = cwlts.wRelateCustWLTranRID


	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wCategoryType,
		wDate,
		wStartDateTime,
		wEndDateTime

		)
	SELECT 
		trt.wBookingRid,
		'eCustWinLossTran',
		trt.wAgentCodeIn,
		trt.wCategoryType ,
		trt.wDate,
	    trt.wStartDateTime ,
	    trt.wEndDateTime 
	FROM #tempRollTran trt
	
    ---------------------------------------------------------------------------
	-- CONTACT
	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wCategoryType,
		wDate,
		wStartDateTime,
		wEndDateTime
		)
	SELECT 
		eac.RowID,
		'eAgentContact',
		cal.wAgentCodeIn,
		'CONTACT',
		eac.wContactDateTime,
		eac.wContactDateTime,
		NULL
	FROM RollsMary.dbo.eAgentContact AS eac
	INNER JOIN #sTmpAgentList cal
		ON cal.wAgentCodeIn = eac.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp AS cat
		ON cat.wCode = eac.wContactCategory
			AND cat.wType = 'AG_CON_CAT'
	LEFT JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wCode = eac.wContactMethod
			AND mlu.wType = 'AG_CON_METH'
	LEFT JOIN RollsMary.dbo.mUsr AS uUpd
		ON eac.wUpdBy = uUpd.RowID
	WHERE eac.wContactDateTime BETWEEN @pFmDate AND @pToDate
	
    ---------------------------------------------------------------------------
	-- MD接觸
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFmDate;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTran
	AS (
		SELECT RowID,
			wCompNo,
			wTranNo,
			wAgentCodeIn
		FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
	
		UNION ALL
	
		SELECT RowID,
			wCompNo,
			wTranNo,
			wAgentCodeIn
		FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
	)
	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wCategoryType,
		wDate,
		wStartDateTime,
		wEndDateTime
		)
	SELECT 
		mdcn.RowID,
		'eMDContactNotes',
		cal.wAgentCodeIn,
		'CONTACT',
		mdcn.wUpdDt,
		mdcn.wUpdDt,
		mdcn.wUpdDt
	FROM cteAllRollTran AS rt
	INNER JOIN RollsMary.dbo.mCompany mc
		on mc.wCompNo = rt.wCompNo
	INNER JOIN RollsMary.dbo.eMDContactNotes AS mdcn
		ON rt.wTranNo = mdcn.wRollTranNo
	INNER JOIN #sTmpAgentList cal
		ON cal.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr AS uUpd
		ON uUpd.RowID = mdcn.wOnSiteContactBy
	LEFT JOIN RollsMary.dbo.mUsr AS uFlw
		ON uFlw.RowID = mdcn.wFollowBy
	WHERE mdcn.wUpdDt BETWEEN @pFmDate AND @pToDate

    ---------------------------------------------------------------------------
    -- 送禮
    BEGIN
        SELECT
            wDeptCode = wCode,
            wDeptName = wCName
        INTO #tDepartment
        FROM RollsMary.dbo.mDepartment
        WHERE wIsRealDept = 'Y' AND NULLIF(wUserLineGrp, '') IS NULL AND wActive = 'A';

        WITH tGift AS (
            SELECT
                wTableRid = g.RowID,
                wTableName = 'eGift',
                wAgentCodeIn = g.wReqAgentCodeIn,
                g.wDate,
                wCounter = sc.wName,
                wDepartment = dep.wDeptName,
                g.wRecipient,
                wRegionCd = region.wCode,
                g.wRemark,
                g.wIsReceived,
                wGiftType = CONCAT(gType.wTitle, CASE WHEN NULLIF(gSType.wTitle, '') IS NULL THEN NULL ELSE (' - ' + gSType.wTitle) END)
            FROM CRM.dbo.eGift AS g
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = g.wReqAgentCodeIn
            INNER JOIN CRM.dbo.mServiceCounter AS sc ON sc.RowID = g.wReqCounterRid
            LEFT JOIN RollsMary.dbo.mCompany AS c ON c.wCompNo = g.wCompNo
            LEFT JOIN RollsMary.dbo.mLookUp AS region ON region.wTitle = c.wLocationGrp AND region.wType = 'CRM_REGION_MAP'
            LEFT JOIN CRM.dbo.mLookUp AS gType ON gType.wCode = g.wType AND gType.wLangCd = 'zh-TW' AND gType.wType = 'GIFT_TYPE'
            LEFT JOIN CRM.dbo.mLookUp AS gSType ON gSType.wCode = g.wSubType AND gSType.wParentCode = g.wType AND gSType.wLangCd = 'zh-TW' AND gSType.wType = 'GIFT_SUB_TYPE'
            LEFT JOIN #tDepartment AS dep ON dep.wDeptCode = g.wReqDeptCd
            WHERE g.wStatus = 'A' AND g.wDate BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime        
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'CONTACT',      
            wData = wDate,
            wStartDateTime = wDate,
            wEndDateTime = wDate        
        FROM tGift
        
        IF OBJECT_ID('tempdb..#tDepartment') IS NOT NULL
            DROP TABLE #tDepartment;
    END;

    -- COMPLAIN
    BEGIN
        WITH tComplaint AS (
            SELECT
                wTableRid = ec.RowID,
                wTableName = 'eComplaint',
                wAgentCodeIn = ec.wAgentCodeIn,
                ec.wRefNo,
                wDateTime = ec.wTranDt,
                ec.wComplainantName, -- 投訴人
                ec.wComplainLocation, -- 投訴地點
                ec.wComplaintStatus, -- 投訴狀態
                wRegionCd = region.wCode
            FROM CRM.dbo.eComplaint AS ec
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = ec.wAgentCodeIn
            LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ec.wComplainCompNo
            LEFT JOIN RollsMary.dbo.mLookUp AS region ON region.wTitle = mc.wLocationGrp AND region.wType = 'CRM_REGION_MAP'
            WHERE wComplaintStatus != 'CANCEL' AND wTranDt BETWEEN @pFmDate AND @pToDate
        )
        
		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'COMPLAIN',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = NULL
        FROM tComplaint
        
        IF OBJECT_ID('tempdb..#tComplaint') IS NOT NULL
            DROP TABLE #tComplaint;
    END;

    --------------------------------------------------------------------------
    -- Booking
    -- 酒店
    BEGIN
        WITH tHotelResult AS (
            SELECT
                wTableRid = br.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wHotelName = h.wName, -- 酒店名稱
                wDate = CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END, -- 日程
                wStartDateTime = br.wStartDate, -- 開始日期
                wEndDateTime = br.wEndtDate, -- 結束日期
                wCustomer = STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd
                                   INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
                                   WHERE pd.wRoomBookingRid = br.RowID AND pd.wStatus = 'A'
                                   GROUP BY p.wCName -- 去重名
                                   FOR XML PATH('')), 1, 1, N''),
                wBookingStatus = br.wBookingStatus,
                wRegionCd = h.wRegion
            FROM CRM.dbo.eBookingRoom AS br
            INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID AND hci.wStatus = 'A'
            INNER JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid
            LEFT JOIN (SELECT wMap = 1 UNION SELECT wMap = 2) AS map ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
            WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND br.wEndtDate != '0001-01-01'
	            AND (CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END) BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
        SELECT
            wTableRid =  wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
                     wDate = wDate,
            wStartDateTime = FORMAT(wStartDateTime, 'yyyy-MM-dd 16:00:00'), -- 每條record都包含【開始入住日期】,
            wEndDateTime = FORMAT(wEndDateTime, 'yyyy-MM-dd 12:00:00') -- 最後一天記錄【退房】才包含【退房日期】，其他都是NULL         
		FROM tHotelResult

        IF OBJECT_ID('tempdb..#tHotelResult') IS NOT NULL
            DROP TABLE #tHotelResult;
    END;

    -- 機票
    BEGIN
        WITH tAirTicket AS (
            SELECT
                wTableRid = air.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = b.wReqAgentCodeIn,
                wRouteTitle = CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE '->' END, aa.wCName),
                wDate = CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE), -- 日程(起飛日期和到達日期不是同一天，第一天是起飛日期，第二天是到達日期)
                wStartDateTime = CAST(rout.wTakeOffDt AS DATETIME2(0)), -- 起飛時間
                wEndDateTime = CAST(rout.wArrivalDt AS DATETIME2(0)), -- 抵達時間
                wBookingStatus = pd.wPassengerBookingStatus,
                wCustomer = p.wCName,
                wRegionCd = CONCAT(da.wCity, ',', aa.wCity)
            FROM CRM.dbo.eBookingAirTicket AS air
            INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A'
            INNER JOIN CRM.dbo.eBooking AS b ON b.RowID = pd.wBookingRid
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = b.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout ON  rout.wTypeRid = pd.RowID AND rout.wType = 'PASSENGER' AND rout.wStatus = 'A'
            LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
            LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
            LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
            LEFT JOIN (SELECT wMap = 1 UNION SELECT 2) AS map ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
            WHERE air.wStatus = 'A'
                AND pd.wPassengerBookingStatus NOT IN ('CL', 'UQ', 'RF')
                AND pd.RowID IS NOT NULL
                AND CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE) BETWEEN @pFmDate AND @pToDate
        )
        
        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,         
            wDate,
            wStartDateTime,
            wEndDateTime
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
            wDate = wDate,
            wStartDateTime = wStartDateTime,
            wEndDateTime = CASE WHEN wDate = CAST(wEndDateTime AS DATE) THEN wEndDateTime ELSE NULL END
        FROM tAirTicket
    END;

    -- 直升機
    BEGIN
        SELECT 
            mr.RowID,
            wRouteTitle = CONCAT(luFrom.wTitle, CASE WHEN mr.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
        INTO #tHeliRoute
        FROM CRM.dbo.mRoute AS mr
        INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = mr.wRouteFrom AND luFrom.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND luFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
        INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = mr.wRouteTo AND luTo.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND luTo.wType = 'HELICOPTER_ROUTE_LOCATION';

        WITH tHeliResult AS (
            SELECT
                wTableRid = heli.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wIsCharteredFlight = heli.wIsCharteredFlight,
                wDateTime = CAST(heli.wDepartDt AS DATETIME2(0)),
                wRouteTitle = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN hr.wRouteTitle ELSE pr.wRouteTitle END,
                wCustomer = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN
	                                STUFF((SELECT CONCAT(',', p.wCName)
			                               FROM CRM.dbo.ePassengerDetails AS spd
			                               INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = spd.wPersonRid AND spd.wStatus = 'A'
                                           WHERE spd.wBookingRid = heli.wBookingRid
                                           GROUP BY p.wCName
			                               FOR XML PATH('')), 1, 1, N'')
                                 ELSE rp.wCName
                            END,
                wBookingStatus = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END
            FROM CRM.dbo.eBookingHeli AS heli
            INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = heli.wBookingRid
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            LEFT JOIN CRM.dbo.ePassengerDetails AS rpd ON heli.wIsCharteredFlight != 'Y' AND rpd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
            LEFT JOIN CRM.dbo.mPerson AS rp ON rp.RowID = rpd.wPersonRid
            LEFT JOIN #tHeliRoute AS hr ON hr.RowID = heli.wRouteRid	-- 大單航線
            LEFT JOIN #tHeliRoute AS pr ON pr.RowID = rpd.wRouteRid	-- 小單航線
            WHERE (CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END) NOT IN ('CL', 'UQ', 'RF')AND heli.wDepartDt BETWEEN @pFmDate AND @pToDate
        )

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
		SELECT 
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = wDateTime
		FROM tHeliResult

        IF OBJECT_ID('tempdb..#tHeliRoute') IS NOT NULL
            DROP TABLE #tHeliRoute;
	END;

	-- 船務
	BEGIN
        WITH tFerryRoute AS (
            SELECT 
                RowId = r.RowID,
                wTitle = CONCAT(luFrom.wTitle, CASE WHEN r.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
            FROM CRM.dbo.mRoute AS r
            INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = r.wRouteFrom AND luFrom.wLangCd = 'zh-TW' AND r.wVehicle = 'FERRY' AND luFrom.wType = 'FERRY_ROUTE_LOCATION'
            INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = r.wRouteTo AND luTo.wLangCd = 'zh-TW' AND r.wVehicle = 'FERRY' AND luTo.wType = 'FERRY_ROUTE_LOCATION'
        ),
        tFerryResult AS (
            SELECT
                wTableRid = bf.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wDateTime = CAST(bf.wDepartDt AS DATETIME2(0)), -- 航班時間
                wRouteTitle = fr.wTitle, -- 航線
                wQuantity = bf.wQuantity, -- 票數（人數）,
                wBookingStatus = bf.wBookingStatus
		    FROM CRM.dbo.eBookingFerry AS bf
		    INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = bf.wBookingRid
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = eb.wReqAgentCodeIn
		    LEFT JOIN tFerryRoute AS fr ON fr.RowID = bf.wRouteRid
		    WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND bf.wDepartDt BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = wDateTime
		FROM tFerryResult
	END;

	-- LIMO
	BEGIN

		-- Get eLimoOrder
		SELECT 
			elo.RowID, elo.wAgentCodeIn, elo.wEndDate, elo.wServiceTime, elo.wNumPassengers, elo.wPassengerLst, elo.wDomainCd, elo.wStatus
		INTO #sLimoOrder
		FROM RollsMary.dbo.eLimoOrder AS elo WITH (NOLOCK) 
		WHERE elo.wServiceTime BETWEEN @pFmDate AND @pToDate
			AND elo.wStatus NOT IN ('CANCELLED','FAILED')

		-- Get eLimoRoute
		CREATE TABLE #tempLIMORoute (
			RowID					BIGINT,
			wCheckpointTitle		NVARCHAR(100),
			wArrivedSeqNo			int,
			wRoute					NVARCHAR(4000)
		)

		INSERT INTO #tempLIMORoute
		(
			RowID,
			wCheckpointTitle,
			wArrivedSeqNo,
			wRoute
		)
		SELECT elo.RowID,
			elods.wCheckpointTitle,
			elods.wArrivedSeqNo,
			'' AS wRoute
		FROM #sTmpAgentList AS a
		INNER JOIN #sLimoOrder AS elo ON a.wAgentCodeIn = elo.wAgentCodeIn
		INNER JOIN RollsMary.dbo.eLimoOrderDtl AS elods ON elods.wLimoOrderRid = elo.RowID
		Order by RowID, wArrivedSeqNo
	
		SELECT @count = count(1) FROM #tempLIMORoute trt

		IF (@count > 0)
		BEGIN 

			;WITH cteLimoRoute
			AS
			(
				-- Anchor member definition
				SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(500), e.wCheckpointTitle) AS wRoute
				FROM dbo.#tempLIMORoute AS e
				WHERE e.wArrivedSeqNo=1
				UNION ALL
				---- Recursive member definition
				SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(500), CONCAT(lr.wRoute,' > ',e.wCheckpointTitle)) AS wRoute
				FROM dbo.#tempLIMORoute AS e
				INNER JOIN cteLimoRoute AS lr ON e.RowID=lr.RowID AND e.wArrivedSeqNo=lr.wArrivedSeqNo + 1
			)
			,cteLimoRouteUpdate AS (
				SELECT rn.wRowID, 1 AS wArrivedSeqNo, rn.wRoute 
				FROM
					(SELECT (ROW_NUMBER() OVER (PARTITION BY e.RowID ORDER BY e.wArrivedSeqNo DESC)) AS wRowNum, e.ROWID AS wRowID, e.wRoute
					 FROM cteLimoRoute e) AS rn
				WHERE rn.wRowNum=1
			)
			UPDATE tlr
				SET tlr.wRoute = rupd.wRoute
				FROM cteLimoRouteUpdate rupd
				INNER JOIN #tempLIMORoute tlr ON tlr.RowID = rupd.wRowID AND tlr.wArrivedSeqNo = 1

			/*
				DECLARE @merge_cursor_limo CURSOR
				DECLARE @curRowID BIGINT
				DECLARE @curRoute NVARCHAR(4000) = ''
				SET @merge_cursor_limo = CURSOR FAST_FORWARD FOR SELECT tr.RowID FROM #tempLIMORoute tr
				
				OPEN @merge_cursor_limo
				
				FETCH NEXT FROM @merge_cursor_limo INTO @curRowID
				
				WHILE @@FETCH_STATUS = 0
				BEGIN
					SELECT @curRoute = CASE WHEN r.wArrivedSeqNo = 1 THEN r.wCheckpointTitle ELSE CONCAT(@curRoute,' > ',r.wCheckpointTitle) END
					FROM #tempLIMORoute r
					WHERE r.RowID = @curRowID

					UPDATE tlr
					SET tlr.wRoute = @curRoute
					FROM #tempLIMORoute tlr
					WHERE tlr.RowID = @curRowID
						AND tlr.wArrivedSeqNo = 1
			
					FETCH NEXT FROM @merge_cursor_limo INTO @curRowID
				END
				
				CLOSE @merge_cursor_limo 
				DEALLOCATE @merge_cursor_limo 
			*/
		END 

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
		SELECT elo.RowID,
			'eLimoOrder',
			a.wAgentCodeIn,
			'BOOKING',
			elo.wServiceTime,
			elo.wServiceTime,
			elo.wEndDate
		FROM #sTmpAgentList AS a
		INNER JOIN #sLimoOrder elo ON a.wAgentCodeIn = elo.wAgentCodeIn
		INNER JOIN #tempLIMORoute AS elod ON elod.RowID = elo.RowID AND elod.wArrivedSeqNo = 1
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eLimoOrder'
				AND elo.RowID = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

	END
    
	--餐廳
	BEGIN
        WITH tRestaurantResult AS (
            SELECT
                wTableRid = br.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wRestaurantName = r.wName, -- 餐廳名字
                wDateTime = CAST(br.wBookingDt AS DATETIME2(0)), -- 預約時間
                wQuantity = br.wNoOfPpl,   -- 客人數量
                wBooker = br.wReserveName, -- 預約人
                wBookingStatus = br.wBookingStatus,
                wRegionCd = r.wRegion
            FROM CRM.dbo.eBookingRestaurant AS br
            INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            LEFT JOIN CRM.dbo.mRestaurant AS r ON r.RowID = br.wRestaurantRid
            WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND br.wBookingDt BETWEEN @pFmDate AND @pToDate
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
		SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = wDateTime
		FROM tRestaurantResult
	END;

    -- 流動登機
    BEGIN
        WITH tCheckInResult AS (
            SELECT
                wTableRid = ci.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wRouteTitle = NULLIF(CONCAT(da.wCName, '->', aa.wCName), '->'),
                wDateTime = CAST(ci.wArrivalTimeToG15nG16 AS DATETIME2(0)),
                wCustomer = STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd
			                       LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
                                   WHERE pd.wBookingRid = ci.wBookingRid
                                   GROUP BY p.wCName
                                   FOR XML PATH('')), 1, 1, N''),
                ci.wBookingStatus,
                wRegionCd = CONCAT(da.wCity, ',', aa.wCity)
            FROM CRM.dbo.eBookingCheckInService AS ci
            INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ci.wBookingRid AND ci.wStatus = 'A'
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = ci.wDepartAirport
            LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = ci.wDestination
            WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND ci.wArrivalTimeToG15nG16 BETWEEN @pFmDate AND @pToDate
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
		SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = NULL
        FROM tCheckInResult
	END;

    --機場貴賓服務
    BEGIN
        WITH tPickupResult AS (
            SELECT
                wTableRid = pu.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wRouteTitle = NULLIF(CONCAT(da.wCName, '->', aa.wCName), '->'),
                wDateTime = CAST(pu.wApplyDt AS DATETIME2(0)),
                wServiceType = pu.wServiceType,
                wCustomer = STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd 
                                   LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
                                   WHERE pd.wBookingRid = pu.wBookingRid
                                   GROUP BY p.wCName
                                   FOR XML PATH('')), 1, 1, N''),
                pu.wBookingStatus,
                wRegionCd = CONCAT(da.wCity, ',', aa.wCity)
            FROM CRM.dbo.eBookingPickUpService AS pu
            INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pu.wBookingRid
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = pu.wDepartAirport
            LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = pu.wDestination
            WHERE pu.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND pu.wApplyDt BETWEEN @pFmDate AND @pToDate
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = NULL
        FROM tPickupResult
	END;
    
	--警察開路
	BEGIN
		WITH tLeadResult AS (
            SELECT
                wTableRid = lead.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wDateTime = CAST(lead.wStartDt AS DATETIME2(0)),
                wRegion = region.wTitle,
                wQuantity = lead.wNoofPolice,
                wBookingStatus = lead.wBookingStatus,
                wRegionCd = lead.wRegion
            FROM CRM.dbo.eBookingLeading AS lead
            INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = lead.wBookingRid AND lead.wStatus = 'A' AND lead.wStartDt != '0001-01-01'
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'REGION' AND region.wCode = lead.wRegion
            WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND lead.wStartDt BETWEEN @pFmDate AND @pToDate
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
        SELECT 
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = NULL
        FROM tLeadResult
	END;
    
	--導遊
	BEGIN
		WITH tTourResult AS (
            SELECT
                wTableRid = tg.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wStartDateTime = CAST(tg.wStartDt AS DATETIME2(0)),
                wEndDateTime = CAST(tg.wEndtDt AS DATETIME2(0)),
                wRegion = region.wTitle,
                wCustomer = STUFF(( SELECT CONCAT(',', p.wCName)
                                    FROM CRM.dbo.ePassengerDetails AS pd
			                        INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
                                    WHERE pd.wBookingRid = tg.wBookingRid
                                    GROUP BY p.wCName
                                    FOR XML PATH('')), 1, 1, N''),
                tg.wBookingStatus,
                wRegionCd = tg.wRegion
            FROM CRM.dbo.eBookingTourGuide AS tg
            INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = tg.wBookingRid AND tg.wStartDt != '0001-01-01' AND tg.wEndtDt != '0001-01-01'
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'REGION' AND region.wCode = tg.wRegion
            WHERE tg.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND tg.wStartDt BETWEEN @pFmDate AND @pToDate
		)

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
        SELECT 
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'BOOKING',
            wDate = CAST(wStartDateTime AS DATE),
            wStartDateTime = wStartDateTime,
            wEndDateTime = wEndDateTime
        FROM tTourResult
	END;

	--約會
    BEGIN
        WITH tDepartment AS (
            SELECT DISTINCT
                wDeptCode = wCode,
                wDeptName = wCName
            FROM RollsMary.dbo.mDepartment
            WHERE wIsRealDept = 'Y' AND NULLIF(wUserLineGrp, '') IS NULL AND wActive = 'A'
		),
        tContactResult AS (
            SELECT
                wTableRid = ct.RowID,
                wTableName = 'eContactTran',
                wAgentCodeIn = ctp.wAgentCodeIn,
                wCategoryType = lu.wTitle,
                wDeptName = dep.wDeptName,
                wContactTitle = ct.wContactTypeName,
                wLocation = ct.wLocation,
                wDateTime = DATEADD(DAY, b.number, ct.wDateFrom),
                wStartDateTime = CAST(ct.wDateFrom AS DATETIME2(0)),
                wEndDateTime = CAST(ct.wDateTo AS DATETIME2(0)),
                wQuantity = (SELECT COUNT(1) FROM CRM.dbo.eContactTranUsr WHERE wContactTranRid  = ct.RowID),
                wTranUsr = STUFF((SELECT CONCAT(',', ctu.wCName)
							                FROM (
								                SELECT DISTINCT u.wCName
								                FROM CRM.dbo.eContactTranUsr AS ctu
								                LEFT JOIN RollsMary.dbo.mUsr AS u ON u.RowID = ctu.wUsrRid
								                WHERE ctu.wContactTranRid  = ct.RowID AND ctu.wStatus = 'A'
							                ) AS ctu
							                FOR XML PATH('')), 1, 1, N''),
                wBookingStatus = ct.wContactStatus
            FROM CRM.dbo.eContactTran AS ct
            INNER JOIN (SELECT number FROM master.dbo.spt_values WHERE type = 'P' AND number >= 0) AS b ON CAST(DATEADD(DAY, b.number, ct.wDateFrom) AS DATE) <= ct.wDateTo
            LEFT JOIN CRM.dbo.eContactTranParticipant AS ctp ON ctp.wContactTranRid = ct.RowID
            LEFT JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = ctp.wAgentCodeIn
            LEFT JOIN tDepartment AS dep ON dep.wDeptCode = ct.wDeptCd
            LEFT JOIN CRM.dbo.mLookUp AS lu ON lu.wCode = ct.wCategoryCd AND lu.wType = 'CONTACT_CATEGORY' AND lu.wLangCd = 'zh-TW'
            WHERE ct.wContactStatus IN ('FINISHED', 'INPROGRESS', 'PENDING')
                AND DATEADD(DAY, b.number, ct.wDateFrom) BETWEEN @pFmDate AND @pToDate
                AND a.wAgentCodeIn IS NOT NULL
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
		SELECT 
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'CONTACT',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wStartDateTime,
            wEndDateTime = wEndDateTime
        FROM tContactResult
	END;
    
	-- 需求
    BEGIN
        WITH tAdviceStatus AS (
            SELECT
                wCode,
                wTitle
            FROM CRM.dbo.mLookUp
            WHERE wLangCd = 'zh-TW' AND wType = 'ADVICE_STATUS'
        ),
        tAdviceType AS (
            SELECT
                wCode,
                wTitle
            FROM CRM.dbo.mLookUp
            WHERE wLangCd = 'zh-TW' AND wType = 'ADVICE_TYPE'
        ),
        tAdviceResult AS (
            SELECT
                wTableRid = ea.RowID,
                wTableName = 'eAdvice',
                wAgentCodeIn = ea.wAgentCodeIn,
                ea.wDate,
                wCategoryType = tat.wTitle,
                ea.wContent,
                wAdviceStatus,
                wRemark = ea.wAim
            FROM CRM.dbo.eAdvice AS ea
            INNER JOIN #sTmpAgentList AS a ON a.wAgentCodeIn = ea.wAgentCodeIn
            LEFT JOIN tAdviceStatus AS tas ON tas.wCode = ea.wAdviceStatus
            LEFT JOIN tAdviceType AS tat ON tat.wCode = ea.wType
            WHERE ea.wAdviceStatus NOT IN ('CANCEL', 'REJECT')
                AND ea.wType = '02' -- 需求部份only
                AND ea.wDate BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wCategoryType,
            wDate,
            wStartDateTime,
            wEndDateTime
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wCategoryType = 'REQUEST',
            wData = wDate,
            wStartDateTime = wDate,
            wEndDateTime = NULL
        FROM tAdviceResult
    END;

	
	--------------------------------------------------------------------------
	-- CUSTOM_ACTIVITY 
	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wCategoryType,
		wDate,
		wStartDateTime,
		wEndDateTime
		)
	SELECT 
		etca.RowID,
		'eTripCustomActivity',
		cal.wAgentCodeIn,
		'CUSTOM_ACTIVITY',
		eaa.wStartDateTime,
		eaa.wStartDateTime,
		eaa.wEndDateTime
	FROM RollsMary.dbo.eTripCustomActivity etca
	INNER JOIN RollsMary.dbo.eAgentActivities eaa
		ON eaa.wTableName = 'eTripCustomActivity'
			AND eaa.wTableRid = etca.RowID
	INNER JOIN #sTmpAgentList cal
		ON cal.wAgentCodeIn = eaa.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wType = 'EXP_CATE_TYPE'
			AND mlu.wCode = eaa.wExpCategory
	WHERE eaa.wStartDateTime BETWEEN @pFmDate AND @pToDate
		AND eaa.wStatus = 'A';

	--2018-01-31加上trip的日期 
	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wCategoryType,
		wDate,
		wStartDateTime,
		wEndDateTime
		)
	SELECT   
		wTripRid = et.RowID,	
		wTableName = 'eTrip',
       	stal.wAgentCodeIn,
        wCategoryType = 'eTrip',
        wDate = stdl.wDate,
        wStartDateTime = et.wStartDateTime,
        wEndDateTime = ISNULL(et.wEndDateTime, et.wStartDateTime) 
	FROM RollsMary.dbo.eTrip et
	INNER JOIN #sTmpAgentList stal
		ON stal.wAgentCodeIn = et.wAgentCodeIn
	INNER JOIN @sTmpDateList stdl
			ON stdl.wDate BETWEEN CAST(et.wStartDateTime AS DATE) AND CAST(ISNULL(et.wEndDateTime, et.wStartDateTime) AS DATE);


	INSERT INTO #sHasRtnTable(wDataType,wDate,wAgentCodeIn)
	SELECT 
		'AgentList' AS wDataType ,
		srt.wDate,
        srt.wAgentCodeIn
        
    FROM #sRtnTable AS srt
	GROUP BY srt.wAgentCodeIn, SRT.wDate;

	INSERT INTO #sHasRtnTable(wDataType,wDate,wHasActivityAgentCount)
	SELECT 'Group' AS wDataType,  srt.wDate,  COUNT(*) AS wHasActivityAgentCount
	 FROM #sHasRtnTable  AS srt
	 WHERE srt.wDataType = 'AgentList'
	 GROUP BY srt.wDate

	 SELECT *  FROM #sHasRtnTable ORDER BY wDataType DESC,wDate;
	
	--------------------------------------------------------------------------
   IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
        DROP TABLE #sRtnTable;
	IF OBJECT_ID('tempdb..#sHasRtnTable') IS NOT NULL
        DROP TABLE #sHasRtnTable;
	IF OBJECT_ID('tempdb..#tHotelResult') IS NOT NULL
            DROP TABLE #tHotelResult;
    IF OBJECT_ID('tempdb..#tHeliRoute') IS NOT NULL
        DROP TABLE #tHeliRoute;
    IF OBJECT_ID('tempdb..#tDepartment') IS NOT NULL
        DROP TABLE #tDepartment;
    IF OBJECT_ID('tempdb..#tComplaint') IS NOT NULL
        DROP TABLE #tComplaint;
	IF OBJECT_ID('tempdb..#tempRollTran') IS NOT NULL
        DROP TABLE #tempRollTran;
	IF OBJECT_ID('tempdb..#sRelateCustWLTranRidList') IS NOT NULL
        DROP TABLE #sRelateCustWLTranRidList;
	IF OBJECT_ID('tempdb..#sTempCustWinLossList') IS NOT NULL	
		DROP TABLE #sTempCustWinLossList;
	IF  OBJECT_ID('tempdb..#sCustWinLossRemark') IS NOT NULL
		DROP TABLE #sCustWinLossRemark;
    IF  OBJECT_ID('tempdb..#sCustWinLossRemarkCapital') IS NOT NULL
		DROP TABLE #sCustWinLossRemarkCapital;
	IF OBJECT_ID('tempdb..#sCustWinLossRemarkLeave') IS NOT NULL
		DROP TABLE #sCustWinLossRemarkLeave;
    IF OBJECT_ID('tempdb..#sLimoOrder') IS NOT NULL
        DROP TABLE #sLimoOrder;
    IF OBJECT_ID('tempdb..#tempLIMORoute') IS NOT NULL
        DROP TABLE #tempLIMORoute;
    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
        DROP TABLE #sTmpAgentList;
	
END






GO
