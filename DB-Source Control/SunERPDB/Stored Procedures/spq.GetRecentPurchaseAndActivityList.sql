SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRecentPurchaseAndActivityList]
	@pAgentCodeIn	VARCHAR(14) = '',
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pPitDate		DATE

	/*
	版面: 顯示禮遇清單
	OP: 35995 PitPad 客人有最近禮遇和訂務popup (訂務及送禮部分)
	exec [spq].[GetRecentPurchaseAndActivityList] '2600023135', 10, '1000000001', ''
	*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
		@sCompNo INT = @pCompNo,
		@sCageCodeIn VARCHAR(14) = @pCageCodeIn,
		@sNowDate DATE= dbo.fnUTC8Now(),
		@sPitDate DATE = @pPitDate,
		@sCurShiftEndDT			DATETIME2(7)

	SET @sCurShiftEndDT = dbo.fnShiftCurrEndDT();

	--如果冇入@pPitDate, 拎現更
	IF @sPitDate = ''
	BEGIN
		SELECT 
			@sPitDate = PitDate
		FROM dbo.PitShift ps
		WHERE 
			ps.CompNo = @sCompNo
			AND ps.CageCodeIn = @sCageCodeIn
			AND ((ps.EndDT = @sCurShiftEndDT)
			OR (ps.PitDate = @sPitDate AND @sPitDate <> ''))
	END

	/*
	DECLARE @sResult TABLE (
			AgentCodeIn VARCHAR(14) ,
			AgentCodeDisplay NVARCHAR(50), -- added on 25/03/2020
			RecType VARCHAR(10),
			CompNo		INT,
			CompCName	NVARCHAR(30),
			Remarks NVARCHAR(500),
			Title NVARCHAR(100),
			SubTitle NVARCHAR(200)
	)
	*/	CREATE TABLE #sResult (		AgentCodeIn VARCHAR(14) ,
		RecType VARCHAR(10),
		CompNo		INT,
		CompCName	NVARCHAR(30),
		Remarks NVARCHAR(500),
		Title NVARCHAR(100),
		SubTitle NVARCHAR(200)	)	--有客人已經訂了貨物, 在進場的場館內已到貨
	;WITH ctePurchaseList AS (
		SELECT 
			DISTINCT
			ep.wAgentCodeIn AS AgentCodeIn,
			'Purchase' AS RecType,
			ms.wRollexCompNo AS CompNo,
			mc.wCName AS CompCName,
			ep.wRemarks AS Remarks,
			N'存貨未取 | ' + mc.wCName AS Title,
			N'備註: ' + ep.wRemarks AS SubTitle,
			ep.wCrtDt
		FROM CRM.dbo.eStockInventory es
		INNER JOIN CRM.dbo.ePurchase ep ON es.wPurchaseRid =ep.RowID
		INNER JOIN CRM.dbo.mWarehouse mw ON ep.wInWarehouseRid =mw.RowID
		INNER JOIN CRM.dbo.mServiceCounter ms ON ms.RowID=mw.wCounterRid
		INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = @sCompNo
		WHERE 
			ep.wAgentCodeIn = @sAgentCodeIn 
			AND	ms.wRollexCompNo = @sCompNo 
			AND	ep.wPurchaseStatus = 'COMPLETE' --現存倉庫
	)
	INSERT INTO #sResult 
	( 
		AgentCodeIn ,
	    RecType ,
	    CompNo ,
	    CompCName ,
	    Remarks ,
	    Title ,
	    SubTitle 
	)
	SELECT 
		cpl.AgentCodeIn,
        cpl.RecType,
        cpl.CompNo,
        cpl.CompCName,
        cpl.Remarks,
        cpl.Title,
        cpl.SubTitle
	FROM ctePurchaseList cpl
	ORDER BY cpl.wCrtDt DESC
    	
	
	--有任何訂務 狀態是在 "處理中" / "進行中" (可以用行程內訂務的狀態)
	INSERT INTO #sResult
	( 
		AgentCodeIn ,
	    RecType ,
	    CompNo ,
	    CompCName ,
	    Remarks ,
	    Title ,
	    SubTitle 
	)
	SELECT 
		aa.AgentCodeIn ,
		'Activity',
		0,
		'',
		'',
		aa.Title,
		aa.SubTitle
	FROM SUNERP_Warehouse.dbo.AgentActivity aa
	WHERE 
		aa.AgentCodeIn = @sAgentCodeIn
		AND aa.ActivityType = 'BOOKING' 
		AND aa.ShowStatus = 'INPROGRESS'
	ORDER BY  aa.CrtTimestamp DESC
    

	--送禮/特批管理 開場的那一天內 "00:00 開始 到現在 (用禮遇日期)"
	INSERT INTO #sResult
	( 
		AgentCodeIn ,
	    RecType ,
	    CompNo ,
	    CompCName ,
	    Remarks ,
	    Title ,
	    SubTitle 
	)
	SELECT 
		DISTINCT
		gt.wReqAgentCodeIn,
		'Gift',
		gt.wCompNo,
		mc.wCName,
		gt.wRemark, -- updated on 25/03/2020 ,  #OP 36931  最近訂務及禮遇內容優化
		CONVERT([varchar](10), gt.wUpdDt, 23) + ' ' + 
		RIGHT('0' + CONVERT([varchar](2), DATEPART(HOUR, gt.wUpdDt)), 2) + ':' +
		RIGHT('0' + CONVERT([varchar](2), DATEPART(MINUTE, gt.wUpdDt)), 2) + ' | ' + gt.wReqDeptCd,
		mlu.wTitle + ' | ' + CAST(gt.wAmount AS VARCHAR(30)) + gt.wCurrCode
	FROM CRM.dbo.eGift gt
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = @sCompNo
	INNER JOIN dbo.PitTran pt ON pt.AgentCodeIn = gt.wReqAgentCodeIn
	LEFT JOIN CRM.dbo.mLookUp mlu ON mlu.wCode = gt.wSubType AND mlu.wType = 'GIFT_SUB_TYPE' AND mlu.wLangCd = 'zh-tw'
	WHERE 
		gt.wReqAgentCodeIn = @sAgentCodeIn
		AND gt.wStatus = 'A'
		AND gt.wType = '02'
		AND gt.wDate BETWEEN @sPitDate AND ISNULL(pt.CheckOutPitDate, @sNowDate)  -- 如果未離場用@sNow
		AND	gt.wCompNo = @sCompNo -- added on 13/02/2020
		AND gt.wCageCodeIn = @sCageCodeIn  -- added on 13/02/2020

	SELECT 
		AgentCodeIn ,
		ISNULL( ma.wAgentCode_Display, N'') AS AgentCodeDisplay, -- added on 25/03/2020,  #OP 36931  最近訂務及禮遇內容優化
        RecType ,
        CompNo ,
        CompCName ,
        Remarks ,
        Title ,
        ISNULL(SubTitle , '') AS SubTitle
	FROM #sResult sr
	LEFT JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = sr.AgentCodeIn
	ORDER BY RecType
		   
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL 
		DROP TABLE #sResult
END;

GO
