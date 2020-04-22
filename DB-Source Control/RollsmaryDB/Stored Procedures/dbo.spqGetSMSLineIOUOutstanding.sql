SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSMSLineIOUOutstanding]
(
	/*
	
		exec spqGetSMSLineIOUOutstanding '10','IOU','', '1000010209','HKD','','dfsd'	-- AA1
	*/
    @pIOUCompNo		AS 		INT,
	@pIOUType		AS		VARCHAR(10),
	@pType			AS		VARCHAR(10),
    @pAgentCodeIn	AS 		VARCHAR(14),
	@pCurrCode		AS 		CHAR(3),
	@pBPlayRefNo	AS		VARCHAR(20)='',
	@pRemark		AS		NVARCHAR(500)

)
AS
BEGIN
	SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL read uncommitted
	/*
	-- EDMX --
    
	SELECT
    	a.wAgentCode, a.wGroupNo, a.wAgentNo, a.wCName AS wAgentCName, a.wIsShareGrp, a.wSmsSingleRoom,
		a.wAgentCodeIn, wGroupType = 'UP', wAgentLevel = 0, a.wAgentCode_Display,
		a.wWrittenLang,
        -- IOU
		wIOULocalOutstandingSole = CAST(0 AS NUMERIC(18, 4)),
		wIOUGlobalOutstandingHKDSole = CAST(0 AS NUMERIC(18, 4)),
		wIOULocalOutstanding = CAST(0 AS NUMERIC(18, 4)),
		wIOUGlobalOutstandingHKD = CAST(0 AS NUMERIC(18, 4)),
		-- Cash Loan
        wIOULocalOutstandingCashSole = CAST(0 AS NUMERIC(18, 4)),
        wIOUGlobalOutstandingCashHKDSole = CAST(0 AS NUMERIC(18, 4)),
        wIOULocalOutstandingCash = CAST(0 AS NUMERIC(18, 4)),
        wIOUGlobalOutstandingCashHKD = CAST(0 AS NUMERIC(18, 4)),
        -- Operate
		wSIOULocalOutstandingYellowSole = CAST(0 AS NUMERIC(18, 4)),
		wSIOUGlobalOutstandingYellowHKDSole = CAST(0 AS NUMERIC(18, 4)),
		wSIOULocalOutstandingYellow = CAST(0 AS NUMERIC(18, 4)),
		wSIOUGlobalOutstandingYellowHKD = CAST(0 AS NUMERIC(18, 4)),
		-- Foreign
        wSIOULocalOutstandingForeignSole = CAST(0 AS NUMERIC(18, 4)),
		wSIOUGlobalOutstandingForeignHKDSole = CAST(0 AS NUMERIC(18, 4)),
        wSIOULocalOutstandingForeign = CAST(0 AS NUMERIC(18, 4)),
		wSIOUGlobalOutstandingForeignHKD = CAST(0 AS NUMERIC(18, 4)),
        -- Freeze
        wFreezeAmt = CAST(0 AS NUMERIC(18, 4)), 
        wFreezeAmtHKD = CAST(0 AS NUMERIC(18, 4))
    FROM
    	mAgent a 
    RETURN; 
    */
    -- END EDMX --
	DECLARE @sIOULocationGrp VARCHAR(15)
	SELECT @sIOULocationGrp = wLocationGrp FROM mCompany WHERE wCompNo = @pIOUCompNo;
	--DECLARE @sCurrCode NVARCHAR(5) ='HKD'
	DECLARE @sLocationGrp	VARCHAR(15) ='mac01'
	DECLARE @sLocationCName		AS NVARCHAR(30)
	DECLARE @sLocationEName		AS NVARCHAR(30)
	SELECT @sLocationCName = wTitle FROM mLookUpLang WHERE wLang = 'CHN_T' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	SELECT @sLocationEName = wTitle FROM mLookUpLang WHERE wLang = 'ENG' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	--SELECT @sCurrCode = wCurrCode FROM mCompany WHERE wCompNo = @pIOUCompNo
    CREATE TABLE #sAgentUpLv
    (
    	wUpAgentCodeIn  		VARCHAR(14) NOT NULL DEFAULT '',
    	wGroupType  			VARCHAR(2) NOT NULL DEFAULT '',
        wAgentLevel				INT NOT NULL DEFAULT 0,
        wAgentCodeIn			VARCHAR(14) NOT NULL DEFAULT '',
        wUpAgentShareLevel		INT DEFAULT 0,
        wShareLevel				INT DEFAULT 0
        , PRIMARY KEY (wUpAgentCodeIn, wGroupType, wAgentCodeIn)
    );
	CREATE Table #sBPlayShareTelList (
	   rowID bigint,
	   wBPlayTranRID bigint,
	   wAgentCName nvarchar(50),
	   wType varchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(1000),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wBPlayAgent nvarchar(100),
	   wCustomerCName nvarchar(30)
	);
	DECLARE @sBPlayRowID			AS BIGINT,
			@sBPlayDtlRowID			AS BIGINT,
			@sBPlayIsSecretPlay			AS CHAR(1) ='N'

	-- AgentLevel Set
	----------------------------------------------------------------------------------------------------
	-- 各層全線AgentLevel, 下面再按各層做Grouping
	INSERT INTO #sAgentUpLv (wUpAgentCodeIn, wGroupType, wAgentLevel, wAgentCodeIn, wUpAgentShareLevel, wShareLevel)
		SELECT 
    		a.wLvlAgentCodeIn, 'UP', MAX(a.wAgentLevel), b.wAgentCodeIn, MAX(b.wShareLevel), MAX(ax.wShareLevel)
		FROM 
    		mAgentLevel a
		INNER JOIN
    		mAgentLevel b ON a.wLvlAgentCodeIn = b.wLvlAgentCodeIn
        LEFT JOIN
        	mAgent ax ON b.wAgentCodeIn = ax.wAgentCodeIn
		WHERE 
    		a.wAgentCodeIn = @pAgentCodeIn
        AND
        	a.wType = 'AGENT' And a.wExpireYearMth =''
		AND
        	b.wType = 'AGENT' And b.wExpireYearMth =''
        GROUP BY
        	a.wLvlAgentCodeIn, b.wAgentCodeIn
		ORDER BY
    		MAX(a.wAgentLevel)
    --------------------------------------------------------------------------------------------------------------------------------

	IF (@pBPlayRefNo != '') BEGIN
			SELECT @sBPlayRowID = RowID,@sBPlayIsSecretPlay = ISNULL(wIsSecretPlay,'N') FROM dbo.eBPlayTran ebt WHERE ebt.wRefNo = @pBPlayRefNo
			SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID,-1) FROM dbo.eBPlayTranDtl ebtd WHERE ebtd.wBPlayTranRID = @sBPlayRowID AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
			IF (@sBPlayDtlRowID != -1) BEGIN 
				INSERT INTO #sBPlayShareTelList
				EXEC spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;
			END 

		END 


	-- 自己單一 (自己個人既M 大數)
    INSERT INTO #sAgentUpLv 
		SELECT 
        	wUpAgentCodeIn, '', wAgentLevel, wAgentCodeIn, wUpAgentShareLevel, wShareLevel
		FROM 
        	#sAgentUpLv 
        WHERE 
        	wUpAgentCodeIn=@pAgentCodeIn 
        AND
        	wAgentCodeIn=@pAgentCodeIn;
	----------------------------------------------------------------------------------------------------

	DECLARE @sIOUPenalty AS NUMERIC(18,4) = 0

		Select 
			@sIOUPenalty = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		From 
			eIOUPenalty ip
		Where 
			ip.wActionType = '' 
		AND 
			ip.wDisable_Current != 1 
		AND
			ip.wDisable_Permanent != 1 
		AND 
			ip.wStatus = 'O'
		AND
			wAgentCodeIn = @pAgentCodeIn

	
	DECLARE @sIOULocalOutstandingSoleLine AS NUMERIC(18,4) = 0,
			@sIOUMacauOutstandingHKDSoleLine AS NUMERIC(18,4) = 0,
			@sIOUForeignOutstandingHKDSoleLine AS NUMERIC(18,4) = 0,
			@sIOUGlobalOutstandingCashHKDSoleLine AS NUMERIC(18,4) = 0,
			@sSIOUGlobalOutstandingYellowHKDSoleLine AS NUMERIC(18,4) = 0,
			@sSIOUGlobalOutstandingForeignHKDSoleLine AS NUMERIC(18,4) = 0,
			@sFreezeAmtSoleLine AS NUMERIC(18,4) = 0,
            @sFreezeGlobalAmtSoleLine AS NUMERIC(18,4) = 0,
            @sFreezeAmtHKDSoleLine AS NUMERIC(18,4) = 0,
            @sFreezeGlobalAmtHKDSoleLine AS NUMERIC(18,4) = 0
		SELECT 
            -- 全線 地區M大數
            @sIOULocalOutstandingSoleLine = 
            	SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @pCurrCode AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END),
			--澳門M大數
			@sIOUMacauOutstandingHKDSoleLine = 
            	SUM(CASE WHEN c.wLocationGrp = @sLocationGrp  AND  wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
			--海外廳M大數
			@sIOUForeignOutstandingHKDSoleLine = 
            	SUM(CASE WHEN c.wLocationGrp != @sLocationGrp AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
            @sIOUGlobalOutstandingCashHKDSoleLine =
	            SUM(CASE WHEN wIOUType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn))
    	             THEN ioux.wAmountHKD - wTotSetAmtHKD ELSE 0 END)
		FROM
			#sAgentUpLv v 
        LEFT JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        LEFT JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		WHERE 
			v.wUpAgentCodeIn = @pAgentCodeIn
		And
			v.wGroupType = 'UP'
		AND
			ioux.wStatus ='O'
		
		SELECT 
            @sSIOUGlobalOutstandingYellowHKDSoleLine = 
	            SUM(CASE WHEN wType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
            @sSIOUGlobalOutstandingForeignHKDSoleLine = 
	            SUM(CASE WHEN wType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END)
		FROM
			#sAgentUpLv v 
        LEFT JOIN
        	eSpecialIOUTran siou ON siou.wStatus='O' AND siou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(wTranType, 1) = 'O'
        LEFT JOIN
        	mCompany c ON siou.wCompNo = c.wCompNo
		WHERE 
			v.wUpAgentCodeIn = @pAgentCodeIn
		And
			v.wGroupType = 'UP'
	
		SELECT
            @sFreezeAmtSoleLine = SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp AND cap.wCurrCode = @pCurrCode THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END), 
            @sFreezeGlobalAmtSoleLine = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount), 
            @sFreezeAmtHKDSoleLine = SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmountHKD ELSE 0 END), 
            @sFreezeGlobalAmtHKDSoleLine = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmountHKD)
        FROM
			#sAgentUpLv v 
		INNER JOIN
        	eCapitalTran cap ON cap.wAgentCodeIn = v.wAgentCodeIn
        LEFT JOIN
        	mCompany c ON cap.wCompNo = c.wCompNo
        WHERE
        	wType = 'F'
		And
			v.wUpAgentCodeIn = @pAgentCodeIn
		And
			v.wGroupType = 'UP'

	;WITH cteIOU AS (
		SELECT 
			v.wUpAgentCodeIn AS wAgentCodeIn, v.wGroupType, v.wAgentLevel,
            -- 個人 地區M大數
            wIOULocalOutstandingSole = 
            	SUM(
                	CASE WHEN ioux.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                    CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @pCurrCode AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END),
			-- Agent 地區M大數
            wIOULocalOutstandingAgent = 
            	SUM(
                	CASE WHEN ioux.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
                    CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @pCurrCode AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END),
			--　澳門M大數
			 wIOUMacauOutstandingHKDSole = 
            	SUM(
                	CASE WHEN ioux.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                    CASE WHEN c.wLocationGrp = @sLocationGrp AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
				--　澳門M大數(包下線)
			-- Agent　澳門M大數
			 wIOUMacauOutstandingHKDAgent = 
            	SUM(
                	CASE WHEN ioux.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
                    CASE WHEN c.wLocationGrp = @sLocationGrp AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
			--　海外廳M大數
			wIOUForeignOutstandingHKDSole = 
            	SUM(
                	CASE WHEN ioux.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                    CASE WHEN c.wLocationGrp != @sLocationGrp AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
			--　Agent 海外廳M大數
			wIOUForeignOutstandingHKDAgent = 
            	SUM(
                	CASE WHEN ioux.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
                    CASE WHEN c.wLocationGrp != @sLocationGrp AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
            wIOULocalOutstandingCashSole =
	            SUM(
                	CASE WHEN ioux.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @pCurrCode AND wIOUType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn)
                ) THEN ioux.wAmount - wTotSetAmt ELSE 0 END),
            wIOUGlobalOutstandingHKDSole = 
            	SUM(
                	CASE WHEN ioux.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                    CASE WHEN wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO')
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
			wIOUGlobalOutstandingCashHKDSole =
	            SUM(
                	CASE WHEN ioux.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN wIOUType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn)
                ) THEN ioux.wAmountHKD - wTotSetAmtHKD ELSE 0 END),
			wIOUGlobalOutstandingCashHKDAgent =
	            SUM(
                	CASE WHEN ioux.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN wIOUType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn)
                ) THEN ioux.wAmountHKD - wTotSetAmtHKD ELSE 0 END),
            -- 全線 地區M大數
            wIOULocalOutstanding = 
            	SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @pCurrCode AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END),
			--澳門M大數
			wIOUMacauOutstandingHKD = 
            	SUM(CASE WHEN c.wLocationGrp = @sLocationGrp AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
			--海外廳M大數
			wIOUForeignOutstandingHKD = 
            	SUM(CASE WHEN c.wLocationGrp != @sLocationGrp AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
            wIOULocalOutstandingCash =
	            SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @pCurrCode AND wIOUType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn))
    	             THEN ioux.wAmount - wTotSetAmt ELSE 0 END),
            wIOUGlobalOutstandingHKD = 
            	SUM(CASE WHEN wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO')
                ) THEN ioux.wAmountHKD - ioux.wTotSetAmtHKD ELSE 0 END),
            wIOUGlobalOutstandingCashHKD =
	            SUM(CASE WHEN wIOUType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn))
    	             THEN ioux.wAmountHKD - wTotSetAmtHKD ELSE 0 END)
		FROM
			#sAgentUpLv v 
        LEFT JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O' AND ioux.wStatus ='O'
        LEFT JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		GROUP BY
			v.wUpAgentCodeIn, v.wGroupType, v.wAgentLevel
	), cteSIOU AS (
		SELECT 
			v.wUpAgentCodeIn AS wAgentCodeIn, v.wGroupType, v.wAgentLevel,
            -- 個人
            wSIOULocalOutstandingYellowSole = 
	            SUM(
                	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN c.wLocationGrp = @sIOULocationGrp AND wType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
            wSIOULocalOutstandingForeignSole = 
	            SUM(
                	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN c.wLocationGrp = @sIOULocationGrp AND wType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
            wSIOUGlobalOutstandingYellowHKDSole = 
	            SUM(
                	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN wType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
			wSIOUGlobalOutstandingYellowHKDAgent = 
	            SUM(
                	CASE WHEN siou.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN wType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
            wSIOUGlobalOutstandingForeignHKDSole = 
	            SUM(
                	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN wType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
			 wSIOUGlobalOutstandingForeignHKDAgent = 
	            SUM(
                	CASE WHEN siou.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
                	CASE WHEN wType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
            -- 全線
            wSIOULocalOutstandingYellow = 
	            SUM(CASE WHEN  wType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
            wSIOULocalOutstandingForeign = 
	            SUM(CASE WHEN  wType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
            wSIOUGlobalOutstandingYellowHKD = 
	            SUM(CASE WHEN wType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
            wSIOUGlobalOutstandingForeignHKD = 
	            SUM(CASE WHEN wType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR
                	v.wUpAgentShareLevel=v.wShareLevel OR 
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
                ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END)
		FROM
			#sAgentUpLv v 
        LEFT JOIN
        	eSpecialIOUTran siou ON siou.wStatus='O' AND siou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(wTranType, 1) = 'O'
        LEFT JOIN
        	mCompany c ON siou.wCompNo = c.wCompNo
--        WHERE
--        	siou.wStatus = 'O'
		GROUP BY
			v.wUpAgentCodeIn, v.wGroupType, v.wAgentLevel
	)
    , cteFreeze AS (
    	SELECT
        	wAgentCodeIn = v.wUpAgentCodeIn ,
			wFreezeAmtSole = SUM((CASE WHEN c.wLocationGrp = @sIOULocationGrp AND cap.wCurrCode = @pCurrCode THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END) * CASE WHEN cap.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END ), 
            wFreezeGlobalAmtSole = SUM((CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount) *  CASE WHEN cap.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END), 
            wFreezeAmtHKDSole = SUM((CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmountHKD ELSE 0 END) * CASE WHEN cap.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END), 
            wFreezeGlobalAmtHKDSole = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmountHKD),
            wFreezeAmt = SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp AND cap.wCurrCode = @pCurrCode THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END), 
            wFreezeGlobalAmt = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount), 
            wFreezeAmtHKD = SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmountHKD ELSE 0 END), 
            wFreezeGlobalAmtHKD = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmountHKD),
			wFreezeAmtAgent = SUM((CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END) *  CASE WHEN v.wUpAgentCodeIn = cap.wAgentCodeIn THEN 1 ELSE 0 END) , 
            wFreezeGlobalAmtAgent = SUM((CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount) *  CASE WHEN v.wUpAgentCodeIn = cap.wAgentCodeIn THEN 1 ELSE 0 END), 
            wFreezeAmtHKDAgent = SUM((CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmountHKD ELSE 0 END) *  CASE WHEN v.wUpAgentCodeIn = cap.wAgentCodeIn THEN 1 ELSE 0 END), 
            wFreezeGlobalAmtHKDAgent = SUM((CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmountHKD *  CASE WHEN v.wUpAgentCodeIn = cap.wAgentCodeIn THEN 1 ELSE 0 END ))

        FROM
			#sAgentUpLv v 
		LEFT JOIN
        	eCapitalTran cap ON cap.wAgentCodeIn = v.wAgentCodeIn
        LEFT JOIN
        	mCompany c ON cap.wCompNo = c.wCompNo
        WHERE
        	wType = 'F'
		And
			v.wGroupType = 'UP'
		GROUP BY v.wUpAgentCodeIn 
    )
	SELECT
    	a.wAgentCode, a.wGroupNo, a.wAgentNo, wAgentCName = a.wCName,
        wAgentEName = a.wEName, a.wIsShareGrp, a.wSmsSingleRoom,
		a.wLineGrp,
		iou.wAgentCodeIn, iou.wGroupType, iou.wAgentLevel, a.wAgentCode_Display,
		a.wWrittenLang,wCurrCode = @pCurrCode,wLocationGrp = @sIOULocationGrp,
		wLocationCName =  @sLocationCName,
		wLocationEName = @sLocationEName,
		wIOUType = @pIOUType,
		wType =	 @pType,
		wIOUPenalty = ISNULL(@sIOUPenalty,0),
        -- IOU
		wIOULocalOutstandingSole = ISNULL(iou.wIOULocalOutstandingSole, 0),
		wIOULocalOutstandingSoleLine = ISNULL(@sIOULocalOutstandingSoleLine,0),
		wIOULocalOutstandingAgent = ISNULL(iou.wIOULocalOutstandingAgent, 0),
		wIOUGlobalOutstandingHKDSole = ISNULL(iou.wIOUGlobalOutstandingHKDSole, 0),
		wIOUMacauOutstandingHKDSole = ISNULL(iou.wIOUMacauOutstandingHKDSole,0),
		wIOUMacauOutstandingHKDSoleLine = ISNULL(@sIOUMacauOutstandingHKDSoleLine,0),
		wIOUMacauOutstandingHKDAgent = ISNULL(iou.wIOUMacauOutstandingHKDAgent,0),
		wIOUForeignOutstandingHKDSole = ISNULL(iou.wIOUForeignOutstandingHKDSole,0),
		wIOUForeignOutstandingHKDSoleLine = @sIOUForeignOutstandingHKDSoleLine,
		wIOUForeignOutstandingHKDAgent = ISNULL(iou.wIOUForeignOutstandingHKDAgent,0),
		wIOULocalOutstanding = ISNULL(iou.wIOULocalOutstanding, 0),
		wIOUGlobalOutstandingHKD = ISNULL(iou.wIOUGlobalOutstandingHKD, 0),
		wIOUMacauOutstandingHKD = ISNULL(iou.wIOUMacauOutstandingHKD,0),
		wIOUForeignOutstandingHKD = ISNULL(iou.wIOUForeignOutstandingHKD,0),
		-- Cash Loan
        wIOULocalOutstandingCashSole = ISNULL(iou.wIOULocalOutstandingCashSole, 0),
        wIOUGlobalOutstandingCashHKDSole = ISNULL(iou.wIOUGlobalOutstandingCashHKDSole, 0),  
		wIOUGlobalOutstandingCashHKDSoleLine = @sIOUGlobalOutstandingCashHKDSoleLine,  
		wIOUGlobalOutstandingCashHKDAgent = ISNULL(iou.wIOUGlobalOutstandingCashHKDAgent, 0),  
        wIOULocalOutstandingCash = ISNULL(iou.wIOULocalOutstandingCash, 0),
        wIOUGlobalOutstandingCashHKD = ISNULL(iou.wIOUGlobalOutstandingCashHKD, 0),  
        -- Operate
		wSIOULocalOutstandingYellowSole = ISNULL(siou.wSIOULocalOutstandingYellowSole, 0),
		wSIOUGlobalOutstandingYellowHKDSole = ISNULL(siou.wSIOUGlobalOutstandingYellowHKDSole, 0),
		wSIOUGlobalOutstandingYellowHKDSoleLine = @sSIOUGlobalOutstandingYellowHKDSoleLine,
		wSIOUGlobalOutstandingYellowHKDAgent = ISNULL(siou.wSIOUGlobalOutstandingYellowHKDAgent, 0),
		wSIOULocalOutstandingYellow = ISNULL(siou.wSIOULocalOutstandingYellow, 0),
		wSIOUGlobalOutstandingYellowHKD = ISNULL(siou.wSIOUGlobalOutstandingYellowHKD, 0),
		-- Foreign
        wSIOULocalOutstandingForeignSole = ISNULL(siou.wSIOULocalOutstandingForeignSole, 0),
		wSIOUGlobalOutstandingForeignHKDSole = ISNULL(siou.wSIOUGlobalOutstandingForeignHKDSole, 0),
		wSIOUGlobalOutstandingForeignHKDSoleLine = @sSIOUGlobalOutstandingForeignHKDSoleLine,
		wSIOUGlobalOutstandingForeignHKDAgent = ISNULL(siou.wSIOUGlobalOutstandingForeignHKDAgent, 0),
        wSIOULocalOutstandingForeign = ISNULL(siou.wSIOULocalOutstandingForeign, 0),
		wSIOUGlobalOutstandingForeignHKD = ISNULL(siou.wSIOUGlobalOutstandingForeignHKD, 0),
        -- Freeze
        wFreezeAmtSole = ISNULL(fd.wFreezeAmtSole, 0), 
        wFreezeGlobalAmtSole = ISNULL(fd.wFreezeGlobalAmtSole, 0), 
        wFreezeAmtHKDSole = ISNULL(fd.wFreezeAmtHKDSole, 0),
        wFreezeGlobalAmtHKDSole = ISNULL(fd.wFreezeGlobalAmtHKDSole, 0),
		wFreezeAmt = ISNULL(fd.wFreezeAmt, 0), 
        wFreezeGlobalAmt = ISNULL(fd.wFreezeGlobalAmt, 0), 
        wFreezeAmtHKD = ISNULL(fd.wFreezeAmtHKD, 0),
        wFreezeGlobalAmtHKD = ISNULL(fd.wFreezeGlobalAmtHKD, 0),
		wFreezeAmtAgent = ISNULL(fd.wFreezeAmtAgent, 0), 
        wFreezeGlobalAmtAgent = ISNULL(fd.wFreezeGlobalAmtAgent, 0), 
        wFreezeAmtHKDAgent = ISNULL(fd.wFreezeAmtHKDAgent, 0),
        wFreezeGlobalAmtHKDAgent = ISNULL(fd.wFreezeGlobalAmtHKDAgent, 0),
		wFreezeAmtSoleLine = ISNULL(@sFreezeAmtSoleLine, 0),
		wFreezeGlobalAmtSoleLine = ISNULL(@sFreezeGlobalAmtSoleLine, 0),
        wFreezeAmtHKDSoleLine = ISNULL(@sFreezeAmtHKDSoleLine, 0),
        wFreezeGlobalAmtHKDSoleLine = ISNULL(@sFreezeGlobalAmtHKDSoleLine, 0),
		wIOULocalOutstandingSoleStr = CAST('' AS NVARCHAR(500)),
		wIOULocalOutstandingAgentStr = CAST('' AS NVARCHAR(500)),
		wIOULocalOutstandingStr = CAST('' AS NVARCHAR(500)),
		wBPlayRefNo = CAST(@pBPlayRefNo AS NVARCHAR(20)),
		wBPlayAgentPortionStr = CAST('' AS NVARCHAR(300)),
		wBPlayCompAgentPortionStr = CAST('' AS NVARCHAR(300)),
		wBPlayIsSecretPlay = CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn THEN @sBPlayIsSecretPlay ELSE 'N' END,
		wRemark = @pRemark

	INTO #tmpIOU
   FROM
        cteIOU AS iou
    LEFT JOIN
    	cteSIOU AS siou ON siou.wAgentCodeIn = iou.wAgentCodeIn AND siou.wGroupType = iou.wGroupType
    LEFT JOIN
    	cteFreeze AS fd ON iou.wAgentCodeIn = fd.wAgentCodeIn
    LEFT JOIN
    	mAgent a ON a.wAgentCodeIn = iou.wAgentCodeIn
	

	UPDATE #tmpIOU
	SET
	    wIOULocalOutstandingSoleStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT ioux.wCurrCode + ',' + CAST(SUM(
                    ioux.wAmount - ioux.wTotSetAmt ) AS NVARCHAR(50)) AS wAmt
			FROM
        	eIOUTran ioux
        LEFT JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		WHERE 
			wIOUType != 'CH' AND ioux.wAgentCodeIn = @pAgentCodeIn
		AND	
			c.wLocationGrp = @sIOULocationGrp
		AND
			ioux.wStatus ='O'
		AND	
			 RIGHT(ioux.wTranType, 1) = 'O'
		GROUP BY
			ioux.wCurrCode
			) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')
	   

	DECLARE @wAgentCodeIn varchar(14),@wAgentLevel INT
	DECLARE 
			@sIOULocalOutstandingAgentStr NVARCHAR(50),
			@sIOULocalOutstandingStr NVARCHAR(50)
	DECLARE cuIOU CURSOR FORWARD_ONLY FOR		
		SELECT wAgentCodeIn,wAgentLevel FROM #tmpIOU WHERE wGroupType = 'UP'
		ORDER BY wAgentLevel DESC

	OPEN cuIOU
	FETCH NEXT FROM cuIOU INTO @wAgentCodeIn,@wAgentLevel
	WHILE (@@FETCH_STATUS = 0) BEGIN
		--PRINT @wAgentLevel
		SET @sIOULocalOutstandingAgentStr = ISNULL((SELECT wAmt + '||' FROM (
		SELECT ioux.wCurrCode + ',' + CAST(SUM(ioux.wAmount - ioux.wTotSetAmt) AS NVARCHAR(50)) AS wAmt
		FROM
        	eIOUTran ioux 
        LEFT JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		WHERE 
			wIOUType != 'CH' AND ioux.wAgentCodeIn = @wAgentCodeIn
		AND	
			c.wLocationGrp = @sIOULocationGrp
		AND	
			RIGHT(ioux.wTranType, 1) = 'O'
		AND
			ioux.wStatus ='O'
		GROUP BY
			ioux.wCurrCode
			) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')

		UPDATE #tmpIOU
		SET
	    wIOULocalOutstandingAgentStr = @sIOULocalOutstandingAgentStr
		WHERE wAgentCodeIn = @wAgentCodeIn

		SET @sIOULocalOutstandingStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT ioux.wCurrCode + ',' + CAST(SUM(
                    CASE WHEN  (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END) AS NVARCHAR(50)) AS wAmt
			FROM
			#sAgentUpLv v 
        LEFT JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O' AND v.wGroupType ='UP'
        LEFT JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		WHERE 
			wIOUType != 'CH' 
		AND	
			c.wLocationGrp = @sIOULocationGrp
		AND 
			v.wUpAgentCodeIn = @wAgentCodeIn
		GROUP BY
			ioux.wCurrCode
			) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')

		--PRINT @sIOULocalOutstandingStr
		UPDATE #tmpIOU
		SET
	    wIOULocalOutstandingStr = @sIOULocalOutstandingStr
		WHERE wAgentCodeIn = @wAgentCodeIn

		DECLARE @sBPlayCount AS INT = 0
		DECLARE @sBPlayAgentPortionStr AS NVARCHAR(300) = ''
		SELECT @sBPlayCount = COUNT(*) FROM #sBPlayShareTelList WHERE wAgentCodeIn = @wAgentCodeIn
		
		SELECT @sBPlayAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @wAgentCodeIn
		--((@wAgentCodeIn = @pAgentCodeIn AND @sBPlayIsSecretPlay != 'Y') OR (@wAgentCodeIn != @pAgentCodeIn)) AND
		IF  @sBPlayCount > 0 AND  @sBPlayAgentPortionStr != '' BEGIN
			UPDATE a SET wBPlayAgentPortionStr = CASE WHEN wAgentCodeIn = @pAgentCodeIn AND @sBPlayIsSecretPlay = 'Y' THEN '' ELSE @sBPlayAgentPortionStr + wBPlayAgentPortionStr END
			FROM #tmpIOU a 
			WHERE a.wAgentCodeIn = @wAgentCodeIn OR a.wAgentLevel < @wAgentLevel
		END

	FETCH NEXT FROM cuIOU INTO @wAgentCodeIn,@wAgentLevel
	END
	CLOSE cuIOU
	DEALLOCATE cuIOU
	--Request AgentLevel 1 收全部佔成
	DECLARE @sCompAgentPortionStr  AS NVARCHAR(300) =''
	SELECT @sCompAgentPortionStr = ISNULL(wAgentPortionStr,'') FROM #sBPlayShareTelList WHERE rowID = -1
	UPDATE a SET wBPlayCompAgentPortionStr = @sCompAgentPortionStr ,wBPlayAgentPortionStr = CASE WHEN wAgentLevel = 1 THEN @sCompAgentPortionStr ELSE wBPlayAgentPortionStr END
			FROM #tmpIOU a 

	SELECT * FROM #tmpIOU


	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv

	IF OBJECT_ID('tempdb..#tmpIOU') IS NOT NULL
		DROP TABLE #tmpIOU

END
GO
