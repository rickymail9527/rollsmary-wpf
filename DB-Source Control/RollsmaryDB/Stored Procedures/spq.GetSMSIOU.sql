SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIOU]

	-- exec dbo.spqGetSMSIOU 1000106981
	/*
	 exec spq.GetSMSIOU 10000000010014,'Y'
	 exec spq.GetSMSIOU 10000000010000,''
	 exec spq.GetSMSIOU 100000010012,'F'
	*/
	-- exec spq.GetSMSIOU 10000000135629,''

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
		@sIsSecretPlay AS CHAR(1),
		@sDCLvlAgentCodeIn AS varchar(14),
		@sCFLabel VARCHAR(30)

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
		 SELECT 
    		@sAgentCodeIn		= iou.wAgentCodeIn, 
			@sCageCodeIn		= iou.wCageCodeIn,
			@sIOULocationGrp	= c.wLocationGrp
		FROM 
			eSpecialIOUTran iou
		INNER JOIN 
    		mCompany c ON c.wCompNo = iou.wCompNo 
		WHERE 
    		iou.RowID = @pRowID
	END
	SELECT @sLocationCName = wTitle FROM mLookUpLang WHERE wLang = 'CHN_T' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	SELECT @sLocationEName = wTitle FROM mLookUpLang WHERE wLang = 'ENG' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
		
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
		wMaxIOUHoldAmt					numeric(18,4),
		wRatio					        numeric(18,4),
		wCFLabel						VARCHAR(30)	     
	)
	--SELECT * FROM @tmpRtn RETURN 
	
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

	CREATE TABLE #tmpAgentFreeze_Source (
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wIOUAgentCodeIn VARCHAR(14)
		,wIOUAgentLevel INT
		,wIOURid BIGINT
		,wIOURefNo VARCHAR(15)
		,wFreezeAmt NUMERIC(18,4)
		,wSettleAmt NUMERIC(18,4)
		,wCurrCode VARCHAR(3)
		,wFxRate NUMERIC(18,6)
		--,wIsDirect CHAR(1)
		,wFreezeAmtHKD NUMERIC(18,4)
		,wSettleAmtHKD NUMERIC(18,4)
		,wMType varchar(10)
		,wIOUCompNo int
	)

	----------------------------------------------------------------------------------------------------------------------------------------------
	--get cf label
	SELECT @sCFLabel = mai.wType
	FROM RollsMary.dbo.mAgentIdentity AS mai
    WHERE mai.wValue = 'Y'
          AND mai.wAgentCodeIn = @sAgentCodeIn
          AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' )-- OP#45202[SMS]合資不活躍/合資不達標label結餘顯示
	----------------------------------------------------------------------------------------------------------------------------------------------

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	DECLARE @sBPlayRowID			AS BIGINT,
			@sBPlayDtlRowID			AS BIGINT,
			@sBPlayIsSecretPlay			AS CHAR(1)

	IF (@sBPlayRefNo != '') BEGIN
		SELECT @sBPlayRowID = RowID,@sBPlayIsSecretPlay = ISNULL(wIsSecretPlay,'N') FROM dbo.eBPlayTran ebt WHERE ebt.wRefNo = @sBPlayRefNo
		SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID,-1) FROM dbo.eBPlayTranDtl ebtd WHERE ebtd.wBPlayTranRID = @sBPlayRowID AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
		IF (@sBPlayDtlRowID != -1 AND @sBPlayIsSecretPlay != 'Y') BEGIN 
			INSERT INTO #sBPlayShareTelList
			EXEC spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;
			SELECT @sAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @sAgentCodeIn
		END 

	END 
	SELECT wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel 
	INTO #sDirectCreditAccAgentLst
	FROM dbo.fnGetDirectCreditAccAgentList(@sAgentCodeIn, 'Y')

	SELECT @sDCLvlAgentCodeIn = wLvlAgentCodeIn FROM #sDirectCreditAccAgentLst WHERE wAgentCodeIn = @sAgentCodeIn

	--SELECT * FROM #sDirectCreditAccAgentLst
	
	-- AgentLevel Set
	----------------------------------------------------------------------------------------------------
	-- 各層全線AgentLevel, 下面再按各層做Grouping
	INSERT INTO #sAgentUpLv (wUpAgentCodeIn, wGroupType, wAgentLevel, wAgentCodeIn, wUpAgentShareLevel, wShareLevel)
		SELECT 
    		al.wLvlAgentCodeIn, 'UP', MAX(al.wAgentLevel), al.wAgentCodeIn, MAX(al.wShareLevel), MAX(ax.wShareLevel)
		FROM 
    		mAgentLevel al
        LEFT JOIN
        	mAgent ax ON al.wAgentCodeIn = ax.wAgentCodeIn
		WHERE 
			al.wLvlAgentCodeIn = @sAgentCodeIn
		AND
        	al.wType = 'AGENT' And al.wExpireYearMth =''
        GROUP BY
        	al.wLvlAgentCodeIn, al.wAgentCodeIn
		ORDER BY
    		MAX(al.wAgentLevel)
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
		THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END)
	*/
	--;WITH cteAgentUpLv AS (
	--SELECT
	--	wAgentLevel, wAgentCodeIn
	--FROM
	--	mAgentLevel al
	--WHERE
	--	al.wExpireYearMth = ''
	--AND
	--	al.wLvlAgentCodeIn = @sAgentCodeIn
	--)
	--SELECT
	--    SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount) AS wUpFreezeAmt,
	--	cap.wCurrCode
	--INTO #tmpUpFreeze
	--FROM
	--	eCapitalTran cap
	--LEFT JOIN
	--	mCompany c ON cap.wCompNo = c.wCompNo
	--INNER JOIN 
	--	cteAgentUpLv a on cap.wAgentCodeIn = a.wAgentCodeIn
	--WHERE
	--	wType = 'F'
	--GROUP BY cap.wCurrCode

	INSERT INTO #tmpAgentFreeze_Source
	SELECT ctf.wAgentCodeIn
	,al.wAgentLevel
	,ctf.wIOUAgentCodeIn
	,ald.wAgentLevel AS wIOUAgentLevel
	,ctf.wIOURid
	,ctf.wIOURefNo
	,ctf.wFreezeAmt
	,ctf.wSettleAmt
	,ctf.wCurrCode
	,ctf.wFxRate
	--,CASE WHEN al.wAgentLevel >= dla.wlvlAgentLevel THEN 'Y' ELSE 'N' END AS wIsDirect
	,ctf.wFreezeAmt * (CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN (1/scr.wFxRate) ELSE ctf.wFxRate END)
	,ctf.wSettleAmt * (CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN (1/scr.wFxRate) ELSE ctf.wFxRate END)
	,ISNULL(iou.wIOUType,spiou.wType)
	,ISNULL(iou.wCompNo,spiou.wCompNo)
	FROM dbo.eCapitalTranFreezeDtl ctf   
	INNER JOIN #sAgentUpLv al ON al.wAgentCodeIn = ctf.wAgentCodeIn AND ctf.wEndDate IS null
	INNER JOIN #sAgentUpLv ald ON ald.wAgentCodeIn = ctf.wIOUAgentCodeIn AND ctf.wEndDate IS NULL
	--INNER JOIN #sDirectCreditAccAgentLst dcaal ON dcaal.wAgentCodeIn = ctf.wIOUAgentCodeIn --AND dcaal.wLvlAgentCodeIn = @sAgentCodeIn
	LEFT JOIN dbo.eIOUTran iou ON ctf.wIOURid = iou.RowID AND ctf.wIOURefNo = iou.wRefNo
	LEFT JOIN dbo.eSpecialIOUTran spiou ON ctf.wIOURid = spiou.RowID AND ctf.wIOURefNo = spiou.wRefNo
	LEFT JOIN #sCurrRate scr ON ISNULL(iou.wCurrCode,spiou.wCurrCode) = scr.wToCurrCode

	SELECT
	    SUM(afs.wFreezeAmt - afs.wSettleAmt) AS wUpFreezeAmt,
		afs.wCurrCode
	INTO #tmpUpFreeze
	FROM
		#tmpAgentFreeze_Source afs
	GROUP BY afs.wCurrCode

	DECLARE @results varchar(500)
	SELECT @results = coalesce(@results + ',', '') +  wCurrCodeAvailable
	FROM mCompany GROUP BY wCurrCodeAvailable

	SET @sMarkerUpTotalAmountStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT cur.item + ',' + (CAST(ISNULL(SUM(CASE WHEN (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND miou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) AND miou.wTranType NOT IN ('TSO','CWO') --暫存 未取
				THEN (CASE WHEN (miou.wAmount - miou.wTotSetAmt) > miou.wMaxIOUHoldAmt AND miou.wMaxIOUHoldAmt <> 0 THEN miou.wMaxIOUHoldAmt ELSE (miou.wAmount - miou.wTotSetAmt) END) ELSE 0 END) - MAX(ISNULL(tuf.wUpFreezeAmt,0)),0) AS VARCHAR(30))) AS wAmt
			FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
			LEFT JOIN #sAgentUpLv v ON v.wUpAgentCodeIn = @sAgentCodeIn
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
			LEFT JOIN
        		dbo.mAgentIOU miou ON miou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(miou.wTranType, 1) = 'O' AND cur.item = miou.wCurrCode 
				AND RIGHT(wTranType, 1) = 'O' AND miou.wCheckOutDateTime IS NOT NULL 
				AND ISNULL(miou.wRollSource,'') <> 'HOLD_STORE'
				AND ISNULL(miou.wRollSource,'') <> 'HOLD_COMM'
				AND ISNULL(miou.wRollSource,'') <> 'TIMELY'
			LEFT JOIN #tmpUpFreeze tuf ON miou.wCurrCode = tuf.wCurrCode
			--WHERE 
			--	miou.wRollSource <> 'HOLD_STORE'
			--AND miou.wRollSource <> 'HOLD_COMM'
			GROUP BY 
				cur.item
			HAVING ISNULL(SUM(CASE WHEN (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND miou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) AND miou.wTranType NOT IN ('TSO','CWO') --暫存 未取
				THEN (CASE WHEN (miou.wAmount - miou.wTotSetAmt) > miou.wMaxIOUHoldAmt AND miou.wMaxIOUHoldAmt <> 0 THEN miou.wMaxIOUHoldAmt ELSE (miou.wAmount - miou.wTotSetAmt) END) ELSE 0 END) - MAX(ISNULL(tuf.wUpFreezeAmt,0)),0) <> 0
			) iou GROUP BY wAmt ORDER BY wAmt FOR XML PATH('')), '')
	-- Only get Local IOU outstanding total
	IF (@pType = '') BEGIN
		;WITH cteIOUPenalty AS (
			Select 
				wAgentCodeIn,
				wIOUPenalty = SUM((ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))) 
			From 
				eIOUPenalty ip
			LEFT JOIN
				#sCurrRate scr ON ip.wCurrCode = scr.wToCurrCode 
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
				tafs.wAgentCodeIn, SUM(tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) AS wFreezeAmt
			FROM
				#tmpAgentFreeze_Source tafs 
			WHERE 
				tafs.wAgentCodeIn = @sAgentCodeIn
			GROUP BY
				tafs.wAgentCodeIn
		)
		,cteMaxHoldIOUTran AS (
			SELECT wAgentCodeIn = @sAgentCodeIn, ioux.wCompNo, ioux.wGuid, SUM(ioux.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt, SUM(ioux.wAmount) AS wAmount, SUM(ioux.wTotSetAmt) AS wTotSetAmt, ioux.wCurrCode, ioux.wRateType, MAX(ioux.wFxRate) AS wFxRate,
					ioux.wIOUType
			FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
			WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			GROUP BY ioux.wCompNo,ioux.wGuid, ioux.wCurrCode, ioux.wRateType, ioux.wIOUType
			HAVING SUM(ioux.wMaxIOUHoldAmt) <> 0
		)
		,cteMaxHoldIOUTranSum AS (
			SELECT cmhi.wAgentCodeIn, 
				wUpMarkerTotalAmount = SUM((CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END)),
				wUpMarkerTotalAmount_Cash = SUM( CASE WHEN cmhi.wIOUType = 'CH' THEN (
					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
						ELSE 0 END),
				wUpMarkerTotalAmount_Macau = SUM( CASE WHEN cmhi.wIOUType != 'CH' AND c.wLocationGrp = @sMacauLocationGrp THEN (
					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
						ELSE 0 END),
				wUpMarkerTotalAmount_ForeignGrp = SUM( CASE WHEN cmhi.wIOUType != 'CH' AND c.wLocationGrp != @sMacauLocationGrp THEN (
					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
					ELSE 0 END)
			FROM cteMaxHoldIOUTran cmhi
			INNER JOIN
		    	mCompany c ON cmhi.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON cmhi.wCurrCode = scr.wToCurrCode
			GROUP BY cmhi.wAgentCodeIn
		)
		,cteMaxHoldSpIOUTran AS (
			SELECT wAgentCodeIn = @sAgentCodeIn, ioux.wCompNo,ioux.wGuid, SUM(ioux.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt, SUM(ioux.wAmount) AS wAmount, SUM(ioux.wTotSetAmt) AS wTotSetAmt, ioux.wCurrCode, ioux.wRateType, MAX(ioux.wFxRate) AS wFxRate,
				ioux.wType
			FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
			WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			 And
				wType In ('F','Y')
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND ioux.wCheckOutDateTime IS NOT NULL AND ioux.wTranType NOT IN ('TSO','CWO')
			GROUP BY ioux.wCompNo,ioux.wGuid, ioux.wCurrCode, ioux.wRateType, ioux.wType
			HAVING SUM(ioux.wMaxIOUHoldAmt) <> 0
		)
		,cteMaxHoldSpIOUTranSum AS (
			SELECT cmhsi.wAgentCodeIn,
				wUpMarkerTotalAmount_Yellow = SUM( CASE WHEN cmhsi.wType = 'Y' THEN (
					(CASE WHEN ((cmhsi.wAmount - cmhsi.wTotSetAmt) > cmhsi.wMaxIOUHoldAmt) THEN cmhsi.wMaxIOUHoldAmt ELSE (cmhsi.wAmount - cmhsi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhsi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhsi.wFxRate END))
						ELSE 0 END),
				wUpMarkerTotalAmount_Foreign = SUM( CASE WHEN cmhsi.wType = 'F' THEN (
					(CASE WHEN ((cmhsi.wAmount - cmhsi.wTotSetAmt) > cmhsi.wMaxIOUHoldAmt) THEN cmhsi.wMaxIOUHoldAmt ELSE (cmhsi.wAmount - cmhsi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhsi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhsi.wFxRate END))
						ELSE 0 END)
			FROM cteMaxHoldSpIOUTran cmhsi
			LEFT JOIN
				#sCurrRate scr ON cmhsi.wCurrCode = scr.wToCurrCode
			GROUP BY cmhsi.wAgentCodeIn
		)
		, cteUpMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn, 
				wUpMarkerTotalAmount = 
					SUM(
		                CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @sCurrCode AND ioux.wIOUType != 'CH' THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END),
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wUpMarkerTotalAmount_Cash = 
					SUM(
		                CASE WHEN ioux.wIOUType = 'CH' THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	mCompany c ON ioux.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wToCurrCode
			LEFT JOIN
				cteMaxHoldIOUTran cmhi ON ioux.wGuid = cmhi.wGuid
		    WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND cmhi.wGuid IS NULL
		)
		, cteUpMacauMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount_Macau = 
					SUM(
		                CASE WHEN ioux.wIOUType != 'CH' THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wToCurrCode
			LEFT JOIN
				cteMaxHoldIOUTran cmhi ON ioux.wGuid = cmhi.wGuid
		    WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND cmhi.wGuid IS NULL
		)
		, cteUpForeignMarkerSum AS (
  			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount_ForeignGrp = 
				SUM(
					CASE WHEN ioux.wIOUType != 'CH' THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wToCurrCode
			LEFT JOIN
				cteMaxHoldIOUTran cmhi ON ioux.wGuid = cmhi.wGuid
		    WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O' 
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND cmhi.wGuid IS NULL
		)
		, cteUpSpMarkerSum AS (
 			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount_Yellow = 
					SUM(
		                CASE WHEN ioux.wType = 'Y' AND ioux.wCheckOutDateTime IS NOT NULL AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
					 THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END),
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wUpMarkerTotalAmount_Foreign = 
					SUM(
		                CASE WHEN  ioux.wType = 'F' AND ioux.wCheckOutDateTime IS NOT NULL AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
					THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	mCompany c ON ioux.wCompNo = c.wCompNo
			LEFT JOIN 
				#sCurrRate scr ON ioux.wCurrCode = scr.wToCurrCode
			LEFT JOIN
				cteMaxHoldSpIOUTran cmhi ON ioux.wGuid = cmhi.wGuid
		    WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			 And
				ioux.wType In ('F','Y')
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND cmhi.wGuid IS NULL		
		)
		, cteUpFreeze AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn, 
				SUM(tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) AS wUpFreezeAmt,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'CH' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_CH,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'Y' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_Y,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'F' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_F,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'IOU' AND mc.wLocationGrp = @sMacauLocationGrp THEN 1 ELSE 0 END)) AS wUpFreezeAmt_Macau,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'IOU' AND mc.wLocationGrp != @sMacauLocationGrp THEN 1 ELSE 0 END)) AS wUpFreezeAmt_ForeignGrp
			FROM 
				#tmpAgentFreeze_Source tafs
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND tafs.wAgentCodeIn = sdcaal.wAgentCodeIn
			LEFT JOIN
				dbo.mCompany mc ON tafs.wIOUCompNo = mc.wCompNo
		)
		, cteIOUTranMaxIOUHold AS (
			SELECT  iou.wGuid, SUM(ei.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt
			FROM dbo.eIOUTran iou 
			LEFT JOIN dbo.eIOUTran ei ON ei.wGuid = iou.wGuid
			WHERE
				iou.RowID = @pRowID
			GROUP BY iou.wGuid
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
			wMarkerTotalAmount = cast(0 AS numeric(18,4)),--ISNULL(iouSum.wMarkerTotalAmount,0),
		    wMarkerCageTotalAmount = cast(0 AS numeric(18,4)),--ISNULL(iouSum.wMarkerCageTotalAmount,0),
			wMarkerTotalAmount_Cash = cast(0 AS numeric(18,4)),--ISNULL(iouSum.wMarkerTotalAmount_Cash,0),
		    wMarkerCageTotalAmount_Cash = cast(0 AS numeric(18,4)),--ISNULL(iouSum.wMarkerCageTotalAmount_Cash,0),
			wMarkerTotalAmount_Macau = cast(0 AS numeric(18,4)),--ISNULL(iouMacuaSum.wMarkerTotalAmount_Macau,0),
			wMarkerTotalAmount_ForeignGrp = cast(0 AS numeric(18,4)),--ISNULL(iouForeignSum.wMarkerTotalAmount_ForeignGrp,0),
			wMarkerTotalAmount_Yellow = cast(0 AS numeric(18,4)),--ISNULL(spIouSum.wMarkerTotalAmount_Yellow,0),
		    wMarkerCageTotalAmount_Yellow = cast(0 AS numeric(18,4)),--ISNULL(spIouSum.wMarkerCageTotalAmount_Yellow,0),
			wMarkerTotalAmount_Foreign = cast(0 AS numeric(18,4)),--ISNULL(spIouSum.wMarkerTotalAmount_Foreign,0),
		    wMarkerCageTotalAmount_Foreign = cast(0 AS numeric(18,4)),--ISNULL(spIouSum.wMarkerCageTotalAmount_Foreign,0),
			wIOUPenalty = ISNULL(iouPenalty.wIOUPenalty,0),
			wUpMarkerTotalAmount = ISNULL(iouUpSum.wUpMarkerTotalAmount,0) + ISNULL(cmhis.wUpMarkerTotalAmount,0),
			wUpMarkerTotalAmount_Cash = ISNULL(iouUpSum.wUpMarkerTotalAmount_Cash,0) + ISNULL(cmhis.wUpMarkerTotalAmount_Cash,0) - ISNULL(upFreeze.wUpFreezeAmt_CH,0),
			wUpMarkerTotalAmount_Macau = ISNULL(iouUpMacauSum.wUpMarkerTotalAmount_Macau,0) + ISNULL(cmhis.wUpMarkerTotalAmount_Macau,0) - ISNULL(upFreeze.wUpFreezeAmt_Macau,0),
			wUpMarkerTotalAmount_ForeignGrp = ISNULL(iouUpForeignSum.wUpMarkerTotalAmount_ForeignGrp,0) + ISNULL(cmhis.wUpMarkerTotalAmount_ForeignGrp,0) - ISNULL(upFreeze.wUpFreezeAmt_ForeignGrp,0),
			wUpMarkerTotalAmount_Foreign = ISNULL(spUpIouSum.wUpMarkerTotalAmount_Foreign,0) + ISNULL(cmhsis.wUpMarkerTotalAmount_Foreign,0) - ISNULL(upFreeze.wUpFreezeAmt_F,0),
			wUpMarkerTotalAmount_Yellow = ISNULL(spUpIouSum.wUpMarkerTotalAmount_Yellow,0) + ISNULL(cmhsis.wUpMarkerTotalAmount_Yellow,0) - ISNULL(upFreeze.wUpFreezeAmt_Y,0),
			wFreezeAmt = ISNULL(freeze.wFreezeAmt,0),
			wUpFreezeAmt = ISNULL(upfreeze.wUpFreezeAmt,0),
			aUp.wAgentCode AS wUpLvAgentCode,
			wUpLvMarkTotalAmount = cast(0 AS numeric(18,4)),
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
			cimi.wMaxIOUHoldAmt,
			ISNULL(tawt.wRatio,tawt2.Ratio) AS wRatio,
			ISNULL(@sCFLabel,'') AS wCFLabel
		FROM
			eIOUTran AS iou WITH (NOLOCK)
			--select wtelebetrid,* from eIOUTran where wtelebetrid in (select rowid from telb.eTelebetAgentWalletTran)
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
		--LEFT JOIN
		--	cteMarkerSum AS iouSum ON iouSum.wAgentCodeIn = a.wAgentCodeIn
		--LEFT JOIN 
		--	cteMacauMarkerSum AS iouMacuaSum ON iouMacuaSum.wAgentCodeIn = a.wAgentCodeIn
		--LEFT JOIN 
		--	cteForeignMarkerSum AS iouForeignSum ON iouForeignSum.wAgentCodeIn = a.wAgentCodeIn
		--LEFT JOIN
		--	cteSpMarkerSum AS spIouSum ON spIouSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			cteUpMarkerSum AS iouUpSum ON iouUpSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteUpMacauMarkerSum AS iouUpMacauSum ON iouUpMacauSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteUpForeignMarkerSum AS iouUpForeignSum ON iouUpForeignSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteUpSpMarkerSum AS spUpIouSum ON spUpIouSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			cteMaxHoldIOUTranSum cmhis ON cmhis.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			cteMaxHoldSpIOUTranSum cmhsis ON cmhsis.wAgentCodeIn = a.wAgentCodeIn 
		LEFT JOIN 
			cteIOUPenalty AS iouPenalty ON iouPenalty.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteFreeze AS freeze ON freeze.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteUpFreeze AS upFreeze ON upFreeze.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			mCustomer mc on iou.wCustomerRid=mc.RowID 
		LEFT JOIN 
			cteIOUTranMaxIOUHold cimi ON iou.wGuid = cimi.wGuid
		LEFT JOIN 
		    telb.eTelebetAgentWalletTran tawt ON tawt.wIOUGuid =  iou.wGuid
		LEFT JOIN 
		    SUNERP.dbo.TelebetWalletTran tawt2 ON tawt2.UUIDMarker =  iou.wGuid
		WHERE
			iou.RowID = @pRowID
	END 
	ELSE BEGIN
		;WITH 
		--cteMarkerSum AS (
		--	SELECT 
		--    	wAgentCodeIn, 
		--		wMarkerTotalAmount = SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
		--        wMarkerCageTotalAmount = SUM(CASE WHEN wCageCodeIn = @sCageCodeIn THEN (CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END) ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
		--		wMarkerTotalAmount_Cash = SUM(CASE WHEN wIOUType = 'CH' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END ),
		--        wMarkerCageTotalAmount_Cash = SUM(CASE WHEN wCageCodeIn = @sCageCodeIn THEN (CASE WHEN wIOUType = 'CH' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END) ELSE 0 END)
		--	FROM 
		--    	eIOUTran iou WITH (NOLOCK)
		--    INNER JOIN
		--    	mCompany c ON iou.wCompNo = c.wCompNo 
		--	LEFT JOIN
		--		#sCurrRate scr ON iou.wCurrCode = scr.wToCurrCode
		--    WHERE 
		--    	RIGHT(wTranType, 1) = 'O'
		--    AND
		--    	wAgentCodeIn = @sAgentCodeIn
		--	AND 
		--		iou.wStatus = 'O'
		--    GROUP BY
		--    	wAgentCodeIn
		--)
		--, cteMacauMarkerSum AS (
		--	SELECT 
		--    	wAgentCodeIn, 
		--		wMarkerTotalAmount_Macau = SUM(CASE WHEN wIOUType = 'IOU' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
		--    FROM 
		--    	eIOUTran iou WITH (NOLOCK)
		--    INNER JOIN
		--    	mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
		--	LEFT JOIN
		--		#sCurrRate scr ON iou.wCurrCode = scr.wToCurrCode
		--    WHERE 
		--    	RIGHT(wTranType, 1) = 'O'
		--    AND
		--    	wAgentCodeIn = @sAgentCodeIn
		--	AND 
		--		iou.wStatus = 'O'
		--    GROUP BY
		--    	wAgentCodeIn
		--)
		--, cteForeignMarkerSum AS (
		--	SELECT 
		--    	wAgentCodeIn, 
		--		wMarkerTotalAmount_ForeignGrp = SUM(CASE WHEN wIOUType = 'IOU' THEN ((wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END)) ELSE 0 END)
		--    FROM 
		--    	eIOUTran iou WITH (NOLOCK)
		--    INNER JOIN
		--    	mCompany c ON iou.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
		--	LEFT JOIN
		--		#sCurrRate scr ON iou.wCurrCode = scr.wToCurrCode
		--    WHERE 
		--    	RIGHT(wTranType, 1) = 'O'
		--    AND
		--    	wAgentCodeIn = @sAgentCodeIn
		--	AND 
		--		iou.wStatus = 'O'
		--    GROUP BY
		--    	wAgentCodeIn
		--)
		--, cteSpMarkerSum AS (
		--	SELECT 
		--    	wAgentCodeIn, 
		--        SUM((CASE WHEN wType = 'Y' AND iou.wCheckOutDateTime IS NOT NULL THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Yellow,
		--        SUM(CASE WHEN wType = 'Y' And wCageCodeIn = @sCageCodeIn THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Yellow,
		--		SUM((CASE WHEN wType = 'F' AND iou.wCheckOutDateTime IS NOT NULL THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' 1/THEN ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END)) AS wMarkerTotalAmount_Foreign,
		--        SUM(CASE WHEN wType = 'F' And wCageCodeIn = @sCageCodeIn THEN (wAmount - wTotSetAmt) * (CASE WHEN ISNULL(iou.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE iou.wFxRate END) ELSE 0 END) AS wMarkerCageTotalAmount_Foreign
		--    FROM 
		--    	eSpecialIOUTran iou WITH (NOLOCK)
		--    INNER JOIN
		--    	mCompany c ON iou.wCompNo = c.wCompNo
		--	LEFT JOIN 
		--		#sCurrRate scr ON iou.wCurrCode = scr.wToCurrCode
		--    WHERE 
		--		wType In ('F','Y')
		--	AND
		--    	RIGHT(wTranType, 1) = 'O'
		--    AND
		--    	wAgentCodeIn = @sAgentCodeIn
		--	AND 
		--		iou.wStatus = 'O'
		--    GROUP BY
		--    	wAgentCodeIn
		--)
		--, 
		cteIOUPenalty AS (
			Select 
				wAgentCodeIn,
				wIOUPenalty = SUM((ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0)))
			From 
				eIOUPenalty ip
			LEFT JOIN
				#sCurrRate scr ON ip.wCurrCode = scr.wToCurrCode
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
				tafs.wAgentCodeIn, SUM(tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) AS wFreezeAmt
			FROM
				#tmpAgentFreeze_Source tafs 
			WHERE 
				tafs.wAgentCodeIn = @sAgentCodeIn
			GROUP BY
				tafs.wAgentCodeIn
		)
		,cteMaxHoldIOUTran AS (
			SELECT wAgentCodeIn = @sAgentCodeIn, ioux.wCompNo, ioux.wGuid, SUM(ioux.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt, SUM(ioux.wAmount) AS wAmount, SUM(ioux.wTotSetAmt) AS wTotSetAmt, ioux.wCurrCode, ioux.wRateType, MAX(ioux.wFxRate) AS wFxRate,
					ioux.wIOUType
			FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
			WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			GROUP BY ioux.wCompNo,ioux.wGuid, ioux.wCurrCode, ioux.wRateType, ioux.wIOUType
			HAVING SUM(ioux.wMaxIOUHoldAmt) <> 0
		)
		,cteMaxHoldIOUTranSum AS (
			SELECT cmhi.wAgentCodeIn, 
				wUpMarkerTotalAmount = SUM((CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END)),
				wUpMarkerTotalAmount_Cash = SUM( CASE WHEN cmhi.wIOUType = 'CH' THEN (
					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
						ELSE 0 END),
				wUpMarkerTotalAmount_Macau = SUM( CASE WHEN cmhi.wIOUType != 'CH' AND c.wLocationGrp = @sMacauLocationGrp THEN (
					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
						ELSE 0 END),
				wUpMarkerTotalAmount_ForeignGrp = SUM( CASE WHEN cmhi.wIOUType != 'CH' AND c.wLocationGrp != @sMacauLocationGrp THEN (
					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
					ELSE 0 END)
			FROM cteMaxHoldIOUTran cmhi
			INNER JOIN
		    	mCompany c ON cmhi.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON cmhi.wCurrCode = scr.wToCurrCode
			GROUP BY cmhi.wAgentCodeIn
		)
		,cteMaxHoldSpIOUTran AS (
			SELECT wAgentCodeIn = @sAgentCodeIn, ioux.wCompNo,ioux.wGuid, SUM(ioux.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt, SUM(ioux.wAmount) AS wAmount, SUM(ioux.wTotSetAmt) AS wTotSetAmt, ioux.wCurrCode, ioux.wRateType, MAX(ioux.wFxRate) AS wFxRate,
				ioux.wType
			FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
			WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			 And
				wType In ('F','Y')
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND ioux.wCheckOutDateTime IS NOT NULL AND ioux.wTranType NOT IN ('TSO','CWO')
			GROUP BY ioux.wCompNo,ioux.wGuid, ioux.wCurrCode, ioux.wRateType, ioux.wType
			HAVING SUM(ioux.wMaxIOUHoldAmt) <> 0
		)
		,cteMaxHoldSpIOUTranSum AS (
			SELECT cmhsi.wAgentCodeIn,
				wUpMarkerTotalAmount_Yellow = SUM( CASE WHEN cmhsi.wType = 'Y' THEN (
					(CASE WHEN ((cmhsi.wAmount - cmhsi.wTotSetAmt) > cmhsi.wMaxIOUHoldAmt) THEN cmhsi.wMaxIOUHoldAmt ELSE (cmhsi.wAmount - cmhsi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhsi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhsi.wFxRate END))
						ELSE 0 END),
				wUpMarkerTotalAmount_Foreign = SUM( CASE WHEN cmhsi.wType = 'F' THEN (
					(CASE WHEN ((cmhsi.wAmount - cmhsi.wTotSetAmt) > cmhsi.wMaxIOUHoldAmt) THEN cmhsi.wMaxIOUHoldAmt ELSE (cmhsi.wAmount - cmhsi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhsi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhsi.wFxRate END))
						ELSE 0 END)
			FROM cteMaxHoldSpIOUTran cmhsi
			LEFT JOIN
				#sCurrRate scr ON cmhsi.wCurrCode = scr.wToCurrCode
			GROUP BY cmhsi.wAgentCodeIn
		)
		, cteUpMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount = 
					SUM(
		                CASE WHEN c.wLocationGrp = @sIOULocationGrp AND ioux.wCurrCode = @sCurrCode AND ioux.wIOUType != 'CH' THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END),
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wUpMarkerTotalAmount_Cash = 
					SUM(
		                CASE WHEN ioux.wIOUType = 'CH' 
				THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	mCompany c ON ioux.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wToCurrCode
			LEFT JOIN
				cteMaxHoldIOUTran cmhi ON ioux.wGuid = cmhi.wGuid
		    WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND cmhi.wGuid IS NULL
		)
		, cteUpMacauMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount_Macau = 
					SUM(
		                CASE WHEN ioux.wIOUType != 'CH' THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp = @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wToCurrCode
			LEFT JOIN
				cteMaxHoldIOUTran cmhi ON ioux.wGuid = cmhi.wGuid
		    WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND cmhi.wGuid IS NULL
		)
		, cteUpForeignMarkerSum AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount_ForeignGrp = 
				SUM(
					CASE WHEN ioux.wIOUType != 'CH' THEN ((ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END)) ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	mCompany c ON ioux.wCompNo = c.wCompNo AND c.wLocationGrp != @sMacauLocationGrp
			LEFT JOIN
				#sCurrRate scr ON ioux.wCurrCode = scr.wToCurrCode
			LEFT JOIN
				cteMaxHoldIOUTran cmhi ON ioux.wGuid = cmhi.wGuid
		    WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND cmhi.wGuid IS NULL
		   
		)
		, cteUpSpMarkerSum AS (
 			SELECT 
				wAgentCodeIn = @sAgentCodeIn,
				wUpMarkerTotalAmount_Yellow = 
					SUM(
		                CASE WHEN ioux.wType = 'Y' AND ioux.wCheckOutDateTime IS NOT NULL AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
					 THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END),
				--SUM(CASE WHEN wIOUType = 'IOU' THEN wAmount - wTotSetAmt ELSE 0 END * CASE WHEN (c.wLocationGrp = @sIOULocationGrp) THEN 1 ELSE 0 END),
				wUpMarkerTotalAmount_Foreign = 
					SUM(
		                CASE WHEN  ioux.wType = 'F' AND ioux.wCheckOutDateTime IS NOT NULL AND ioux.wTranType NOT IN ('TSO','CWO') --暫存 未取
					THEN (ioux.wAmount - ioux.wTotSetAmt) * (CASE WHEN ISNULL(ioux.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE ioux.wFxRate END) ELSE 0 END)
				--SUM(CASE WHEN wIOUType = 'CH' THEN wAmount - wTotSetAmt ELSE 0 END)
		    FROM 
				#sAgentUpLv v 
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND v.wAgentCodeIn = sdcaal.wAgentCodeIn
		    INNER JOIN
		    	eSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
		    INNER JOIN
		    	mCompany c ON ioux.wCompNo = c.wCompNo
			LEFT JOIN 
				#sCurrRate scr ON ioux.wCurrCode = scr.wToCurrCode
			LEFT JOIN
				cteMaxHoldSpIOUTran cmhi ON ioux.wGuid = cmhi.wGuid
		    WHERE 
		    	RIGHT(wTranType, 1) = 'O'
			 And
				ioux.wType In ('F','Y')
			And
				v.wUpAgentCodeIn = @sAgentCodeIn
			AND 
				ioux.wStatus = 'O'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
			AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
			AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
			AND cmhi.wGuid IS NULL
		)
		, cteUpFreeze AS (
			SELECT 
				wAgentCodeIn = @sAgentCodeIn, 
				SUM(tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) AS wUpFreezeAmt,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'CH' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_CH,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'Y' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_Y,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'F' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_F,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'IOU' AND mc.wLocationGrp = @sMacauLocationGrp THEN 1 ELSE 0 END)) AS wUpFreezeAmt_Macau,
				SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'IOU' AND mc.wLocationGrp != @sMacauLocationGrp THEN 1 ELSE 0 END)) AS wUpFreezeAmt_ForeignGrp
			FROM 
				#tmpAgentFreeze_Source tafs
			INNER JOIN #sDirectCreditAccAgentLst sdcaal ON sdcaal.wLvlAgentCodeIn = @sDCLvlAgentCodeIn AND tafs.wAgentCodeIn = sdcaal.wAgentCodeIn
			LEFT JOIN
				dbo.mCompany mc ON tafs.wIOUCompNo = mc.wCompNo
		)
		, cteIOUTranMaxIOUHold AS (
			SELECT  iou.wGuid, SUM(ei.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt
			FROM dbo.eSpecialIOUTran iou 
			LEFT JOIN dbo.eSpecialIOUTran ei ON ei.wGuid = iou.wGuid
			WHERE
				iou.RowID = @pRowID
			GROUP BY iou.wGuid
		)
		
		SELECT
			iou.RowID, iou.wCompNo,wLocationGrp = @sIOULocationGrp,wLocationCName =  @sLocationCName, wLocationEName = @sLocationEName, iou.wCageCodeIn, iou.wDate, 
			iou.wCurDateTime, iou.wShift, iou.wCounter, CAST (iou.wTranType AS varchar(5)) AS wTranType, CAST (iou.wIOUType AS VARCHAR(10)) AS wIOUType,CAST(iou.wType AS VARCHAR(1)) AS wType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, 
			--iou.RowID, iou.wCompNo,wLocationGrp = @sIOULocationGrp,wLocationCName =  @sLocationCName, wLocationEName = @sLocationEName, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, iou.wCounter, CAST (iou.wTranType AS varchar(5)), CAST (iou.wIOUType AS VARCHAR(10),CAST(iou.wType AS VARCHAR(1), iou.wAgentCodeIn, iou.wAgentCodeInRoll, 
			iou.wAgentStaff, 
			CASE WHEN (ISNULL(mc.wTelbCustomerID ,'') != '') THEN mc.wTelbCustomerID + ' ' ELSE '' END + isnull(mc.wCustCName,'') as wBorrower, 
			iou.wOrgDate,CAST( iou.wRefNo AS VARCHAR(15)) AS wRefNo, (CASE WHEN iou.wCurrCode = 'VND' THEN 'DONG' ELSE iou.wCurrCode END) AS wCurrCode,
			iou.wAmount, wAmount_ToNew = iou.wAmount, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid,
			iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, 
			--CAST (iou.wReferRID AS VARCHAR(15)) AS wReferRID, iou.wLinkRefNo, iou.wPeriodCodeIn, 
			CAST (iou.wReferRID AS VARCHAR(15)) AS wReferRID, CAST (iou.wLinkRefNo AS VARCHAR(15)) AS wLinkRefNo, iou.wPeriodCodeIn, 
			iou.wUpdBy, iou.wUpdDt,
			c.wCName AS wCageCName,
			c.wEName AS wCageEName,
			a.wAgentCode AS wAgentCode,
			a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,
			wMarkerTotalAmount = cast(0 AS numeric(18,4)),--ISNULL(iouSum.wMarkerTotalAmount,0),
		    wMarkerCageTotalAmount = cast(0 AS numeric(18,4)),--ISNULL(iouSum.wMarkerCageTotalAmount,0),
			wMarkerTotalAmount_Cash = cast(0 AS numeric(18,4)),--ISNULL(iouSum.wMarkerTotalAmount_Cash,0),
		    wMarkerCageTotalAmount_Cash = cast(0 AS numeric(18,4)),--ISNULL(iouSum.wMarkerCageTotalAmount_Cash,0),
			wMarkerTotalAmount_Macau = cast(0 AS numeric(18,4)),--ISNULL(iouMacuaSum.wMarkerTotalAmount_Macau,0),
			wMarkerTotalAmount_ForeignGrp = cast(0 AS numeric(18,4)),--ISNULL(iouForeignSum.wMarkerTotalAmount_ForeignGrp,0),
			wMarkerTotalAmount_Yellow = cast(0 AS numeric(18,4)),--ISNULL(spIouSum.wMarkerTotalAmount_Yellow,0),
		    wMarkerCageTotalAmount_Yellow = cast(0 AS numeric(18,4)),--ISNULL(spIouSum.wMarkerCageTotalAmount_Yellow,0),
			wMarkerTotalAmount_Foreign = cast(0 AS numeric(18,4)),--ISNULL(spIouSum.wMarkerTotalAmount_Foreign,0),
		    wMarkerCageTotalAmount_Foreign = cast(0 AS numeric(18,4)),--ISNULL(spIouSum.wMarkerCageTotalAmount_Foreign,0),
			wIOUPenalty = ISNULL(iouPenalty.wIOUPenalty,0),
			wUpMarkerTotalAmount = ISNULL(iouUpSum.wUpMarkerTotalAmount,0) + ISNULL(cmhis.wUpMarkerTotalAmount,0),
			wUpMarkerTotalAmount_Cash = ISNULL(iouUpSum.wUpMarkerTotalAmount_Cash,0) + ISNULL(cmhis.wUpMarkerTotalAmount_Cash,0) - ISNULL(upFreeze.wUpFreezeAmt_CH,0),
			wUpMarkerTotalAmount_Macau = ISNULL(iouUpMacauSum.wUpMarkerTotalAmount_Macau,0) + ISNULL(cmhis.wUpMarkerTotalAmount_Macau,0) - ISNULL(upFreeze.wUpFreezeAmt_Macau,0),
			wUpMarkerTotalAmount_ForeignGrp = ISNULL(iouUpForeignSum.wUpMarkerTotalAmount_ForeignGrp,0) + ISNULL(cmhis.wUpMarkerTotalAmount_ForeignGrp,0) - ISNULL(upFreeze.wUpFreezeAmt_ForeignGrp,0),
			wUpMarkerTotalAmount_Foreign = ISNULL(spUpIouSum.wUpMarkerTotalAmount_Foreign,0) + ISNULL(cmhsis.wUpMarkerTotalAmount_Foreign,0) - ISNULL(upFreeze.wUpFreezeAmt_F,0),
			wUpMarkerTotalAmount_Yellow = ISNULL(spUpIouSum.wUpMarkerTotalAmount_Yellow,0) + ISNULL(cmhsis.wUpMarkerTotalAmount_Yellow,0) - ISNULL(upFreeze.wUpFreezeAmt_Y,0),
			wFreezeAmt = ISNULL(freeze.wFreezeAmt,0),
			wUpFreezeAmt = ISNULL(upfreeze.wUpFreezeAmt,0),
			aUp.wAgentCode AS wUpLvAgentCode,
			wUpLvMarkTotalAmount = cast(0 AS numeric(18,4)),
		    u.wUsrId, u.wCName AS wUpdByCName,
		    uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName,
		    @sAgentLine AS wAgentLine,
			'' AS wMarkerTotalAmountStr,
		    '' AS wMarkerCageTotalAmountStr,
			@sMarkerUpTotalAmountStr AS wMarkerUpTotalAmountStr,
			--'' AS wMarkerUpTotalAmountStr,
			'' AS wBPlayRefNo,
			'' AS wBPlayAgentPortionStr,
			'N' AS wBPlayIsSecretPlay,
			iou.wRollSource,
			cimi.wMaxIOUHoldAmt,
			NULL AS wRatio,
			ISNULL(@sCFLabel,'') AS wCFLabel
		FROM
			eSpecialIOUTran AS iou WITH (NOLOCK)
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
		--LEFT JOIN
		--	cteMarkerSum AS iouSum ON iouSum.wAgentCodeIn = a.wAgentCodeIn
		--LEFT JOIN 
		--	cteMacauMarkerSum AS iouMacuaSum ON iouMacuaSum.wAgentCodeIn = a.wAgentCodeIn
		--LEFT JOIN 
		--	cteForeignMarkerSum AS iouForeignSum ON iouForeignSum.wAgentCodeIn = a.wAgentCodeIn
		--LEFT JOIN
		--	cteSpMarkerSum AS spIouSum ON spIouSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			cteUpMarkerSum AS iouUpSum ON iouUpSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteUpMacauMarkerSum AS iouUpMacauSum ON iouUpMacauSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteUpForeignMarkerSum AS iouUpForeignSum ON iouUpForeignSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteUpSpMarkerSum AS spUpIouSum ON spUpIouSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			cteMaxHoldIOUTranSum cmhis ON cmhis.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			cteMaxHoldSpIOUTranSum cmhsis ON cmhsis.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteIOUPenalty AS iouPenalty ON iouPenalty.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteFreeze AS freeze ON freeze.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			cteUpFreeze AS upFreeze ON upFreeze.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN 
			mCustomer mc on iou.wCustomerRid=mc.RowID
		LEFT JOIN 
			cteIOUTranMaxIOUHold cimi ON iou.wGuid = cimi.wGuid
		WHERE
			iou.RowID = @pRowID
	END 

	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
		DROP TABLE #sBPlayShareTelList
	IF OBJECT_ID('tempdb..#tmpAgentFreeze_Source') IS NOT NULL
		DROP TABLE #tmpAgentFreeze_Source
	IF OBJECT_ID('tempdb..#tmpUpFreeze') IS NOT NULL
		DROP TABLE #tmpUpFreeze
	IF OBJECT_ID('tempdb..#sDirectCreditAccAgentLst') IS NOT NULL
		DROP TABLE #sDirectCreditAccAgentLst
   END



GO
