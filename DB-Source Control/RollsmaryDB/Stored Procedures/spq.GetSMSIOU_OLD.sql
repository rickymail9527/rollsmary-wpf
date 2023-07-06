SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIOU_OLD]

	-- exec dbo.spqGetSMSIOU 1000106981
	/*
	 exec spq.GetSMSIOU 10000000010014,'Y'
	 exec spq.GetSMSIOU 10000000010000,''
	 exec spq.GetSMSIOU 100000010012,'F'
	*/
	-- exec [spq].[GetSMSIOU_OLD] 10000000010000,''

(
	@pRowID AS				BIGINT,
	@pType AS				VARCHAR(50) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE 
    	@sAgentCodeIn		AS VARCHAR(14),
		@sCageCodeIn		AS VARCHAR(14),
        @sAgentLine			AS NVARCHAR(100) = '',
        @sIOULocationGrp	AS VARCHAR(15),
		@sMacauLocationGrp	AS VARCHAR(15) = 'mac01',
		@sLocationCName		AS NVARCHAR(30),
		@sLocationEName		AS NVARCHAR(30),
		@sCurrCode			AS VARCHAR(3),
		@sMarkerTotalAmountStr AS NVARCHAR(500),
        @sMarkerCageTotalAmount AS NVARCHAR(500),
		@sMarkerUpTotalAmountStr AS NVARCHAR(500),
		@sBPlayRefNo	AS VARCHAR(20) = '',
		@sAgentPortionStr NVARCHAR(300) = '',
		@sIsSecretPlay AS CHAR(1)

	IF (@pType = '') BEGIN
		SELECT 
    		@sAgentCodeIn = iou.wAgentCodeIn, 
			@sCageCodeIn = iou.wCageCodeIn,
			@sIOULocationGrp = c.wLocationGrp,
			@sCurrCode = iou.wCurrCode,
			@sBPlayRefNo	= ISNULL(iou.wBPlayRefNo,'')
		FROM 
			eIOUTran iou
		INNER JOIN 
    		mCompany c ON c.wCompNo = iou.wCompNo 
		WHERE 
    		iou.RowID = @pRowID

	END 

	ELSE 
	BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wCageCodeIn, wCompNo FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCageCodeIn, wCompNo FROM arch.vwSpecialIOUTran AS vsit
		)
		 SELECT 
    		@sAgentCodeIn		= iou.wAgentCodeIn, 
			@sCageCodeIn		= iou.wCageCodeIn,
			@sIOULocationGrp	= c.wLocationGrp
		FROM 
			cteAllSpecialIOUTran iou
		INNER JOIN 
    		mCompany c ON c.wCompNo = iou.wCompNo 
		WHERE 
    		iou.RowID = @pRowID
	END
	SELECT @sLocationCName = wTitle FROM mLookUpLang WHERE wLang = 'CHN_T' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	SELECT @sLocationEName = wTitle FROM mLookUpLang WHERE wLang = 'ENG' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	/*	
	DECLARE @tmpRtn TABLE(
		RowID							bigint,
		wCompNo							int,
		wLocationGrp					varchar(15),
		wLocationCName					nvarchar(30),
		wLocationEName					nvarchar(30),
		wCageCodeIn						varchar(14),
		wDate							date,
		wCurDateTime					datetime2(7),
		wShift							char(1),
		wCounter						char(1),
		wTranType						varchar(5),
		wIOUType						varchar(10),
		wType							varchar(1),
		wAgentCodeIn					varchar(14),
		wAgentCodeInRoll				varchar(14),
		wAgentStaff						nvarchar(100),
		wBorrower						nvarchar(61),
		wOrgDate						datetime2(7),
		wRefNo							varchar(15),
		wCurrCode						varchar(3),
		wAmount							numeric(18,4),
		wAmount_ToNew					numeric(18,4),
		wPenaltyRtnAmount				numeric(18,4),
		wPenaltyRtnRid					bigint,
		wCreditDay						int,
		wPenaltyRate					numeric(18,4),
		wRemark							nvarchar(500),
		wGuarantorCodeIn				varchar(14),
		wChqCodeIn						varchar(14),
		wStatus							char(1),
		wLastSettleDate					date,
		wReturnType						varchar(10),
		wTotSetAmt						numeric(18,4),
		wReferRID						varchar(15),
		wLinkRefNo						varchar(15),
		wPeriodCodeIn					varchar(14),
		wUpdBy							bigint,
		wUpdDt							datetime2(7),
		wCageCName						nvarchar(30),
		wCageEName						nvarchar(40),
		wAgentCode						nvarchar(20),
		wAgentCName						nvarchar(30),
		wAgentEName						nvarchar(40),
		wMarkerTotalAmount				numeric(18,4),
		wMarkerCageTotalAmount			numeric(18,4),
		wMarkerTotalAmount_Cash			numeric(18,4),
		wMarkerCageTotalAmount_Cash		numeric(18,4),
		wMarkerTotalAmount_Macau		numeric(18,4),
		wMarkerTotalAmount_ForeignGrp	numeric(18,4),
		wMarkerTotalAmount_Yellow		numeric(18,4),
		wMarkerCageTotalAmount_Yellow	numeric(18,4),
		wMarkerTotalAmount_Foreign		numeric(18,4),
		wMarkerCageTotalAmount_Foreign	numeric(18,4),
		wIOUPenalty						numeric(18,4),
		wUpMarkerTotalAmount			numeric(18,4),
		wUpMarkerTotalAmount_Cash		numeric(18,4),
		wUpMarkerTotalAmount_Macau		numeric(18,4),
		wUpMarkerTotalAmount_ForeignGrp	numeric(18,4),
		wUpMarkerTotalAmount_Foreign	numeric(18,4),
		wUpMarkerTotalAmount_Yellow		numeric(18,4),
		wFreezeAmt						numeric(18,6),
		wUpFreezeAmt					numeric(18,6),
		wUpLvAgentCode					nvarchar(20),
		wUpLvMarkTotalAmount			numeric(18,4),
		wUsrId							varchar(15),
		wUpdByCName						nvarchar(30),
		wAuthByUsrId					varchar(15),
		wAuthByCName					nvarchar(30),
		wAgentLine						nvarchar(100),
		wMarkerTotalAmountStr			nvarchar(500),
		wMarkerCageTotalAmountStr		nvarchar(500),
		wMarkerUpTotalAmountStr			nvarchar(500),
		wBPlayRefNo						varchar(20),
		wBPlayAgentPortionStr			nvarchar(300),
		wBPlayIsSecretPlay				char(1),
		wRollSource						varchar(15), 
		wMaxIOUHoldAmt					numeric(18,4)
	)
	SELECT * FROM @tmpRtn RETURN 
	*/
	 CREATE TABLE #sAgentUpLv
    (
    	wUpAgentCodeIn  		varchar(14) NOT NULL DEFAULT '',
    	wGroupType  			VARCHAR(2) NOT NULL DEFAULT '',
        wAgentLevel				INT NOT NULL DEFAULT 0,
        wAgentCodeIn			varchar(14) NOT NULL DEFAULT '',
        wUpAgentShareLevel		INT DEFAULT 0,
        wShareLevel				INT DEFAULT 0
        , PRIMARY KEY (wUpAgentCodeIn, wGroupType, wAgentCodeIn)
    );
	
	CREATE Table #sBPlayShareTelList (
	   rowID bigint,
	   wBPlayTranRID bigint,
	   wAgentCName nvarchar(50),
	   wType nvarchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(1300),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wBPlayAgent nvarchar(100),
	   wCustomerCName nvarchar(30)
	);

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	DECLARE @sBPlayRowID			AS BIGINT,
			@sBPlayDtlRowID			AS BIGINT,
			@sBPlayIsSecretPlay			AS CHAR(1)

	IF (@sBPlayRefNo != '') BEGIN
			WITH cteAllBPlayTran AS
		     (
			  SELECT RowID, wIsSecretPlay, wRefNo FROM dbo.eBPlayTran AS ebpt
			  UNION ALL
			  SELECT RowID, wIsSecretPlay, wRefNo FROM arch.vwBPlayTran AS vbpt
		     )
			SELECT @sBPlayRowID = RowID,@sBPlayIsSecretPlay = ISNULL(wIsSecretPlay,'N') FROM cteAllBPlayTran ebt WHERE ebt.wRefNo = @sBPlayRefNo;

			WITH cteAllBPlayTranDtl AS
		     (
			   SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd
			   UNION ALL
			   SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd
		     )
			SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID,-1) FROM cteAllBPlayTranDtl ebtd WHERE ebtd.wBPlayTranRID = @sBPlayRowID AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
			
			IF (@sBPlayDtlRowID != -1 AND @sBPlayIsSecretPlay != 'Y') BEGIN 
				INSERT INTO #sBPlayShareTelList
				EXEC spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;
				SELECT @sAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @sAgentCodeIn
			END 

		END 
	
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
    		a.wAgentCodeIn = @sAgentCodeIn
		And
			a.wLvlAgentCodeIn = @sAgentCodeIn
        AND
        	a.wType = 'AGENT' And a.wExpireYearMth =''
		AND
        	b.wType = 'AGENT' And b.wExpireYearMth =''
        GROUP BY
        	a.wLvlAgentCodeIn, b.wAgentCodeIn
		ORDER BY
    		MAX(a.wAgentLevel)
    --------------------------------------------------------------------------------------------------------------------------------

	SELECT 
		TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old,'')
	FROM 	
		mAgentLevel al 
	INNER JOIN
		mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wGroupNo != ''
	WHERE
		al.wAgentCodeIn = @sAgentCodeIn
    AND 
    	al.wAgentCodeIn = al.wLvlAgentCodeIn 
    AND 
    	al.wExpireYearMth = ''
    AND
    	alGrp.wExpireYearMth = ''
	ORDER BY
		alGrp.wAgentLevel DESC

	SET @sMarkerTotalAmountStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT iou.wCurrCode + ',' + CAST(SUM(wAmount - wTotSetAmt) AS VARCHAR(30)) AS wAmt
			FROM eIOUTran iou WITH (NOLOCK)
			INNER JOIN mCompany c
				ON iou.wCompNo = c.wCompNo
			WHERE RIGHT(wTranType, 1) = 'O'
				AND wAgentCodeIn = @sAgentCodeIn
				AND c.wLocationGrp = @sIOULocationGrp
				AND iou.wIOUType = 'IOU'
			GROUP BY 
				iou.wCurrCode
			) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')
	SET @sMarkerCageTotalAmount = ISNULL((SELECT wAmt + '||' FROM (
			SELECT iou.wCurrCode + ',' + CAST(SUM(wAmount - wTotSetAmt) AS VARCHAR(30)) AS wAmt
			FROM eIOUTran iou WITH (NOLOCK)
			INNER JOIN mCompany c
				ON iou.wCompNo = c.wCompNo
			WHERE RIGHT(wTranType, 1) = 'O'
				AND wAgentCodeIn = @sAgentCodeIn
				AND c.wLocationGrp = @sIOULocationGrp
				AND iou.wCageCodeIn = @sCageCodeIn
				AND iou.wIOUType = 'IOU'
			GROUP BY
				iou.wCurrCode
			) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')

	SET @sMarkerUpTotalAmountStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT ioux.wCurrCode + ',' + CAST(SUM(CASE WHEN (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END) AS VARCHAR(30)) AS wAmt
			FROM 
				#sAgentUpLv v 
			INNER JOIN
        		eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
			INNER JOIN
        		mCompany c ON ioux.wCompNo = c.wCompNo
			WHERE 
        		RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				c.wLocationGrp = @sIOULocationGrp
			AND 
				ioux.wIOUType = 'IOU'
			AND 
				ioux.wStatus = 'O'
			GROUP BY 
				ioux.wCurrCode
			) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')
	-- Only get Local IOU outstanding total
	IF (@pType = '') BEGIN
		;WITH cteAgentUpLv AS (
	    SELECT
    		wAgentLevel, wAgentCodeIn
	    FROM
    		mAgentLevel al
	    WHERE
    		al.wExpireYearMth = ''
	    AND
    		wLvlAgentCodeIn = @sAgentCodeIn
    ),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wType, wCheckOutDateTime, wTranType, wAmount, wTotSetAmt, wRateType, wAgentCodeIn, wCompNo, wFxRate,
		wCurrCode, wCageCodeIn, wStatus 
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wType, wCheckOutDateTime, wTranType, wAmount, wTotSetAmt, wRateType, wAgentCodeIn, wCompNo, wFxRate,
		wCurrCode, wCageCodeIn, wStatus  
		FROM arch.vwSpecialIOUTran AS vsit
	)
	, cteMarkerSum AS (
    	SELECT 
        	wAgentCodeIn, 
			wMarkerTotalAmount = SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp AND iou.wCurrCode = @sCurrCode) THEN 1 ELSE 0 END),
            wMarkerCageTotalAmount = SUM(CASE WHEN wCageCodeIn = @sCageCodeIn THEN (CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END) ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp AND iou.wCurrCode = @sCurrCode) THEN 1 ELSE 0 END),
			wMarkerTotalAmount_Cash = SUM(CASE WHEN wIOUType = 'CH' THEN ((iou.wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END ),
            wMarkerCageTotalAmount_Cash = SUM(CASE WHEN wCageCodeIn = @sCageCodeIn THEN (CASE WHEN wIOUType = 'CH' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END) ELSE 0 END)
        FROM 
        	eIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo 
		LEFT JOIN
			#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
        AND
        	wAgentCodeIn = @sAgentCodeIn
		AND 
				iou.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    )
	, cteMacauMarkerSum AS (
    	SELECT 
        	wAgentCodeIn, 
			wMarkerTotalAmount_Macau = SUM(CASE WHEN wIOUType = 'IOU' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
        FROM 
        	eIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
		LEFT JOIN
			#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
        AND
        	wAgentCodeIn = @sAgentCodeIn
		AND 
			iou.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    )
	, cteForeignMarkerSum AS (
    	SELECT 
        	wAgentCodeIn, 
			wMarkerTotalAmount_ForeignGrp = SUM(CASE WHEN wIOUType = 'IOU' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
        FROM 
        	eIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
		LEFT JOIN
			#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
        AND
        	wAgentCodeIn = @sAgentCodeIn
		AND 
			iou.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    )
	, cteSpMarkerSum AS (
    	SELECT 
        	wAgentCodeIn, 
            SUM((CASE WHEN wType = 'Y' AND iou.wCheckOutDateTime IS NOT NULL THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Yellow,
            SUM(CASE WHEN wType = 'Y' And  wCageCodeIn = @sCageCodeIn THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Yellow,
			SUM((CASE WHEN wType = 'F' AND iou.wCheckOutDateTime IS NOT NULL THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Foreign,
            SUM(CASE WHEN wType = 'F' And wCageCodeIn = @sCageCodeIn THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Foreign
        FROM 
        	cteAllSpecialIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo 
		LEFT JOIN 
			#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
        WHERE 
			wType In ('F','Y')
		AND
        	RIGHT(wTranType, 1) = 'O'
        AND
        	wAgentCodeIn = @sAgentCodeIn
		AND 
			iou.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    )
	, cteAllCapitalTran AS (
		SELECT RowID, wAgentCodeIn, wTranType, wAmount, wCompNo, wCurrCode, wType FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wTranType, wAmount, wCompNo, wCurrCode, wType FROM arch.vwCapitalTran AS vct WITH (nolock) 
	)
	, cteAllIOUPenalty AS 
     (
		SELECT wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wCurrCode, wActionType, wDisable_Current, wDisable_Permanent, wStatus FROM dbo.eIOUPenalty AS eip
		-- UNION ALL
		-- SELECT wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wCurrCode, wActionType, wDisable_Current, wDisable_Permanent, wStatus FROM arch.vwIOUPenalty AS vip
     ),
	  cteIOUPenalty AS (
		Select 
			wAgentCodeIn,
			wIOUPenalty = SUM((ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))) 
		From 
			cteAllIOUPenalty ip
		LEFT JOIN
			#sCurrRate scr ON ip.wCurrCode = scr.wCurrCode 
		Where 
			ip.wActionType = '' 
		AND 
			ip.wDisable_Current != 1 
		AND
			ip.wDisable_Permanent != 1 
		AND 
			ip.wStatus = 'O'
		AND
			wAgentCodeIn = @sAgentCodeIn
		GROUP BY 
			wAgentCodeIn
	)
	, cteFreeze AS (
    	SELECT
        	cap.wAgentCodeIn, 
            wFreezeAmt = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * ISNULL(scr.wFxRate,1))
        FROM
        	cteAllCapitalTran cap
        LEFT JOIN
        	mCompany c ON cap.wCompNo = c.wCompNo
		LEFT JOIN
			#sCurrRate scr ON cap.wCurrCode = scr.wCurrCode 
        WHERE
        	wType = 'F'
		AND
			wAgentCodeIn = @sAgentCodeIn
		GROUP BY
			cap.wAgentCodeIn
	)
	, cteUpMarkerSum AS (
    	SELECT 
			wAgentCodeIn = @sAgentCodeIn,
			wUpMarkerTotalAmount = 
				SUM(
                    CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @sCurrCode AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END),
			--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
			wUpMarkerTotalAmount_Cash = 
				SUM(
                    CASE WHEN wIOUType = 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
			--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
        FROM 
			#sAgentUpLv v 
        INNER JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        INNER JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		LEFT JOIN
			#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
		And
			v.wUpAgentCodeIn = @sAgentCodeIn

    )
	, cteUpMacauMarkerSum AS (
    	SELECT 
			wAgentCodeIn = @sAgentCodeIn,
			wUpMarkerTotalAmount_Macau = 
				SUM(
                    CASE WHEN wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
			--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END)
        FROM 
		
			#sAgentUpLv v 
        INNER JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        INNER JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
		LEFT JOIN
			#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
		And
			v.wUpAgentCodeIn = @sAgentCodeIn
		AND 
			ioux.wStatus = 'O'

       
    )
	, cteUpForeignMarkerSum AS (
  		SELECT 
			wAgentCodeIn = @sAgentCodeIn,
			wUpMarkerTotalAmount_ForeignGrp = 
			SUM(
				CASE WHEN wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
        FROM 
		
			#sAgentUpLv v 
        INNER JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        INNER JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
		LEFT JOIN
			#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
		And
			v.wUpAgentCodeIn = @sAgentCodeIn
		AND 
			ioux.wStatus = 'O'

       
    )
	, cteUpSpMarkerSum AS (
 		SELECT 
			wAgentCodeIn = @sAgentCodeIn,
			wUpMarkerTotalAmount_Yellow = 
				SUM(
                    CASE WHEN ioux.wType = 'Y' AND ioux.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    --(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
					(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType Not In ('SO','TSO','CWO'))
                ) THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END),
			--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
			wUpMarkerTotalAmount_Foreign = 
				SUM(
                    CASE WHEN  ioux.wType = 'F' AND ioux.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    --(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
					(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType Not In ('SO','TSO','CWO'))
                ) THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END)
			--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
        FROM 
			#sAgentUpLv v 
        INNER JOIN
        	cteAllSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        INNER JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		LEFT JOIN 
			#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
		 And
			wType In ('F','Y')
		And
			v.wUpAgentCodeIn = @sAgentCodeIn
		AND 
			ioux.wStatus = 'O'

    )
	, cteUpFreeze AS (
    	SELECT
        	wAgentCodeIn = @sAgentCodeIn,
            wUpFreezeAmt = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * (cap.wAmount * ISNULL(scr.wFxRate,1)))
        FROM
        	cteAllCapitalTran cap
        LEFT JOIN
        	mCompany c ON cap.wCompNo = c.wCompNo
		INNER JOIN 
			cteAgentUpLv a on cap.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			#sCurrRate scr ON cap.wCurrCode = scr.wCurrCode
        WHERE
        	wType = 'F'
	)

	
	
	SELECT 
		iou.RowID, iou.wCompNo,wLocationGrp = @sIOULocationGrp,wLocationCName =  @sLocationCName, wLocationEName = @sLocationEName, iou.wCageCodeIn, iou.wDate,
		iou.wCurDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType,'' AS wType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, 
		iou.wAgentStaff, isnull(mc.wCustCName,'') as wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wAmount, iou.wAmount_ToNew, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid,
		iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, 
		iou.wReferRID, iou.wLinkRefNo, iou.wPeriodCodeIn, 
		iou.wUpdBy, iou.wUpdDt,
		c.wCName AS wCageCName,
		c.wEName AS wCageEName,
		a.wAgentCode AS wAgentCode,
		a.wCName AS wAgentCName,
		a.wEName AS wAgentEName,
		wMarkerTotalAmount = ISNULL(iouSum.wMarkerTotalAmount,0),
        wMarkerCageTotalAmount = ISNULL(iouSum.wMarkerCageTotalAmount,0),
		wMarkerTotalAmount_Cash = ISNULL(iouSum.wMarkerTotalAmount_Cash,0),
        wMarkerCageTotalAmount_Cash = ISNULL(iouSum.wMarkerCageTotalAmount_Cash,0),
		wMarkerTotalAmount_Macau = ISNULL(iouMacuaSum.wMarkerTotalAmount_Macau,0),
		wMarkerTotalAmount_ForeignGrp = ISNULL(iouForeignSum.wMarkerTotalAmount_ForeignGrp,0),
		wMarkerTotalAmount_Yellow = ISNULL(spIouSum.wMarkerTotalAmount_Yellow,0),
        wMarkerCageTotalAmount_Yellow = ISNULL(spIouSum.wMarkerCageTotalAmount_Yellow,0),
		wMarkerTotalAmount_Foreign = ISNULL(spIouSum.wMarkerTotalAmount_Foreign,0),
        wMarkerCageTotalAmount_Foreign = ISNULL(spIouSum.wMarkerCageTotalAmount_Foreign,0),
		wIOUPenalty = ISNULL(iouPenalty.wIOUPenalty,0),
		wUpMarkerTotalAmount = ISNULL(iouUpSum.wUpMarkerTotalAmount,0),
		wUpMarkerTotalAmount_Cash = ISNULL(iouUpSum.wUpMarkerTotalAmount_Cash,0),
		wUpMarkerTotalAmount_Macau = ISNULL(iouUpMacauSum.wUpMarkerTotalAmount_Macau,0),
		wUpMarkerTotalAmount_ForeignGrp = ISNULL(iouUpForeignSum.wUpMarkerTotalAmount_ForeignGrp,0),
		wUpMarkerTotalAmount_Foreign = ISNULL(spUpIouSum.wUpMarkerTotalAmount_Foreign,0),
		wUpMarkerTotalAmount_Yellow = ISNULL(spUpIouSum.wUpMarkerTotalAmount_Yellow,0),
		wFreezeAmt = ISNULL(freeze.wFreezeAmt,0),
		wUpFreezeAmt = ISNULL(upfreeze.wUpFreezeAmt,0),
		aUp.wAgentCode AS wUpLvAgentCode,
		iouSumUp.wUpLvMarkTotalAmount,
        u.wUsrId, u.wCName AS wUpdByCName,
        uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName,
        @sAgentLine AS wAgentLine,
		@sMarkerTotalAmountStr AS wMarkerTotalAmountStr,
        @sMarkerCageTotalAmount AS wMarkerCageTotalAmountStr,
		@sMarkerUpTotalAmountStr AS wMarkerUpTotalAmountStr,
		@sBPlayRefNo AS wBPlayRefNo,
		@sAgentPortionStr AS wBPlayAgentPortionStr,
		@sBPlayIsSecretPlay AS wBPlayIsSecretPlay,
		iou.wRollSource,
		iou.wMaxIOUHoldAmt
	FROM
		eIOUTran AS iou WITH (NOLOCK)
	LEFT JOIN
		mCage AS c ON iou.wCageCodeIn = c.wCageCodeIn
	LEFT JOIN
		mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		mAgent AS aUp WITH (NOLOCK) ON aUp.wAgentCodeIn = a.wUpLvlAgentCodeIn
    LEFT JOIN
    	mUsr AS u WITH (NOLOCK) ON u.RowID = iou.wUpdBy
    LEFT JOIN
    	mUsr AS uA WITH (NOLOCK) ON uA.RowID = iou.wAuthBy
	LEFT JOIN
		cteMarkerSum AS iouSum ON iouSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteMacauMarkerSum AS iouMacuaSum ON iouMacuaSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteForeignMarkerSum AS iouForeignSum ON iouForeignSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		cteSpMarkerSum AS spIouSum ON spIouSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		cteUpMarkerSum AS iouUpSum ON iouUpSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteUpMacauMarkerSum AS iouUpMacauSum ON iouUpMacauSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteUpForeignMarkerSum AS iouUpForeignSum ON iouUpForeignSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteUpSpMarkerSum AS spUpIouSum ON spUpIouSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteIOUPenalty AS iouPenalty ON iouPenalty.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteFreeze AS freeze ON freeze.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteUpFreeze AS upFreeze ON upFreeze.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		mCustomer mc on iou.wCustomerRid=mc.RowID
	CROSS JOIN
		(SELECT SUM(wAmount - wTotSetAmt) AS wUpLvMarkTotalAmount FROM eIOUTran a, cteAgentUpLv b WHERE a.wAgentCodeIn=b.wAgentCodeIn AND wTranType IN ('SO', 'IO', 'CIO','PO') AND wStatus = 'O')  AS iouSumUp 
	WHERE
		iou.RowID = @pRowID
	END 
	ELSE BEGIN
			;WITH cteAgentUpLv AS (
	    SELECT
    		wAgentLevel, wAgentCodeIn
	    FROM
    		mAgentLevel al
	    WHERE
    		al.wExpireYearMth = ''
	    AND
    		wLvlAgentCodeIn = @sAgentCodeIn
    ), cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wType, wCheckOutDateTime, wCageCodeIn, wAmount, wTotSetAmt, wFxRate, wCurrCode, wCompNo,
			wStatus, wTranType, wRateType, wDate, wAgentStaff, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn,
			wLastSettleDate, wReturnType, wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wIOUType, wAgentCodeInRoll, wPenaltyRtnAmount,
			wPenaltyRtnRid, wCurDateTime, wShift, wCounter, wOrgDate, wRefNo, wCustomerRid, wRollSource, wMaxIOUHoldAmt, wAuthBy
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wType, wCheckOutDateTime, wCageCodeIn, wAmount, wTotSetAmt, wFxRate, wCurrCode, wCompNo,
			wStatus, wTranType, wRateType, wDate, wAgentStaff, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn,
			wLastSettleDate, wReturnType, wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wIOUType, wAgentCodeInRoll, wPenaltyRtnAmount,
			wPenaltyRtnRid, wCurDateTime, wShift, wCounter, wOrgDate, wRefNo, wCustomerRid, wRollSource, wMaxIOUHoldAmt, wAuthBy 
			FROM arch.vwSpecialIOUTran AS vsit
	), cteMarkerSum AS (
    	SELECT 
        	wAgentCodeIn, 
			wMarkerTotalAmount = SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
            wMarkerCageTotalAmount = SUM(CASE WHEN wCageCodeIn = @sCageCodeIn THEN (CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END) ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
			wMarkerTotalAmount_Cash = SUM(CASE WHEN wIOUType = 'CH' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END ),
            wMarkerCageTotalAmount_Cash = SUM(CASE WHEN wCageCodeIn = @sCageCodeIn THEN (CASE WHEN wIOUType = 'CH' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END) ELSE 0 END)
		FROM 
        	eIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo 
		LEFT JOIN
			#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
        AND
        	wAgentCodeIn = @sAgentCodeIn
		AND 
			iou.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    )
	, cteMacauMarkerSum AS (
    	SELECT 
        	wAgentCodeIn, 
			wMarkerTotalAmount_Macau = SUM(CASE WHEN wIOUType = 'IOU' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
        FROM 
        	eIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
		LEFT JOIN
			#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
        AND
        	wAgentCodeIn = @sAgentCodeIn
		AND 
			iou.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    )
	, cteForeignMarkerSum AS (
    	SELECT 
        	wAgentCodeIn, 
			wMarkerTotalAmount_ForeignGrp = SUM(CASE WHEN wIOUType = 'IOU' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
        FROM 
        	eIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
		LEFT JOIN
			#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
        AND
        	wAgentCodeIn = @sAgentCodeIn
		AND 
			iou.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    )
	, cteSpMarkerSum AS (
    	SELECT 
        	wAgentCodeIn, 
            SUM((CASE WHEN wType = 'Y' AND iou.wCheckOutDateTime IS NOT NULL THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Yellow,
            SUM(CASE WHEN wType = 'Y' And wCageCodeIn = @sCageCodeIn THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Yellow,
			SUM((CASE WHEN wType = 'F' AND iou.wCheckOutDateTime IS NOT NULL THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Foreign,
            SUM(CASE WHEN wType = 'F' And wCageCodeIn = @sCageCodeIn THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Foreign
        FROM 
        	cteAllSpecialIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
        WHERE 
			wType In ('F','Y')
		AND
        	RIGHT(wTranType, 1) = 'O'
        AND
        	wAgentCodeIn = @sAgentCodeIn
		AND 
			iou.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    )
    , cteAllIOUPenalty AS 
    (
		SELECT wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wCurrCode, wActionType, wDisable_Current, wDisable_Permanent, wStatus FROM dbo.eIOUPenalty AS eip
		-- UNION ALL
		-- SELECT wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wCurrCode, wActionType, wDisable_Current, wDisable_Permanent, wStatus FROM arch.vwIOUPenalty AS vip
    )
	, cteIOUPenalty AS (
		Select 
			wAgentCodeIn,
			wIOUPenalty = SUM((ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0)))
		From 
			cteAllIOUPenalty ip
		LEFT JOIN
			#sCurrRate scr ON ip.wCurrCode = scr.wCurrCode
		Where 
			ip.wActionType = '' 
		AND 
			ip.wDisable_Current != 1 
		AND
			ip.wDisable_Permanent != 1 
		AND 
			ip.wStatus = 'O'
		AND
			wAgentCodeIn = @sAgentCodeIn
		GROUP BY 
			wAgentCodeIn
	)
	, cteAllCapitalTran AS (
		SELECT RowID, wAgentCodeIn, wTranType, wAmount, wCompNo, wCurrCode, wType FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wTranType, wAmount, wCompNo, wCurrCode, wType FROM arch.vwCapitalTran AS vct WITH (nolock) 
	)
	, cteFreeze AS (
    	SELECT
        	cap.wAgentCodeIn, 
            wFreezeAmt = SUM((CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount) * ISNULL(scr.wFxRate,1))
        FROM
        	cteAllCapitalTran cap
        LEFT JOIN
        	mCompany c ON cap.wCompNo = c.wCompNo
		LEFT JOIN
			#sCurrRate scr ON cap.wCurrCode = scr.wCurrCode
        WHERE
        	wType = 'F'
		AND
			wAgentCodeIn = @sAgentCodeIn
		GROUP BY
			cap.wAgentCodeIn
	)
	, cteUpMarkerSum AS (
    	SELECT 
			wAgentCodeIn = @sAgentCodeIn,
			wUpMarkerTotalAmount = 
				SUM(
                    CASE WHEN c.wLocationGrp = @sIOULocationGrp AND wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END),
			--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
			wUpMarkerTotalAmount_Cash = 
				SUM(
                    CASE WHEN  wIOUType = 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
			--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
        FROM 
			#sAgentUpLv v 
        INNER JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        INNER JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		LEFT JOIN
			#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
		And
			v.wUpAgentCodeIn = @sAgentCodeIn

    )
	, cteUpMacauMarkerSum AS (
    	SELECT 
			wAgentCodeIn = @sAgentCodeIn,
			wUpMarkerTotalAmount_Macau = 
				SUM(
                    CASE WHEN wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
			--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END)
        FROM 
			#sAgentUpLv v 
        INNER JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        INNER JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
		LEFT JOIN
			#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
		And
			v.wUpAgentCodeIn = @sAgentCodeIn
		AND 
			ioux.wStatus = 'O'
	)
	, cteUpForeignMarkerSum AS (
		SELECT 
			wAgentCodeIn = @sAgentCodeIn,
			wUpMarkerTotalAmount_ForeignGrp = 
				SUM(
                    CASE WHEN wIOUType != 'CH' AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
			--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END)
        FROM 
		
			#sAgentUpLv v 
        INNER JOIN
        	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        INNER JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
		LEFT JOIN
			#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
		And
			v.wUpAgentCodeIn = @sAgentCodeIn
		AND 
			ioux.wStatus = 'O'

       
    )
	, cteUpSpMarkerSum AS (
 		SELECT 
			wAgentCodeIn = @sAgentCodeIn,
			wUpMarkerTotalAmount_Yellow = 
				SUM(
                    CASE WHEN ioux.wType = 'Y' AND ioux.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    --(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
					(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType Not In ('SO','TSO','CWO'))
                ) THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END),
			--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
			wUpMarkerTotalAmount_Foreign = 
				SUM(
                    CASE WHEN  ioux.wType = 'F' AND ioux.wCheckOutDateTime IS NOT NULL AND (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    --(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
					(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType Not In ('SO','TSO','CWO'))
                ) THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END)
			--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
        FROM 
			#sAgentUpLv v 
        INNER JOIN
        	cteAllSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
        INNER JOIN
        	mCompany c ON ioux.wCompNo = c.wCompNo
		LEFT JOIN 
			#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
        WHERE 
        	RIGHT(wTranType, 1) = 'O'
		 And
			wType In ('F','Y')
		And
			v.wUpAgentCodeIn = @sAgentCodeIn
		AND 
			ioux.wStatus = 'O'

    )
	, cteUpFreeze AS (
    	SELECT
        	wAgentCodeIn = @sAgentCodeIn,
            wUpFreezeAmt = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * ISNULL(scr.wFxRate,1))
        FROM
        	cteAllCapitalTran cap
        LEFT JOIN
        	mCompany c ON cap.wCompNo = c.wCompNo
		INNER JOIN 
			cteAgentUpLv a on cap.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			#sCurrRate scr ON cap.wCurrCode = scr.wCurrCode
        WHERE
        	wType = 'F'
	)
	
	SELECT
		iou.RowID, iou.wCompNo,wLocationGrp = @sIOULocationGrp,wLocationCName =  @sLocationCName, wLocationEName = @sLocationEName, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, iou.wCounter, CAST (iou.wTranType AS varchar(5)) AS wTranType, CAST (iou.wIOUType AS VARCHAR(10)) AS wIOUType,CAST(iou.wType AS VARCHAR(1)) AS wType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, 
		--iou.RowID, iou.wCompNo,wLocationGrp = @sIOULocationGrp,wLocationCName =  @sLocationCName, wLocationEName = @sLocationEName, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, iou.wCounter, CAST (iou.wTranType AS varchar(5)), CAST (iou.wIOUType AS VARCHAR(10),CAST(iou.wType AS VARCHAR(1), iou.wAgentCodeIn, iou.wAgentCodeInRoll, 
		iou.wAgentStaff, CASE WHEN (ISNULL(mc.wTelbCustomerID ,'') != '') THEN mc.wTelbCustomerID + ' ' ELSE '' END + isnull(mc.wCustCName,'') as wBorrower, iou.wOrgDate,CAST( iou.wRefNo AS VARCHAR(15)) AS wRefNo, iou.wCurrCode,iou.wAmount, wAmount_ToNew = iou.wAmount, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid,
		iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, 
		--CAST (iou.wReferRID AS VARCHAR(15)) AS wReferRID, iou.wLinkRefNo, iou.wPeriodCodeIn, 
		CAST (iou.wReferRID AS VARCHAR(15)) AS wReferRID, CAST (iou.wLinkRefNo AS VARCHAR(15)) AS wLinkRefNo, iou.wPeriodCodeIn, 
		iou.wUpdBy, iou.wUpdDt,
		c.wCName AS wCageCName,
		c.wEName AS wCageEName,
		a.wAgentCode AS wAgentCode,
		a.wCName AS wAgentCName,
		a.wEName AS wAgentEName,
		wMarkerTotalAmount = ISNULL(iouSum.wMarkerTotalAmount,0),
        wMarkerCageTotalAmount = ISNULL(iouSum.wMarkerCageTotalAmount,0),
		wMarkerTotalAmount_Cash = ISNULL(iouSum.wMarkerTotalAmount_Cash,0),
        wMarkerCageTotalAmount_Cash = ISNULL(iouSum.wMarkerCageTotalAmount_Cash,0),
		wMarkerTotalAmount_Macau = ISNULL(iouMacuaSum.wMarkerTotalAmount_Macau,0),
		wMarkerTotalAmount_ForeignGrp = ISNULL(iouForeignSum.wMarkerTotalAmount_ForeignGrp,0),
		wMarkerTotalAmount_Yellow = ISNULL(spIouSum.wMarkerTotalAmount_Yellow,0),
        wMarkerCageTotalAmount_Yellow = ISNULL(spIouSum.wMarkerCageTotalAmount_Yellow,0),
		wMarkerTotalAmount_Foreign = ISNULL(spIouSum.wMarkerTotalAmount_Foreign,0),
        wMarkerCageTotalAmount_Foreign = ISNULL(spIouSum.wMarkerCageTotalAmount_Foreign,0),
		wIOUPenalty = ISNULL(iouPenalty.wIOUPenalty,0),
		wUpMarkerTotalAmount = ISNULL(iouUpSum.wUpMarkerTotalAmount,0),
		wUpMarkerTotalAmount_Cash = ISNULL(iouUpSum.wUpMarkerTotalAmount_Cash,0),
		wUpMarkerTotalAmount_Macau = ISNULL(iouUpMacauSum.wUpMarkerTotalAmount_Macau,0),
		wUpMarkerTotalAmount_ForeignGrp = ISNULL(iouUpForeignSum.wUpMarkerTotalAmount_ForeignGrp,0),
		wUpMarkerTotalAmount_Foreign = ISNULL(spUpIouSum.wUpMarkerTotalAmount_Foreign,0),
		wUpMarkerTotalAmount_Yellow = ISNULL(spUpIouSum.wUpMarkerTotalAmount_Yellow,0),
		wFreezeAmt = ISNULL(freeze.wFreezeAmt,0),
		wUpFreezeAmt = ISNULL(upfreeze.wUpFreezeAmt,0),
		aUp.wAgentCode AS wUpLvAgentCode,
		iouSumUp.wUpLvMarkTotalAmount,
        u.wUsrId, u.wCName AS wUpdByCName,
        uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName,
        @sAgentLine AS wAgentLine,
		'' AS wMarkerTotalAmountStr,
        '' AS wMarkerCageTotalAmountStr,
		'' AS wMarkerUpTotalAmountStr,
		'' AS wBPlayRefNo,
		'' AS wBPlayAgentPortionStr,
		'N' AS wBPlayIsSecretPlay,
		iou.wRollSource,
		iou.wMaxIOUHoldAmt
	FROM
		cteAllSpecialIOUTran AS iou WITH (NOLOCK)
	LEFT JOIN
		mCage AS c ON iou.wCageCodeIn = c.wCageCodeIn
	LEFT JOIN
		mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		mAgent AS aUp WITH (NOLOCK) ON aUp.wAgentCodeIn = a.wUpLvlAgentCodeIn
    LEFT JOIN
    	mUsr AS u WITH (NOLOCK) ON u.RowID = iou.wUpdBy
    LEFT JOIN
    	mUsr AS uA WITH (NOLOCK) ON uA.RowID = iou.wAuthBy
	LEFT JOIN
		cteMarkerSum AS iouSum ON iouSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteMacauMarkerSum AS iouMacuaSum ON iouMacuaSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteForeignMarkerSum AS iouForeignSum ON iouForeignSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		cteSpMarkerSum AS spIouSum ON spIouSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		cteUpMarkerSum AS iouUpSum ON iouUpSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteUpMacauMarkerSum AS iouUpMacauSum ON iouUpMacauSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteUpForeignMarkerSum AS iouUpForeignSum ON iouUpForeignSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteUpSpMarkerSum AS spUpIouSum ON spUpIouSum.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteIOUPenalty AS iouPenalty ON iouPenalty.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteFreeze AS freeze ON freeze.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		cteUpFreeze AS upFreeze ON upFreeze.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		mCustomer mc on iou.wCustomerRid=mc.RowID
	CROSS JOIN
		(SELECT SUM(wAmount - wTotSetAmt) AS wUpLvMarkTotalAmount FROM eIOUTran a, cteAgentUpLv b WHERE a.wAgentCodeIn=b.wAgentCodeIn AND wTranType IN ('SO', 'IO', 'CIO','PO') AND wStatus = 'O') AS iouSumUp 
	WHERE
		iou.RowID = @pRowID
	END 

	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv

END







GO
