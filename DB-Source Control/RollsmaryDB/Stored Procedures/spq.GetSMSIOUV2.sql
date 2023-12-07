SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIOUV2]

	-- exec dbo.spqGetSMSIOU 1000106981
	/*
	 exec [spq].[GetSMSIOUV2] 10000000010014,'Y'
	 exec spq.GetSMSIOU 10000000010000,''
	 exec spq.GetSMSIOU 100000010012,'F'
	*/
	-- exec [spq].[GetSMSIOUV2] 10000000010000,''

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
		@sMarkerTotalAmountStr AS NVARCHAR(500) = '',
        @sMarkerCageTotalAmount AS NVARCHAR(500) = '',
		@sMarkerUpTotalAmountStr AS NVARCHAR(500) = '',
		@sBPlayRefNo	AS VARCHAR(20) = '',
		@sAgentPortionStr NVARCHAR(300) = '',
		@sIsSecretPlay AS CHAR(1)

	IF (@pType = '') BEGIN
		WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wCageCodeIn, wCurrCode, wBPlayRefNo, wCompNo FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wCageCodeIn, wCurrCode, wBPlayRefNo, wCompNo FROM arch.vwIOUTran AS vit WITH (nolock)
		)
		SELECT 
    		@sAgentCodeIn = iou.wAgentCodeIn, 
			@sCageCodeIn = iou.wCageCodeIn,
			@sIOULocationGrp = c.wLocationGrp,
			@sCurrCode = iou.wCurrCode,
			@sBPlayRefNo	= ISNULL(iou.wBPlayRefNo,'')
		FROM 
			cteAllIOUTran iou
		INNER JOIN 
    		dbo.mCompany c ON c.wCompNo = iou.wCompNo 
		WHERE 
    		iou.RowID = @pRowID

	END 

	ELSE 
	BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wCageCodeIn, wCompNo FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCageCodeIn, wCompNo FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		 SELECT 
    		@sAgentCodeIn		= iou.wAgentCodeIn, 
			@sCageCodeIn		= iou.wCageCodeIn,
			@sIOULocationGrp	= c.wLocationGrp
		FROM 
			cteAllSpecialIOUTran iou
		INNER JOIN 
    		dbo.mCompany c ON c.wCompNo = iou.wCompNo 
		WHERE 
    		iou.RowID = @pRowID
	END
	SELECT @sLocationCName = wTitle FROM dbo.mLookUpLang WHERE wLang = 'CHN_T' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	SELECT @sLocationEName = wTitle FROM dbo.mLookUpLang WHERE wLang = 'ENG' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	/*	
	DECLARE @tmpRtn TABLE(/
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
		  SELECT RowID, wIsSecretPlay, wRefNo FROM dbo.eBPlayTran AS ebpt WITH (nolock)
		  UNION ALL
		  SELECT RowID, wIsSecretPlay, wRefNo FROM arch.vwBPlayTran AS vbpt WITH (nolock)
	     )
		SELECT @sBPlayRowID = ebt.RowID,@sBPlayIsSecretPlay = ISNULL(ebt.wIsSecretPlay,'N') FROM cteAllBPlayTran ebt WHERE ebt.wRefNo = @sBPlayRefNo;

		WITH cteAllBPlayTranDtl AS
	     (
		  SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
		  UNION ALL
		  SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock)
	     )
		SELECT TOP 1 @sBPlayDtlRowID = ISNULL(ebtd.RowID,-1) FROM cteAllBPlayTranDtl ebtd WHERE ebtd.wBPlayTranRID = @sBPlayRowID AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
		
		IF (@sBPlayDtlRowID != -1 AND @sBPlayIsSecretPlay != 'Y') BEGIN 
			INSERT INTO #sBPlayShareTelList
			EXEC dbo.spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;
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
    		dbo.mAgentLevel a
		INNER JOIN
    		dbo.mAgentLevel b ON a.wLvlAgentCodeIn = b.wLvlAgentCodeIn
        LEFT JOIN
        	dbo.mAgent ax ON b.wAgentCodeIn = ax.wAgentCodeIn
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
		dbo.mAgentLevel al 
	INNER JOIN
		dbo.mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		dbo.mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCodeIn AND a.wGroupNo != ''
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

	--SET @sMarkerTotalAmountStr = ISNULL((SELECT wAmt + '||' FROM (
	--		SELECT iou.wCurrCode + ',' + CAST(SUM(wAmount - wTotSetAmt) AS VARCHAR(30)) AS wAmt
	--		FROM mAgentIOU iou WITH (NOLOCK)
	--		INNER JOIN mCompany c
	--			ON iou.wCompNo = c.wCompNo
	--		WHERE RIGHT(wTranType, 1) = 'O'
	--			AND wAgentCodeIn = @sAgentCodeIn
	--			AND iou.wTranType NOT IN ('TSO','CWO') --暫存 未取
	--			--AND c.wLocationGrp = @sIOULocationGrp
	--			--AND iou.wIOUType = 'IOU'
	--		GROUP BY 
	--			iou.wCurrCode
	--		) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')
	--SET @sMarkerCageTotalAmount = ISNULL((SELECT wAmt + '||' FROM (
	--		SELECT iou.wCurrCode + ',' + CAST(SUM(wAmount - wTotSetAmt) AS VARCHAR(30)) AS wAmt
	--		FROM eIOUTran iou WITH (NOLOCK)
	--		INNER JOIN mCompany c
	--			ON iou.wCompNo = c.wCompNo
	--		WHERE RIGHT(wTranType, 1) = 'O'
	--			AND wAgentCodeIn = @sAgentCodeIn
	--			AND c.wLocationGrp = @sIOULocationGrp
	--			AND iou.wCageCodeIn = @sCageCodeIn
	--			AND iou.wIOUType = 'IOU'
	--		GROUP BY
	--			iou.wCurrCode
	--		) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')
	/*
			SUM(
		             CASE WHEN  ioux.wType = 'F' AND ioux.wCheckOutDateTime IS NOT NULL AND (
		         	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		         	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		             --(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
			(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType != 'SO')
		         ) AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
		THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END)
	*/
	;WITH cteAllCapitalTran AS (
		SELECT ect.RowID, ect.wAgentCodeIn, ect.wTranType, ect.wAmount, ect.wCompNo, ect.wCurrCode, ect.wType FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wAgentCodeIn, vct.wTranType, vct.wAmount, vct.wCompNo, vct.wCurrCode, vct.wType FROM arch.vwCapitalTran AS vct WITH (nolock) 
	),
	cteAgentUpLv AS (
	SELECT
		al.wAgentLevel, al.wAgentCodeIn
	FROM
		dbo.mAgentLevel al
	WHERE
		al.wExpireYearMth = ''
	AND
		al.wLvlAgentCodeIn = @sAgentCodeIn
	)
	SELECT
	    wUpFreezeAmt = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount),
		cap.wCurrCode
	INTO #tmpUpFreeze
	FROM
		cteAllCapitalTran cap
	LEFT JOIN
		dbo.mCompany c ON cap.wCompNo = c.wCompNo
	INNER JOIN 
		cteAgentUpLv a on cap.wAgentCodeIn = a.wAgentCodeIn
	WHERE
		cap.wType = 'F'
	GROUP BY cap.wCurrCode

	SET @sMarkerUpTotalAmountStr = ISNULL((SELECT iou.wAmt + '||' FROM (
			SELECT miou.wCurrCode + ',' + (CAST(SUM(CASE WHEN (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND miou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) AND miou.wTranType NOT IN ('TSO','CWO') --暫存 未取
				THEN miou.wAmount - miou.wTotSetAmt ELSE 0 END)  - SUM(ISNULL(tuf.wUpFreezeAmt,0)) AS VARCHAR(30)))AS wAmt
			FROM 
				#sAgentUpLv v 
			INNER JOIN
        		dbo.mAgentIOU miou ON miou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(miou.wTranType, 1) = 'O'
			LEFT JOIN #tmpUpFreeze tuf ON miou.wCurrCode = tuf.wCurrCode
			WHERE 
        		RIGHT(miou.wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			--AND 
			--	miou.wMType = 'IOU'
			GROUP BY 
				miou.wCurrCode
			) iou GROUP BY iou.wAmt ORDER BY iou.wAmt FOR XML PATH('')), '')
	-- Only get Local IOU outstanding total
	IF (@pType = '') BEGIN
		;WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wIOUType, wAmount, wTotSetAmt, wCageCodeIn, wCompNo, wCurrCode, wTranType, wStatus,
		  wFxRate, wRateType, wCurDateTime, wShift, wCounter, wAgentCodeInRoll, wAgentStaff, wCreditDay, wPenaltyRate, wRemark,
		  wGuarantorCodeIn, wChqCodeIn, wLastSettleDate, wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wDate, wOrgDate,
		  wRefNo, wAmount_ToNew, wPenaltyRtnAmount, wPenaltyRtnRid, wReturnType, wRollSource, wAuthBy, wCustomerRid,wMaxIOUHoldAmt
		  FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wIOUType, wAmount, wTotSetAmt, wCageCodeIn, wCompNo, wCurrCode, wTranType, wStatus,
		  wFxRate, wRateType, wCurDateTime, wShift, wCounter, wAgentCodeInRoll, wAgentStaff, wCreditDay, wPenaltyRate, wRemark,
		  wGuarantorCodeIn, wChqCodeIn, wLastSettleDate, wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wDate, wOrgDate,
		  wRefNo, wAmount_ToNew, wPenaltyRtnAmount, wPenaltyRtnRid, wReturnType, wRollSource, wAuthBy, wCustomerRid,wMaxIOUHoldAmt 
		  FROM arch.vwIOUTran AS vit WITH (nolock)
		),
		cteAgentUpLv AS (
		    SELECT
				al.wAgentLevel, al.wAgentCodeIn
		    FROM
				dbo.mAgentLevel al
		    WHERE
				al.wExpireYearMth = ''
		    AND
				al.wLvlAgentCodeIn = @sAgentCodeIn
		),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wType, wCheckOutDateTime, wTranType, wAmount, wTotSetAmt, wRateType, wAgentCodeIn, wCompNo, wFxRate,
			wCurrCode, wCageCodeIn, wStatus 
			FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wType, wCheckOutDateTime, wTranType, wAmount, wTotSetAmt, wRateType, wAgentCodeIn, wCompNo, wFxRate,
			wCurrCode, wCageCodeIn, wStatus  
			FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		), 
		cteMarkerSum AS (
			SELECT 
		    	iou.wAgentCodeIn, 
				wMarkerTotalAmount = SUM(CASE WHEN iou.wIOUType = 'IOU' THEN iou.wAmount - iou.wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp AND iou.wCurrCode = @sCurrCode) THEN 1 ELSE 0 END),
		        wMarkerCageTotalAmount = SUM(CASE WHEN iou.wCageCodeIn = @sCageCodeIn THEN (CASE WHEN iou.wIOUType = 'IOU' THEN iou.wAmount - iou.wTotSetAmt ELSE 0 END) ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp AND iou.wCurrCode = @sCurrCode) THEN 1 ELSE 0 END),
				wMarkerTotalAmount_Cash = SUM(CASE WHEN iou.wIOUType = 'CH' THEN ((iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END ),
		        wMarkerCageTotalAmount_Cash = SUM(CASE WHEN iou.wCageCodeIn = @sCageCodeIn THEN (CASE WHEN iou.wIOUType = 'CH' THEN ((iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END) ELSE 0 END)
		    FROM 
		    	cteAllIOUTran iou WITH (NOLOCK)
		    INNER JOIN
		    	dbo.mCompany c ON iou.wCompNo = c.wCompNo 
			LEFT JOIN
				#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(iou.wTranType, 1) = 'O'
		    AND
		    	iou.wAgentCodeIn = @sAgentCodeIn
			AND 
					iou.wStatus = 'O'
		    GROUP BY
		    	iou.wAgentCodeIn
		)
		, cteMacauMarkerSum AS (
			SELECT 
		    	iou.wAgentCodeIn, 
				wMarkerTotalAmount_Macau = SUM(CASE WHEN iou.wIOUType = 'IOU' THEN ((iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
		    FROM 
		    	cteAllIOUTran iou WITH (NOLOCK)
		    INNER JOIN
		    	dbo.mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(iou.wTranType, 1) = 'O'
		    AND
		    	iou.wAgentCodeIn = @sAgentCodeIn
			AND 
				iou.wStatus = 'O'
		    GROUP BY
		    	iou.wAgentCodeIn
		)
		, cteForeignMarkerSum AS (
			SELECT 
		    	iou.wAgentCodeIn, 
				wMarkerTotalAmount_ForeignGrp = SUM(CASE WHEN iou.wIOUType = 'IOU' THEN ((iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
		    FROM 
		    	cteAllIOUTran iou WITH (NOLOCK)
		    INNER JOIN
		    	dbo.mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(iou.wTranType, 1) = 'O'
		    AND
		    	iou.wAgentCodeIn = @sAgentCodeIn
			AND 
				iou.wStatus = 'O'
		    GROUP BY
		    	iou.wAgentCodeIn
		)
		, cteSpMarkerSum AS (
			SELECT 
		    	iou.wAgentCodeIn, 
		        SUM((CASE WHEN iou.wType = 'Y' AND iou.wCheckOutDateTime IS NOT NULL THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Yellow,
		        SUM(CASE WHEN iou.wType = 'Y' And  iou.wCageCodeIn = @sCageCodeIn THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Yellow,
				SUM((CASE WHEN iou.wType = 'F' AND iou.wCheckOutDateTime IS NOT NULL THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Foreign,
		        SUM(CASE WHEN iou.wType = 'F' And iou.wCageCodeIn = @sCageCodeIn THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Foreign
		    FROM 
		    	cteAllSpecialIOUTran iou WITH (NOLOCK)
		    INNER JOIN
		    	dbo.mCompany c ON iou.wCompNo = c.wCompNo 
			LEFT JOIN 
				#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		    WHERE 
				iou.wType In ('F','Y')
			AND
		    	RIGHT(iou.wTranType, 1) = 'O'
		    AND
		    	iou.wAgentCodeIn = @sAgentCodeIn
			AND 
				iou.wStatus = 'O'
		    GROUP BY
		    	iou.wAgentCodeIn
		),
		cteAllIOUPenalty AS 
	     (
		    SELECT RowID, wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wCurrCode, wActionType, wDisable_Current, 
			wDisable_Permanent, wStatus
			FROM dbo.eIOUPenalty AS eip WITH (nolock)
		    -- UNION ALL
		    -- SELECT RowID, wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wCurrCode, wActionType, wDisable_Current, 
			-- wDisable_Permanent, wStatus 
			-- FROM arch.vwIOUPenalty AS vip WITH (nolock)
	     )
		, cteIOUPenalty AS (
			Select 
				ip.wAgentCodeIn,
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
				ip.wAgentCodeIn = @sAgentCodeIn
			GROUP BY 
				ip.wAgentCodeIn
		)
		, cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wAgentCodeIn, ect.wTranType, ect.wAmount, ect.wCompNo, ect.wCurrCode, ect.wType FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wAgentCodeIn, vct.wTranType, vct.wAmount, vct.wCompNo, vct.wCurrCode, vct.wType FROM arch.vwCapitalTran AS vct WITH (nolock) 
		)
		, cteFreeze AS (
			SELECT
		    	cap.wAgentCodeIn, 
		        wFreezeAmt = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * ISNULL(scr.wFxRate,1))
		    FROM
		    	cteAllCapitalTran cap
		    LEFT JOIN
		    	dbo.mCompany c ON cap.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON cap.wCurrCode = scr.wCurrCode 
		    WHERE
		    	cap.wType = 'F'
			AND
				cap.wAgentCodeIn = @sAgentCodeIn
			GROUP BY
				cap.wAgentCodeIn
		)
		, cteUpMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount = 
					SUM(
		                CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @sCurrCode AND ioux.wIOUType != 'CH' AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
		            ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END),
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wUpMarkerTotalAmount_Cash = 
					SUM(
		                CASE WHEN ioux.wIOUType = 'CH' AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
		            ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
		    INNER JOIN
		    	cteAllIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	dbo.mCompany c ON ioux.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(ioux.wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn

		)
		, cteUpMacauMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount_Macau = 
					SUM(
		                CASE WHEN ioux.wIOUType != 'CH' AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
		            ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
			
				#sAgentUpLv v 
		    INNER JOIN
		    	cteAllIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	dbo.mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(ioux.wTranType, 1) = 'O'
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
					CASE WHEN ioux.wIOUType != 'CH' AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
		            ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
		    FROM 
			
				#sAgentUpLv v 
		    INNER JOIN
		    	cteAllIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	dbo.mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(ioux.wTranType, 1) = 'O'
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
						(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType != 'SO')
		            ) AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
					 THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END),
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wUpMarkerTotalAmount_Foreign = 
					SUM(
		                CASE WHEN  ioux.wType = 'F' AND ioux.wCheckOutDateTime IS NOT NULL AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                --(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
						(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType != 'SO')
		            ) AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
					THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
		    INNER JOIN
		    	cteAllSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	dbo.mCompany c ON ioux.wCompNo = c.wCompNo
			LEFT JOIN 
				#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(ioux.wTranType, 1) = 'O'
			 And
				ioux.wType In ('F','Y')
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
		    	dbo.mCompany c ON cap.wCompNo = c.wCompNo
			INNER JOIN 
				cteAgentUpLv a on cap.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				#sCurrRate scr ON cap.wCurrCode = scr.wCurrCode
		    WHERE
		    	cap.wType = 'F'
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
			wUpFreezeAmt = ISNULL(upFreeze.wUpFreezeAmt,0),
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
			cteAllIOUTran AS iou WITH (NOLOCK)
		LEFT JOIN
			dbo.mCage AS c ON iou.wCageCodeIn = c.wCageCodeIn
		LEFT JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.mAgent AS aUp WITH (NOLOCK) ON aUp.wAgentCodeIn = a.wUpLvlAgentCodeIn
		LEFT JOIN
			dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = iou.wUpdBy
		LEFT JOIN
			dbo.mUsr AS uA WITH (NOLOCK) ON uA.RowID = iou.wAuthBy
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
			dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
		CROSS JOIN
			(SELECT SUM(a.wAmount - a.wTotSetAmt) AS wUpLvMarkTotalAmount FROM dbo.eIOUTran a, cteAgentUpLv b WHERE a.wAgentCodeIn=b.wAgentCodeIn AND a.wTranType IN ('SO', 'IO', 'CIO','PO') AND a.wStatus = 'O')  AS iouSumUp 
		WHERE
			iou.RowID = @pRowID
	END 
	ELSE BEGIN
		;WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wIOUType, wAmount, wTotSetAmt, wCageCodeIn, wCompNo, wTranType, wCurrCode, wStatus,
		  wFxRate, wRateType
		  FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wIOUType, wAmount, wTotSetAmt, wCageCodeIn, wCompNo, wTranType, wCurrCode, wStatus,
		  wFxRate, wRateType FROM arch.vwIOUTran AS vit WITH (nolock)
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wType, wCheckOutDateTime, wCageCodeIn, wAmount, wTotSetAmt, wFxRate, wCurrCode, wCompNo,
			wStatus, wTranType, wRateType, wDate, wAgentStaff, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn,
			wLastSettleDate, wReturnType, wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wIOUType, wAgentCodeInRoll, wPenaltyRtnAmount,
			wPenaltyRtnRid, wCurDateTime, wShift, wCounter, wOrgDate, wRefNo, wCustomerRid, wRollSource, wMaxIOUHoldAmt, wAuthBy
			FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wType, wCheckOutDateTime, wCageCodeIn, wAmount, wTotSetAmt, wFxRate, wCurrCode, wCompNo,
			wStatus, wTranType, wRateType, wDate, wAgentStaff, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn,
			wLastSettleDate, wReturnType, wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wIOUType, wAgentCodeInRoll, wPenaltyRtnAmount,
			wPenaltyRtnRid, wCurDateTime, wShift, wCounter, wOrgDate, wRefNo, wCustomerRid, wRollSource, wMaxIOUHoldAmt, wAuthBy 
			FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		), cteAgentUpLv AS (
		    SELECT
				al.wAgentLevel, al.wAgentCodeIn
		    FROM
				dbo.mAgentLevel al
		    WHERE
				al.wExpireYearMth = ''
		    AND
				al.wLvlAgentCodeIn = @sAgentCodeIn
		), cteMarkerSum AS (
			SELECT 
		    	iou.wAgentCodeIn, 
				wMarkerTotalAmount = SUM(CASE WHEN iou.wIOUType = 'IOU' THEN iou.wAmount - iou.wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
		        wMarkerCageTotalAmount = SUM(CASE WHEN iou.wCageCodeIn = @sCageCodeIn THEN (CASE WHEN iou.wIOUType = 'IOU' THEN iou.wAmount - iou.wTotSetAmt ELSE 0 END) ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wMarkerTotalAmount_Cash = SUM(CASE WHEN iou.wIOUType = 'CH' THEN ((iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END ),
		        wMarkerCageTotalAmount_Cash = SUM(CASE WHEN iou.wCageCodeIn = @sCageCodeIn THEN (CASE WHEN iou.wIOUType = 'CH' THEN ((iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END) ELSE 0 END)
			FROM 
		    	cteAllIOUTran iou WITH (NOLOCK)
		    INNER JOIN
		    	dbo.mCompany c ON iou.wCompNo = c.wCompNo 
			LEFT JOIN
				#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(iou.wTranType, 1) = 'O'
		    AND
		    	iou.wAgentCodeIn = @sAgentCodeIn
			AND 
				iou.wStatus = 'O'
		    GROUP BY
		    	iou.wAgentCodeIn
		)
		, cteMacauMarkerSum AS (
			SELECT 
		    	iou.wAgentCodeIn, 
				wMarkerTotalAmount_Macau = SUM(CASE WHEN iou.wIOUType = 'IOU' THEN ((iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
		    FROM 
		    	cteAllIOUTran iou WITH (NOLOCK)
		    INNER JOIN
		    	dbo.mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(iou.wTranType, 1) = 'O'
		    AND
		    	iou.wAgentCodeIn = @sAgentCodeIn
			AND 
				iou.wStatus = 'O'
		    GROUP BY
		    	iou.wAgentCodeIn
		)
		, cteForeignMarkerSum AS (
			SELECT 
		    	iou.wAgentCodeIn, 
				wMarkerTotalAmount_ForeignGrp = SUM(CASE WHEN iou.wIOUType = 'IOU' THEN ((iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
		    FROM 
		    	cteAllIOUTran iou WITH (NOLOCK)
		    INNER JOIN
		    	dbo.mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(iou.wTranType, 1) = 'O'
		    AND
		    	iou.wAgentCodeIn = @sAgentCodeIn
			AND 
				iou.wStatus = 'O'
		    GROUP BY
		    	iou.wAgentCodeIn
		)
		, cteSpMarkerSum AS (
			SELECT 
		    	iou.wAgentCodeIn, 
		        SUM((CASE WHEN iou.wType = 'Y' AND iou.wCheckOutDateTime IS NOT NULL THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Yellow,
		        SUM(CASE WHEN iou.wType = 'Y' And iou.wCageCodeIn = @sCageCodeIn THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Yellow,
				SUM((CASE WHEN iou.wType = 'F' AND iou.wCheckOutDateTime IS NOT NULL THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Foreign,
		        SUM(CASE WHEN iou.wType = 'F' And iou.wCageCodeIn = @sCageCodeIn THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Foreign
		    FROM 
		    	cteAllSpecialIOUTran iou WITH (NOLOCK)
		    INNER JOIN
		    	dbo.mCompany c ON iou.wCompNo = c.wCompNo
			LEFT JOIN 
				#sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		    WHERE 
				iou.wType In ('F','Y')
			AND
		    	RIGHT(iou.wTranType, 1) = 'O'
		    AND
		    	iou.wAgentCodeIn = @sAgentCodeIn
			AND 
				iou.wStatus = 'O'
		    GROUP BY
		    	iou.wAgentCodeIn
		),
		cteAllIOUPenalty AS 
	     (
		    SELECT RowID, wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wCurrCode, wActionType, wDisable_Current, wDisable_Permanent,
			wStatus
			FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		    -- UNION ALL
		    -- SELECT RowID, wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wCurrCode, wActionType, wDisable_Current, wDisable_Permanent,
			-- wStatus 
			-- FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     )
		, cteIOUPenalty AS (
			Select 
				ip.wAgentCodeIn,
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
				ip.wAgentCodeIn = @sAgentCodeIn
			GROUP BY 
				ip.wAgentCodeIn
		)
		, cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wAgentCodeIn, ect.wTranType, ect.wAmount, ect.wCompNo, ect.wCurrCode, ect.wType FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wAgentCodeIn, vct.wTranType, vct.wAmount, vct.wCompNo, vct.wCurrCode, vct.wType FROM arch.vwCapitalTran AS vct WITH (nolock) 
		)
		, cteFreeze AS (
			SELECT
		    	cap.wAgentCodeIn, 
		        wFreezeAmt = SUM((CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount) * ISNULL(scr.wFxRate,1))
		    FROM
		    	cteAllCapitalTran cap
		    LEFT JOIN
		    	dbo.mCompany c ON cap.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON cap.wCurrCode = scr.wCurrCode
		    WHERE
		    	cap.wType = 'F'
			AND
				cap.wAgentCodeIn = @sAgentCodeIn
			GROUP BY
				cap.wAgentCodeIn
		)
		, cteUpMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount = 
					SUM(
		                CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wIOUType != 'CH' AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
		            ) THEN ioux.wAmount - ioux.wTotSetAmt ELSE 0 END),
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wUpMarkerTotalAmount_Cash = 
					SUM(
		                CASE WHEN  ioux.wIOUType = 'CH' AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
		            ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
		    INNER JOIN
		    	cteAllIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	dbo.mCompany c ON ioux.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(ioux.wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn

		)
		, cteUpMacauMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount_Macau = 
					SUM(
		                CASE WHEN ioux.wIOUType != 'CH' AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
		            ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
		    INNER JOIN
		    	cteAllIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	dbo.mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(ioux.wTranType, 1) = 'O'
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
		                CASE WHEN ioux.wIOUType != 'CH' AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                (v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
		            ) THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
			
				#sAgentUpLv v 
		    INNER JOIN
		    	cteAllIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	dbo.mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(ioux.wTranType, 1) = 'O'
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
						(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType != 'SO')
		            ) AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
					THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END),
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wUpMarkerTotalAmount_Foreign = 
					SUM(
		                CASE WHEN  ioux.wType = 'F' AND ioux.wCheckOutDateTime IS NOT NULL AND (
		            	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
		            	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
		                --(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
						(v.wUpAgentShareLevel!=v.wShareLevel AND ioux.wTranType != 'SO')
		            ) AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
					THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
		    INNER JOIN
		    	cteAllSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	dbo.mCompany c ON ioux.wCompNo = c.wCompNo
			LEFT JOIN 
				#sCurrRate scr ON ioux.wCurrCode = scr.wCurrCode
		    WHERE 
		    	RIGHT(ioux.wTranType, 1) = 'O'
			 And
				ioux.wType In ('F','Y')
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
		    	dbo.mCompany c ON cap.wCompNo = c.wCompNo
			INNER JOIN 
				cteAgentUpLv a on cap.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				#sCurrRate scr ON cap.wCurrCode = scr.wCurrCode
		    WHERE
		    	cap.wType = 'F'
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
			wUpFreezeAmt = ISNULL(upFreeze.wUpFreezeAmt,0),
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
			dbo.mCage AS c ON iou.wCageCodeIn = c.wCageCodeIn
		LEFT JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.mAgent AS aUp WITH (NOLOCK) ON aUp.wAgentCodeIn = a.wUpLvlAgentCodeIn
		LEFT JOIN
			dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = iou.wUpdBy
		LEFT JOIN
			dbo.mUsr AS uA WITH (NOLOCK) ON uA.RowID = iou.wAuthBy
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
			dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
		CROSS JOIN
			(SELECT SUM(a.wAmount - a.wTotSetAmt) AS wUpLvMarkTotalAmount FROM cteAllIOUTran a, cteAgentUpLv b WHERE a.wAgentCodeIn=b.wAgentCodeIn AND a.wTranType IN ('SO', 'IO', 'CIO','PO') AND a.wStatus = 'O') AS iouSumUp 
		WHERE
			iou.RowID = @pRowID
	END 

	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv

END







GO
