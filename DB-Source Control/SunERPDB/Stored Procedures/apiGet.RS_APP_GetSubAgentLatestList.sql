SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[RS_APP_GetSubAgentLatestList]
(	
	/*
		Finance App
		 4.4 Get Sub Agent Latest List 下線管理-下線管理列表 [依類型]
	*/
	/*
		exec apiGet.Finance_GetSubAgentLatestList '10000000015857', '', 'PN', '', 'All',''

		exec apiGet.Finance_GetSubAgentLatestList '1000010180', '', 'WL', '', ''
		exec apiGet.Finance_GetSubAgentLatestList '1000010180', 'HKD', 'I', ''
		exec apiGet.Finance_GetSubAgentLatestList '1000010180', '', 'WL',@pType = ''
		
		-- Date: 2016-04-07 
		--  IF (I: 借貸,	O: 營運,	 F: 海外, 	R: 轉碼) 
				係LOGIN ACCT ge 下線 ge 下線..
			else 
				LOGIN ACCT ge 下線 (直屬下線[不包括自己,即指下一層ONLY])
		-----------------------------------------------------------------
		
	*/
	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3) = '',	-- 不輸入顯示所有
    @pShowType		VARCHAR(5) = '',-- 顯示類型 I: 借貸, P: 罰息,  PO: 罰息(營運), PF: 罰息(海外), O: 營運, F: 海外, R: 轉碼, WL: 上下數, PS: 共通積分, PN: 永利積分, C:佣金 , IOF = 借貸 + 營運 + 海外
	@pType          VARCHAR(3)=''       --2018-05-31 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型	
	
	--@pLocationGrp	VARCHAR(15) = '',
	--@pSearchKey		NVARCHAR(100)='',
	--@pAppType VARCHAR(20)=''
						----2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)		
)
AS
BEGIN
	SET NOCOUNT ON;
	--SET @pSearchKey = replace(isnull(@pSearchKey,''), ' ', '')
	--SET @pCurrCode =isnull(@pCurrCode,'')

    -- FOR DBML
	
	
	--SELECT
	--	wAgentCode_up	= CAST('' AS NVARCHAR(20)), 
	--	wAgentCodeDisplay_up = CAST('' AS NVARCHAR(40)), 
	--	wAgentCodeIn_up	= CAST('' AS VARCHAR(14)), 
	--	wAgentCName_up	= CAST('' AS NVARCHAR(50)),
	--	wAgentLevel_up	= CAST(0 AS INT),	
		
	--	-- 直屬上線
	--	wUpLvlAgentCode   = CAST('' AS NVARCHAR(20)), 
	--	wUpLvlAgentCodeDisplay  = CAST('' AS NVARCHAR(40)), 
	--	wUpLvlAgentCodeIn = CAST('' AS VARCHAR(14)), 
	--	wUpLvlAgentCName  = CAST('' AS NVARCHAR(50)),
	--	wUpLvlAgentLevel  = CAST(0 AS INT),

	--	wAgentCodeIn	= CAST('' AS VARCHAR(14)), 
	--	wAgentCode		= CAST('' AS NVARCHAR(20)),
	--	wAgentCode_Display = CAST('' AS NVARCHAR(40)),
	--	wAgentLevel		= CAST(0 AS INT),
	--	wAgentCName		= CAST('' AS NVARCHAR(50)),
	--	wCurrCode_TT	= CAST('TT_CURRENCY' AS VARCHAR(50)),
	--	wCurrCode		= CAST('' AS VARCHAR(3)),
	--	wAmount			= CAST(0 AS NUMERIC(22, 4)),
	--	wLatest_Tran_DateTime = CAST(GETDATE() AS DATETIME2),
	--	wType			= CAST('' AS VARCHAR(3))				--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	--RETURN;
	

	CREATE TABLE #sRtnLst
	(
		wAgentCodeIn	VARCHAR(14) NOT NULL, 
    	wAgentCode		NVARCHAR(20), 
        wAgentCName		NVARCHAR(50),
        wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(22, 4),
		wCurDateTime	DATETIME2,
		wType			VARCHAR(3)			--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	)

	CREATE TABLE #sTmpList
	(
		wAgentCodeIn	VARCHAR(14) NOT NULL, 
    	wAgentCode		NVARCHAR(20), 
        wAgentCName		NVARCHAR(50),
        wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(22, 4),
		wCurDateTime	DATETIME2
	)

	DECLARE @sAgentCode			NVARCHAR(20),
			@sAgentCodeDisplay  NVARCHAR(40),
			@sType				VARCHAR(10),
			@sAgentCodeIn		VARCHAR(14),
			@sMType				VARCHAR(5),
			@sAgentLevel		INT,				
			@sAgentCName_up		NVARCHAR(50)
		

	IF @pShowType='P'		-- 罰息(IOU)
		SET @sMType='IOU'
	ELSE IF @pShowType='PO'	-- 罰息(營運)
		SET @sMType='Y'
	ELSE IF @pShowType='PF'	-- 罰息(海外)
		SET @sMType='F'
	ELSE 
		SET @sMType=''

	SET @sAgentCodeIn = @pAgentCodeIn
	 SELECT 
		@sAgentCode =  ma.wAgentCode, @sType = ma.wType, @sAgentLevel=ma.wAgentLevel, @sAgentCName_up=ma.wCName, @sAgentCodeDisplay = ma.wAgentCode_Display
	 FROM 
		RollsMary.dbo.mAgent ma  WITH (NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn

	 IF (@sType != 'AGENT') BEGIN
		SELECT 
			@sAgentCode =  ma.wAgentCode, @sType = ma.wType, @sAgentLevel=ma.wAgentLevel, @sAgentCName_up=ma.wCName			 
		FROM 
			RollsMary.dbo.mAgent ma  WITH (NOLOCK) 
		WHERE 
			ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	DECLARE 
    	@sYearMth	VARCHAR(6),
        @sYear		VARCHAR(4),
        @sMonth		VARCHAR(2)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM RollsMary.dbo.mSettlePeriod sp  WITH (NOLOCK) WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime

	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYear = '2014' 
		SET @sMonth = '10'
	END
	--######
	SET @sYearMth = @sYear + @sMonth;

	--------------------------------------------------------------------------------------------------------------------------------
	-- GET 下線	
	IF (@pShowType In ('R','WL','PS','PN','C'))
	BEGIN		
		-- R: 轉碼, WL: 上下數, PS: 共通積分, PN: 永利積分, C:佣金

		DECLARE @sAgentShareLevelUse INT
		SET @sAgentShareLevelUse = (SELECT wShareLevel FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeIn)

		SELECT v.wAgentCodeIn, v.wLvlAgentCodeIn, a.wShareLevel 
		INTO #subAgentCodeInRolling
		FROM 
			RollsMary.dbo.fnGetDirectCreditAccAgentList(@sAgentCodeIn,'N') v
		INNER JOIN 
			RollsMary.dbo.magent a ON a.wAgentCodeIn=v.wAgentCodeIn

	END
	ELSE IF (@pShowType IN ('I','P','PO','PF','O','F','IOF'))
	BEGIN
		-- (I: 借貸,	O: 營運,	 F: 海外, P: 罰息)
		/*
			SELECT f.* INTO #subAgentCodeIn 
				FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') f
				INNER JOIN mAgent a on a.wAgentCodeIn=f.wAgentCodeIn
			Where ((@pShowType not in ('I', 'O', 'F', 'P') And a.wAgentLevel= (@sAgentLevel + 1)) -- 只取@pAgentCodeIn 之下第個Level	
					Or @pShowType in ('I', 'O', 'F', 'P')) 
		*/
		SELECT v.wAgentCodeIn, v.wLvlAgentCodeIn, a.wShareLevel 
		INTO #subAgentCodeIn
		FROM 
			RollsMary.dbo.mAgentLevel v
		INNER JOIN 
			RollsMary.dbo.magent a ON a.wAgentCodeIn=v.wAgentCodeIn
		WHERE (v.wEffectYearMth <= @sYearMth AND (v.wExpireYearMth='' OR v.wExpireYearMth>= @sYearMth))
			AND v.wLvlAgentCodeIn=@sAgentCodeIn
			--AND 
			--	((@pShowType not in ('I', 'O', 'F', 'P','IOF') And a.wAgentLevel= (@sAgentLevel + 1)) -- 只取@pAgentCodeIn 之下第個Level	
			--		Or @pShowType in ('I', 'O', 'F', 'P','IOF')) 
	END

	--------------------------------------------------------------------------------------------------------------------------------
	-- exec apiGet.SUN_GetSubAgentInfoByType '1000010180', '', 'I'
	-- I: 借貸
	IF (@pShowType IN ('I','IOF')) -- IOU
	BEGIN
    	;WITH cteMaxCurDateTime AS (
			SELECT iou.wAgentCodeIn, iou.wCurrCode, MAX(iou.wCurDateTime) AS wCurDateTime
			FROM 
				RollsMary.dbo.eIOUTran iou WITH (NOLOCK)
			INNER JOIN
    			#subAgentCodeIn al ON iou.wAgentCodeIn = al.wAgentCodeIn
			GROUP BY iou.wAgentCodeIn, iou.wCurrCode
		),cteSorting AS (
	        SELECT 
            	iou.wAgentCodeIn, 
				iou.wCurrCode,
				SUM(wAmount - ISNULL(wTotSetAmt, 0)) AS wAmount,
				MAX(mcd.wCurDateTime) AS wCurDateTime
            FROM 
            	RollsMary.dbo.mAgentIOU iou  WITH (NOLOCK)
            INNER JOIN
    			#subAgentCodeIn al ON iou.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN
				cteMaxCurDateTime mcd ON iou.wAgentCodeIn = mcd.wAgentCodeIn
				AND iou.wCurrCode = mcd.wCurrCode
			WHERE				
				iou.wMType IN ('IOU','CH')
			AND
				wTranType IN ('SO','IO','CIO','PO')
			AND
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
			AND
				iou.wAgentCodeIn != @sAgentCodeIn
            GROUP BY
            	iou.wAgentCodeIn, iou.wCurrCode
        )
		INSERT INTO 
			#sRtnLst (wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode, wAmount, wCurDateTime)
    	SELECT 
        	r.wAgentCodeIn, '', '',
			iou.wCurrCode,
            wAmount = CAST(ISNULL(iou.wAmount, 0) AS NUMERIC(22,4)),
			iou.wCurDateTime
        FROM 
        	#subAgentCodeIn r
        INNER JOIN
        	cteSorting iou ON iou.wAgentCodeIn = r.wAgentCodeIn
	END
	---------------------------------------------
	-- exec apiGet.SUN_GetSubAgentInfoByType '1000010180', '', 'P'
	-- P: 罰息,  PO: 罰息(營運), PF: 罰息(海外)
	IF (@pShowType in ( 'P', 'PO', 'PF' )) 
	BEGIN
		;WITH cteSorting AS
		(
			SELECT 
				ioup.wAgentCodeIn,
				ioup.wCurrCode,
				SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty,
				MAX(ioup.wCurDateTime) AS wCurDateTime
			FROM
    			RollsMary.dbo.eIOUPenalty ioup WITH (NOLOCK)
			LEFT JOIN 
					RollsMary.dbo.mCompany mc ON ioup.wCompNo = mc.wCompNo
			WHERE
    			iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
			AND
    			ioup.wStatus = 'O'
			AND
    			ioup.wDisable_Current = 0
			AND
    			ioup.wDisable_Permanent = 0
			AND
    			wActionType = ''
			AND 
				wMType = @sMType			--'IOU'
			AND
				ioup.wAgentCodeIn != @sAgentCodeIn
			GROUP BY
				ioup.wAgentCodeIn, ioup.wCurrCode
		)
		INSERT INTO 
			#sRtnLst (wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode, wAmount, wCurDateTime)
    	SELECT 
        	r.wAgentCodeIn, '', '',
			ioup.wCurrCode,
            wAmount = CAST(ISNULL(ioup.wIOUPenalty, 0) AS NUMERIC(22,4)),
			ioup.wCurDateTime
        FROM 
        	#subAgentCodeIn r
        INNER JOIN
        	cteSorting ioup ON ioup.wAgentCodeIn = r.wAgentCodeIn
	END
	---------------------------------------------
	-- exec apiGet.SUN_GetSubAgentInfoByType '1000010180', '', 'F'
	-- O: 營運, F: 海外
	
	IF (@pShowType IN ('O','F','IOF') )
	BEGIN
    	;WITH cteMaxCurDateTime AS (
			SELECT iou.wAgentCodeIn, iou.wCurrCode, MAX(ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) AS wCurDateTime
			FROM 
				RollsMary.dbo.eSpecialIOUTran iou WITH (NOLOCK)
			INNER JOIN
    			#subAgentCodeIn al ON iou.wAgentCodeIn = al.wAgentCodeIn
			GROUP BY iou.wAgentCodeIn, iou.wCurrCode
		), cteSorting AS (
	        SELECT 
            	iou.wAgentCodeIn, 
				iou.wCurrCode,
				SUM(wAmount - ISNULL(wTotSetAmt, 0)) AS wAmount, 
				MAX(mcd.wCurDateTime) AS wCurDateTime
            FROM 
            	RollsMary.dbo.mAgentIOU iou  WITH (NOLOCK)
            INNER JOIN
    			#subAgentCodeIn al ON iou.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN 
				cteMaxCurDateTime mcd ON iou.wAgentCodeIn = mcd.wAgentCodeIn
				AND iou.wCurrCode = mcd.wCurrCode
			WHERE 
				iou.wTranType IN ('SO','IO','CIO') 
			AND
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
			AND 
				( (@pShowType = 'O' AND wMType ='Y') OR (@pShowType = 'F' AND wMType ='F') OR (@pShowType = 'IOF' AND wMType IN ('Y','F')) )
			AND
				iou.wAgentCodeIn != @sAgentCodeIn
            GROUP BY
            	iou.wAgentCodeIn, iou.wCurrCode
        )
		INSERT INTO 
			#sRtnLst (wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode, wAmount, wCurDateTime)
    	SELECT 
        	r.wAgentCodeIn, '', '',
			iou.wCurrCode,
            wAmount = CAST(ISNULL(iou.wAmount, 0) AS NUMERIC(22,4)),
			wCurDateTime
        FROM 
        	#subAgentCodeIn r
        INNER JOIN
        	cteSorting iou ON iou.wAgentCodeIn = r.wAgentCodeIn
	END
	---------------------------------------------
	-- exec apiGet.SUN_GetSubAgentInfoByType '1000010180', '', 'R'
	-- R: 轉碼

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sYearMth + '01';
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	IF (@pShowType = 'R')
	BEGIN
		;WITH cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		), cteAllRollTranDtl AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wRollDateTime, wYear, wMonth FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wRollDateTime, wYear, wMonth FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
		), cteSorting AS (
	        SELECT 
            	rtd.wAgentCodeIn,
				rtd.wCurrCode,				
				SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('','E','BX') THEN rtd.wRolling ELSE 0 END) AS wRollingAPlay,		-- 20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
				SUM(CASE WHEN ISNULL(rt.wShowType,'') IN ('B', 'BE','BG') THEN rtd.wRolling ELSE 0 END) AS wRollingBPlay,	-- 20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
				SUM(rtd.wRolling) AS wRolling,
				MAX(rtd.wRollDateTime) AS wCurDateTime,
				wType = CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') in ('B','BG','BE') THEN 'B' END
            FROM 
            	cteAllRollTranDtl rtd  WITH (NOLOCK)
			INNER JOIN
				cteAllRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
            WHERE 
            	wYear = @sYear AND wMonth = @sMonth
				AND ISNULL(rt.wShowType,'') IN ('','BX', 'B','BG','E','BE')
				AND
					(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
				AND
					rt.wAgentCodeIn != @sAgentCodeIn
            GROUP BY
            	rtd.wAgentCodeIn, rtd.wCurrCode,CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') in ('B','BG','BE') THEN 'B' END
        )
		-- 20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
		INSERT INTO 
			#sRtnLst(wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode, wAmount, wCurDateTime,wType)
    	SELECT 
        	r.wAgentCodeIn, '', '',
			rtd.wCurrCode,
            wAmount = ISNULL(rtd.wRollingAPlay, 0),
			wCurDateTime,
			'A'
        FROM 
        	#subAgentCodeInRolling r
        INNER JOIN
        	cteSorting rtd ON rtd.wAgentCodeIn = r.wAgentCodeIn
	    WHERE (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND rtd.wType = 'A' ----2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		UNION ALL
     	SELECT 
        	r.wAgentCodeIn, '', '',
			rtd.wCurrCode,
            wAmount = ISNULL(rtd.wRollingBPlay, 0),
			wCurDateTime,
			'B'
        FROM 
        	#subAgentCodeInRolling r
        INNER JOIN
        	cteSorting rtd ON rtd.wAgentCodeIn = r.wAgentCodeIn    
		WHERE (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) AND rtd.wType = 'B' ----2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		UNION ALL
     	SELECT 
        	r.wAgentCodeIn, '', '',
			rtd.wCurrCode,
            wAmount = ISNULL(rtd.wRolling, 0),
			wCurDateTime,
			'All'
        FROM 
        	#subAgentCodeInRolling r
        INNER JOIN
        	cteSorting rtd ON rtd.wAgentCodeIn = r.wAgentCodeIn       
        WHERE ISNULL(@pType,'') = 'All' OR  ISNULL(@pType,'') = ''

	END
	---------------------------------------------
	-- exec apiGet.SUN_GetSubAgentInfoByType '1000010180', '', 'WL'
	-- WL: 上下數
	--/*
	ELSE IF (@pShowType = 'WL')
	BEGIN
		/* --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
		;With cteSorting as (
			SELECT 		
				cust.wAgentCodeIn As wAgentCodeIn,
				ISNULL(winloss.wCurrCode, 'HKD') AS wCurrCode,
				SUM(winloss.wWinloss) AS wWinLoss
			FROM 
				mCustomer AS cust
			INNER JOIN 
				eCustWinLossTran winloss WITH (NOLOCK)  ON cust.RowID = winloss.wCustomerRid
			INNER JOIN 
				eRollTranDtl AS rd WITH (NOLOCK)  ON winloss.wRollTranNo = rd.wTranNo AND rd.wAgentCodeIn = cust.wAgentCodeIn
			INNER JOIN 
				eRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
			WHERE winloss.wStatus = 'C'
				AND 
					wRealEndTime IS NOT NULL
				AND 
					ISNULL(rt.wShowType,'') in ('','BX')
				AND 
					rd.wYear + rd.wMonth = @sYearMth
				AND
					rt.wAgentCodeIn != @sAgentCodeIn
				AND
					(@pCurrCode = '' OR winloss.wCurrCode = @pCurrCode)
			GROUP BY 
				cust.wAgentCodeIn, winloss.wCurrCode
		)
		INSERT INTO 
			#sRtnLst
    	SELECT 
        	r.wAgentCodeIn, '', '',
			wl.wCurrCode,
            wAmount = ISNULL(wl.wWinLoss, 0),
			NULL
        FROM 
        	#subAgentCodeInRolling r
        INNER JOIN
        	cteSorting wl ON wl.wAgentCodeIn = r.wAgentCodeIn
		*/

		
		-- 20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
		--INSERT INTO  --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
		--	#sRtnLst
  --  	SELECT 
  --      	r.wAgentCodeIn, '', '',
		--	abrm.wCurrCode,
  --          wAmount = SUM(abrm.wWinLossAPlay + abrm.wWinLossBPlay),
		--	NULL
  --      FROM dbo.mAgentBalRollingMonth abrm
		--INNER JOIN #subAgentCodeInRolling r ON r.wAgentCodeIn = abrm.wAgentCodeIn
		--WHERE abrm.wYearMth = @sYearMth AND
		--	  abrm.wAgentCodeIn != @sAgentCodeIn AND
		--	  (@pCurrCode = '' OR abrm.wCurrCode = @pCurrCode)
		--GROUP BY r.wAgentCodeIn, abrm.wCurrCode 

		--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
		INSERT INTO  --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
			#sRtnLst(wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode, wAmount, wCurDateTime,wType)
    	SELECT 
        	r.wAgentCodeIn, '', '',
			abrm.wCurrCode,
            wAmount = SUM(abrm.wWinLossAPlay),
			NULL,
			'A'
        FROM RollsMary.dbo.mAgentBalRollingMonth abrm
		INNER JOIN #subAgentCodeInRolling r ON r.wAgentCodeIn = abrm.wAgentCodeIn
		WHERE abrm.wYearMth = @sYearMth AND
			  abrm.wAgentCodeIn != @sAgentCodeIn AND
			  (@pCurrCode = '' OR abrm.wCurrCode = @pCurrCode)
			  AND (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		GROUP BY r.wAgentCodeIn, abrm.wCurrCode  HAVING SUM(abrm.wWinLossAPlay) <> 0
		UNION ALL
        SELECT 
        	r.wAgentCodeIn, '', '',
			abrm.wCurrCode,
            wAmount = SUM(abrm.wWinLossBPlay),
			NULL,
			'B'
        FROM RollsMary.dbo.mAgentBalRollingMonth abrm
		INNER JOIN #subAgentCodeInRolling r ON r.wAgentCodeIn = abrm.wAgentCodeIn
		WHERE abrm.wYearMth = @sYearMth AND
			  abrm.wAgentCodeIn != @sAgentCodeIn AND
			  (@pCurrCode = '' OR abrm.wCurrCode = @pCurrCode)
			  AND (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		GROUP BY r.wAgentCodeIn, abrm.wCurrCode   HAVING SUM(abrm.wWinLossBPlay) <> 0
		UNION ALL
        SELECT 
        	r.wAgentCodeIn, '', '',
			abrm.wCurrCode,
            wAmount = SUM(abrm.wWinLossAPlay + abrm.wWinLossBPlay),
			NULL,
			'All'
        FROM RollsMary.dbo.mAgentBalRollingMonth abrm
		INNER JOIN #subAgentCodeInRolling r ON r.wAgentCodeIn = abrm.wAgentCodeIn
		WHERE abrm.wYearMth = @sYearMth AND
			  abrm.wAgentCodeIn != @sAgentCodeIn AND
			  (@pCurrCode = '' OR abrm.wCurrCode = @pCurrCode)
			  AND (ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = '') 
		GROUP BY r.wAgentCodeIn, abrm.wCurrCode 


	END
	--*/
	---------------------------------------------
	-- exec apiGet.SUN_GetSubAgentInfoByType '1000010180', '', 'PS'
	-- PS: 共通積分, PN: 永利積分, C:佣金
	IF (@pShowType IN ('PS','PN','C'))
	BEGIN
		CREATE TABLE #sLocalCommRtnList
		(	
			wSeqNo int,
			wCompNo int,
			wCompCName nvarchar(30),
			wAgentCode nvarchar(20),
    		wAgentCodeIn varchar(14),
			wAgentCName nvarchar(30),
			wLvlAgentCode nvarchar(20),
			wLvlAgentCodeIn varchar(14),
			wLvlAgentCName nvarchar(30),
			wRolling NUMERIC(22,4) default 0,
			wComm NUMERIC(18,4) default 0,
			wDrinkShare NUMERIC(18,4) default 0,
			wDrinkNonShare NUMERIC(18,4) default 0,
			wType varchar(1),
			wCurrCode varchar(3)
		);
	 --   DECLARE @sCurrLst AS TABLE
		--(	
		--	wCurrCode VARCHAR(3)
		--)	

		--
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wShowType from RollsMary.arch.vwRollTran With (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wShowType  from RollsMary.dbo.eRollTran With (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wRollDateTime, wYear, wMonth from RollsMary.arch.vwRollTranDtl With (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wRollDateTime, wYear, wMonth from RollsMary.dbo.eRollTranDtl With (nolock)
		), cteSorting AS (
	        SELECT 
            	rtd.wAgentCodeIn,
				rtd.wCurrCode,
				SUM(rtd.wRolling) AS wRolling, 
				MAX(rtd.wRollDateTime) AS wCurDateTime
            FROM 
				cteAllRollTranDtl rtd
			INNER JOIN
            	#subAgentCodeInRolling sub  WITH (NOLOCK) ON rtd.wAgentCodeIn=sub.wAgentCodeIn
			INNER JOIN
				cteAllRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
            WHERE 
            	rtd.wYear = @sYear AND rtd.wMonth = @sMonth
				AND ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
				AND
					(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
				AND
					rtd.wAgentCodeIn != @sAgentCodeIn
            GROUP BY
            	rtd.wAgentCodeIn, rtd.wCurrCode
			HAVINg SUM(rtd.wRolling) <>0
        )
		INSERT INTO #sTmpList
			( wAgentCodeIn ,
				wAgentCode ,
				wAgentCName ,
				wCurrCode ,
				wAmount ,
				wCurDateTime
			)
    	SELECT 
        	rtd.wAgentCodeIn, '', '',
			rtd.wCurrCode,
            wAmount = ISNULL(rtd.wRolling, 0),
			wCurDateTime
        FROM cteSorting rtd
		
		--
		

		--
		INSERT INTO #sLocalCommRtnList (wSeqNo,	wCompNo, wCompCName, wAgentCode, wAgentCodeIn, wAgentCName,	wLvlAgentCode,
												wLvlAgentCodeIn, wLvlAgentCName, wCurrCode, wRolling, wComm, wDrinkShare, wDrinkNonShare, wType)
			EXEC spq.GetAgentCommDrinkDtl_AgentLine 0, @sYearMth, @sAgentCodeIn, '', '', '', '', ''

		--Delete From #sLocalCommRtnList
		--	where wAgentCodeIn Not In (SELECT wAgentCodeIn FROM #sRtnLst)


		/*
			INSERT INTO @sCurrLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')
			declare @sCurrCode varchar(3)
			declare @subAgentCodeIn varchar(14)

			DECLARE curAgent CURSOR LOCAL FOR
				SELECT wAgentCodeIn
				FROM #sRtnLst
				group by wAgentCodeIn			
			OPEN curAgent
			FETCH NEXT FROM curAgent INTO @subAgentCodeIn
			WHILE @@FETCH_STATUS = 0
			BEGIN	
				DECLARE cur1 CURSOR LOCAL FOR
					SELECT wCurrCode   
					FROM @sCurrLst 
					WHERE (wCurrCode =@pCurrCode or @pCurrCode ='')		
				OPEN cur1
				FETCH NEXT FROM cur1 INTO @sCurrCode
				WHILE @@FETCH_STATUS = 0
				BEGIN	

					--INSERT INTO #sLocalCommRtnList 
					INSERT INTO #sLocalCommRtnList (wSeqNo,	wCompNo, wCompCName, wAgentCode, wAgentCodeIn, wAgentCName,	wLvlAgentCode,
												wLvlAgentCodeIn, wLvlAgentCName, wRolling, wComm, wDrinkShare, wDrinkNonShare, wType)
					--EXEC dbo.spqGetAgentCommDrinkDtl 0, @sYearMth, @sAgentCodeIn, '', '', '', @pLocationGrp, @sCurrCode
					EXEC spq.GetAgentCommDrinkDtl 0, @sYearMth, @subAgentCodeIn, @subAgentCodeIn, '', '', @pLocationGrp, @sCurrCode
 
					update s  set s.wCurrCode=@sCurrCode,
								  s.wDrinkShare=isnull(s.wDrinkShare,0), 
								  s.wDrinkNonShare=isnull(s.wDrinkNonShare,0)
					from #sLocalCommRtnList s where isnull(wCurrCode,'') =''
				FETCH NEXT FROM cur1 INTO @sCurrCode
				END
				CLOSE cur1
				DEALLOCATE cur1	
			FETCH NEXT FROM curAgent INTO @subAgentCodeIn
			END
			CLOSE curAgent
			DEALLOCATE curAgent	
		*/
		
		-- remove Temp Agent List
		--TRUNCATE TABLE #sTmpList
	
		INSERT INTO 
			#sRtnLst (wAgentCodeIn, wAgentCode, wAgentCName, wCurrCode, wAmount, wCurDateTime)    
		SELECT
    		r.wAgentCodeIn,
			r.wAgentCode,
			r.wAgentCName,
			r.wCurrCode,
			wAmount = CASE WHEN @pShowType = 'PS' THEN CAST(SUM(wDrinkShare) AS NUMERIC(22, 4))
						   WHEN @pShowType = 'PN' THEN CAST(SUM(wDrinkNonShare) AS NUMERIC(22, 4))
						   WHEN @pShowType = 'C'  THEN CAST(SUM(wComm) AS NUMERIC(22, 4))
					  ELSE CAST(0 AS NUMERIC(22,4)) END,
			MAX(stl.wCurDateTime) AS wCurDateTime
			--wCompCName, 
			--wRolling = CAST(SUM(wRolling) AS NUMERIC(18, 4)),
			--wComm = CAST(SUM(wComm) AS NUMERIC(18, 4)),
			--wDrinkShare = CAST(SUM(wDrinkShare) AS NUMERIC(18, 4)),
			--wDrinkNonShare = CAST(SUM(wDrinkNonShare) AS NUMERIC(18, 4))
		FROM
    		#sLocalCommRtnList r
		INNER JOIN 
			#sTmpList stl ON r.wAgentCodeIn = stl.wAgentCodeIn
		INNER JOIN
			RollsMary.dbo.mCompany comp ON r.wCompNo = comp.wCompNo
		WHERE
			r.wAgentCodeIn != @pAgentCodeIn
		GROUP BY
    		r.wAgentCodeIn, r.wAgentCName, r.wAgentCode, r.wCurrCode    
	END

	;WITH cteSumRtnLst AS (
		SELECT wAgentCodeIn,wCurrCode,SUM(wAmount) AS wAmount, MAX(wCurDateTime) AS wCurDateTime,wType
		FROM #sRtnLst
		GROUP BY wAgentCodeIn,wCurrCode,wType
	)

	----- return
	SELECT 	
		@sAgentCode		AS	wAgentCode_up, 
		@pAgentCodeIn	AS	wAgentCodeIn_up, 
		@sAgentCodeDisplay AS	wAgentCodeDisplay_up, 
		@sAgentCName_up	AS	wAgentCName_up,
		@sAgentLevel	AS	wAgentLevel_up,
		up.wAgentCode	AS	wUpLvlAgentCode, 
		up.wAgentCode_Display	AS	wUpLvlAgentCodeDisplay, 
		up.wAgentCodeIn AS	wUpLvlAgentCodeIn, 
		up.wCName		AS	wUpLvlAgentCName,
		up.wAgentLevel	AS	wUpLvlAgentLevel,
		a.wAgentLevel, 
		r.wAgentCodeIn, 
    	a.wAgentCode, 
		a.wAgentCode_Display,
        a.wCName AS wAgentCName,
		'TT_CURRENCY' AS wCurrCode_TT,
		r.wCurrCode,
        r.wAmount,
		r.wCurDateTime AS wLatest_Tran_DateTime,
		r.wType						--20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	FROM cteSumRtnLst r
		INNER JOIN RollsMary.dbo.mAgent a ON r.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mAgent up ON up.wAgentCodeIn= a.wUpLvlAgentCodeIn
	WHERE r.wAmount<>0
		--AND (@pSearchKey = '' OR REPLACE(a.wAgentCode,' ','') = @pSearchKey OR REPLACE(a.wAgentCode_Old,' ','') = @pSearchKey OR REPLACE(a.wAgentCode_Src,' ','') = @pSearchKey OR
		--	 REPLACE(a.wCName,' ','') LIKE '%'+@pSearchKey+'%')
	ORDER BY wAmount DESC, wAgentCode

exitsp:	
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst
	IF OBJECT_ID('tempdb..#sTmpList') IS NOT NULL
		DROP TABLE #sTmpList
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL 	
		DROP TABLE #subAgentCodeIn		
	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL 			
		DROP TABLE #sLocalCommRtnList
END














GO
