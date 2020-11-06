SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNTrip_GetAgentCommission]
(
	/*
		EXEC apiGet.SUNTrip_GetAgentCommission @pAgentCodeIn = '4000029818' -- varchar(14)
	*/	
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
-- added by clifford

	DECLARE @rtn TABLE (
		wFinalComm NUMERIC(18, 4)
	)
	/* For dbml
	select * from rtn 
	return;
	--*/
--    	
	DECLARE 
		@pYearMth VARCHAR(6),
		@pLineGrp nvarchar(10) = '',
		@sNow DateTime2(7) = dbo.fnUTC8Now(),
		@sCageDate DATE,
		@sRollComm NUMERIC(18, 4),
		@sHoldCommMarker NUMERIC(18, 4)

	SELECT @sCageDate = ecs.wDate 
	FROM dbo.eCompShift ecs
	WHERE ecs.wCompNo = 95
		AND ecs.wComplete = 0

	SELECT @pYearMth = msp.wYear + msp.wMonth 
	FROM dbo.mSettlePeriod msp
	WHERE @sCageDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime
		AND msp.wCompNo = 95

	IF (@pYearMth IS NULL)
	BEGIN
		SELECT @pYearMth = MAX(msp.wYear + msp.wMonth)
		FROM dbo.mSettlePeriod msp
		WHERE msp.wCompNo = 95
	END

	Create table #sAgentSettleLevelList
    (	
        wAgentCodeIn varchar(14) 
		--UNIQUE Clustered (wAgentCodeIn)
    );

    Create table #sRateList
    (
		wRowId int identity(1,1) primary key,
		wCompNo int,
		wCageCodeIn VARCHAR(14), 
    	wRollTypeCode varchar(10) ,
		wPlayType varchar (10) ,
		wChipCode varchar (10) ,
		wCurrCode varchar (3) ,
		wAgentCodeIn varchar(14) ,
		wLvlAgentCodeIn varchar(14) ,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1) default 'N',
		wType varchar(1)  default '',  -- B-Bonus, '' -Normal
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );
    
    Create table #sIOUBonus
    (	            
		wRid bigint not null,
        wRollTranNo varchar(14) , 
        wHoldAgentCodeIn varchar(14) , 
        wStatus varchar(2) ,
        wPartialPercentage numeric(16,6) null default 0,
        wBonusRate numeric(18,6) null default 0,
		wDrinkGrp int
        UNIQUE Clustered (wRollTranNo)
    );
    
    Create table #sRollList_Bonus
    (			
        wCompNo int,    
		wCageCodeIn VARCHAR(14),
        wRollTranNo varchar(14) ,
		wYearMth varchar(6) ,
        wAgentCodeIn varchar(14) ,
        wCardCode nvarchar(5) ,
        wRollTypeCode varchar(10) ,
		wTableType varchar(10) ,
		wPlayType varchar(10) ,
		wChipCode varchar(10) ,
        wCurr varchar(3) ,
		wCustType varchar(1) ,
        wRolling NUMERIC(22,4) default 0,        
        wBonusType varchar(10) , -- NORMAL, MONTHLY (月結M)
		wBonusStatus varchar(1) , -- Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
        wRollStatus varchar(1) , -- O - 未離場, C - 離場		
        wBonusRid bigint null,
        wHoldAgentCodeIn varchar(14) , 
        wPartialPercentage numeric(16,6) null default 0,        
        wBonusRate numeric(18,6) null default 0,
        wBonusRate_ToHolder numeric(18,6) null default 0,
        wBonusRate_ToRollAgent numeric(18,6) null default 0,
		wDrinkGrp int,
		wShowType varchar(3)
    );
     
	Create table #sRollList
    (	
        wCompNo int,    
		wCageCodeIn VARCHAR(14),    
        wAgentCodeIn varchar(14) ,
        wRollTypeCode varchar(10) ,
		wTableType varchar(10) ,
		wPlayType varchar(30) ,
		wChipCode varchar(10) ,
        wCurr varchar(3) ,
		wCustType varchar(1) ,
        wRolling NUMERIC(22,4) default 0,
		wDrinkGrp int,
		wIsLocalCapital char(1),	-- for oversea
		wCommRate NUMERIC(18,6) default 0,	-- for BPlay
    	wComm NUMERIC(18,4) default 0,	-- for BPlay
		wDrinkRate NUMERIC(18,6) default 0,	-- for BPlay
    	wDrinkShare NUMERIC(18,4) default 0,	-- for BPlay
		wShowType varchar(3),
		wIsTelbRolling char(1),
		wIsSCGunner CHAR(1),
		wPointSettleType VARCHAR(10)
    );
    
    CREATE TABLE #sMthEnd_BPlayList (
		RowID BIGINT NOT NULL ,
        wCompNo INT,
        wAgentCodeIn VARCHAR(14) NOT NULL ,
        wRefNo VARCHAR(20) NULL ,
        wSessionID BIGINT,
        wCommRate NUMERIC(18,6) DEFAULT 0,
        wSettleCommission NUMERIC(18,6) DEFAULT 0,
        wSettleCurrCode VARCHAR(3),
        wToAgentCodeIn VARCHAR(14),
        wCapitalType VARCHAR(15)
	);	

    Create table #sCommListDtl
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wAgentCodeIn varchar(14) ,
    	wDnAgentCodeIn varchar(14) ,
    	wRollTypeCode varchar(10) ,
		wTableType varchar(10) ,
		wPlayType varchar(10) ,
		wChipCode varchar(10) ,
    	wCurr varchar(3) ,
		wCustType varchar(1) ,
		wCurrCodeLocal varchar(3)  default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
    	wCommRate NUMERIC(18,6) default 0,
    	wDrinkRate NUMERIC(18,6) default 0,
		wRollingOrg NUMERIC(22,4) default 0,		
    	wCommOrg NUMERIC(18,4) default 0,
    	wDrinkShareOrg NUMERIC(18,4) default 0,
    	wDrinkNonShareOrg NUMERIC(18,4) default 0,
		wRolling NUMERIC(22,4) default 0,
    	wComm NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,    	
    	wDrinkGrp INT ,
    	wIsBonus varchar(1)  default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wBonusType varchar(10)  default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
    	wCondition varchar(5)  default '',  -- KEEP
    	wRollTranNo varchar(14) ,
		wSettleCurrCode varchar(3)  default '', 
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wFxRateLocalToHKD_Exp NUMERIC(12,6),
		wCommDeductPriority smallint null,
		wIsLocalCapital char(1),		-- for oversea
		wShowType varchar(3),
		wIsTelbRolling char(1),
		wIsSCGunner CHAR(1),
		wPointSettleType VARCHAR(10)
    );  

    Create table #sLocCompList
    (	
        wCompNo int,        
        wCageCodeIn varchar(14) ,
        wCName nvarchar(30) ,
		wCurr varchar(3) ,
        wDrinkGrp int,
        wSortSeq int,
        wStatus varchar(2) ,		
		wMain smallint,
		wNotForRolling smallint	,
		wCompNoMain INT,
		wCageCodeInMain varchar(14),
		wSettleTranNo VARCHAR(15),
		wSettleCageCodeIn varchar(14) ,
		wMainCompNo_Share int,
		wMainCageCodeIn_Share varchar(14) ,
		wMainCompNo_NonShare int,
		wMainCageCodeIn_NonShare varchar(14) ,
		wLastCompNo_Share int,
		wLastCageCodeIn_Share varchar(14) ,
		wLastCompNo_NonShare INT,
		wLastCageCodeIn_NonShare varchar(14) ,
		wLocationGrp VARCHAR(15)
    ); 

	Create table #sCurrList
    (	
		wTableType varchar(10) ,
		wCurr varchar(3) ,
		wCName nvarchar(20) ,
		wEName nvarchar(20) ,
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide NUMERIC(12,6) default 0,
		wFxRateDaily NUMERIC(12,6) default 0,
		wFxRateDivideDaily NUMERIC(12,6) default 0,
		wGlobalPointFxRate NUMERIC(12,6) default 0,
		wToCurr varchar(3) 		
    );

	-- New Temp Table For #sCurrList
	Create table #sSettleCurrList 
	(	
		wYearMth			VARCHAR(6),
		wType				VARCHAR(10),
		wCurrCode			VARCHAR(3), 
		wToCurrCode			VARCHAR(3), 
		wFxRate				NUMERIC(12,6) default 0, 
		wFxRateDivide		NUMERIC(12,6) default 0, 
		wFxRateDaily		NUMERIC(12,6) default 0, 
		wFxRateDivideDaily	NUMERIC(12,6) default 0
	);

	Create table #sSpecialSetting
    (	
        wAgentCodeIn varchar(14) ,
		wSetCode varchar(15) ,
		wValue numeric(18,6),
		wDeductValue numeric(18,6)
    );

	Create table #sAgentSettleAtMacauList
    (
		wLocationGrp VARCHAR(15),
        wAgentCodeIn varchar(14) ,
		wSettleCurrCode varchar(3) 
    );

	Create table #sExcludeRollingCurr
    (	
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
        wCurrCode VARCHAR(3) 
    );
	
	Create table #sCompCurrCode
    (	
		wCompNo int,
		wCurrCode varchar(3)
    );

	Create table #sLocationGrpPriorityList
    (
		wRowId int identity(1,1) primary key,
		wComboSetNo VARCHAR(5),
		wComboType VARCHAR(10),	-- '', LC (Local Deduct Combo - For All Point and Comm), GC-XXX (Global Deduct Combo)  [refer ** Set LocationGrp Priority List **]
		wLocationGrp VARCHAR(15),		
		wLocPointDeductPriority smallint null,
		wLocExpDeductPriority smallint null,
		wLocCommDeductPriority smallint null,
		wHaveBonusPoint char(1) default 'N',
		wHaveGlobalPoint char(1) default 'N',
		wHaveGlobalComm char(1) default 'N',		
		wDeductLocationGrp VARCHAR(15),
		wDeLocPointDeductPriority smallint null,
		wDeLocBonusPointDeductRatio NUMERIC(18,4) null,		-- Deduct Location using Ratio
		wDeLocGlobalPointDeductRatio NUMERIC(18,4) null,
		wDeLocGlobalCommDeductRatio NUMERIC(18,4) null,
		wIsGlobalDeduct VARCHAR(1),
		wSrcSeqId int
		UNIQUE Clustered (wComboType, wLocationGrp, wDeductLocationGrp)
    );

	--------------------------------------------------------------------------------------
	DECLARE @sLocationGrp VARCHAR(15) = ''
	--------------------------------------------------------------------------------------
	Declare @sTryRunDeveloperTestMode varchar(1) = 'Y'
	-- set to Y when testing the TryRun when develop (for code testing) 
	SET @sTryRunDeveloperTestMode = 'Y'
	
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'Start'
		Print convert(varchar(30), getdate(),121);
	END
	--------------------------------------------------------------------------------------
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01a'
		Print convert(varchar(30), getdate(),121);
	END

	DECLARE @sMthEndCount INT
    --- Check if month end exist
    ;WITH cteAllSettleTran AS
    (
	   SELECT est.wYearMth, est.wSettleLineGrp, est.wAgentCodeIn FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT vst.wYearMth, vst.wSettleLineGrp, vst.wAgentCodeIn FROM arch.vwSettleTran AS vst
    )
    SELECT @sMthEndCount = COUNT(*)
    FROM cteAllSettleTran s
    WHERE s.wYearMth = @pYearMth
		AND s.wSettleLineGrp = @pLineGrp
		AND s.wAgentCodeIn = @pAgentCodeIn;
	--------------------------------------------------------------------------------------
	INSERT INTO #sSettleCurrList ( wYearMth, wType, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily )
	EXEC [spq].[GetMthEndCurrList] @pYearMth

	INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
	SELECT 
		sscl.wType,
		sscl.wCurrCode,
		sscl.wFxRate,
		sscl.wFxRateDivide,
		sscl.wFxRateDaily,
		sscl.wFxRateDivideDaily,
		sscl.wToCurrCode 
	FROM #sSettleCurrList sscl
	
	--- Create FxRate which Same Currency of From/To		
	;With cteCurr as (
		Select wCurr as wCurr, wCurr as wToCurr from #sCurrList Group by wCurr
	)
	INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)	
		Select '' as wTableType, c.wCurr, 1, 1, 1, 1, c.wToCurr
		From cteCurr c
		Left Join #sCurrList cu on cu.wCurr=c.wCurr And cu.wToCurr=c.wToCurr
		Where cu.wCurr is null

	--- if RMB Use wFxRateDivide, others use wFxRate
	Update #sCurrList Set wFxRate=isnull(wFxRate, 1), wFxRateDivide=isnull(wFxRateDivide, 1)
	
	--------------------------------------------------------------------------------------	
	DECLARE @sCompNoMain INT, @sCageCodeInMain VARCHAR(14), @sDefaultMainCompNo int, @sDefaultMainCageCodeIn VARCHAR(14)

	-- Get Company List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
	SELECT m.wCompNo, mc.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, wLocationGrp
	FROM mCompany m
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = m.wCompNo
	WHERE m.wNotForRolling = 0
		AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王

	--- Set CompNoMain (use when create eSettleTran, eSettleTranDtl, eIOUBonusDtl, eBFTran - wCompNo)
	--- set wMainCompNo_NonShare, wLastCompNo_Share (use when create BFDrink Settle - wCompNo)
	UPDATE lc SET wCompNoMain = 33,wLocationGrp = 'philip02'
	FROM #sLocCompList lc WHERE wLocationGrp = 'philip01'
	--UPDATE lc SET wCompNoMain = mc.wCompNo, wMainCompNo_Share = mc.wCompNo
	UPDATE lc
	SET lc.wCompNoMain = mc.wCompNo ,
		lc.wCageCodeInMain = mc.wCageCodeIn,
		lc.wMainCompNo_Share = mc.wCompNo,
		lc.wMainCageCodeIn_Share = mc.wCageCodeIn
	FROM #sLocCompList lc
	INNER JOIN (
		SELECT wLocationGrp,
			MIN(m.wCompNo) AS wCompNo,
			MIN(mc.wCageCodeIn) AS wCageCodeIn
		FROM dbo.mCompany m
		INNER JOIN mCage mc
			ON mc.wCompNo = m.wCompNo
		GROUP BY wLocationGrp
		) mc
		ON lc.wLocationGrp = mc.wLocationGrp

	UPDATE lc 
	SET wMainCompNo_NonShare = (CASE WHEN wDrinkGrp = 1 THEN 60 ELSE 0 END),
		lc.wMainCageCodeIn_NonShare = (CASE WHEN wDrinkGrp = 1 THEN '6000000001' ELSE '' END)
	FROM #sLocCompList lc	
	
	--- set wLastCompNo_Share, wLastCompNo_NonShare (use when update #sMthEndLst- wExpRemain,wExpRemainFinal_Normal,wExpRemainFinal_Normal)
	UPDATE lc 
	SET wLastCompNo_Share = ISNULL(mc.wCompNo,0),
		wLastCageCodeIn_Share = ISNULL(mc.wCageCodeIn, '')
	FROM #sLocCompList lc
	LEFT JOIN (
		SELECT lca.wLocationGrp,
			MIN(wCompNo) AS wCompNo,
			MIN(lca.wCageCodeIn) AS wCageCodeIn
		FROM #sLocCompList lca
		INNER JOIN (
			SELECT wLocationGrp,
				MAX(wSortSeq) AS wSortSeq
			FROM #sLocCompList
			WHERE wStatus = 'A'
				AND wDrinkGrp = 0
				AND wNotForRolling = 0
			GROUP BY wLocationGrp
			) AS lcb
			ON lca.wLocationGrp = lcb.wLocationGrp
				AND lca.wSortSeq = lcb.wSortSeq
		GROUP BY lca.wLocationGrp
		) AS mc
		ON lc.wLocationGrp = mc.wLocationGrp

	UPDATE lc 
	SET wLastCompNo_NonShare = ISNULL(mc.wCompNo,0),
		lc.wLastCageCodeIn_NonShare = ISNULL(mc.wCageCodeIn, '')
	FROM #sLocCompList lc
	LEFT JOIN (
		SELECT lca.wLocationGrp,
			MIN(wCompNo) AS wCompNo,
			MIN(lca.wCageCodeIn) AS wCageCodeIn
		FROM #sLocCompList lca
		INNER JOIN (
			SELECT wLocationGrp,
				MAX(wSortSeq) AS wSortSeq
			FROM #sLocCompList
			WHERE wStatus = 'A'
				AND wDrinkGrp = 1
				AND wNotForRolling = 0
			GROUP BY wLocationGrp
			) AS lcb
			ON lca.wLocationGrp = lcb.wLocationGrp
				AND lca.wSortSeq = lcb.wSortSeq
		GROUP BY lca.wLocationGrp
		) AS mc
		ON lc.wLocationGrp = mc.wLocationGrp
	
	--- set wSettleTranNo, wSettleCageCodeIn (use when create eSettleTran, eSettleTranDtl , eBFTran - wSettleTranNo, wCageCodeIn)
	UPDATE #sLocCompList SET wSettleTranNo =  CAST(wCompNoMain  as varchar(2)) + '_' + @pYearMth + '_M' + @pLineGrp 
	UPDATE #sLocCompList SET wSettleCageCodeIn =  CAST(wCompNoMain  as varchar(2)) + '00000001'
	
	--Select wLocationGrp, wCompNo, wCompNoMain, wMainCompNo_Share, wMainCompNo_NonShare, wLastCompNo_Share, wLastCompNo_NonShare, wSettleTranNo, wSettleCageCodeIn, wCName from #sLocCompList lc Order by lc.wLocationGrp, lc.wCompNo
	--SELECT wLocationGrp,wLastCompNo_Share,wLastCompNo_NonShare FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_Share,wLastCompNo_NonShare;goto spreturn;

		--- Get Other Setting
	SET @sCompNoMain = @sDefaultMainCompNo
	SET @sCageCodeInMain = @sDefaultMainCageCodeIn
	
	-- Select @sCompNoMain, @sSettleDate, @sCageCodeIn; goto spreturn
		
	---------------------------------------------------------------------------------	
	DECLARE @sAgentCodeIn VARCHAR(14) = ''
	DECLARE @sAgentCode_Display NVARCHAR(30)= N''
	DECLARE @sCName NVARCHAR(30) = N''

	SELECT 
		@sAgentCodeIn = ma.wAgentCodeIn,
		@sAgentCode_Display = ma.wAgentCode_Display,
		@sCName = ma.wCName
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	---------------------------------------------------------------------------------	
	IF (@sMthEndCount <> 0)
	BEGIN
	   PRINT '@sMthEndCount <> 0';
	   ;WITH cteAllSettleTranDtlSum AS
	   (
		  SELECT
			 estds.RowID, estds.wProcessType, estds.wCurrCode, estds.wDrinkGrp, estds.wPoint, estds.wExpense, estds.wGuid, estds.wAgentCodeIn, estds.wSettleTranNo, estds.wTranType
		  FROM dbo.eSettleTranDtlSum AS estds WITH (NOLOCK)
		  UNION ALL
		  SELECT
			 vstds.RowID, vstds.wProcessType, vstds.wCurrCode, vstds.wDrinkGrp, vstds.wPoint, vstds.wExpense, vstds.wGuid, vstds.wAgentCodeIn, vstds.wSettleTranNo, vstds.wTranType
		  FROM arch.vwSettleTranDtlSum AS vstds WITH (NOLOCK)
	   )
	   INSERT INTO #rtnTable (wAgentCodeIn, wType, wLocationGrp, wCurrCode, wAmount_Share, wAmount_NonShare)
	   SELECT
		  esttr.wAgentCodeIn, estds.wProcessType AS wType, esttr.wLocationGrp, estds.wCurrCode,
		  SUM(   (CASE
				    WHEN estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
					    AND estds.wDrinkGrp = '0' THEN estds.wPoint
				    ELSE 0
			    END
			    ) + (CASE
					    WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
						    AND estds.wDrinkGrp = '0'
						    AND estds.wPoint = 0 THEN estds.wExpense
					    WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
						    AND estds.wDrinkGrp = '0'
						    AND estds.wPoint < 0 THEN estds.wPoint * -1
					    ELSE 0
				    END
				   )
			) AS wAmount_Share,
		  SUM(   (CASE
				    WHEN estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
					    AND estds.wDrinkGrp = '1' THEN estds.wPoint
				    ELSE 0
			    END
			    ) + (CASE
					    WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
						    AND estds.wDrinkGrp = '1'
						    AND estds.wPoint = 0 THEN estds.wExpense
					    WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
						    AND estds.wDrinkGrp = '1'
						    AND estds.wPoint < 0 THEN estds.wPoint * -1
					    ELSE 0
				    END
				   )
			) AS wAmount_NonShare
	   FROM dbo.eSettleTran esttr WITH (NOLOCK)
	   INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid
													AND estds.wAgentCodeIn = esttr.wAgentCodeIn
													AND estds.wSettleTranNo = esttr.wSettleTranNo
	   WHERE esttr.wYearMth = @pYearMth
		    AND (	  esttr.wAgentCodeIn = @pAgentCodeIn
				  OR @pAgentCodeIn = ''
			   )
		    AND esttr.wSettleLineGrp = @pLineGrp
		    AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_EXP',
								 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP'
								)
		    AND estds.wTranType = 'H_PointExpDtl'
	   GROUP BY estds.wProcessType, esttr.wLocationGrp, estds.wCurrCode, esttr.wAgentCodeIn;
    END
	ELSE
	BEGIN
		--------------------------------------------------------------------------------------		
		Declare @sYear varchar(4), @sMonth varchar(2), @sBase int    
		DECLARE @sDeductCardExpRatio NUMERIC(18,4), @sDefaultKeeperCodeIn varchar(14), @sCompGrpID nvarchar(50)
		Declare @sLocationCurrCode varchar(3), @sMissCurrFxRate nvarchar(10)
		Declare @sCompanyCodeIn varchar(14)
		Declare @sDrinkNormalDeduct NUMERIC(18,4)
	
		DECLARE @sLoopPointCommCount INT ,@sLoopPointCommStart INT ,@sLoopExpDtlCount INT,@sLoopExpDtlStart BIGINT,@sLoopSeqNoStart BIGINT
		DECLARE @sLoopComboCount INT, @sLoopComboStart INT, @sLoopPointTypeCount INT, @sLoopComboType VARCHAR(10), @sLoopIsGlobalDeduct VARCHAR(1)
		DECLARE @sLoopComboLocationGrp varchar(15), @sLoopComboDecLocationGrp varchar(15), @sLoopComboPointDeductRatio NUMERIC(18,4), @sLoopComboCommDeductRatio NUMERIC(18,4)
		DECLARE @sLoopExpTypeStart INT
		DECLARE @sShowConfirmedSetting VARCHAR(1) = 'Y'

		-- Add queue process use
		DECLARE @vXML XML,
				@pErrCode INT = 0,
				@pErrMsg NVARCHAR(200)
		----
		SET @sCompanyCodeIn = '1000000000'
		SET @sBase = 10000;
		SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, 'mac01');
		SET @sDefaultMainCageCodeIn = dbo.fnGetMainCompCage(@sDefaultMainCompNo);
		SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
		SET @sYear = left(@pYearMth ,4);
		SET @sMonth = substring(@pYearMth,5,2);		
		Set @sDeductCardExpRatio =0.8;
		SET @sDefaultKeeperCodeIn = '1000000003';	-- 月結獎金暫存卡 	

		--OP#3302, In AgentSummary show all setting include undetermined record
		IF (@pAgentCodeIn <> '')
		BEGIN 
			SET @sShowConfirmedSetting = 'N'
		END
		----
		Set @sLocationCurrCode = isnull((Select top 1 wCurrCode from mCompany Where wCompNo=@sDefaultMainCompNo), '')
		INSERT INTO #sCompCurrCode
		(
			dbo.#sCompCurrCode.wCompNo,
			dbo.#sCompCurrCode.wCurrCode
		)
		SELECT mc.wCompNo,
			mc.wCurrCode
		FROM dbo.mCompany mc
		WHERE mc.wStatus = 'A'

		/***** IF 卡卡灣, exclude all PHP Rolling *****/
		Insert into #sExcludeRollingCurr (wCompNo, wCageCodeIn, wCurrCode)
			Select 30, '3000000001','PHP'

		-- Comment at 2018-01-18
		/***** Set Comp List which Exclude DrinkToCash List *****/
		--Insert into #sCompExcludeDrinkToCash ( wCompNo, wCageCodeIn )
		--VALUES ( 31, '3100000001'),	-- 墨爾本
		--	   ( 35, '3500000001'), -- 韓國華克
		--	   ( 42, '4200000001') -- 韓國仁川

		/***** Set LocationGrp Priority List *****/
		--- LC (Local Deduct Combo - For All Point and Comm)
		--- GC-BP , GC-GP, GC-SHP, GC-COMM (Global Deduct Combo - Bonus Point, Global Point, Share Point, Commission)
		Insert into #sLocationGrpPriorityList
				(wComboSetNo, wComboType, wLocationGrp, wLocPointDeductPriority, wLocExpDeductPriority, wLocCommDeductPriority, wHaveBonusPoint, wHaveGlobalPoint, wHaveGlobalComm)
			Select '' as wComboSetNo, '' as wComboType, wLocationGrp, 99 as wLocPointDeductPriority, 99 as wLocExpDeductPriority, 99 as wLocCommDeductPriority, 
					'N' as wHaveBonusPoint, 'N' as wHaveGlobalPoint, 'Y' as wHaveGlobalComm				
			From mCompany 
			Where wStatus='A' And wLocationGrp Not In ('philip01') 
			Group by wLocationGrp
		---
		Update gp Set wLocPointDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 5 WHEN wLocationGrp='philip02' THEN 4
													WHEN wLocationGrp='viet01' THEN 2 WHEN wLocationGrp='aust01' THEN 3 
													WHEN wLocationGrp='kor01' THEN 1 ELSE wLocPointDeductPriority END)	
					  ,wLocExpDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 5 WHEN wLocationGrp='philip02' THEN 4
										  		   WHEN wLocationGrp='viet01' THEN 2 WHEN wLocationGrp='aust01' THEN 3 
												   WHEN wLocationGrp='kor01' THEN 1 ELSE wLocExpDeductPriority END)	
					  ,wLocCommDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 5 WHEN wLocationGrp='philip02' THEN 4
										  			WHEN wLocationGrp='viet01' THEN 2 WHEN wLocationGrp='aust01' THEN 3 
													WHEN wLocationGrp='kor01' THEN 1 ELSE wLocCommDeductPriority END)	
					  --,wHaveBonusPoint=(CASE WHEN wLocationGrp In ('mac01','philip02','viet01') THEN 'Y' ELSE wHaveBonusPoint END)	
					  --,wHaveGlobalPoint=(CASE WHEN wLocationGrp In ('mac01','philip02','viet01') THEN 'Y' ELSE wHaveGlobalPoint END)
					  -- OP#8696, 全球積分一對一互通及澳洲積分改可折現
					  ,wHaveBonusPoint='Y'
					  ,wHaveGlobalPoint='Y'
			From #sLocationGrpPriorityList gp
	
		--- Set Local Deduct Combo List
		Insert into #sLocationGrpPriorityList
				(wComboSetNo, wComboType, wLocationGrp, wLocPointDeductPriority, wLocExpDeductPriority, wLocCommDeductPriority, wHaveBonusPoint, wHaveGlobalPoint, wHaveGlobalComm,
				 wDeductLocationGrp, wDeLocPointDeductPriority, wDeLocBonusPointDeductRatio, wDeLocGlobalPointDeductRatio, wDeLocGlobalCommDeductRatio, wIsGlobalDeduct)
			Select '00' as wComboSetNo, 'LC' as wComboType, gp.wLocationGrp, gp.wLocPointDeductPriority, gp.wLocExpDeductPriority, gp.wLocCommDeductPriority, 
					gp.wHaveBonusPoint, gp.wHaveGlobalPoint, gp.wHaveGlobalComm,
					gp.wLocationGrp as wDeductLocationGrp, gp.wLocPointDeductPriority, 1 as wDeLocBonusPointDeductRatio, 1 as wDeLocGlobalPointDeductRatio, 1 as wDeLocGlobalCommDeductRatio, 'N' as wIsGlobalDeduct
			From #sLocationGrpPriorityList gp
			Where gp.wComboType=''
			Order by gp.wLocPointDeductPriority

		--- Set Global Deduct Combo List
		Declare @sDeductTypeCountStart INT=1
		WHILE @sDeductTypeCountStart <= 4
		BEGIN	
			Insert into #sLocationGrpPriorityList
				(wComboSetNo, wComboType, wLocationGrp, wLocPointDeductPriority, wLocExpDeductPriority, wLocCommDeductPriority, wHaveBonusPoint, wHaveGlobalPoint, wHaveGlobalComm,
				 wDeductLocationGrp, wDeLocPointDeductPriority, wDeLocBonusPointDeductRatio, wDeLocGlobalPointDeductRatio, wDeLocGlobalCommDeductRatio, wIsGlobalDeduct)
			Select Left('0'+ Convert(VARCHAR(2), @sDeductTypeCountStart),2) as wComboSetNo, 
					'GC-' + (CASE WHEN @sDeductTypeCountStart=1 THEN 'BP' 
								  WHEN @sDeductTypeCountStart=2 THEN 'GP' 
								  WHEN @sDeductTypeCountStart=3 THEN 'SHP' 
								  ELSE 'COMM' END) as wComboType, 
					gp1.wLocationGrp, gp1.wLocPointDeductPriority, gp1.wLocExpDeductPriority, gp1.wLocCommDeductPriority, 
					gp1.wHaveBonusPoint, gp1.wHaveGlobalPoint, gp1.wHaveGlobalComm,
					gp2.wLocationGrp as wDeductLocationGrp, gp2.wLocPointDeductPriority as wDeLocPointDeductPriority,
					-- OP#8696, 全球積分一對一互通
					--(CASE WHEN gp2.wHaveBonusPoint='Y' THEN 1 ELSE 0.8 END)	as wDeLocBonusPointDeductRatio,
					--(CASE WHEN gp2.wHaveGlobalPoint='Y' THEN 1 ELSE 0.8 END) as wDeLocGlobalPointDeductRatio,
					--(CASE WHEN gp2.wHaveGlobalComm='Y' THEN 1 ELSE 0.8 END) as wDeLocGlobalCommDeductRatio,
					1 AS wDeLocBonusPointDeductRatio,
					1 AS wDeLocGlobalPointDeductRatio,
					1 AS wDeLocGlobalCommDeductRatio,
					'Y' as wIsGlobalDeduct
			From #sLocationGrpPriorityList gp1
			Cross Join #sLocationGrpPriorityList gp2
			Where gp1.wComboType='' And gp2.wComboType='' And  gp1.wLocationGrp != gp2.wLocationGrp 
					And ((@sDeductTypeCountStart=1 And gp1.wHaveBonusPoint='Y')
							Or (@sDeductTypeCountStart In (2,3) And gp1.wHaveGlobalPoint='Y')
							Or (@sDeductTypeCountStart=4 And gp1.wHaveGlobalComm='Y'))
			Order by gp1.wLocPointDeductPriority, gp2.wLocPointDeductPriority
			---
			SET  @sDeductTypeCountStart =  @sDeductTypeCountStart + 1;
		END

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-01b'
			Print convert(varchar(30), getdate(),121);
		END

	--Select 'A', * from #sLocationGrpPriorityList Order by wComboSetNo, wLocPointDeductPriority, wDeLocPointDeductPriority;goto spreturn;
		--------------------------------------------------------------------------------------
		----
		Declare @sMissGlobalPointFxRateCurrStr varchar(100)
		SET @sMissGlobalPointFxRateCurrStr = isnull((Select Substring((select ','+ wCurr as 'data()' from #sCurrList 
					where wToCurr IN (SELECT wCurrCode FROM #sCompCurrCode) --@sLocationCurrCode 
						AND wCurr != wToCurr
						And ((isnull(wFxRateDaily,1)=1 And isnull(wFxRateDivideDaily,1)=1) Or (wFxRateDaily=0 Or wFxRateDivideDaily=0))
					FOR XML PATH('')),2,100)),'')
	--SELECT @sMissGlobalPointFxRateCurrStr;goto spreturn;

		IF (LEN(@sMissGlobalPointFxRateCurrStr)) > 0 BEGIN
			--SELECT @sMissGlobalPointFxRateCurrStr return;
			--RAISERROR (@pErrMessage, 11, 1)
			--GOTO SPReturn;

			RETURN;
		END
		--- Set Global Point Rate
		Update #sCurrList Set wGlobalPointFxRate=(CASE WHEN wFxRateDaily=1 THEN 1/wFxRateDivideDaily ELSE wFxRateDaily END)

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-01c'
			Print convert(varchar(30), getdate(),121);
		END

	--Select * from #sCurrList;goto spreturn;
		--------------------------------------------------------------------------------------	
		INSERT INTO #sSpecialSetting
		SELECT s.wAgentCodeIn,
			s.wSetCode,
			MAX(s.wValue),
			0 AS wDeductValue
		FROM eSettleItemSetOther s
		--inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
		WHERE wYearMth = @pYearMth
		GROUP BY wAgentCodeIn,
			wSetCode
	/********************/

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-02a'
			Print convert(varchar(30), getdate(),121);
		END

		---------------------------------------------------------------------------------	
		-- Get Commission Rate of Rolling

		Insert into #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wIsRewards)
			exec [spq].[GetCommRate_Settlement] 0, '', @pYearMth, @pAgentCodeIn, '', @sLocationGrp, 'N', @sShowConfirmedSetting;

	--select getdate(), 7
	--SELECT * from #sRateList Order by wAgentCodeIn, wCompNo;goto spReturn;
	/********************/

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-02c'
			Print convert(varchar(30), getdate(),121);
		END

		---------------------------------------------------------------------------------		
		/*  
			eIOUBonus - Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
			Condition:  
			1. RollTran - CardCode ='Z' 
			2. Rolling >= 2500萬 (already filter at eIOUBonus)
			3. Rolling have not finished (離場) at month end (wStatus is 'O')
		
			已離場:
				 Normal - 即還 (自己)
				 => normal (A - ignore, P - ignore, H - ignore, C - ignore, I - Gain 現金佣)
				月M - 即還, 15日 (自己, 上線)
				 => 月M (A - ignore, P - 扣起獎金, H - ignore, C - Gain 獎金, I - Gain 現金佣)

			未離場 (扣起上線佣目的是怕會轉C,但差額先出比上線不能取回, 但現在 31號-5號 必需離場, 所以需要轉C都應該轉左, 
					月結M Entry 係月結後, Rolling橫越2個月都唔比轉)

			   Normal
			   => normal (RollStatus is O- 扣起上線佣[not handle])

			   月M
			   => 月M (P - 扣起獎金, RollStatus is O- 扣起上線佣[not handle])
		*/		

		IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin
			-- Bonus Rolling And 未離場 Rolling
			Declare @sHaveBonusIOU varchar(1)
			SET @sHaveBonusIOU = 'N'
			if (@pLineGrp = '') begin -- for SunCity only
				Select @sHaveBonusIOU = wValue From mSysTable Where wItemCode = 'IS_SHOW_IOU_MARKER_M'
				IF @sHaveBonusIOU IS NULL BEGIN
					SET @sHaveBonusIOU = 'N'
				END
			END	
			--
			IF @sHaveBonusIOU = 'Y' 
			BEGIN
				-- Get IOU Bonus Tran (A數 Only)
				Insert into #sIOUBonus (wRid, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wBonusRate, wDrinkGrp)
					Select b.RowID, b.wRollTranNo, b.wHoldAgentCodeIn, b.wStatus, b.wPartialPercentage, b.wDiffAmt, lc.wDrinkGrp
						From eIOUBonus b
							inner join eRollTran rt on rt.wTranNo = b.wRollTranNo
							inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo AND lc.wCageCodeIn = rt.wCageCodeIn
							LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCageCodeIn = lc.wCageCodeIn AND er.wCurrCode = rt.wCurrCode
						Where ((b.wStatus In ('C', 'I') and b.wCompleteYear = @sYear and b.wCompleteMonth = @sMonth) or b.wStatus = 'P')
								-- 不包括海外團 轉碼數
								-- Jay & Mark 海外團唔會有Rolling 數
								--And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
								And ISNULL(rt.wShowType,'') IN ('','E')
								--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
								AND er.wCompNo IS NULL
					
				--------------------------------------------------------------------------------------------------------------
				-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
				-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
				Insert into #sRollList_Bonus (wCompNo, wCageCodeIn, wRollTranNo, wYearMth, wAgentCodeIn, wCardCode, wRollTypeCode, wTableType, wPlayType, wChipCode, wCurr, wCustType,
											  wRolling, wBonusType, wBonusStatus, 
											  wRollStatus, wBonusRid, wHoldAgentCodeIn, wPartialPercentage, wBonusRate, wBonusRate_ToHolder, wBonusRate_ToRollAgent,
											  wDrinkGrp, wShowType)
					Select rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, max(rd.wYear+rd.wMonth), rt.wAgentCodeIn, rt.wCardCode, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), 			
						   rt.wChipCode, rt.wCurrCode as wCurr, isnull(rt.wCustType,'N'), SUM(rr.wRollRatio * rd.wFxRateChip) as wRolling, 
						   (CASE WHEN rt.wCardCode like N'%Z%' THEN 'MONTHLY' ELSE 'NORMAL' END) as wBonusType, ib.wStatus as wBonusStatus, rt.wStatus as wRollStatus,
						   max(ib.wRid) as wBonusRid, MAX(ib.wHoldAgentCodeIn), max(ib.wPartialPercentage),(max(ib.wBonusRate)/@sBase) as wBonusRate, 0 as wBonusRate_ToHolder, 
						   0 as wBonusRate_ToRollAgent, ib.wDrinkGrp, '' as wShowType
					From #sIOUBonus ib
						inner join eRollTran rt on rt.wTranNo = ib.wRollTranNo
						inner join eRollTranDtl rd on rd.wTranNo = rt.wTranNo
						inner join eRollTranDtlRatio rr on rr.wReferRID=rd.RowID
						inner Join mAgent a on a.wAgentCodeIn = rt.wAgentCodeIn
						LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCageCodeIn = rt.wCageCodeIn AND er.wCurrCode = rt.wCurrCode
					Where rd.wYear+rd.wMonth = @pYearMth
						-- And ((rt.wStatus ='O' And rr.wRollTypeCode != 'C') Or ib.wRollTranNo is not null)
						-- 不包括海外團 轉碼數
						-- Jay & Mark 海外團唔會有Rolling 數
						-- And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)
						--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
						AND er.wCompNo IS NULL
					Group by rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wAgentCodeIn, rt.wCardCode, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode, 
							 isnull(rt.wCustType,'N'), ib.wStatus, rt.wStatus, ib.wDrinkGrp
					Having SUM(rr.wRollRatio) > 0			

				-- if 日結M, set Percentage to 100 because the rollType already change to Cash base on percentage when input 月M管理, and no need to change again		
				-- BonusRate set to zero becuase no bonus for 日結
				Update #sRollList_Bonus Set wPartialPercentage = 100, wBonusRate = 0 Where wBonusType ='NORMAL' And wRollTypeCode ='C'

				-- if 月結M, set Percentage to 100 and Bonus Rate to 0.02% (default setting) if IOU Bonus is 'P' 
				Update #sRollList_Bonus Set wHoldAgentCodeIn = null, wPartialPercentage = 100, 
											wBonusRate = (CASE WHEN wBonusRid is null THEN 200/@sBase ELSE wBonusRate END)  
					Where wBonusType ='MONTHLY' And wBonusStatus='P' -- And wRollStatus='O'
				-- Split the Bonus Rate base on Percentage (eg. if wPartialPercentage is 70%, means 70% to holder And 30% to Rolling Agent)

				Update #sRollList_Bonus Set wBonusRate_ToHolder = ROUND(wBonusRate * (wPartialPercentage/100),6),
						wBonusRate_ToRollAgent = wBonusRate - ROUND(wBonusRate * (wPartialPercentage/100),6)
					Where wBonusRate > 0
	--select * from  #sRollList_Bonus;return

				--------------------------------------------------------------------------------------------------------------
				-- Get Commission Rate of Bonus Rolling
					--Insert into #sRateList (wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)		
					--	exec dbo.spqGetCommRate 0, @pYearMth, @pAgentCodeIn, @pLocationGrp, 'B';	
					--Update #sRateList Set wType ='B'
			
				--------------------------------------------------------------------------------------------------------------
				-- Commission List Dtl of Bonus Tran's Commission (if Rolling status is 'O', then store upper line Commission to 月結獎金暫存卡)
				-- Cut the wBonusRate at wCommRate From Rolling Agent (eg. wBonusRate is 20 And CommRate is 90, means the CommRate is (90-20)=70)
				-- the BonusRate is zero if status is 'I'[完成轉C] (包括日結,月結), if 月結, Bonus Rate also belong to Rolling Agent, so set to zero
				--------------------------------------------------------------------------------------------------------------
				-- For 獨立場月結 (old) or For 綜合月結 [所有場mix] (new)
				INSERT INTO #sCommListDtl
					SELECT r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn AS wAgentCodeIn, r.wAgentCodeIn AS wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode,
							r.wCurr, r.wCustType, ccc.wCurrCode AS wCurrCodeLocal, 
							MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) AS wFxRateCurrToLocal,
							MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) AS wFxRateDivideCurrToLocal,						
							MAX(ISNULL(ra.wCommRate,0)) AS wCommRate, MAX(ISNULL(ra.wDrinkRate,0)) AS wDrinkRate,
							SUM(r.wRolling) AS wRollingOrg, 
							(SUM(r.wRolling) * 
									(ISNULL(MAX(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN MAX(ISNULL(r.wBonusRate,0)) ELSE 0 END)))
									/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
									 AS wCommOrg,
							SUM((CASE WHEN r.wDrinkGrp = 0 THEN (ISNULL(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) AS wDrinkShareOrg,
							SUM((CASE WHEN r.wDrinkGrp = 1 THEN (ISNULL(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) AS wDrinkNonShareOrg,							
							ROUND(SUM(r.wRolling) * ISNULL(MAX(cu.wFxRate),1) / ISNULL(MAX(cu.wFxRateDivide),1),0) AS wRolling, 			
							ROUND(((SUM(r.wRolling) * 
									(ISNULL(MAX(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN MAX(ISNULL(r.wBonusRate,0)) ELSE 0 END))
									) * ISNULL(MAX(cu.wFxRate),1) / ISNULL(MAX(cu.wFxRateDivide),1))
									/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
									,4) AS wComm,
							ROUND((SUM((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * ISNULL(MAX(ra.wDrinkRate),0)
									) * ISNULL(MAX(cu.wFxRate),1) / ISNULL(MAX(cu.wFxRateDivide),1),4) AS wDrinkShare,
							ROUND((SUM((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * ISNULL(MAX(ra.wDrinkRate),0)
									) * ISNULL(MAX(cu.wFxRate),1) / ISNULL(MAX(cu.wFxRateDivide),1),4) AS wDrinkNonShare,	
							r.wDrinkGrp, 'Y' AS wIsBonus,
							(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN 'BASE' ELSE 'UPLINE' END) AS wType,
							'' AS wCondition, r.wRollTranNo,
							NULL AS wSettleCurrCode, NULL AS wFxRateCurrToHKD, NULL AS wFxRateDivideCurrToHKD, NULL AS wFxRateLocalToHKD_Exp,
							1 AS wCommDeductPriority, 'N' AS wIsLocalCapital, '' AS wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
							-- (CASE WHEN r.wAgentCodeIn != ra.wLvlAgentCodeIn And r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo -- 扣起上線佣
						FROM #sRollList_Bonus r
							INNER JOIN #sRateList ra ON ra.wCompNo=r.wCompNo 
										AND ra.wCageCodeIn = r.wCageCodeIn
										AND ra.wRollTypeCode=r.wRollTypeCode 
										AND ra.wAgentCodeIn=r.wAgentCodeIn --And ra.wType='B'						
										AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
										AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
										AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)
							INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
							LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo 
							LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType AND cu.wCurr = r.wCurr AND cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode						
						GROUP BY r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr,
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
						ORDER BY r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr,
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
				--END
				
				-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
				-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
				Insert into #sCommListDtl
				Select r.wCompNo, r.wCageCodeIn, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END) as wAgentCodeIn, 
						r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode,r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						max(isnull(r.wBonusRate_ToHolder,0)) as wCommRate, 0 as wDrinkRate,
						sum(r.wRolling) as wRollingOrg, 
						(SUM(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0))
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						 as wCommOrg,
						0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,
						round(sum(r.wRolling) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wRolling, 				
						round(((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1))
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,4) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 			
						r.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType,
						(CASE WHEN r.wBonusStatus='P' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, null as wFxRateLocalToHKD_Exp,
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
					From #sRollList_Bonus r
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo 
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
					Where r.wBonusRate_ToHolder >0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
						  And (@pAgentCodeIn = '' Or
								  (@pAgentCodeIn !='' And (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END) = @pAgentCodeIn))
					Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END), 
							 r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus
					Order by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END), 
							 r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus

				-- Commission List Dtl of Bonus Tran's Bonus to Rolling Agent (if Bonus Status is 'P', then store Rolling Agent's bonus to 月結獎金暫存卡)
				-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn And wCondition to 'KEEP'
				Insert into #sCommListDtl
				Select r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, 
						r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						max(isnull(r.wBonusRate_ToRollAgent,0)) as wCommRate, 0 as wDrinkRate,
						sum(r.wRolling) as wRollingOrg, 
						(SUM(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0))
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						 as wCommOrg,
						0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,				
						round(sum(r.wRolling) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wRolling, 
						round(((sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0)) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1))
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,4) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 			
						r.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType,
						(CASE WHEN r.wBonusStatus='P' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, null as wFxRateLocalToHKD_Exp,
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
					From #sRollList_Bonus r
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo 
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
					Where r.wBonusRate_ToRollAgent >0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
							And (@pAgentCodeIn = '' Or (@pAgentCodeIn !='' And r.wAgentCodeIn = @pAgentCodeIn))
					Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
							 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus	
					Order by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
							 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus	

				--- Get PayBack Bonus which is 扣起at Previous Month (A數 Only)
				;With TmpBonusKeepDtl as (
					select wRollTranNo, wYearMth_Create as wYearMth, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wCommGain_MIOU, wAgentCodeIn_Gain, 
						   wFxRateCurrToLocal, wFxRateDivideCurrToLocal
						From eioubonusDtl Where wStatus='KEEP'
				)
				,TmpBonusRtn as (
					Select rt.wCompNo, rd.wCageCodeIn, bd.wRollTranNo, rt.wCurrCode, bd.wYearMth, rr.wRollTypeCode, isnull(rt.wTableType,'') as wTableType,rt.wPlayType,rt.wChipCode,rt.wCustType,
							sum(rr.wRollRatio * rd.wFxRateChip) as wRollingOrg,
							round(sum(wRollRatio) * isnull(max(bd.wFxRateCurrToLocal),1) / isnull(max(bd.wFxRateDivideCurrToLocal),1),0) as wRolling,
							sum((CASE WHEN wRollTypeCode = 'C' THEN wCommGain_Cash 
									  WHEN wRollTypeCode = 'I' THEN wCommGain_IOU
									  WHEN wRollTypeCode = 'S' THEN wCommGain_Share 
									  WHEN wRollTypeCode = 'CI' THEN wCommGain_CIOU
									  WHEN wRollTypeCode = 'MI' THEN wCommGain_MIOU
								ELSE 0 END)) as wTotCommGain, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn as wAgentCodeIn_Roll, b.wPartialPercentage,
							bd.wFxRateCurrToLocal, bd.wFxRateDivideCurrToLocal
						From TmpBonusKeepDtl bd 
							inner join eIOUBonus b on b.wRollTranNo = bd.wRollTranNo
							inner join eRollTranDtl rd on rd.wTranNo = bd.wRollTranNo And rd.wYear+rd.wMonth = bd.wYearMth
							inner join eRolltranDtlRatio rr on rr.wReferRID = rd.RowID
							inner join eRollTran rt on rt.wTranNo = rd.wTranNo
							LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCageCodeIn = rd.wCageCodeIn AND er.wCurrCode = rt.wCurrCode
						Where b.wCompleteYear + b.wCompleteMonth = @pYearMth
								-- 不包括海外團 轉碼數
								-- Jay & Mark 海外團唔會有Rolling 數
								--And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)  
								And ISNULL(rt.wShowType,'') IN ('','E')
								--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
								AND er.wCompNo IS NULL
						Group by rt.wCompNo, rd.wCageCodeIn, bd.wRollTranNo, rt.wCurrCode, bd.wYearMth, rr.wRollTypeCode, isnull(rt.wTableType,''),rt.wPlayType,rt.wChipCode,rt.wCustType,
								 b.wPartialPercentage, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn, bd.wFxRateCurrToLocal, bd.wFxRateDivideCurrToLocal
				)
				, TmpBonusRtnFinal as (
					Select wCompNo, wCageCodeIn, wRollTranNo, wCurrCode, wYearMth, wRollTypeCode, wTableType,wPlayType,wChipCode,wCustType, wRollingOrg, wRolling, wTotCommGain, wAgentCodeIn_Gain as wAgentcodeIn, wPartialPercentage, 
						isnull(round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgent_GainComm, wFxRateCurrToLocal, wFxRateDivideCurrToLocal
						From TmpBonusRtn
					union all
					Select wCompNo, wCageCodeIn, wRollTranNo, wCurrCode, wYearMth, wRollTypeCode, wTableType,wPlayType,wChipCode,wCustType, wRollingOrg, wRolling, wTotCommGain, wAgentCodeIn_Roll, 100- wPartialPercentage, 
						isnull(wTotCommGain - round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgentRoll_Comm, wFxRateCurrToLocal, wFxRateDivideCurrToLocal 
						From TmpBonusRtn Where wPartialPercentage !=100
				)
				Insert into #sCommListDtl
				Select r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,
					r.wCurrCode, r.wCustType, ccc.wCurrCode, max(wFxRateCurrToLocal), max(wFxRateDivideCurrToLocal),
					0 as wCommRate, 0 as wDrinkRate,
					sum(r.wRollingOrg) as wRollingOrg, 
					sum(isnull(r.wTotCommGain,0)) as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,		
					sum(r.wRolling) as wRolling, 		
					sum(isnull(r.wAgent_GainComm, 0)) as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare, 			
					lc.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType, '' as wCondition, r.wRollTranNo,
					null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, null as wFxRateLocalToHKD_Exp,
					1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
				From TmpBonusRtnFinal r
					inner join #sLocCompList lc on lc.wCompNo= r.wCompNo AND lc.wCageCodeIn = r.wCageCodeIn
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = lc.wCompNo 
				Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurrCode, r.wCustType, ccc.wCurrCode, lc.wDrinkGrp	
				Order by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurrCode, r.wCustType, ccc.wCurrCode, lc.wDrinkGrp	

	--select * from #sCommListDtl;return;
				---
			DELETE FROM #sCommListDtl WHERE wComm =0 AND wDrinkShare = 0 AND wDrinkNonShare = 0
		--Select * from #sIOUBonus
		--Select * from #sRollList_Bonus
		--Select * from #sCommListDtl c Order by c.wCompNo, c.wAgentCodeIn, c.wDnAgentCodeIn, c.wRollTypeCode, c.wCurr, c.wDrinkGrp;return; 
			END		
		END
	--select 'A', * from #sCommListDtl;goto spreturn;
	--select getdate(), 8

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-02d'
			Print convert(varchar(30), getdate(),121);
		END
	
		----------------------------------------------------------------------------------------------
		-- Find eSettleItemSetLevel			
		Insert into #sAgentSettleLevelList
			Select distinct v.wAgentCodeIn 
			From eSettleItemSetLevel v Where (@pAgentCodeIn='' Or v.wLvlAgentCodeIn = @pAgentCodeIn)
					And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)

		-- Rolling (A數)
		Insert into #sRollList
			Select rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode,
				rt.wCurrCode as wCurr, isnull(rt.wCustType,'N') as wCustType, sum(isnull(rr.wRollRatio,0) * isnull(rd.wFxRateChip,1)) as wRoll, lc.wDrinkGrp, isnull(rd.wIsLocalCapital,'N'), 
				null as wCommRate, null as wComm, null as wDrinkRate, null as wDrinkShare, ISNULL(rt.wShowType, ''), 
				(CASE WHEN (ISNULL(rt.wTelbSessionID, 0) <> 0) THEN 'Y' ELSE 'N'END) AS wIsTelbRolling , ISNULL(rt.wIsSCGunner, 'N') AS wIsSCGunner, rt.wPointSettleType
			From eRollTranDtl rd
				inner join #sAgentSettleLevelList glv on glv.wAgentCodeIn=rd.wAgentCodeIn
				inner join #sLocCompList lc on lc.wCompNo= rd.wCompNo AND lc.wCageCodeIn = rd.wCageCodeIn
				Left Join eRollTran rt on rt.wCompNo=rd.wCompNo And rt.wTranNo=rd.wTranNo
				Left Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID	
				Left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn		
				LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode
				LEFT JOIN #sRollList_Bonus erb ON erb.wRollTranNo = rd.wTranNo AND erb.wRollTypeCode= rr.wRollTypeCode
			Where rd.wYear = @sYear And rd.wMonth = @sMonth
					--And (@pAgentCodeIn = '' Or rt.wAgentCodeIn In 
					--	(Select v.wAgentCodeIn From eSettleItemSetLevel v Where v.wLvlAgentCodeIn = @pAgentCodeIn
					--	And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)))
					--And rr.wRollRatio > 0 -- adjust 會負, so can't use
					And erb.wRollTranNo IS NULL
					-- 不包括海外團 轉碼數
					-- Jay & Mark 海外團唔會有Rolling 數
					--And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
					And ISNULL(rt.wShowType,'') IN ('', 'E')
					--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
					AND er.wCompNo IS NULL
			Group by rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode, isnull(rt.wCustType,'N'), lc.wDrinkGrp, 
					 isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, ''), (CASE WHEN (ISNULL(rt.wTelbSessionID, 0) <> 0) THEN 'Y' ELSE 'N'END), ISNULL(rt.wIsSCGunner, 'N'), rt.wPointSettleType
				Having sum(isnull(rr.wRollRatio,0)) <>0

	--Select 'A', * from #sRollList;goto spreturn	
		-----
		-- Rolling (B/BX數)
		--/*	
			;With cteTelebetB AS (
				SELECT ettd.wBPlayRefNo  
				FROM dbo.eTelebetTran ett
				INNER JOIN dbo.eTelebetTranDtl ettd
					ON ettd.wTelebetTranRid = ett.RowID
				WHERE ettd.wBPlayRefNo <> ''
					AND ettd.wType = 'FUND_IN'
					AND (
							ett.wAgentCodeIn = @pAgentCodeIn
							OR @pAgentCodeIn = ''
							)
				GROUP BY ettd.wBPlayRefNo
			),
			cteBPlayComm as (
				Select bpd.wCompNo, rd.wCageCodeIn, bps.wBPlayAgentCodeIn as wAgentCodeIn, 
				(CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' 
					  WHEN isnull(bpd.wCapitalType,'') In ('M') THEN 'MI' 
					  ELSE bpd.wCapitalType END) as wRollTypeCode, 
					isnull(rt.wTableType,'') as wTableType, isnull(rt.wCustType,'N') as wCustType,isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, 
					(CASE WHEN rd.wFxRateChip<>1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END) as wCurr, rd.wFxRateChip, 
					(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wSettleCommission,0)) as wComm, 
					(bps.wDrinkRate/100) as wDrinkRate, sum(isnull(bps.wSettleDrink,0)) as wSettleDrink, lc.wDrinkGrp, 
					isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital, isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID
				From eBPlayTranSettle bps
						inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
						inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
						inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
						inner join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner join #sLocCompList lc on lc.wCompNo= bpd.wCompNo AND lc.wCageCodeIn = bpd.wCageCodeIn
						Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
						LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode		-- 應該無PHP
						LEFT join cteTelebetB ctb ON bps.wRefNo = ctb.wBPlayRefNo
					Where bps.wRollTranYearMth = @sYear + @sMonth 
							And isnull(bps.wSettleInstantTranNo,'') =''
							AND bps.wType='MTHCOMM'
							And ((ISNULL(rt.wShowType,'') IN ('B','BG') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
							AND rt.wAgentCodeIn = bps.wBPlayAgentCodeIn
							And (@pAgentCodeIn = '' Or bps.wBPlayAgentCodeIn = @pAgentCodeIn)
							AND ctb.wBPlayRefNo IS NULL	-- 不要好E投B月結出數
					Group by bpd.wCompNo, rd.wCageCodeIn, bps.wBPlayAgentCodeIn, 
					(CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' 
					 WHEN isnull(bpd.wCapitalType,'') In ('M') THEN 'MI' 
					 ELSE bpd.wCapitalType END),
								isnull(rt.wTableType,''), isnull(rt.wCustType,'N'), rt.wChipCode, isnull(rt.wPlayType,'') , 
								(CASE WHEN rd.wFxRateChip<>1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END), rd.wFxRateChip, bps.wCommRate, bps.wDrinkRate, lc.wDrinkGrp, 
								isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID
			)
			Insert into #sRollList
					( wCompNo, wCageCodeIn, wAgentCodeIn , wRollTypeCode , wTableType , wPlayType , wChipCode , wCurr , wCustType ,  wRolling ,
					  wDrinkGrp , wIsLocalCapital , wCommRate , wComm , wDrinkRate , wDrinkShare ,
					  wShowType , wIsTelbRolling , wIsSCGunner , wPointSettleType
					)
				Select bpc.wCompNo, bpc.wCageCodeIn, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType,wPlayType,wChipCode, bpc.wCurr, bpc.wCustType, (bp.wRolling * bpc.wFxRateChip) as wRolling, 
						bpc.wDrinkGrp, bpc.wIsLocalCapital, bpc.wCommRate, (bpc.wComm  * bpc.wFxRateChip), bpc.wDrinkRate, bpc.wSettleDrink AS wDrinkShare
						, bpc.wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
					from cteBPlayComm bpc
					inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID

	--select 'A', wCurr, sum(wComm) from #sRollList where wShowType In ('BX','B') group by wCurr
	--;goto spreturn;
				
		-- Delete #sRollList Where wRolling =0;	
	/********************/	
	--Select * from #sCommListDtl;
	--Select * from #sRollList; goto SPReturn;
	--select getdate(), 9;

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-02e'
			Print convert(varchar(30), getdate(),121);
		END

		-- Commission List Dtl of Normal Rolling
		-- For 獨立場月結 (old) And For 綜合月結 [所有場mix] (new)
	
		INSERT INTO #sCommListDtl
		SELECT r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,r.wCurr, r.wCustType, ccc.wCurrCode AS wCurrCodeLocal, 
				MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
					(CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) END),0)) AS wFxRateCurrToLocal,
				MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
					(CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END) END),0)) AS wFxRateDivideCurrToLocal,	
				(ISNULL((CASE WHEN r.wShowType IN ('','E') THEN ra.wCommRate ELSE r.wCommRate END),0)), 
				(ISNULL((CASE WHEN r.wShowType IN ('','E') THEN ra.wDrinkRate ELSE r.wDrinkRate END),0)),
				SUM(r.wRolling) AS wRollingOrg,
				(CASE WHEN r.wShowType IN ('','E') THEN SUM(r.wRolling) * ISNULL((ra.wCommRate),0) ELSE 					
					SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
					AS wCommOrg,
				sum((CASE WHEN r.wDrinkGrp = 0 And r.wShowType IN ('','E') 
						--A 數
						THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) * r.wRolling  
						--B 數
						ELSE (CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN ISNULL(r.wDrinkShare, 0) ELSE 0 END) END)) as wDrinkShareOrg,
				SUM((CASE WHEN r.wDrinkGrp = 1 AND r.wShowType IN ('','E') THEN 
						ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) * r.wRolling ELSE 0 END)) AS wDrinkNonShareOrg,
				ROUND(SUM(r.wRolling)
						* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
						/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					,0) AS wRolling,
				ROUND((CASE WHEN r.wShowType IN ('','E') THEN SUM(r.wRolling) * ISNULL((ra.wCommRate),0) ELSE 
							SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) 
						* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
						/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
					,4) AS wComm,
				ROUND((CASE WHEN r.wShowType IN ('','E') 
						--A 數
						THEN (SUM((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END))  
						* ISNULL(MAX((CASE WHEN r.wShowType IN ('','E') THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) ELSE 0 END)),0))  
						--B 數
						ELSE SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN ISNULL(r.wDrinkShare, 0) ELSE 0 END)) END)
						* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
						/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					,4) as wDrinkShare,
				ROUND((SUM((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) 
						* ISNULL(MAX((CASE WHEN r.wShowType IN ('','E') THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) ELSE 0 END)),0)) 
						* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
						/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					,4) AS wDrinkNonShare,				 			
				r.wDrinkGrp, 'N' AS wIsBonus, '' AS wType, '' AS wCondition, '' AS wRollTranNo,
				NULL AS wSettleCurrCode, NULL AS wFxRateCurrToHKD, NULL AS wFxRateDivideCurrToHKD, NULL AS wFxRateLocalToHKD_Exp,
				1 AS wCommDeductPriority, r.wIsLocalCapital, r.wShowType, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType
			FROM #sRollList r
				INNER JOIN #sRateList ra ON r.wCompNo=ra.wCompNo AND ra.wCageCodeIn = r.wCageCodeIn AND r.wRollTypeCode=ra.wRollTypeCode AND r.wAgentCodeIn=ra.wAgentCodeIn AND ISNULL(ra.wType,'')=''
								AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
								AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
								AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)
				INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
				LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType AND cu.wCurr = r.wCurr AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
		
			GROUP BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType
			ORDER BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType
		--END
	--SELECT * FROM #sCommListDtl
	--SELECT 'A', * FROM #sCommListDtl;goto spreturn;

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-02g'
			Print convert(varchar(30), getdate(),121);
		END

		------------------------------------------------------
		-- B數偷食回佣
		;WITH cteBCommReturn AS (
			SELECT ebpt.wCompNo,
				rd.wCageCodeIn,
				ebpts.wBPlayAgentCodeIn,
				ebpt.wAgentCodeIn,
				ebpts.wSettleCurrCode,
				(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END) AS wRollTypeCode,
				isnull(rt.wTableType, '') AS wTableType,
				isnull(rt.wCustType, 'N') AS wCustType,
				rt.wChipCode,
				isnull(rt.wPlayType, '') AS wPlayType,
				(ebpts.wCommRate/100) AS wCommRate,
				ebpts.wDrinkRate,
				lc.wDrinkGrp,
				isnull(rd.wIsLocalCapital, 'N') AS wIsLocalCapital,
				isnull(rt.wShowType, '') AS wShowType,
				SUM(ebpts.wSettleCommission) AS wSettleCommission
			FROM dbo.eBPlayTranSettle ebpts
			INNER JOIN eRollTranDtlBPlay rbp
				ON rbp.wReferRID = ebpts.wRollTranDtlRID
					AND rbp.wBPlayTranRefNo = ebpts.wRefNo
			INNER JOIN eBPlayTranDtl bpd
				ON bpd.RowID = rbp.wBPlayTranDtlRID
			INNER JOIN dbo.eBPlayTran ebpt
				ON ebpt.wRefNo = ebpts.wRefNo
			INNER JOIN eRollTranDtl rd
				ON rd.RowID = ebpts.wRollTranDtlRID
			INNER JOIN eRollTran rt
				ON rt.wTranNo = rd.wTranNo
			INNER JOIN #sLocCompList lc
				ON lc.wCompNo = rt.wCompNo
					AND lc.wCageCodeIn = ebpt.wCageCodeIn
			LEFT JOIN mAgent m
				ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
			WHERE ebpts.wType = 'MTHCOMMRTN'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
			GROUP BY ebpt.wCompNo,
				rd.wCageCodeIn,
				ebpts.wBPlayAgentCodeIn,
				ebpt.wAgentCodeIn,
				ebpts.wSettleCurrCode,
				(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END),
				isnull(rt.wTableType, ''),
				isnull(rt.wCustType, 'N'),
				rt.wChipCode,
				isnull(rt.wPlayType, ''),
				ebpts.wCommRate,
				ebpts.wDrinkRate,
				lc.wDrinkGrp,
				isnull(rd.wIsLocalCapital, 'N'),
				isnull(rt.wShowType, '')
		)
		INSERT INTO #sCommListDtl (
			wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
			wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
			wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
			wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, wRolling, 
			wComm, 
			wDrinkShare, wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
			wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
		)
		SELECT cbcr.wCompNo, cbcr.wCageCodeIn, cbcr.wBPlayAgentCodeIn, cbcr.wAgentCodeIn, cbcr.wRollTypeCode,
			   cbcr.wTableType, cbcr.wPlayType, cbcr.wChipCode, cbcr.wSettleCurrCode, cbcr.wCustType, ccc.wCurrCode,
			   CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
			   CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END,
			   cbcr.wCommRate, cbcr.wDrinkRate, 0, cbcr.wSettleCommission, 0, 0, 0, 
			   (cbcr.wSettleCommission 
			   * (CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
			   / (CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
			   0, 0, cbcr.wDrinkGrp, 'N', '', 
			   '', '', NULL, NULL, NULL, NULL, 
			   1, cbcr.wIsLocalCapital, cbcr.wShowType, 'N', 'N', ''
		FROM cteBCommReturn cbcr
		LEFT JOIN #sCompCurrCode ccc
			ON ccc.wCompNo = cbcr.wCompNo
		LEFT JOIN #sCurrList cu
			ON cu.wTableType = cbcr.wTableType
				AND cu.wCurr = cbcr.wSettleCurrCode
				AND cu.wToCurr = ccc.wCurrCode
	--SELECT * FROM #sCommListDtl
	--SELECT 'B', * FROM #sCommListDtl;goto spreturn;	
		------------------------------------------------------
		-- B數 股東佣差
		;WITH cteBCommReturn AS (
			SELECT ebpt.wCompNo,
				rd.wCageCodeIn,
				ebpts.wBPlayAgentCodeIn,
				ebpt.wAgentCodeIn,
				ebpts.wSettleCurrCode,
				(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END) AS wRollTypeCode,
				isnull(rt.wTableType, '') AS wTableType,
				isnull(rt.wCustType, 'N') AS wCustType,
				rt.wChipCode,
				isnull(rt.wPlayType, '') AS wPlayType,
				(ebpts.wCommRate/100) AS wCommRate,
				ebpts.wDrinkRate,
				lc.wDrinkGrp,
				isnull(rd.wIsLocalCapital, 'N') AS wIsLocalCapital,
				isnull(rt.wShowType, '') AS wShowType,
				SUM(ebpts.wSettleCommission) AS wSettleCommission
			FROM dbo.eBPlayTranSettle ebpts
			INNER JOIN eRollTranDtlBPlay rbp
				ON rbp.wReferRID = ebpts.wRollTranDtlRID
					AND rbp.wBPlayTranRefNo = ebpts.wRefNo
			INNER JOIN eBPlayTranDtl bpd
				ON bpd.RowID = rbp.wBPlayTranDtlRID
			INNER JOIN dbo.eBPlayTran ebpt
				ON ebpt.wRefNo = ebpts.wRefNo
			INNER JOIN eRollTranDtl rd
				ON rd.RowID = ebpts.wRollTranDtlRID
			INNER JOIN eRollTran rt
				ON rt.wTranNo = rd.wTranNo
			INNER JOIN #sLocCompList lc
				ON lc.wCompNo = rt.wCompNo
					AND lc.wCageCodeIn = ebpt.wCageCodeIn
			LEFT JOIN mAgent m
				ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
			WHERE ebpts.wType = 'MTHCOMM'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND ebpt.wAgentCodeIn <> ebpts.wBPlayAgentCodeIn
				AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
			GROUP BY ebpt.wCompNo,
				rd.wCageCodeIn,
				ebpts.wBPlayAgentCodeIn,
				ebpt.wAgentCodeIn,
				ebpts.wSettleCurrCode,
				(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END),
				isnull(rt.wTableType, ''),
				isnull(rt.wCustType, 'N'),
				rt.wChipCode,
				isnull(rt.wPlayType, ''),
				ebpts.wCommRate,
				ebpts.wDrinkRate,
				lc.wDrinkGrp,
				isnull(rd.wIsLocalCapital, 'N'),
				isnull(rt.wShowType, '')
		)
		INSERT INTO #sCommListDtl (
			wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
			wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
			wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
			wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, wRolling, 
			wComm, 
			wDrinkShare, wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
			wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
		)
		SELECT cbcr.wCompNo, cbcr.wCageCodeIn, cbcr.wBPlayAgentCodeIn, cbcr.wAgentCodeIn, cbcr.wRollTypeCode,
			   cbcr.wTableType, cbcr.wPlayType, cbcr.wChipCode, cbcr.wSettleCurrCode, cbcr.wCustType, ccc.wCurrCode,
			   CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
			   CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END,
			   cbcr.wCommRate, cbcr.wDrinkRate, 0, cbcr.wSettleCommission, 0, 0, 0, 
			   (cbcr.wSettleCommission 
			   * (CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
			   / (CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
			   0, 0, cbcr.wDrinkGrp, 'N', '', 
			   '', '', NULL, NULL, NULL, NULL, 
			   1, cbcr.wIsLocalCapital, cbcr.wShowType, 'N', 'N', ''
		FROM cteBCommReturn cbcr
		LEFT JOIN #sCompCurrCode ccc
			ON ccc.wCompNo = cbcr.wCompNo
		LEFT JOIN #sCurrList cu
			ON cu.wTableType = cbcr.wTableType
				AND cu.wCurr = cbcr.wSettleCurrCode
				AND cu.wToCurr = ccc.wCurrCode
	--SELECT * FROM #sCommListDtl
	--SELECT 'B', * FROM #sCommListDtl;goto spreturn;	

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-03'
			Print convert(varchar(30), getdate(),121);
		END
		
		---------------------------------------------
		-- 好E投 已即出B單 (回即出卡戶口)
		---------------------------------------------
		SELECT DISTINCT bps.RowID,
			bps.wCompNo,
			ebptd.wAgentCodeIn,
			bps.wRefNo,
			ett.wSessionID,
			(bps.wCommRate/100) AS wCommRate,
			bps.wSettleCommission,
			bps.wSettleInstantTranNo
		INTO #sBPlayList
		FROM eBPlayTranSettle bps WITH (NOLOCK)
		INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK)
			ON ebpt.wRefNo = bps.wRefNo
		INNER JOIN dbo.eBPlayTranDtl ebptd WITH (NOLOCK)
			ON ebptd.wBPlayTranRID = ebpt.RowID
				AND ebptd.wSeqNo = 1
		INNER JOIN dbo.eTelebetTranDtl ettd WITH (NOLOCK)
			ON ettd.wBPlayRefNo = bps.wRefNo
		INNER JOIN dbo.eTelebetTran ett WITH (NOLOCK)
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE bps.wRollTranYearMth = @pYearMth
			AND isnull(bps.wSettleInstantTranNo, '') <> ''
			AND bps.wType = 'MTHCOMM_EB'
			AND isnull(ebptd.wCapitalType, '') IN ('C', 'CM')
			AND bps.wSettleCommission > 0

		;WITH cteIntNo
		AS (
			SELECT DISTINCT sbpl.wSettleInstantTranNo,
				sbpl.wCompNo
			FROM #sBPlayList sbpl
			)
		SELECT ert.wTelbSessionID,
			ertd.wAgentCodeIn,
			ertd.wCompNo,
			ertd.wCageCodeIn,
			ert.wChipCode,
			ert.wCurrCode,
			ertdr.wRollTypeCode,
			ertdr.wRollRatio AS wRolling,
			ertd.wSettleInstantTranNo
		INTO #sMthEnd_RollLst
		FROM cteIntNo cb
		INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
			ON cb.wSettleInstantTranNo = ertd.wSettleInstantTranNo
				AND ertd.wCompNo = cb.wCompNo
		INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
			ON ert.wTranNo = ertd.wTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertdr WITH (NOLOCK)
			ON ertdr.wReferRID = ertd.RowID
		WHERE ertd.wYear + ertd.wMonth = @pYearMth
			AND ertdr.wRollRatio <> 0
			AND ertd.wRemark LIKE N'%好E投%'

		;WITH cteRolling
		AS (
			SELECT srl.wTelbSessionID ,
				   srl.wAgentCodeIn ,
				   srl.wCompNo ,
				   srl.wChipCode ,
				   srl.wCurrCode ,
				   srl.wRollTypeCode ,
				   srl.wRolling ,
				   srl.wSettleInstantTranNo,
				   sbpl.wCommRate,
				   sbpl.wSettleCommission
			FROM #sMthEnd_RollLst srl
			INNER JOIN #sBPlayList sbpl
				ON sbpl.wCompNo = srl.wCompNo
					AND sbpl.wSettleInstantTranNo = srl.wSettleInstantTranNo
					AND sbpl.wSessionID = srl.wTelbSessionID
			),
		cteInstantRolling
		AS (
			SELECT ert.wTelbSessionID ,
				   ert.wAgentCodeIn ,
				   ert.wCompNo ,
				   ert.wCageCodeIn,
				   ert.wChipCode ,
				   ert.wCurrCode ,
				   ert.wRollTypeCode ,
				   ert.wRolling ,
				   ert.wSettleInstantTranNo,
				   cr.wCommRate,
				   cr.wSettleCommission
			FROM #sMthEnd_RollLst ert
			INNER JOIN cteRolling cr
				ON cr.wSettleInstantTranNo = ert.wSettleInstantTranNo
					AND cr.wCompNo = ert.wCompNo
			WHERE ert.wRolling * - 1 = cr.wRolling
				AND ert.wTelbSessionID = 9999999999
			),
		cteInstantRollingBE AS (
			SELECT ma.wAgentCode_Old,
				cr.wAgentCodeIn,
				cr.wCompNo,
				cr.wCageCodeIn,
				cr.wChipCode,
				cr.wCurrCode,
				cr.wRollTypeCode,
				cr.wRolling AS wRolling,
				cr.wCommRate,
				cr.wSettleCommission
			FROM cteInstantRolling cr
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = cr.wAgentCodeIn
		)
		INSERT INTO #sCommListDtl (
			wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
			wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
			wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
			wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
			wRolling, 
			wComm, 
			wDrinkShare, 
			wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
			wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
		)
		SELECT cirbe.wCompNo, cirbe.wCageCodeIn, cirbe.wAgentCodeIn, cirbe.wAgentCodeIn, cirbe.wRollTypeCode,
		'', 'TEL', cirbe.wChipCode, cirbe.wCurrCode, '', '',
		CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
		CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END, 
		cirbe.wCommRate, 0, cirbe.wRolling, cirbe.wSettleCommission, 0, 0, 
		(cirbe.wRolling
		* (CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		/ (CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
		(cirbe.wSettleCommission
		* (CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		/ (CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
		0, 
		0, slcl.wDrinkGrp, 'N', '',
		'', '', NULL, NULL, NULL, NULL, 
		1, '', 'BE', 'Y', 'Y', '' 
		FROM cteInstantRollingBE cirbe
		INNER JOIN #sLocCompList slcl
			ON cirbe.wCompNo = slcl.wCompNo
				AND slcl.wCageCodeIn = cirbe.wCageCodeIn
		LEFT JOIN #sCompCurrCode ccc
			ON ccc.wCompNo = cirbe.wCompNo
		LEFT JOIN #sCurrList cu
			ON cu.wTableType = ''
				AND cu.wCurr = cirbe.wCurrCode
				AND cu.wToCurr = ccc.wCurrCode
		WHERE (
				cirbe.wAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-03a'
			Print convert(varchar(30), getdate(),121);
		END

		---------------------------------------------
		-- 好E投 B單
		---------------------------------------------
		--;WITH cteBPlayLst
		--AS (
		TRUNCATE TABLE #sMthEnd_BPlayList
		INSERT INTO #sMthEnd_BPlayList 
				(RowID, wCompNo, wAgentCodeIn, wRefNo, wSessionID, wCommRate, wSettleCommission, wToAgentCodeIn)
			SELECT DISTINCT bps.RowID,
				bps.wCompNo,
				ebptd.wAgentCodeIn,
				bps.wRefNo,
				ett.wSessionID,
				(bps.wCommRate/100) AS wCommRate,
				bps.wSettleCommission,
				esti.wToAgentCodeIn
			FROM eBPlayTranSettle bps
			INNER JOIN dbo.eBPlayTran ebpt
				ON ebpt.wRefNo = bps.wRefNo
			INNER JOIN dbo.eBPlayTranDtl ebptd
				ON ebptd.wBPlayTranRID = ebpt.RowID
					AND ebptd.wSeqNo = 1
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wBPlayRefNo = bps.wRefNo
			INNER JOIN dbo.eTelebetTran ett
				ON ettd.wTelebetTranRid = ett.RowID
			INNER JOIN dbo.eSettleTranInstant esti
				ON bps.wSettleInstantTranNo = esti.wSettleTranNo
			WHERE bps.wRollTranYearMth = @pYearMth
				AND isnull(bps.wSettleInstantTranNo, '') <> ''
				AND bps.wType = 'MTHCOMM_EB'
				AND isnull(ebptd.wCapitalType, '') IN ('C', 'CM')
				AND bps.wSettleCommission > 0
		--),

		;With cteInstantRolling
		AS (
			SELECT cb.wRefNo,
				cb.wCompNo,
				SUM(ertd.wRolling) AS wRolling 
			FROM dbo.eRollTranDtl ertd
			INNER JOIN dbo.eRollTran ert 
				ON ertd.wTranNo = ert.wTranNo
			INNER JOIN #sMthEnd_BPlayList cb
				ON cb.wSessionID = ert.wTelbSessionID
					AND ert.wCompNo = cb.wCompNo
			WHERE ertd.wYear + ertd.wMonth = @pYearMth
				AND ertd.wSettleInstantTranNo != ''
			GROUP BY cb.wRefNo,
				cb.wCompNo
		),
		cteTelebetB
		AS (
			SELECT ettd.wTelebetTranRid,
				ettd.wBPlayRefNo
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			WHERE ettd.wBPlayRefNo <> ''
				AND ettd.wType = 'FUND_IN'
				AND (ett.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			GROUP BY ettd.wTelebetTranRid,
				ettd.wBPlayRefNo
			),
		cteGuid
		AS (
			SELECT ettd.wGuid,
				ctb.wBPlayRefNo
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			INNER JOIN cteTelebetB ctb
				ON ctb.wTelebetTranRid = ettd.wTelebetTranRid
			WHERE ettd.wType IN ('ROLLING', 'MTH_END_SETTLE')
			),
		cteRolltranDtl
		AS (
			SELECT cg.wBPlayRefNo,
				ertd.wCompNo,
				ertd.wCageCodeIn,
				ertd.wCurrCode,
				ert.wChipCode,
				SUM(ertd.wRolling) AS wRolling
			FROM cteGuid cg
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wGuid = cg.wGuid
			INNER JOIN dbo.eRollTran ert
				ON ert.wTranNo = ertd.wTranNo
			WHERE ertd.wYear + ertd.wMonth = @pYearMth
				AND ertd.wAgentCodeIn <> '9500027293'
				AND (ertd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			GROUP BY  cg.wBPlayRefNo,
				ertd.wCompNo,
				ertd.wCageCodeIn,
				ertd.wCurrCode,
				ert.wChipCode
			),
		cteMthCommEB
		AS (
			SELECT ebpts.wCompNo,
				ebpts.wRefNo,
				ebpts.wBPlayAgentCodeIn,
				ebpts.wSettleCurrCode,
				(ebpts.wCommRate/100) AS wCommRate,
				ebpts.wDrinkRate,
				SUM(ebpts.wSettleCommission) AS wSettleCommission
			FROM dbo.eBPlayTranSettle ebpts
			WHERE ebpts.wType = 'MTHCOMM_EB'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND ebpts.wSettleCommission <> 0
				AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
			GROUP BY  ebpts.wCompNo,
				ebpts.wRefNo,
				ebpts.wBPlayAgentCodeIn,
				ebpts.wSettleCurrCode,
				ebpts.wCommRate,
				ebpts.wDrinkRate
			)
		INSERT INTO #sCommListDtl (
			wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
			wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
			wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
			wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
			wRolling, 
			wComm, 
			wDrinkShare, 
			wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
			wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
		)
		SELECT
		crtd.wCompNo, crtd.wCageCodeIn, cmceb.wBPlayAgentCodeIn, cmceb.wBPlayAgentCodeIn, (CASE WHEN isnull(ebptd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE ebptd.wCapitalType END),
		'', 'TEL', crtd.wChipCode, cmceb.wSettleCurrCode, '', '',
		CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
		CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END, 
		cmceb.wCommRate, cmceb.wDrinkRate, (crtd.wRolling + ISNULL(cir.wRolling, 0))AS wRolling, cmceb.wSettleCommission, 0, 0, 
		((crtd.wRolling + ISNULL(cir.wRolling, 0)) 
		* (CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		/ (CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
		(cmceb.wSettleCommission 
		* (CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		/ (CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
		0, 
		0, slcl.wDrinkGrp, 'N', '',
		'', '', NULL, NULL, NULL, NULL, 
		1, '', 'BE', 'Y', 'Y', ''
	
		FROM cteMthCommEB cmceb
		INNER JOIN cteRolltranDtl crtd
			ON crtd.wCompNo = cmceb.wCompNo
				AND crtd.wBPlayRefNo = cmceb.wRefNo
		INNER JOIN dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = cmceb.wRefNo
		INNER JOIN dbo.eBPlayTranDtl ebptd
			ON ebptd.wBPlayTranRID = ebpt.RowID
			AND ebptd.wSeqNo = 1
		INNER JOIN #sLocCompList slcl
			ON crtd.wCompNo = slcl.wCompNo
				AND slcl.wCageCodeIn = crtd.wCageCodeIn
		LEFT JOIN cteInstantRolling cir
			ON crtd.wBPlayRefNo = cir.wRefNo
				AND cir.wCompNo = crtd.wCompNo
		LEFT JOIN #sCompCurrCode ccc
			ON ccc.wCompNo = crtd.wCompNo
		LEFT JOIN #sCurrList cu
			ON cu.wTableType = ''
				AND cu.wCurr = cmceb.wSettleCurrCode
				AND cu.wToCurr = ccc.wCurrCode
		WHERE (
				cmceb.wBPlayAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-03b'
			Print convert(varchar(30), getdate(),121);
		END
	
		---------------------------------------------
		-- 即出 好E投 有佔成數 (回即出卡戶口)
		---------------------------------------------
		;WITH cteTeb
		AS (
			SELECT e.wCompNo,
				e.wCageCodeIn,
				e.wSessionID,
				e.wYearMth,
				e.wAgentCodeIn,
				e.wSettleCurrCode,
				e.wCommRate,
				e.wSettleCommission,
				e.wSettleInstantTranNo
			FROM eTelebetTranSettle e
			WHERE e.wYearMth = @pYearMth
				AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
				AND ISNULL(e.wSettleInstantTranNo, '') <> ''
				AND e.wRollTypeCode IN ('C', 'MI')
				AND e.wSettleCommission <> 0
			),
		cteRolling
		AS (
			SELECT ertd.wAgentCodeIn,
				cb.wCompNo,
				cb.wCageCodeIn,
				ertdr.wRollTypeCode,
				SUM(ertdr.wRollRatio) AS wRolling,
				cb.wCommRate,
				ertd.wSettleInstantTranNo,
				ert.wChipCode,
				ert.wCurrCode,
				SUM(cb.wSettleCommission) AS wSettleCommission
			FROM cteTeb cb
			INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
				ON cb.wSessionID = ert.wTelbSessionID
					AND ert.wCompNo = cb.wCompNo
			INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
				ON ertd.wTranNo = ert.wTranNo
					AND ertd.wSettleInstantTranNo = cb.wSettleInstantTranNo
			INNER JOIN dbo.eRollTranDtlRatio ertdr
				ON ertdr.wReferRID = ertd.RowID
			WHERE ertd.wYear + ertd.wMonth = @pYearMth
				AND ertd.wAgentCodeIn <> cb.wAgentCodeIn
				AND ertdr.wRollRatio <> 0
			GROUP BY ertd.wAgentCodeIn,
				cb.wCompNo,
				cb.wCageCodeIn,
				ertdr.wRollTypeCode,
				cb.wCommRate,
				ertd.wSettleInstantTranNo,
				ert.wChipCode,
				ert.wCurrCode
			)
		INSERT INTO #sCommListDtl (
			wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
			wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
			wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
			wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
			wRolling, 
			wComm, 
			wDrinkShare, wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
			wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
		)
		SELECT 
			cr.wCompNo, cr.wCageCodeIn, cr.wAgentCodeIn, cr.wAgentCodeIn, cr.wRollTypeCode,
			'', 'TEL', cr.wChipCode, cr.wCurrCode, '', '',
			CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
			CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END, 
			cr.wCommRate, 0, cr.wRolling, cr.wSettleCommission, 0, 0,
			(cr.wRolling
			* (CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
			/ (CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),
			(cr.wSettleCommission 
			* (CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
			/ (CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
			0, 0, slcl.wDrinkGrp, 'N', '',
			'', '', NULL, NULL, NULL, NULL, 
			1, '', 'BE', 'Y', 'Y', ''
		FROM cteRolling cr
		INNER JOIN #sLocCompList slcl
			ON cr.wCompNo = slcl.wCompNo
				AND slcl.wCageCodeIn = cr.wCageCodeIn
		LEFT JOIN #sCompCurrCode ccc
			ON ccc.wCompNo = cr.wCompNo
		LEFT JOIN #sCurrList cu
			ON cu.wTableType = ''
				AND cu.wCurr = cr.wCurrCode
				AND cu.wToCurr = ccc.wCurrCode
		WHERE (cr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')

		---------------------------------------------
		-- 好E投 有佔成數
		---------------------------------------------
		DECLARE @sChipCodeExchangeList TABLE (
			wCompNo int,
			wChipCode varchar(10),
			wFinalChipCode VARCHAR(10)
		)
		INSERT INTO @sChipCodeExchangeList ( wCompNo , wChipCode , wFinalChipCode )
		VALUES  ( 34, 'HKDCNYA', 'HKDCNYA' ),
				( 34, 'HKDCNYB', 'HKDCNYB' ),
				( 34, 'CNYA', 'HKDCNYA' ),
				( 34, 'CNYB', 'HKDCNYB' ),
				( 30, 'HKDCNYA', 'CNYA' ),
				( 30, 'HKDCNYB', 'CNYB' ),
				( 30, 'CNYA', 'CNYA' ),
				( 30, 'CNYB', 'CNYB' )

		INSERT INTO #sCommListDtl (
			wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
			wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
			wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
			wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
			wRolling, 
			wComm, 
			wDrinkShare, wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
			wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
		)
		SELECT 
			etts.wCompNo, etts.wCageCodeIn, ett.wAgentCodeIn, ett.wAgentCodeIn, etts.wRollTypeCode,
			'', 'TEL', sccel.wFinalChipCode, etts.wSettleCurrCode, '', '',
			CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
			CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END, 
			etts.wCommRate, etts.wDrinkRate, etts.wRollingAmt, etts.wSettleCommission, 0, 0,
			(etts.wRollingAmt
			* (CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
			/ (CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),
			(etts.wSettleCommission 
			* (CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
			/ (CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
			0, 0, slcl.wDrinkGrp, 'N', '',
			'', '', NULL, NULL, NULL, NULL, 
			1, '', 'BE', 'Y', 'Y', ''
		FROM dbo.eTelebetTranSettle etts
		INNER JOIN dbo.eTelebetTran ett
			ON ett.wSessionID = etts.wSessionID
		INNER JOIN dbo.mCompany slcl
			ON etts.wCompNo = slcl.wCompNo
		LEFT JOIN @sChipCodeExchangeList sccel
			ON sccel.wChipCode = ett.wChipCode
				AND sccel.wCompNo = etts.wCompNo
		LEFT JOIN #sCompCurrCode ccc
			ON ccc.wCompNo = etts.wCompNo
		LEFT JOIN #sCurrList cu
			ON cu.wTableType = ''
				AND cu.wCurr = etts.wSettleCurrCode
				AND cu.wToCurr = ccc.wCurrCode
		WHERE etts.wSettleInstantTranNo = ''
			AND etts.wYearMth = @pYearMth
			AND (ett.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND etts.wSettleCommission <> 0

		--SELECT * FROM #sCommListDtl GOTO SPReturn;

		---------------------------------------------------------------------------------
		-- Find Settle List which is settle at HKD
		---------------------------------------------------------------------------------
		Declare @sDeductRatio numeric(18,4) = 1;
		;With cteAgentList as (
			Select distinct wAgentCodeIn,wLocationGrp From #sCommListDtl scld
			INNER JOIN #sLocCompList lc ON scld.wCompNo = lc.wCompNo AND lc.wCageCodeIn = scld.wCageCodeIn
		)
		Insert into #sAgentSettleAtMacauList
		Select c.wLocationGrp,c.wAgentCodeIn, v.wSettleCurrCode
			From (Select distinct wAgentCodeIn,wLocationGrp From cteAgentList) c
			inner join
				(Select wLocationGrp,v.wAgentCodeIn, v.wSettleCurrCode From eSettleItemSet v 
				INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNo AND lc.wLocationGrp IN ('aust01', 'kor01')
					Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							And v.wType = 'I'
							And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn AND v.wLocationGrp = c.wLocationGrp
			Group by c.wAgentCodeIn, v.wSettleCurrCode,c.wLocationGrp
		--- Add Upper which have no transaction
		/*
		Insert into #sAgentSettleAtMacauList
			Select v.wLocationGrp,c.wAgentCodeIn, v.wSettleCurrCode
				From 
					(Select wLvlAgentCodeIn as wAgentCodeIn,wLocationGrp From mAgentLevel v
							inner Join #sAgentSettleAtMacauList sh on sh.wAgentCodeIn = v.wAgentCodeIn
						Where v.wAgentCodeIn != v.wLvlAgentCodeIn 
								--AND v.wLvlAgentCodeIn Not In (Select wAgentCodeIn From #sAgentSettleAtMacauList)
						Group by v.wLvlAgentCodeIn,wLocationGrp) c
					inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode,lc.wLocationGrp From eSettleItemSet v 
						INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNoMain AND lc.wLocationGrp !='mac01'
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
								And v.wType = 'I' And v.wRollTypeCode = 'C'
								And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn AND v.wLocationGrp = c.wLocationGrp
				Group by c.wAgentCodeIn, v.wSettleCurrCode,v.wLocationGrp	
		*/
		--------

		;WITH cte
				 AS (SELECT ROW_NUMBER() OVER (PARTITION BY wLocationGrp, wAgentCodeIn, wSettleCurrCode 
										   ORDER BY ( SELECT 0)) RN
					FROM   #sAgentSettleAtMacauList)
				DELETE FROM cte
				WHERE  RN > 1

		-- Level 1 AgentCodeIn
		Insert into #sAgentSettleAtMacauList
			Select wLocationGrp,wAgentCodeIn, 'HKD' From mAgent ma
			CROSS JOIN (SELECT wLocationGrp FROM #sLocCompList WHERE wLocationGrp != 'mac01' GROUP BY wLocationGrp) ctea
				Where wAgentLevel =1 And wType ='AGENT'
		--------
		-- CompanyCodeIn
		Insert into #sAgentSettleAtMacauList
			Select wLocationGrp,@sCompanyCodeIn, 'HKD'
			FROM 
				(SELECT wLocationGrp FROM #sLocCompList WHERE wLocationGrp != 'mac01' GROUP BY wLocationGrp) ctea
	
	--Select * from #sAgentSettleAtMacauList;
	--Select * from #sBFDrinkList ;goto spreturn;
	
	--select getdate(), 10
	--SELECT * FROM #sAgentSettleAtMacauList goto spreturn;

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print 'P-02f'
			Print convert(varchar(30), getdate(),121);
		END

		---------------------------------------------
		-- Update HKD Settle's FxRate
		---------------------------------------------
		-- Set wFxRateLocaltoHKD_Exp
		Update cd Set wFxRateLocalToHKD_Exp = isnull(cuExp.wFxRateDaily,1) / isnull(cuExp.wFxRateDivideDaily,1)
			From #sCommListDtl cd			
				LEFT JOIN #sCurrList cuExp ON cuExp.wCurr = cd.wCurrCodeLocal AND cuExp.wToCurr = 'HKD'

		-- ** 如海外, 當地現金Rolling (eRollTranDtl-wIsLocalCapital='Y'), commission 用當地rate, 同時要扣澳門Rate佣金先
		Update cd Set wSettleCurrCode='HKD', 
						wFxRateCurrToHKD=(CASE WHEN wIsLocalCapital='Y' THEN isnull(cu.wFxRateDaily,1) ELSE isnull(cu.wFxRate, 1) END), 
						wFxRateDivideCurrToHKD=(CASE WHEN wIsLocalCapital='Y' THEN isnull(cu.wFxRateDivideDaily, 1) ELSE isnull(cu.wFxRateDivide, 1) END),
						wFxRateLocalToHKD_Exp = isnull(cuExp.wFxRateDaily,1) / isnull(cuExp.wFxRateDivideDaily,1)
			From #sCommListDtl cd
				LEFT JOIN #sLocCompList lc ON cd.wCompNo = lc.wCompNo AND lc.wCageCodeIn = cd.wCageCodeIn
				Inner Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = cd.wAgentCodeIn  AND lc.wLocationGrp = s.wLocationGrp
				LEFT JOIN #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD' 
				LEFT JOIN #sCurrList cuExp ON cuExp.wCurr = cd.wCurrCodeLocal AND cuExp.wToCurr = 'HKD'

		-- Update wFxRateCurrToHKD using currenct Location FxRate if upper settle Currency is HKD but downline settle currency is local currency (for oversea)
		-- ** 如海外, eg. 澳洲佣金, 如上線出港幣而下線出澳幣, 果部份Commission 要用當地rate to hkd, 同時要扣澳門Rate佣金先 (wCommDeductPriority default is 1)
		-- Problem: if not Local Cash, but settle CurrCode is not hkd, (use suncity rate [RMB to PHP], if upper is hkd and downline is settle at php, then to settle curr use 當日 rate ??)
		Update cd Set wCommDeductPriority=3, wFxRateCurrToHKD=isnull(cug.wGlobalPointFxRate, 1), wFxRateDivideCurrToHKD=1
			From #sCommListDtl cd
				LEFT JOIN #sLocCompList lc ON cd.wCompNo = lc.wCompNo AND lc.wCageCodeIn = cd.wCageCodeIn
				Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = cd.wDnAgentCodeIn AND lc.wLocationGrp = s.wLocationGrp
				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cd.wCompNo
				Left Join #sCurrList cug on cug.wCurr=ccc.wCurrCode And cug.wToCurr=cd.wSettleCurrCode
			Where cd.wSettleCurrCode='HKD' And s.wAgentCodeIn is null

		------------------------------------------------------
		-- All Currency != LocationCurr need to deduct first (and not dailyrate commission)
		-- 扣佣金Priority: 1 Commission (Other than @sLocationCurrCode) > 2 Commission (Is @sLocationCurrCode) > 3 commission (using DailyRate and 出糧 at Macau)
		Update cd Set wCommDeductPriority=2
				From #sCommListDtl cd
				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cd.wCompNo
				Where cd.wCurr=ccc.wCurrCode And wCommDeductPriority!=3
		--SELECT @sMissCurrFxRate, '1'
		--SELECT * FROM #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0 return;
	
		-- Check if any Currcode fxrate Missing
		--For Testing THOMAS TOTOTOT
		UPDATE  #sCommListDtl SET wFxRateCurrToLocal = 1,wFxRateDivideCurrToLocal =1 Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0
		---
		--SELECT @sMissCurrFxRate RETURN
		--SET @sMissCurrFxRate = ''
	
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-03c'
		Print convert(varchar(30), getdate(),121);
	END
	---------------------------------------------------------------------------------	
	SELECT @sRollComm = SUM(scld.wCommOrg * isnull(scl.wFxRate,1))
	FROM #sCommListDtl scld
	LEFT JOIN (SELECT * FROM dbo.fnGetCurrListByDate('', 'HKD', NULL)) scl
		ON scl.wCurr = scld.wCurr
	Where scld.wAgentCodeIn is not NULL
    
	SELECT @sHoldCommMarker = SUM(eit.wAmount * isnull(scl.wFxRate,1))
	FROM dbo.eIOUTran eit
	LEFT JOIN (SELECT * FROM dbo.fnGetCurrListByDate('', 'HKD', NULL)) scl
		ON scl.wCurr = eit.wCurrCode
	WHERE eit.wAgentCodeIn = @pAgentCodeIn
		AND eit.wStatus = 'O'
		AND RIGHT(eit.wTranType, 1) = 'O'
		AND eit.wRollSource = 'HOLD_COMM'

	IF ((ISNULL(@sRollComm, 0) * 0.9) - ISNULL(@sHoldCommMarker, 0)) < 0
	BEGIN
		INSERT INTO @rtn ( wFinalComm )
		VALUES ( 0 )
	END
	ELSE 
	BEGIN
		INSERT INTO @rtn ( wFinalComm )
		VALUES (( ISNULL(@sRollComm, 0) * 0.9) - ISNULL(@sHoldCommMarker, 0) )
	END

	---------------------------------------------------------------------------------	
	--Return result
	SELECT wFinalComm FROM @rtn

	--------------------------------------------------------------------------------------

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sIOUBonus') IS NOT NULL
		DROP TABLE #sIOUBonus
	IF OBJECT_ID('tempdb..#sRollList_bonus') IS NOT NULL
		DROP TABLE #sRollList_bonus
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
		DROP TABLE #sCommListDtl
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sSpecialSetting') IS NOT NULL
		DROP TABLE #sSpecialSetting
	IF OBJECT_ID('tempdb..#sAgentSettleAtMacauList') IS NOT NULL
		DROP TABLE #sAgentSettleAtMacauList
	IF OBJECT_ID('tempdb..#sCompCurrCode') IS NOT NULL
		DROP TABLE #sCompCurrCode
	IF OBJECT_ID('tempdb..#sLocationGrpPriorityList') IS NOT NULL
		DROP TABLE #sLocationGrpPriorityList
	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
	IF OBJECT_ID('tempdb..#sAgentSettleLevelList') IS NOT NULL
		DROP TABLE #sAgentSettleLevelList
	IF OBJECT_ID('tempdb..#sExcludeRollingCurr') IS NOT NULL
		DROP TABLE #sExcludeRollingCurr	
	IF OBJECT_ID('tempdb..#sMthEnd_BPlayList') IS NOT NULL
		DROP TABLE #sMthEnd_BPlayList		
				
END
SET ANSI_NULLS ON

END
GO
