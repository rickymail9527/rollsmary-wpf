SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSLineIOUOutstanding] (
	/*
		EXEC [spq].[GetSMSLineIOUOutstanding] 0, '', '', '1000031235', '', 'BTA01225', ''
		exec spqGetSMSLineIOUOutstanding '10','IOU','', '1000010209','HKD','BTA00354','dfsd'	-- AA1
		exec spq.GetSMSLineIOUOutstanding '10','IOU','', '1000010209','HKD','BTA00354','dfsd'	-- AA1
	*/
	@pIOUCompNo AS INT,
	@pIOUType AS VARCHAR(10),
	@pType AS VARCHAR(10),
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3),
	@pBPlayRefNo varchar(15) = '',
	@pRemark AS NVARCHAR(500),
	@pOutputType varchar(50) = '' -- BPLAYPORTION
)
AS
--DECLARE @pIOUCompNo AS INT = 0,
--        @pIOUType AS VARCHAR(10) = '',
--        @pType AS VARCHAR(10) = '',
--        @pAgentCodeIn VARCHAR(14) = '1000031235',
--        @pCurrCode VARCHAR(3) = '',
--        @pBPlayRefNo VARCHAR(15) = /*
--                                   	'BTA01215', 
--                                   */'BTA01215',
--        @pRemark AS NVARCHAR(500) = '',
--		@pOutputType varchar(50) = 'BPLAYPORTION';
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--/*
	-- EDMX --
    
	DECLARE @stmpIOU TABLE(
		wAgentCode NVARCHAR(20), 
		wGroupNo NVARCHAR(15), 
		wAgentNo NVARCHAR(20), 
		wAgentCName NVARCHAR(50),
        wAgentEName NVARCHAR(40), 
		wIsShareGrp CHAR(1), 
		wSmsSingleRoom  CHAR(1),
		wLineGrp NVARCHAR(10),
		wAgentCodeIn VARCHAR(14), 
		wGroupType VARCHAR(2) NOT NULL DEFAULT '', 
		wAgentLevel INT NOT NULL DEFAULT 0, 
		wAgentCode_Display nvarchar(30),
		wRollSMSUnderAgent char(1),
		wWrittenLang VARCHAR(50),
		wCurrCode VARCHAR(3),
		wLocationGrp VARCHAR(15),
		wLocationCName NVARCHAR(15),
		wLocationEName NVARCHAR(15),
		wIOUType VARCHAR(10),
		wType VARCHAR(10),
		wIOUPenalty  NUMERIC(18, 4),
        -- IOU
		wIOULocalOutstandingSole  NUMERIC(18, 4),
		wIOULocalOutstandingSoleLine  NUMERIC(18, 4),
		wIOULocalOutstandingAgent  NUMERIC(18, 4),
		wIOUGlobalOutstandingHKDSole  NUMERIC(18, 4),
		wIOUMacauOutstandingHKDSole  NUMERIC(18, 4),
		wIOUMacauOutstandingHKDSoleLine NUMERIC(18, 4),
		wIOUMacauOutstandingHKDAgent NUMERIC(18, 4),
		wIOUForeignOutstandingHKDSole NUMERIC(18, 4),
		wIOUForeignOutstandingHKDSoleLine NUMERIC(18, 4),
		wIOUForeignOutstandingHKDAgent NUMERIC(18, 4),
		wIOULocalOutstanding NUMERIC(18, 4),
		wIOUGlobalOutstandingHKD NUMERIC(18, 4),
		wIOUMacauOutstandingHKD NUMERIC(18, 4),
		wIOUForeignOutstandingHKD NUMERIC(18, 4),
		-- Cash Loan
        wIOULocalOutstandingCashSole NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKDSole NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDSoleLine NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDAgent NUMERIC(18, 4),
        wIOULocalOutstandingCash NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKD NUMERIC(18, 4),
        -- Operate
		wSIOULocalOutstandingYellowSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDSoleLine NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDAgent NUMERIC(18, 4),
		wSIOULocalOutstandingYellow NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKD NUMERIC(18, 4),
		-- Foreign
        wSIOULocalOutstandingForeignSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDSoleLine NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDAgent NUMERIC(18, 4),
        wSIOULocalOutstandingForeign NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKD NUMERIC(18, 4),
        -- Freeze
        wFreezeAmtSole NUMERIC(18, 4),
        wFreezeGlobalAmtSole NUMERIC(18, 4),
        wFreezeAmtHKDSole NUMERIC(18, 4),
        wFreezeGlobalAmtHKDSole NUMERIC(18, 4),
		wFreezeAmt NUMERIC(18, 4),
        wFreezeGlobalAmt NUMERIC(18, 4),
        wFreezeAmtHKD NUMERIC(18, 4),
        wFreezeGlobalAmtHKD NUMERIC(18, 4),
		wFreezeAmtAgent NUMERIC(18, 4),
        wFreezeGlobalAmtAgent NUMERIC(18, 4),
        wFreezeAmtHKDAgent NUMERIC(18, 4),
        wFreezeGlobalAmtHKDAgent NUMERIC(18, 4),
		wFreezeAmtSoleLine NUMERIC(18, 4),
		wFreezeGlobalAmtSoleLine NUMERIC(18, 4),
        wFreezeAmtHKDSoleLine NUMERIC(18, 4),
        wFreezeGlobalAmtHKDSoleLine NUMERIC(18, 4),
		wIOULocalOutstandingSoleStr  NVARCHAR(500),
		wIOULocalOutstandingAgentStr NVARCHAR(500),
		wIOULocalOutstandingStr NVARCHAR(500),
		wBPlayRefNo NVARCHAR(20),
		wBPlayAgentPortionStr NVARCHAR(300),
		wBPlayCompAgentPortionStr  NVARCHAR(300),
		wBPlayIsSecretPlay CHAR(1) ,
		wRemark NVARCHAR(500),
		wBPlayRatio numeric(18,4),

		wIsSameLineGrp VARCHAR(1),
		wCFLabelOrg VARCHAR(30)-- OP#45202[SMS]合資不活躍/合資不達標label of orginal trigger person
	);
	
	/*
		select * from @stmpIOU
		    RETURN; 
	--*/
    
	/*
	CREATE TABLE #tmpSkipAgent(
		wAgentCodeIn varchar(14)
	)

	--INSERT INTO #tmpSkipAgent( wAgentCodeIn)VALUES('')
	--INSERT INTO #tmpSkipAgent( wAgentCodeIn)VALUES('1000047061')


	IF (SELECT count(1) FROM #tmpSkipAgent sa WHERE sa.wAgentCodeIn = @pAgentCodeIn) > 0 BEGIN
		select * from @stmpIOU
		RETURN;
	END 
	--*/

	-- END EDMX --
	DECLARE @sIOULocationGrp VARCHAR(15)
	SELECT @sIOULocationGrp = wLocationGrp FROM dbo.mCompany WHERE wCompNo = @pIOUCompNo;
	--DECLARE @sCurrCode NVARCHAR(5) ='HKD'
	DECLARE @sLocationGrp	VARCHAR(15) ='mac01'
	DECLARE @sLocationCName		AS NVARCHAR(30)
	DECLARE @sLocationEName		AS NVARCHAR(30)
	SELECT @sLocationCName = wTitle FROM dbo.mLookUpLang WHERE wLang = 'CHN_T' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	SELECT @sLocationEName = wTitle FROM dbo.mLookUpLang WHERE wLang = 'ENG' and wCode = @sIOULocationGrp and wType = 'LOCATIONGRP'
	--SELECT @sCurrCode = wCurrCode FROM mCompany WHERE wCompNo = @pIOUCompNo
    CREATE TABLE #sAgentUpLv
    (
    	wUpAgentCodeIn  		VARCHAR(14) NOT NULL DEFAULT '',
    	wGroupType  			VARCHAR(2) NOT NULL DEFAULT '',
        wAgentLevel				INT NOT NULL DEFAULT 0,
        wAgentCodeIn			VARCHAR(14) NOT NULL DEFAULT '',
        wUpAgentShareLevel		INT DEFAULT 0,
        wShareLevel				INT DEFAULT 0,
		wIsSameLineGrp			VARCHAR(1) DEFAULT 'Y'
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

	CREATE TABLE #tmpIOU (
		wAgentCode NVARCHAR(20), 
		wGroupNo NVARCHAR(15), 
		wAgentNo NVARCHAR(20), 
		wAgentCName NVARCHAR(50),
        wAgentEName NVARCHAR(40), 
		wIsShareGrp CHAR(1), 
		wSmsSingleRoom  CHAR(1),
		wLineGrp NVARCHAR(10),
		wAgentCodeIn VARCHAR(14), 
		wGroupType VARCHAR(2) NOT NULL DEFAULT '', 
		wAgentLevel INT NOT NULL DEFAULT 0, 
		wAgentCode_Display nvarchar(30),
		wRollSMSUnderAgent char(1),
		wWrittenLang VARCHAR(50),
		wCurrCode VARCHAR(3),
		wLocationGrp VARCHAR(15),
		wLocationCName NVARCHAR(15),
		wLocationEName NVARCHAR(15),
		wIOUType VARCHAR(10),
		wType VARCHAR(10),
		wIOUPenalty  NUMERIC(18, 4),
        -- IOU
		wIOULocalOutstandingSole  NUMERIC(18, 4),
		wIOULocalOutstandingSoleLine  NUMERIC(18, 4),
		wIOULocalOutstandingAgent  NUMERIC(18, 4),
		wIOUGlobalOutstandingHKDSole  NUMERIC(18, 4),
		wIOUMacauOutstandingHKDSole  NUMERIC(18, 4),
		wIOUMacauOutstandingHKDSoleLine NUMERIC(18, 4),
		wIOUMacauOutstandingHKDAgent NUMERIC(18, 4),
		wIOUForeignOutstandingHKDSole NUMERIC(18, 4),
		wIOUForeignOutstandingHKDSoleLine NUMERIC(18, 4),
		wIOUForeignOutstandingHKDAgent NUMERIC(18, 4),
		wIOULocalOutstanding NUMERIC(18, 4),
		wIOUGlobalOutstandingHKD NUMERIC(18, 4),
		wIOUMacauOutstandingHKD NUMERIC(18, 4),
		wIOUForeignOutstandingHKD NUMERIC(18, 4),
		-- Cash Loan
        wIOULocalOutstandingCashSole NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKDSole NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDSoleLine NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDAgent NUMERIC(18, 4),
        wIOULocalOutstandingCash NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKD NUMERIC(18, 4),
        -- Operate
		wSIOULocalOutstandingYellowSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDSoleLine NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDAgent NUMERIC(18, 4),
		wSIOULocalOutstandingYellow NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKD NUMERIC(18, 4),
		-- Foreign
        wSIOULocalOutstandingForeignSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDSole NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDSoleLine NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDAgent NUMERIC(18, 4),
        wSIOULocalOutstandingForeign NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKD NUMERIC(18, 4),
        -- Freeze
        wFreezeAmtSole NUMERIC(18, 4),
        wFreezeGlobalAmtSole NUMERIC(18, 4),
        wFreezeAmtHKDSole NUMERIC(18, 4),
        wFreezeGlobalAmtHKDSole NUMERIC(18, 4),
		wFreezeAmt NUMERIC(18, 4),
        wFreezeGlobalAmt NUMERIC(18, 4),
        wFreezeAmtHKD NUMERIC(18, 4),
        wFreezeGlobalAmtHKD NUMERIC(18, 4),
		wFreezeAmtAgent NUMERIC(18, 4),
        wFreezeGlobalAmtAgent NUMERIC(18, 4),
        wFreezeAmtHKDAgent NUMERIC(18, 4),
        wFreezeGlobalAmtHKDAgent NUMERIC(18, 4),
		wFreezeAmtSoleLine NUMERIC(18, 4),
		wFreezeGlobalAmtSoleLine NUMERIC(18, 4),
        wFreezeAmtHKDSoleLine NUMERIC(18, 4),
        wFreezeGlobalAmtHKDSoleLine NUMERIC(18, 4),
		wIOULocalOutstandingSoleStr  NVARCHAR(500),
		wIOULocalOutstandingAgentStr NVARCHAR(500),
		wIOULocalOutstandingStr NVARCHAR(500),
		wBPlayRefNo NVARCHAR(20),
		wBPlayAgentPortionStr NVARCHAR(300),
		wBPlayCompAgentPortionStr  NVARCHAR(300),
		wBPlayIsSecretPlay CHAR(1) ,
		wRemark NVARCHAR(500),
		wBPlayRatio numeric(18,4),
		-- OP#7782
		wIsSameLineGrp VARCHAR(1)
	);
	CREATE CLUSTERED INDEX idx_tmp_tatmpIOU ON #tmpIOU(wAgentCodeIn)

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

	DECLARE @sBPlayRowID			AS BIGINT,
			@sBPlayDtlRowID			AS BIGINT,
			@sBPlayIsSecretPlay			AS CHAR(1) ='N',
			@sCFLabelOrg AS VARCHAR(30)

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	----------------------------------------------------------------------------------------------------------------------------------------------
	--get cf label of orginal trigger person
	SELECT @sCFLabelOrg = mai.wType
	FROM RollsMary.dbo.mAgentIdentity AS mai
	WHERE mai.wValue = 'Y'
	AND mai.wAgentCodeIn = @pAgentCodeIn
	AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' )-- OP#45202[SMS]合資不活躍/合資不達標label
	----------------------------------------------------------------------------------------------------------------------------------------------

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
			SELECT @sBPlayRowID = ebt.RowID,@sBPlayIsSecretPlay = ISNULL(ebt.wIsSecretPlay,'N') FROM dbo.eBPlayTran ebt WHERE ebt.wRefNo = @pBPlayRefNo;

			WITH cteAllBPlayTranDtl AS
		     (
				SELECT ebptd.RowID, ebptd.wBPlayTranRID, ebptd.wStatusPlace, ebptd.wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
				UNION ALL
				SELECT vbptd.RowID, vbptd.wBPlayTranRID, vbptd.wStatusPlace, vbptd.wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock)
		     )
			SELECT TOP 1 @sBPlayDtlRowID = ISNULL(ebtd.RowID,-1) FROM cteAllBPlayTranDtl ebtd WHERE ebtd.wBPlayTranRID = @sBPlayRowID AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
			IF (@sBPlayDtlRowID != -1) BEGIN 
				INSERT INTO #sBPlayShareTelList
				EXEC spq.GetSMSBPlayShareTelLst @sBPlayDtlRowID;
			END 

		END 

	----------------------------------------------------------------Insert other line's agents to the list----------------------------------------------------------------
	--OP#7782

	--SELECT * FROM #sBPlayShareTelList AS sbpstl;

	INSERT INTO #sAgentUpLv
	(
		wUpAgentCodeIn,
		wGroupType,
		wAgentLevel,
		wAgentCodeIn,
		wUpAgentShareLevel,
		wShareLevel,
		wIsSameLineGrp
	)
	SELECT mal.wLvlAgentCodeIn,
		   'UP',
		   MAX(mal.wAgentLevel),
		   mal.wAgentCodeIn,
		   MAX(mal.wShareLevel),
		   MAX(mal.wShareLevel),
		   'N'
	FROM #sBPlayShareTelList   AS sbpstl
	INNER JOIN dbo.mAgentLevel AS mal
		ON mal.wAgentCodeIn = sbpstl.wAgentCodeIn
		   AND mal.wLvlAgentCodeIn = mal.wAgentCodeIn
	LEFT JOIN #sAgentUpLv      AS saul
		ON saul.wAgentCodeIn = sbpstl.wAgentCodeIn AND saul.wUpAgentCodeIn = sbpstl.wAgentCodeIn
	WHERE saul.wUpAgentCodeIn IS NULL
		  AND mal.wType = 'AGENT'
		  AND mal.wExpireYearMth = ''
	GROUP BY mal.wLvlAgentCodeIn,
			 mal.wAgentCodeIn;

	--------------------------------------------------------------------------------------------------------------------------------


	-- 自己單一 (自己個人既M 大數)
    INSERT INTO #sAgentUpLv 
		SELECT 
        	wUpAgentCodeIn, '', wAgentLevel, wAgentCodeIn, wUpAgentShareLevel, wShareLevel, 'Y'
		FROM 
        	#sAgentUpLv 
        WHERE 
        	wUpAgentCodeIn=@pAgentCodeIn 
        AND
        	wAgentCodeIn=@pAgentCodeIn;
	----------------------------------------------------------------------------------------------------
	IF (ISNULL(@pOutputType, '') = '')
	BEGIN
		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT ectfd.RowID, ectfd.wAgentCodeIn, ectfd.wIOUAgentCodeIn, ectfd.wIOURid, ectfd.wIOURefNo, ectfd.wFreezeAmt, ectfd.wSettleAmt, ectfd.wCurrCode, ectfd.wFxRate, ectfd.wEndDate
			FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT vctfd.RowID, vctfd.wAgentCodeIn, vctfd.wIOUAgentCodeIn, vctfd.wIOURid, vctfd.wIOURefNo, vctfd.wFreezeAmt, vctfd.wSettleAmt, vctfd.wCurrCode, vctfd.wFxRate, vctfd.wEndDate 
			FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
		),
		cteAllIOUTran AS (
			  SELECT eit.RowID, eit.wRateType, eit.wIOUType, eit.wCompNo, eit.wCurrCode, eit.wRefNo FROM dbo.eIOUTran AS eit WITH (nolock)
			  UNION ALL
			  SELECT vit.RowID, vit.wRateType, vit.wIOUType, vit.wCompNo, vit.wCurrCode, vit.wRefNo FROM arch.vwIOUTran AS vit WITH (nolock)
		),
		cteAllSpecialIOUTran AS (
			SELECT esit.RowID, esit.wRateType, esit.wType, esit.wCompNo, esit.wRefNo FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT vsit.RowID, vsit.wRateType, vsit.wType, vsit.wCompNo, vsit.wRefNo FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		INSERT INTO #tmpAgentFreeze_Source
		SELECT ctf.wAgentCodeIn
		,0--al.wAgentLevel
		,ctf.wIOUAgentCodeIn
		,0--ald.wAgentLevel AS wIOUAgentLevel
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
		FROM cteAllCapitalTranFreezeDtl ctf   
		INNER JOIN (SELECT t.wAgentCodeIn FROM #sAgentUpLv t GROUP BY t.wAgentCodeIn) AS al ON al.wAgentCodeIn = ctf.wAgentCodeIn AND ctf.wEndDate IS NULL
		INNER JOIN (SELECT t.wAgentCodeIn FROM #sAgentUpLv t GROUP BY t.wAgentCodeIn) AS ald ON ald.wAgentCodeIn = ctf.wIOUAgentCodeIn AND ctf.wEndDate IS NULL
		--INNER JOIN #sAgentUpLv al ON al.wAgentCodeIn = ctf.wAgentCodeIn AND ctf.wEndDate IS null
		--INNER JOIN #sAgentUpLv ald ON ald.wAgentCodeIn = ctf.wIOUAgentCodeIn AND ctf.wEndDate IS NULL
		LEFT JOIN cteAllIOUTran iou ON ctf.wIOURid = iou.RowID AND ctf.wIOURefNo = iou.wRefNo
		LEFT JOIN cteAllSpecialIOUTran spiou ON ctf.wIOURid = spiou.RowID AND ctf.wIOURefNo = spiou.wRefNo
		LEFT JOIN #sCurrRate scr ON iou.wCurrCode = scr.wToCurrCode
		--WHERE al.wGroupType = 'UP'

		DECLARE @sIOUPenalty AS NUMERIC(18,4) = 0;

			WITH cteAllIOUPenalty AS 
			 (
				SELECT eip.RowID, eip.wCurPenaltyHKD, eip.wTotSettleAmtHKD, eip.wCurrCode, eip.wActionType, eip.wDisable_Current, eip.wDisable_Permanent,
				eip.wStatus, eip.wAgentCodeIn
				FROM dbo.eIOUPenalty AS eip WITH (nolock)
				UNION ALL
				SELECT vip.RowID, vip.wCurPenaltyHKD, vip.wTotSettleAmtHKD, vip.wCurrCode, vip.wActionType, vip.wDisable_Current, vip.wDisable_Permanent,
				vip.wStatus, vip.wAgentCodeIn 
				FROM arch.vwIOUPenalty AS vip WITH (nolock)
			 )
			Select 
				@sIOUPenalty = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))--  * (1/scr.wFxRate)
			From 
				cteAllIOUPenalty ip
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
				ip.wAgentCodeIn = @pAgentCodeIn

	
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
            		SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp AND siou.wCurrCode = @pCurrCode AND siou.wMType = 'IOU' AND (
                		v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                		v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
						(v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
					) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
				--澳門M大數
				@sIOUMacauOutstandingHKDSoleLine = 
            		SUM(CASE WHEN c.wLocationGrp = @sLocationGrp  AND  siou.wMType = 'IOU' AND (
                		v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                		v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
						(v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
					) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
				--海外廳M大數
				@sIOUForeignOutstandingHKDSoleLine = 
            		SUM(CASE WHEN c.wLocationGrp != @sLocationGrp AND siou.wMType = 'IOU' AND (
                		v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                		v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
						(v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
					) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
				@sIOUGlobalOutstandingCashHKDSoleLine =
					SUM(CASE WHEN siou.wMType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn))
    					 THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END)
			FROM
				#sAgentUpLv v 
			LEFT JOIN
        		dbo.mAgentIOU siou ON siou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(siou.wTranType, 1) = 'O'
			LEFT JOIN
        		dbo.mCompany c ON siou.wCompNo = c.wCompNo
			WHERE 
				v.wUpAgentCodeIn = @pAgentCodeIn
			And
				v.wGroupType = 'UP'
		
		
			SELECT 
				@sSIOUGlobalOutstandingYellowHKDSoleLine = 
					SUM(CASE WHEN siou.wMType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
                		v.wUpAgentShareLevel IS NULL OR
                		v.wUpAgentShareLevel=v.wShareLevel OR 
						(v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
					) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
				@sSIOUGlobalOutstandingForeignHKDSoleLine = 
					SUM(CASE WHEN siou.wMType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
                		v.wUpAgentShareLevel IS NULL OR
                		v.wUpAgentShareLevel=v.wShareLevel OR 
						(v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType Not In ('SO','TSO','CWO'))
					) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END)
			FROM
				#sAgentUpLv v 
			LEFT JOIN
        		dbo.mAgentIOU siou ON  siou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(siou.wTranType, 1) = 'O'
			LEFT JOIN
        		dbo.mCompany c ON siou.wCompNo = c.wCompNo
			WHERE 
				v.wUpAgentCodeIn = @pAgentCodeIn
			And
				v.wGroupType = 'UP'
	
			;WITH cteAllCapitalTran AS (
				SELECT ect.RowID, ect.wTranType, ect.wAmount, ect.wAgentCodeIn, ect.wCompNo, ect.wCurrCode, ect.wType FROM dbo.eCapitalTran AS ect WITH (nolock)
				UNION ALL
				SELECT vct.RowID, vct.wTranType, vct.wAmount, vct.wAgentCodeIn, vct.wCompNo, vct.wCurrCode, vct.wType FROM arch.vwCapitalTran AS vct WITH (nolock) 
			)
			SELECT
				@sFreezeAmtSoleLine = SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp AND cap.wCurrCode = @pCurrCode THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END), 
				@sFreezeGlobalAmtSoleLine = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount), 
				@sFreezeAmtHKDSoleLine = SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate) ELSE 0 END), 
				@sFreezeGlobalAmtHKDSoleLine = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate))
			FROM
				#sAgentUpLv v 
			INNER JOIN
        		cteAllCapitalTran cap ON cap.wAgentCodeIn = v.wAgentCodeIn
			LEFT JOIN
        		dbo.mCompany c ON cap.wCompNo = c.wCompNo
			LEFT JOIN
				#sCurrRate scr ON cap.wCurrCode = scr.wToCurrCode
			WHERE
        		cap.wType = 'F'
			And
				v.wUpAgentCodeIn = @pAgentCodeIn
			And
				v.wGroupType = 'UP'

	
	    ;WITH cteMaxHoldIOUTran AS (
	    		SELECT v.wUpAgentCodeIn AS wAgentCodeIn, ei.wCompNo, ei.wGuid, SUM(ei.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt, SUM(ei.wAmount) AS wAmount, SUM(ei.wTotSetAmt) AS wTotSetAmt, ei.wCurrCode, ei.wRateType, MAX(ei.wFxRate) AS wFxRate,
	    					ei.wIOUType
	    		FROM
	    			#sAgentUpLv v
	    		INNER JOIN
	    		    	dbo.eIOUTran ei ON  ei.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ei.wTranType, 1) = 'O'
	    		WHERE 
	    		   	RIGHT(ei.wTranType, 1) = 'O'
	    		AND 
	    			ei.wStatus = 'O'
	    		AND ISNULL(ei.wRollSource,'') <> 'HOLD_STORE'
	    		AND ISNULL(ei.wRollSource,'') <> 'HOLD_COMM'
				AND ISNULL(ei.wRollSource,'') <> 'TIMELY'
	    		GROUP BY v.wUpAgentCodeIn, ei.wCompNo,ei.wGuid, ei.wCurrCode, ei.wRateType, ei.wIOUType
	    		HAVING SUM(ei.wMaxIOUHoldAmt) <> 0
	    	),cteMaxHoldIOUTranSum AS (
	    			SELECT cmhi.wAgentCodeIn, 
	    				wUpMarkerTotalAmount = SUM((CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END)),
	    				wUpMarkerTotalAmount_Cash = SUM( CASE WHEN cmhi.wIOUType = 'CH' THEN (
	    					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
	    						ELSE 0 END),
	    				wUpMarkerTotalAmount_Macau = SUM( CASE WHEN cmhi.wIOUType != 'CH' AND c.wLocationGrp = @sLocationGrp THEN (
	    					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
	    						ELSE 0 END),
	    				wUpMarkerTotalAmount_ForeignGrp = SUM( CASE WHEN cmhi.wIOUType != 'CH' AND c.wLocationGrp != @sLocationGrp THEN (
	    					(CASE WHEN ((cmhi.wAmount - cmhi.wTotSetAmt) > cmhi.wMaxIOUHoldAmt) THEN cmhi.wMaxIOUHoldAmt ELSE (cmhi.wAmount - cmhi.wTotSetAmt) END) * (CASE WHEN ISNULL(cmhi.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE cmhi.wFxRate END))
	    					ELSE 0 END)
	    			FROM cteMaxHoldIOUTran cmhi
	    			INNER JOIN
	    		    	dbo.mCompany c ON cmhi.wCompNo = c.wCompNo
	    			LEFT JOIN
	    				#sCurrRate scr ON cmhi.wCurrCode = scr.wToCurrCode
	    			GROUP BY cmhi.wAgentCodeIn
	    	)
	    	,cteMaxHoldSpIOUTran AS (
	    		SELECT v.wUpAgentCodeIn AS wAgentCodeIn, ioux.wCompNo,ioux.wGuid, SUM(ioux.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt, SUM(ioux.wAmount) AS wAmount, SUM(ioux.wTotSetAmt) AS wTotSetAmt, ioux.wCurrCode, ioux.wRateType, MAX(ioux.wFxRate) AS wFxRate,
	    			ioux.wType
	    		FROM
	    			#sAgentUpLv v
	    		INNER JOIN
	    	    	dbo.eSpecialIOUTran ioux ON ioux.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(ioux.wTranType, 1) = 'O'
	    		WHERE 
	    	    	RIGHT(ioux.wTranType, 1) = 'O'
	    		 And
	    			ioux.wType In ('F','Y')
	    		AND 
	    			ioux.wStatus = 'O'
	    		AND ISNULL(ioux.wRollSource,'') <> 'HOLD_STORE'
	    		AND ISNULL(ioux.wRollSource,'') <> 'HOLD_COMM'
				AND ISNULL(ioux.wRollSource,'') <> 'TIMELY'
	    		AND ioux.wCheckOutDateTime IS NOT NULL AND ioux.wTranType NOT IN ('TSO','CWO')
	    		GROUP BY v.wUpAgentCodeIn, ioux.wCompNo,ioux.wGuid, ioux.wCurrCode, ioux.wRateType, ioux.wType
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
	    	,cteIOURef AS (
	    		SELECT ei.RowID, ei.wRefNo, cmhi.wGuid
	    		FROM cteMaxHoldIOUTran cmhi
	    		INNER JOIN dbo.eIOUTran ei ON cmhi.wGuid = ei.wGuid
	    		GROUP BY ei.RowID, ei.wRefNo, cmhi.wGuid
	    		UNION ALL
	    		SELECT ei.RowID, ei.wRefNo, cmhi.wGuid
	    		FROM cteMaxHoldSpIOUTran cmhi
	    		INNER JOIN dbo.eSpecialIOUTran ei ON cmhi.wGuid = ei.wGuid
	    		GROUP BY ei.RowID, ei.wRefNo, cmhi.wGuid
	    	)
	    	,cteIOU AS (
	    		SELECT 
	    			v.wUpAgentCodeIn AS wAgentCodeIn, v.wGroupType, v.wAgentLevel,
	                -- 個人 地區M大數
	                wIOULocalOutstandingSole = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                        CASE WHEN c.wLocationGrp = @sIOULocationGrp AND siou.wCurrCode = @pCurrCode AND siou.wMType = 'IOU' AND (
	                    	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
	                    	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
	                    ) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	    			-- Agent 地區M大數
	                wIOULocalOutstandingAgent = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
	                        CASE WHEN c.wLocationGrp = @sIOULocationGrp AND siou.wCurrCode = @pCurrCode AND siou.wMType = 'IOU' AND (
	                    	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
	                    	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
	                    ) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	    			--　澳門M大數
	    			 wIOUMacauOutstandingHKDSole = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                        CASE WHEN c.wLocationGrp = @sLocationGrp AND siou.wMType = 'IOU' AND (
	                    	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
	                    	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
	                    ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	    				--　澳門M大數(包下線)
	    			-- Agent　澳門M大數
	    			 wIOUMacauOutstandingHKDAgent = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
	                        CASE WHEN c.wLocationGrp = @sLocationGrp AND siou.wMType = 'IOU' AND (
	                    	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
	                    	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
	                    ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	    			--　海外廳M大數
	    			wIOUForeignOutstandingHKDSole = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                        CASE WHEN c.wLocationGrp != @sLocationGrp AND siou.wMType = 'IOU' AND (
	                    	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
	                    	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
	                    ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	    			--　Agent 海外廳M大數
	    			wIOUForeignOutstandingHKDAgent = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
	                        CASE WHEN c.wLocationGrp != @sLocationGrp AND siou.wMType = 'IOU' AND (
	                    	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
	                    	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
	                    ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	                wIOULocalOutstandingCashSole =
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN c.wLocationGrp = @sIOULocationGrp AND siou.wCurrCode = @pCurrCode AND siou.wMType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn)
	                    ) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	                wIOUGlobalOutstandingHKDSole = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                        CASE WHEN siou.wMType = 'IOU' AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO')
	                    ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	    			wIOUGlobalOutstandingCashHKDSole =
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wMType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn)
	                    ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	    			wIOUGlobalOutstandingCashHKDAgent =
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wMType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn)
	                    ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	                -- 全線 地區M大數
	                wIOULocalOutstanding = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN c.wLocationGrp = @sIOULocationGrp AND siou.wCurrCode = @pCurrCode AND siou.wMType = 'IOU' 
	    				THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	    			--澳門M大數
	    			wIOUMacauOutstandingHKD = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN c.wLocationGrp = @sLocationGrp AND siou.wMType = 'IOU'
	    				THEN (siou.wAmount - siou.wTotSetAmt) * (CASE WHEN ISNULL(siou.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE siou.wFxRate END)  ELSE 0 END),
	    			--海外廳M大數
	    			wIOUForeignOutstandingHKD = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN c.wLocationGrp != @sLocationGrp AND siou.wMType = 'IOU'
	    				THEN (siou.wAmount - siou.wTotSetAmt) * (CASE WHEN ISNULL(siou.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE siou.wFxRate END) ELSE 0 END),
	                wIOULocalOutstandingCash =
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN c.wLocationGrp = @sIOULocationGrp AND siou.wCurrCode = @pCurrCode AND siou.wMType = 'CH' AND (v.wAgentLevel <=2 Or (v.wAgentLevel > 2 AND v.wAgentCodeIn = v.wUpAgentCodeIn))
	        	             THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	                wIOUGlobalOutstandingHKD = 
	                	SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN siou.wMType = 'IOU' AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO')
	                    ) THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	                wIOUGlobalOutstandingCashHKD =
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN siou.wMType = 'CH'
	        	             THEN (siou.wAmount - siou.wTotSetAmt) * (CASE WHEN ISNULL(siou.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE siou.wFxRate END) ELSE 0 END),
	    	
	                wSIOULocalOutstandingYellowSole = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN c.wLocationGrp = @sIOULocationGrp AND siou.wMType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR 
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType != 'SO')
	                    ) AND siou.wTranType NOT IN ('TSO','CWO') THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	                wSIOULocalOutstandingForeignSole = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN c.wLocationGrp = @sIOULocationGrp AND siou.wMType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR 
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType != 'SO')
	                    ) AND siou.wTranType NOT IN ('TSO','CWO') THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	                wSIOUGlobalOutstandingYellowHKDSole = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wMType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR 
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType != 'SO')
	                    ) AND siou.wTranType NOT IN ('TSO','CWO') THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	    			wSIOUGlobalOutstandingYellowHKDAgent = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wMType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR 
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType != 'SO')
	                    ) AND siou.wTranType NOT IN ('TSO','CWO') THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	                wSIOUGlobalOutstandingForeignHKDSole = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wMType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR 
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType != 'SO')
	                    ) AND siou.wTranType NOT IN ('TSO','CWO') THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	    			 wSIOUGlobalOutstandingForeignHKDAgent = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wAgentCodeIn = v.wUpAgentCodeIn THEN 1 ELSE 0 END *
	                    	CASE WHEN siou.wMType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR 
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType != 'SO')
	                    ) AND siou.wTranType NOT IN ('TSO','CWO') THEN siou.wAmountHKD - siou.wTotSetAmtHKD ELSE 0 END),
	                -- 全線
	                wSIOULocalOutstandingYellow = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN  siou.wMType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR 
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType != 'SO')
	                    ) AND siou.wTranType NOT IN ('TSO','CWO') THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	                wSIOULocalOutstandingForeign = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN  siou.wMType = 'F' AND siou.wCheckOutDateTime IS NOT NULL AND (
	                    	v.wUpAgentShareLevel IS NULL OR
	                    	v.wUpAgentShareLevel=v.wShareLevel OR 
	                        (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType != 'SO')
	                    ) AND siou.wTranType NOT IN ('TSO','CWO') THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END),
	                wSIOUGlobalOutstandingYellowHKD = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN siou.wMType = 'Y' AND siou.wCheckOutDateTime IS NOT NULL
	    				AND siou.wTranType NOT IN ('TSO','CWO') THEN (siou.wAmount - siou.wTotSetAmt) * (CASE WHEN ISNULL(siou.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE siou.wFxRate END) ELSE 0 END),
	                wSIOUGlobalOutstandingForeignHKD = 
	    	            SUM(CASE WHEN ISNULL(siou.wRollSource,'') NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ci.wRefNo IS NULL THEN 1 ELSE 0 END *
	    				CASE WHEN siou.wMType = 'F' AND siou.wCheckOutDateTime IS NOT NULL
	    				AND siou.wTranType NOT IN ('TSO','CWO') THEN (siou.wAmount - siou.wTotSetAmt) * (CASE WHEN ISNULL(siou.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE siou.wFxRate END) ELSE 0 END),
	    			MAX(v.wIsSameLineGrp) AS wIsSameLineGrp
	    		FROM
	    			#sAgentUpLv v 
	            LEFT JOIN
	            	dbo.mAgentIOU siou ON  siou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(siou.wTranType, 1) = 'O'
	            LEFT JOIN
	            	dbo.mCompany c ON siou.wCompNo = c.wCompNo
	    		LEFT JOIN
	    			#sCurrRate scr ON siou.wCurrCode = scr.wToCurrCode 
	    		LEFT JOIN 
	    			cteIOURef ci ON ci.wRefNo = siou.wRefNo
	            --WHERE
	            --	siou.wRollSource <> 'HOLD_COMM' AND siou.wRollSource <> 'HOLD_STORE' AND ci.wRefNo IS NULL
	    		GROUP BY
	    			v.wUpAgentCodeIn, v.wGroupType, v.wAgentLevel
	    	)
	        , cteFreeze AS (
	        	/*SELECT
	            	wAgentCodeIn = v.wUpAgentCodeIn ,
	    			wFreezeAmtSole = SUM((CASE WHEN c.wLocationGrp = @sIOULocationGrp AND cap.wCurrCode = @pCurrCode THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END) * CASE WHEN cap.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END ), 
	                wFreezeGlobalAmtSole = SUM((CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount) *  CASE WHEN cap.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END), 
	                wFreezeAmtHKDSole = SUM((CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate) ELSE 0 END) * CASE WHEN cap.wAgentCodeIn = @pAgentCodeIn THEN 1 ELSE 0 END), 
	                wFreezeGlobalAmtHKDSole = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate)),
	                wFreezeAmt = SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp AND cap.wCurrCode = @pCurrCode THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END), 
	                wFreezeGlobalAmt = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount), 
	                wFreezeAmtHKD = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate)),--SUM(CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate) ELSE 0 END), 
	                wFreezeGlobalAmtHKD = SUM(CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate)),
	    			wFreezeAmtAgent = SUM((CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END) *  CASE WHEN v.wUpAgentCodeIn = cap.wAgentCodeIn THEN 1 ELSE 0 END) , 
	                wFreezeGlobalAmtAgent = SUM((CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount) *  CASE WHEN v.wUpAgentCodeIn = cap.wAgentCodeIn THEN 1 ELSE 0 END), 
	                wFreezeAmtHKDAgent = SUM((CASE WHEN c.wLocationGrp = @sIOULocationGrp THEN CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate) ELSE 0 END) *  CASE WHEN v.wUpAgentCodeIn = cap.wAgentCodeIn THEN 1 ELSE 0 END), 
	                wFreezeGlobalAmtHKDAgent = SUM((CASE WHEN cap.wTranType = 'CS' THEN 1 ELSE -1 END * cap.wAmount * (1/scr.wFxRate) *  CASE WHEN v.wUpAgentCodeIn = cap.wAgentCodeIn THEN 1 ELSE 0 END ))
	    
	            FROM
	    			#sAgentUpLv v 
	    		LEFT JOIN
	            	eCapitalTran cap ON cap.wAgentCodeIn = v.wAgentCodeIn
	            LEFT JOIN
	            	mCompany c ON cap.wCompNo = c.wCompNo
	    		LEFT JOIN
	    			#sCurrRate scr ON cap.wCurrCode = scr.wToCurrCode
	            WHERE
	            	wType = 'F'
	    		And
	    			v.wGroupType = 'UP'
	    		GROUP BY v.wUpAgentCodeIn */
	    		SELECT 
	    			wAgentCodeIn = v.wUpAgentCodeIn ,
	    			wFreezeAmtSole = 0, 
	                wFreezeGlobalAmtSole = 0, 
	                wFreezeAmtHKDSole = 0, 
	                wFreezeGlobalAmtHKDSole = 0,
	                wFreezeAmt = 0,
	                wFreezeGlobalAmt = 0, 
	                wFreezeAmtHKD = SUM(tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD),
	                wFreezeGlobalAmtHKD = 0,
	    			wFreezeAmtAgent = 0,
	                wFreezeGlobalAmtAgent = 0,
	                wFreezeAmtHKDAgent = 0,
	                wFreezeGlobalAmtHKDAgent = 0,
	    			SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'CH' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_CH,
	    			SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'Y' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_Y,
	    			SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'F' THEN 1 ELSE 0 END)) AS wUpFreezeAmt_F,
	    			SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'IOU' AND mc.wLocationGrp = @sLocationGrp THEN 1 ELSE 0 END)) AS wUpFreezeAmt_Macau,
	    			SUM((tafs.wFreezeAmtHKD - tafs.wSettleAmtHKD) * (CASE WHEN tafs.wMType = 'IOU' AND mc.wLocationGrp != @sLocationGrp THEN 1 ELSE 0 END)) AS wUpFreezeAmt_ForeignGrp
	    		FROM
	    			#sAgentUpLv v 
	    		LEFT JOIN 
	    			#tmpAgentFreeze_Source tafs ON tafs.wAgentCodeIn = v.wAgentCodeIn
	    		LEFT JOIN
	    			dbo.mCompany mc ON tafs.wIOUCompNo = mc.wCompNo
	    		WHERE 
	    			v.wGroupType = 'UP'
	    		AND
	    			tafs.wIOUAgentCodeIn IN (SELECT tv.wAgentCodeIn FROM #sAgentUpLv tv WHERE tv.wUpAgentCodeIn = v.wUpAgentCodeIn AND tv.wGroupType = 'UP')
	    		GROUP BY v.wUpAgentCodeIn
	        ),
	         cteAllBPlayTran AS
	         (
	    	   SELECT ebpt.RowID, ebpt.wRefNo FROM dbo.eBPlayTran AS ebpt WITH (nolock)
	    	   UNION ALL
	    	   SELECT vbpt.RowID, vbpt.wRefNo FROM arch.vwBPlayTran AS vbpt WITH (nolock)
	         ),
	    	cteAllBPlayTranAgent AS
	         (
	    	   SELECT ebpta.RowID, ebpta.wRatio, ebpta.wBPlayTranRID, ebpta.wAgentCodeIn FROM dbo.eBPlayTranAgent AS ebpta WITH (nolock)
	    	   UNION ALL
	    	   SELECT vbpta.RowID, vbpta.wRatio, vbpta.wBPlayTranRID, vbpta.wAgentCodeIn FROM arch.vwBPlayTranAgent AS vbpta WITH (nolock)
	         ),
	    	cteAllIOUPenalty AS 
	         (
	    		SELECT eip.RowID, eip.wCurPenaltyHKD, eip.wTotSettleAmtHKD, eip.wActionType, eip.wDisable_Current, eip.wDisable_Permanent, eip.wStatus, eip.wAgentCodeIn FROM dbo.eIOUPenalty AS eip WITH (nolock)
	    		UNION ALL
	    		SELECT vip.RowID, vip.wCurPenaltyHKD, vip.wTotSettleAmtHKD, vip.wActionType, vip.wDisable_Current, vip.wDisable_Permanent, vip.wStatus, vip.wAgentCodeIn FROM arch.vwIOUPenalty AS vip WITH (nolock)
	         )
	    	INSERT INTO 
	    	#tmpIOU (
	    		wAgentCode, wGroupNo,wAgentNo,wAgentCName,wAgentEName, 
	    		wIsShareGrp, wSmsSingleRoom,wLineGrp,
	    		wAgentCodeIn,wGroupType, wAgentLevel ,wAgentCode_Display ,
	    		wRollSMSUnderAgent, wWrittenLang,
	    		wCurrCode,wLocationGrp ,wLocationCName ,wLocationEName ,
	    		wIOUType,wType,	wIOUPenalty,
	    		wIOULocalOutstandingSole,
	    		wIOULocalOutstandingSoleLine,
	    		wIOULocalOutstandingAgent,
	    		wIOUGlobalOutstandingHKDSole,
	    		wIOUMacauOutstandingHKDSole,
	    		wIOUMacauOutstandingHKDSoleLine,
	    		wIOUMacauOutstandingHKDAgent,
	    		wIOUForeignOutstandingHKDSole,
	    		wIOUForeignOutstandingHKDSoleLine,
	    		wIOUForeignOutstandingHKDAgent,
	    		wIOULocalOutstanding,
	    		wIOUGlobalOutstandingHKD,
	    		wIOUMacauOutstandingHKD,
	    		wIOUForeignOutstandingHKD,
	    		wIOULocalOutstandingCashSole,
	            wIOUGlobalOutstandingCashHKDSole,
	    		wIOUGlobalOutstandingCashHKDSoleLine,
	    		wIOUGlobalOutstandingCashHKDAgent,
	            wIOULocalOutstandingCash,
	            wIOUGlobalOutstandingCashHKD,
	            wSIOULocalOutstandingYellowSole,
	    		wSIOUGlobalOutstandingYellowHKDSole,
	    		wSIOUGlobalOutstandingYellowHKDSoleLine,
	    		wSIOUGlobalOutstandingYellowHKDAgent,
	    		wSIOULocalOutstandingYellow,
	    		wSIOUGlobalOutstandingYellowHKD,
	    		wSIOULocalOutstandingForeignSole,
	    		wSIOUGlobalOutstandingForeignHKDSole,
	    		wSIOUGlobalOutstandingForeignHKDSoleLine,
	    		wSIOUGlobalOutstandingForeignHKDAgent,
	            wSIOULocalOutstandingForeign,
	    		wSIOUGlobalOutstandingForeignHKD,
	            wFreezeAmtSole ,
	            wFreezeGlobalAmtSole,
	            wFreezeAmtHKDSole,
	            wFreezeGlobalAmtHKDSole,
	    		wFreezeAmt,
	            wFreezeGlobalAmt,
	            wFreezeAmtHKD,
	            wFreezeGlobalAmtHKD,
	    		wFreezeAmtAgent,
	            wFreezeGlobalAmtAgent,
	            wFreezeAmtHKDAgent,
	            wFreezeGlobalAmtHKDAgent,
	    		wFreezeAmtSoleLine,
	    		wFreezeGlobalAmtSoleLine,
	            wFreezeAmtHKDSoleLine,
	            wFreezeGlobalAmtHKDSoleLine,
	    		wIOULocalOutstandingSoleStr,
	    		wIOULocalOutstandingAgentStr,
	    		wIOULocalOutstandingStr,
	    		wBPlayRefNo,
	    		wBPlayAgentPortionStr,
	    		wBPlayCompAgentPortionStr,
	    		wBPlayIsSecretPlay,
	    		wRemark,
	    		wBPlayRatio,
	    		wIsSameLineGrp
	    	)
	    	SELECT
	        	a.wAgentCode, a.wGroupNo, a.wAgentNo, wAgentCName = a.wCName,
	            wAgentEName = a.wEName, a.wIsShareGrp, a.wSmsSingleRoom,
	    		a.wLineGrp,
	    		iou.wAgentCodeIn, iou.wGroupType, iou.wAgentLevel, a.wAgentCode_Display, ISNULL(mae.wRollSMSUnderAgent,'N'),
	    		a.wWrittenLang,wCurrCode = @pCurrCode,wLocationGrp = @sIOULocationGrp,
	    		wLocationCName =  @sLocationCName,
	    		wLocationEName = @sLocationEName,
	    		wIOUType = @pIOUType,
	    		wType =	 @pType,
	    		wIOUPenalty = (Select 
	    			ISNULL(SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0)),0) --* (1/scr.wFxRate)
	    		From 
	    			cteAllIOUPenalty ip
	    		--LEFT JOIN
	    		--	#sCurrRate scr ON ip.wCurrCode = scr.wToCurrCode
	    		Where 
	    			ip.wActionType = '' 
	    		AND 
	    			ip.wDisable_Current != 1 
	    		AND
	    			ip.wDisable_Permanent != 1 
	    		AND 
	    			ip.wStatus = 'O'
	    		AND
	    			ip.wAgentCodeIn = iou.wAgentCodeIn), 
	    		--wIOUPenalty = ISNULL(@sIOUPenalty,0),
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
	    		wIOUMacauOutstandingHKD = ISNULL(iou.wIOUMacauOutstandingHKD,0) + ISNULL(cmhis.wUpMarkerTotalAmount_Macau,0) - ISNULL(fd.wUpFreezeAmt_Macau, 0),
	    		wIOUForeignOutstandingHKD = ISNULL(iou.wIOUForeignOutstandingHKD,0) + ISNULL(cmhis.wUpMarkerTotalAmount_ForeignGrp,0) - ISNULL(fd.wUpFreezeAmt_ForeignGrp, 0),
	    		-- Cash Loan
	            wIOULocalOutstandingCashSole = ISNULL(iou.wIOULocalOutstandingCashSole, 0),
	            wIOUGlobalOutstandingCashHKDSole = ISNULL(iou.wIOUGlobalOutstandingCashHKDSole, 0),  
	    		wIOUGlobalOutstandingCashHKDSoleLine = @sIOUGlobalOutstandingCashHKDSoleLine,  
	    		wIOUGlobalOutstandingCashHKDAgent = ISNULL(iou.wIOUGlobalOutstandingCashHKDAgent, 0),  
	            wIOULocalOutstandingCash = ISNULL(iou.wIOULocalOutstandingCash, 0),
	            wIOUGlobalOutstandingCashHKD = ISNULL(iou.wIOUGlobalOutstandingCashHKD, 0) + ISNULL(cmhis.wUpMarkerTotalAmount_Cash,0) - ISNULL(fd.wUpFreezeAmt_CH, 0),  
	            -- Operate
	    		wSIOULocalOutstandingYellowSole = ISNULL(iou.wSIOULocalOutstandingYellowSole, 0),
	    		wSIOUGlobalOutstandingYellowHKDSole = ISNULL(iou.wSIOUGlobalOutstandingYellowHKDSole, 0),
	    		wSIOUGlobalOutstandingYellowHKDSoleLine = @sSIOUGlobalOutstandingYellowHKDSoleLine,
	    		wSIOUGlobalOutstandingYellowHKDAgent = ISNULL(iou.wSIOUGlobalOutstandingYellowHKDAgent, 0),
	    		wSIOULocalOutstandingYellow = ISNULL(iou.wSIOULocalOutstandingYellow, 0),
	    		wSIOUGlobalOutstandingYellowHKD = ISNULL(iou.wSIOUGlobalOutstandingYellowHKD, 0) + ISNULL(cmhsis.wUpMarkerTotalAmount_Yellow,0) - ISNULL(fd.wUpFreezeAmt_Y, 0),
	    		-- Foreign
	            wSIOULocalOutstandingForeignSole = ISNULL(iou.wSIOULocalOutstandingForeignSole, 0),
	    		wSIOUGlobalOutstandingForeignHKDSole = ISNULL(iou.wSIOUGlobalOutstandingForeignHKDSole, 0),
	    		wSIOUGlobalOutstandingForeignHKDSoleLine = @sSIOUGlobalOutstandingForeignHKDSoleLine,
	    		wSIOUGlobalOutstandingForeignHKDAgent = ISNULL(iou.wSIOUGlobalOutstandingForeignHKDAgent, 0),
	            wSIOULocalOutstandingForeign = ISNULL(iou.wSIOULocalOutstandingForeign, 0),
	    		wSIOUGlobalOutstandingForeignHKD = ISNULL(iou.wSIOUGlobalOutstandingForeignHKD, 0) + ISNULL(cmhsis.wUpMarkerTotalAmount_Foreign,0) - ISNULL(fd.wUpFreezeAmt_F, 0),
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
	    		wRemark = @pRemark,
	    		wBPlayRatio = ISNULL(ebta.wRatio,0),
	    		iou.wIsSameLineGrp
	       FROM
	            cteIOU AS iou
	        LEFT JOIN 
	    		cteMaxHoldIOUTranSum cmhis ON iou.wAgentCodeIn = cmhis.wAgentCodeIn
	    	LEFT JOIN 
	    		cteMaxHoldSpIOUTranSum cmhsis ON iou.wAgentCodeIn = cmhsis.wAgentCodeIn
	        LEFT JOIN
	        	cteFreeze AS fd ON iou.wAgentCodeIn = fd.wAgentCodeIn
	        LEFT JOIN
	        	dbo.mAgent a ON a.wAgentCodeIn = iou.wAgentCodeIn
	    	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = a.wAgentCodeIn
	    	LEFT JOIN cteAllBPlayTran ebt ON ebt.wRefNo = @pBPlayRefNo
	    	LEFT JOIN cteAllBPlayTranAgent ebta ON ebta.wBPlayTranRID = ebt.RowID AND ebta.wAgentCodeIn = iou.wAgentCodeIn
	    	PRINT SYSDATETIME()
	    
	    	UPDATE #tmpIOU
	    	SET
	    	    wIOULocalOutstandingSoleStr = ISNULL((SELECT iou.wAmt + '||' FROM (
	    			SELECT siou.wCurrCode + ',' + CAST(SUM(
	                        siou.wAmount - siou.wTotSetAmt ) AS NVARCHAR(50)) AS wAmt
	    			FROM
	            	dbo.mAgentIOU siou
	            LEFT JOIN
	            	dbo.mCompany c ON siou.wCompNo = c.wCompNo
	    		WHERE 
	    			siou.wMType = 'IOU' AND siou.wAgentCodeIn = @pAgentCodeIn
	    		AND	
	    			c.wLocationGrp = @sIOULocationGrp
	    		
	    		AND	
	    			 RIGHT(siou.wTranType, 1) = 'O'
	    		GROUP BY
	    			siou.wCurrCode
	    			) iou GROUP BY iou.wAmt ORDER BY iou.wAmt FOR XML PATH('')), '')
	    	   
	    	   PRINT SYSDATETIME()
	END
	ELSE IF (ISNULL(@pOutputType, '') = 'BPLAYPORTION')
	BEGIN
		PRINT 'BPLAYPORTION';

		WITH cteAllBPlayTran AS
		(
			SELECT ebpt.RowID,
				   ebpt.wRefNo
			FROM dbo.eBPlayTran AS ebpt WITH (NOLOCK)
			UNION ALL
			SELECT vbpt.RowID,
				   vbpt.wRefNo
			FROM arch.vwBPlayTran AS vbpt WITH (NOLOCK)
		),
			 cteAllBPlayTranAgent AS
		(
			SELECT ebpta.RowID,
				   ebpta.wRatio,
				   ebpta.wBPlayTranRID,
				   ebpta.wAgentCodeIn
			FROM dbo.eBPlayTranAgent AS ebpta WITH (NOLOCK)
			UNION ALL
			SELECT vbpta.RowID,
				   vbpta.wRatio,
				   vbpta.wBPlayTranRID,
				   vbpta.wAgentCodeIn
			FROM arch.vwBPlayTranAgent AS vbpta WITH (NOLOCK)
		)
		INSERT INTO #tmpIOU
		(
			wAgentCode,
			wGroupNo,
			wAgentNo,
			wAgentCName,
			wAgentEName,
			wIsShareGrp,
			wSmsSingleRoom,
			wLineGrp,
			wAgentCodeIn,
			wGroupType,
			wAgentLevel,
			wAgentCode_Display,
			wRollSMSUnderAgent,
			wWrittenLang,
			wCurrCode,
			wLocationGrp,
			wLocationCName,
			wLocationEName,
			wIOUType,
			wType,
			wBPlayRefNo,
			wBPlayAgentPortionStr,
			wBPlayCompAgentPortionStr,
			wBPlayIsSecretPlay,
			wRemark,
			wBPlayRatio,
			wIsSameLineGrp
		)
		SELECT DISTINCT 
			   a.wAgentCode,
			   a.wGroupNo,
			   a.wAgentNo,
			   a.wCName AS wAgentCName,
			   a.wEName AS wAgentEName,
			   a.wIsShareGrp,
			   a.wSmsSingleRoom,
			   a.wLineGrp,
			   v.wUpAgentCodeIn,
			   v.wGroupType,
			   v.wAgentLevel,
			   a.wAgentCode_Display,
			   ISNULL(mae.wRollSMSUnderAgent, 'N'),
			   a.wWrittenLang,
			   @pCurrCode AS wCurrCode,
			   @sIOULocationGrp AS wLocationGrp,
			   @sLocationCName AS wLocationCName,
			   @sLocationEName AS wLocationEName,
			   @pIOUType AS wIOUType,
			   @pType AS wType,
			   CAST(@pBPlayRefNo AS NVARCHAR(20)) AS wBPlayRefNo,
			   CAST('' AS NVARCHAR(300)) AS wBPlayAgentPortionStr,
			   CAST('' AS NVARCHAR(300)) AS wBPlayCompAgentPortionStr,
			   CASE
				   WHEN a.wAgentCodeIn = @pAgentCodeIn THEN
					   @sBPlayIsSecretPlay
				   ELSE
					   'N'
			   END AS wBPlayIsSecretPlay,
			   @pRemark AS wRemark,
			   ISNULL(ebta.wRatio, 0) AS wBPlayRatio,
			   v.wIsSameLineGrp
		FROM #sAgentUpLv AS v
		INNER JOIN dbo.mAgent AS a
			ON a.wAgentCodeIn = v.wUpAgentCodeIn
		LEFT JOIN dbo.mAgentExt AS mae
			ON mae.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN cteAllBPlayTran AS ebt
			ON ebt.wRefNo = @pBPlayRefNo
		LEFT JOIN cteAllBPlayTranAgent AS ebta
			ON ebta.wBPlayTranRID = ebt.RowID
			   AND ebta.wAgentCodeIn = a.wAgentCodeIn;
	END

	--SELECT * FROM #tmpIOU ti

	DECLARE @wAgentCodeIn varchar(14),@wAgentLevel INT, @wLineGrp NVARCHAR(10), @wIsSameLineGrp VARCHAR(1)
	DECLARE 
			@sIOULocalOutstandingAgentStr NVARCHAR(50),
			@sIOULocalOutstandingStr NVARCHAR(50)
	DECLARE cuIOU CURSOR FORWARD_ONLY FOR		
		SELECT wAgentCodeIn,wAgentLevel, wLineGrp, wIsSameLineGrp FROM #tmpIOU WHERE wGroupType = 'UP'
		ORDER BY wAgentLevel DESC

	OPEN cuIOU
	FETCH NEXT FROM cuIOU INTO @wAgentCodeIn,@wAgentLevel,@wLineGrp,@wIsSameLineGrp
	WHILE (@@FETCH_STATUS = 0) BEGIN
		--PRINT @wAgentLevel
		SET @sIOULocalOutstandingAgentStr = ISNULL((SELECT iou.wAmt + '||' FROM (
		SELECT siou.wCurrCode + ',' + CAST(SUM(siou.wAmount - siou.wTotSetAmt) AS NVARCHAR(50)) AS wAmt
		FROM
        	dbo.mAgentIOU siou 
        LEFT JOIN
        	dbo.mCompany c ON siou.wCompNo = c.wCompNo
		WHERE 
			siou.wMType = 'IOU' AND siou.wAgentCodeIn = @wAgentCodeIn
		AND	
			c.wLocationGrp = @sIOULocationGrp
		AND	
			RIGHT(siou.wTranType, 1) = 'O'
		
		GROUP BY
			siou.wCurrCode
			) iou GROUP BY iou.wAmt ORDER BY iou.wAmt FOR XML PATH('')), '')

		UPDATE #tmpIOU
		SET
	    wIOULocalOutstandingAgentStr = @sIOULocalOutstandingAgentStr
		WHERE wAgentCodeIn = @wAgentCodeIn

		SET @sIOULocalOutstandingStr = ISNULL((SELECT iou.wAmt + '||' FROM (
			SELECT siou.wCurrCode + ',' + CAST(SUM(
                    CASE WHEN  (
                	v.wUpAgentShareLevel IS NULL OR -- 大股東層要包哂全線
                	v.wUpAgentShareLevel=v.wShareLevel OR -- 同一條股東線
                    (v.wUpAgentShareLevel!=v.wShareLevel AND siou.wTranType!='SO') --不同股東線, 又唔包2線股本, 就唔計
                ) THEN siou.wAmount - siou.wTotSetAmt ELSE 0 END) AS NVARCHAR(50)) AS wAmt
			FROM
			#sAgentUpLv v 
        LEFT JOIN
        	dbo.mAgentIOU siou ON siou.wAgentCodeIn = v.wAgentCodeIn AND RIGHT(siou.wTranType, 1) = 'O' AND v.wGroupType ='UP'
        LEFT JOIN
        	dbo.mCompany c ON siou.wCompNo = c.wCompNo
		WHERE 
			siou.wMType = 'IOU' 
		AND	
			c.wLocationGrp = @sIOULocationGrp
		AND 
			v.wUpAgentCodeIn = @wAgentCodeIn
		GROUP BY
			siou.wCurrCode
			) iou GROUP BY iou.wAmt ORDER BY iou.wAmt FOR XML PATH('')), '')

		--PRINT @sIOULocalOutstandingStr
		UPDATE #tmpIOU
		SET
	    wIOULocalOutstandingStr = @sIOULocalOutstandingStr
		WHERE wAgentCodeIn = @wAgentCodeIn;

		DECLARE @sBPlayCount AS INT = 0
		DECLARE @sBPlayAgentPortionStr AS NVARCHAR(300) = ''
		SELECT @sBPlayCount = COUNT(*) FROM #sBPlayShareTelList WHERE wAgentCodeIn = @wAgentCodeIn

		SELECT @sBPlayAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @wAgentCodeIn
		--((@wAgentCodeIn = @pAgentCodeIn AND @sBPlayIsSecretPlay != 'Y') OR (@wAgentCodeIn != @pAgentCodeIn)) AND
		IF  @sBPlayCount > 0 AND  @sBPlayAgentPortionStr != '' BEGIN
			UPDATE a SET a.wBPlayAgentPortionStr = CASE WHEN a.wAgentCodeIn = @pAgentCodeIn AND @sBPlayIsSecretPlay = 'Y' THEN '' ELSE CASE WHEN a.wBPlayRatio = 0 AND a.wAgentLevel < 3 /*<> 3 --Mark edit by 2023-01-03 */ THEN '' ELSE @sBPlayAgentPortionStr + a.wBPlayAgentPortionStr END END
			FROM #tmpIOU a 
			WHERE a.wAgentCodeIn = @wAgentCodeIn OR a.wAgentLevel < @wAgentLevel AND a.wLineGrp = @wLineGrp AND @wIsSameLineGrp = a.wIsSameLineGrp
		END

	FETCH NEXT FROM cuIOU INTO @wAgentCodeIn,@wAgentLevel,@wLineGrp,@wIsSameLineGrp
	END
	CLOSE cuIOU
	DEALLOCATE cuIOU
	--Request AgentLevel 1 收全部佔成
	DECLARE @sCompAgentPortionStr  AS NVARCHAR(300) =''
	--SELECT @sCompAgentPortionStr = ISNULL(wAgentPortionStr,'') FROM #sBPlayShareTelList WHERE rowID = -1

	SELECT @sCompAgentPortionStr = ISNULL(STUFF(
	                                      								   (
	                                      									   SELECT DISTINCT
	                                      											  (', ' + sbpstl.wAgentPortionStr)
	                                      									   FROM #sBPlayShareTelList AS sbpstl
	                                      									   INNER JOIN #sAgentUpLv AS saul
	                                      										   ON saul.wAgentCodeIn = sbpstl.wAgentCodeIn
	                                      											  AND saul.wIsSameLineGrp = 'Y'
	                                      									   WHERE sbpstl.rowID NOT IN ( -1, 9999999999 )
	                                      									   FOR XML PATH('')
	                                      								   ),
	                                      								   1,
	                                      								   2,
	                                      								   ''
	                                      										), '');

	UPDATE a SET a.wBPlayCompAgentPortionStr = @sCompAgentPortionStr ,a.wBPlayAgentPortionStr = CASE WHEN a.wAgentLevel = 1 THEN @sCompAgentPortionStr ELSE a.wBPlayAgentPortionStr END
			FROM #tmpIOU a 



	SELECT *,
		@sCFLabelOrg AS wCFLabelOrg -- OP#45202[SMS]合資不活躍/合資不達標label of orginal trigger person
	FROM #tmpIOU;

	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv

	IF OBJECT_ID('tempdb..#tmpIOU') IS NOT NULL
		DROP TABLE #tmpIOU

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
		DROP TABLE #sBPlayShareTelList

	IF OBJECT_ID('tempdb..#tmpAgentFreeze_Source') IS NOT NULL
		DROP TABLE #tmpAgentFreeze_Source
END






GO
