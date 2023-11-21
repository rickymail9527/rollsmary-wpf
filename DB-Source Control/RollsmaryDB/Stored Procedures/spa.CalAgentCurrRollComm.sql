SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[CalAgentCurrRollComm]
(
	/*
		exec [spa].[CalAgentCurrRollComm] '202106', '1000024347', 0, ''
		exec [spa].[CalAgentCurrRollComm] '202106', '1000031235', 0, ''
	*/
    @pYearMth				VARCHAR(6),
	@pAgentCodeIn			VARCHAR(14),
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

	-------------------------------------------------------------------------------------------------------------------------------------
	--Checking
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()

	IF(
		SELECT COUNT(1) 
		FROM dbo.eServiceLog esl WITH(NOLOCK)
		WHERE esl.wYearMth = @pYearMth
			AND esl.wAgentCodeIn = @pAgentCodeIn
			AND (esl.wEndDateTime IS NULL
					OR
				 DATEADD(MINUTE, 5, esl.wStartDateTime) >= @sNow
				)
	) > 0
	BEGIN 
		RETURN;
	END
	-------------------------------------------------------------------------------------------------------------------------------------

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

	Create table #sAgentSettleLevelList
    (	
        wAgentCodeIn varchar(14) 
		--UNIQUE Clustered (wAgentCodeIn)
    );

    Create table #sLineGrpLst
    (
        wLineGrp nvarchar(10) 
    );

	Create table #sCompCurrCode
    (	
		wCompNo int,
		wCurrCode varchar(3)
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
		unique clustered (wCurr, wToCurr)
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
		wCommRate_IOUSpecial NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1),
		wType varchar(1)  default ''  -- B-Bonus, '' -Normal
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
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
		wPointSettleType VARCHAR(10),
		wCommSettleCurrCode VARCHAR(3)
    );
	
	Create table #sRollListAPlay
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
		wPointSettleType VARCHAR(10),
		wCommSettleCurrCode VARCHAR(3),
		wIOURefNo VARCHAR(30)
    );

	Create table #sCommListDtlAPlay
    (	
		wCompNo int,
		wCageCodeIn VARCHAR(14),   
		wLvlAgentCodeIn  varchar(14) ,
		wAgentCodeIn varchar(14) ,
		wRollTypeCode varchar(10) ,
		wTableType varchar(10) ,
		wPlayType varchar(10) ,
		wChipCode varchar(10) ,
		wCurr varchar(3) ,
		wCustType varchar(1) ,
		wRolling NUMERIC(22,4) default 0,
		wDrinkGrp int, 
		wIsLocalCapital char(1),
		wShowType varchar(3),
		wDrinkRate NUMERIC(18,6) default 0,	
		wCommRate NUMERIC(18,6) default 0,	
		wIsTelbRolling char(1),
		wIsSCGunner char(1),
		wPointSettleType VARCHAR(10),
		wIsRewards VARCHAR(1) DEFAULT 'N',
		wCommSettleCurrCode VARCHAR(3),
		wCommRate_IOUSpecial NUMERIC(18,6) default 0,
		wIOURefNo VARCHAR(30),
		wHaveComm VARCHAR(1),
		wHoldComm VARCHAR(1),
		wExpireComm VARCHAR(1)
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
		wPointSettleType VARCHAR(10),
		wIsRewards VARCHAR(1) default 'N',
		wCommSettleCurrCode VARCHAR(3),
		wCommSettle NUMERIC(18,4) default 0,

		wCommRate_IOUSpecial NUMERIC(18,6) default 0,
		wRollingOrg_IOUSpecial NUMERIC(22,4) default 0,
		wRollingOrg_HoldIOUSpecial NUMERIC(22,4) default 0,
		wRolling_IOUSpecial NUMERIC(22,4) default 0,
		wRolling_HoldIOUSpecial NUMERIC(22,4) default 0,
		wCommOrg_IOUSpecial NUMERIC(18,4) default 0,
		wCommOrg_HoldIOUSpecial NUMERIC(18,4) default 0,
		wComm_IOUSpecial NUMERIC(18,4) default 0,
		wComm_HoldIOUSpecial NUMERIC(18,4) default 0,
		
		wRollingOrg_ExpireIOUSpecial NUMERIC(18,4) default 0,
		wRolling_ExpireIOUSpecial NUMERIC(18,4) default 0,
		wCommOrg_ExpireIOUSpecial NUMERIC(18,4) default 0,
		wCommOrg_BFIOUSpecial NUMERIC(18,4) default 0,
		wComm_ExpireIOUSpecial NUMERIC(18,4) default 0,
		wComm_BFIOUSpecial NUMERIC(18,4) default 0
    );  
	
	-------------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sSpecialFreeFromDate DATETIME2(7) 
	DECLARE @sSpecialFreeToDate DATETIME2(7) 
	DECLARE @sCutOffDate DATE
    DECLARE @sCutOffStartDate DATE
    DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sSpecialFreeFromDate = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_FREE_PENALTY_START_DATE'
	SELECT @sSpecialFreeToDate = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_FREE_PENALTY_END_DATE'
	SET @sYear = LEFT(@pYearMth, 4)
	SET @sMonth = RIGHT(@pYearMth, 2)

	BEGIN TRY
		DECLARE @sBeginTranCount INT
		SET @sBeginTranCount = @@trancount;
		SELECT @pErrCode = 0, @pErrMsg = '';

		--select '#1', dbo.fnUTC8Now()
		-------------------------------------------------------------------------------------------------------------------------------------
		Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
		SELECT m.wCompNo, mc.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, wLocationGrp
		FROM mCompany m
		INNER JOIN dbo.mCage mc
			ON mc.wCompNo = m.wCompNo
		WHERE 
			m.wNotForRolling = 0
			AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王
				
		UPDATE lc SET wCompNoMain = 33,wLocationGrp = 'philip02'
		FROM #sLocCompList lc WHERE wLocationGrp = 'philip01'
		--UPDATE lc SET wCompNoMain = mc.wCompNo, wMainCompNo_Share = mc.wCompNo
		UPDATE lc SET lc.wCompNoMain = mc.wCompNo , 
						lc.wCageCodeInMain = mc.wCageCodeIn, 
						lc.wMainCompNo_Share = mc.wCompNo,
						lc.wMainCageCodeIn_Share = mc.wCageCodeIn
		FROM #sLocCompList lc 
		INNER JOIN (SELECT wLocationGrp,MIN(m.wCompNo) AS wCompNo, MIN(mc.wCageCodeIn) AS wCageCodeIn FROM dbo.mCompany m INNER JOIN mCage mc ON mc.wCompNo = m.wCompNo GROUP BY wLocationGrp ) mc ON lc.wLocationGrp = mc.wLocationGrp		
	
		-------------------------------------------------------------------------------------------------------------------------------------
		-- Find eSettleItemSetLevel			
		Insert into #sAgentSettleLevelList
		Select distinct v.wAgentCodeIn 
		From eSettleItemSetLevel v Where (@pAgentCodeIn='' Or v.wLvlAgentCodeIn = @pAgentCodeIn)
				And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)

		-------------------------------------------------------------------------------------------------------------------------------------
		INSERT INTO #sLineGrpLst
		Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '') Where wLineGrp != '';

		-------------------------------------------------------------------------------------------------------------------------------------
		INSERT INTO #sCompCurrCode
		(
			dbo.#sCompCurrCode.wCompNo,
			dbo.#sCompCurrCode.wCurrCode
		)
		SELECT mc.wCompNo,
			mc.wCurrCode
		FROM dbo.mCompany mc
		WHERE mc.wStatus = 'A'

		-------------------------------------------------------------------------------------------------------------------------------------
		DECLARE @sCurrCode varchar(3), @sCursor CURSOR
		SET @sCursor = CURSOR FAST_FORWARD FOR SELECT wCurrCode FROM dbo.mCompany mc GROUP by wCurrCode
		OPEN @sCursor

		FETCH NEXT FROM @sCursor INTO @sCurrCode

		WHILE @@FETCH_STATUS = 0
		BEGIN
			INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)	
			Select '', fn.wCurr, 1, fn.wFxRateDivide, 1, fn.wFxRateDivide, fn.wToCurr 
			FROM dbo.fnGetCurrList('', @sCurrCode, @pYearMth, '', '') AS fn

			FETCH NEXT FROM @sCursor INTO @sCurrCode
		END

		-------------------------------------------------------------------------------------------------------------------------------------
		SELECT @sCutOffStartDate = wStartDate, @sCutOffDate = wEndDate
		FROM dbo.mSettlePeriod
		WHERE wYear + wMonth = @pYearMth
			AND wCompNo = 10
			
		--select '#2', dbo.fnUTC8Now()
		-------------------------------------------------------------------------------------------------------------------------------------
		Insert into #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wCommRate_IOUSpecial, wDrinkRate, wIsRewards)
		EXEC [spq].[GetCommRateV2_Settlement] 0, '', @pYearMth, @pAgentCodeIn, '', '', 'N', 'Y';
		
		--select '#3', dbo.fnUTC8Now()
		-------------------------------------------------------------------------------------------------------------------------------------
		
		--select '#4', dbo.fnUTC8Now()
		-------------------------------------------------------------------------------------------------------------------------------------
		-- Rolling (A數)
		INSERT INTO #sRollListAPlay
		(
			wCompNo, wCageCodeIn, wAgentCodeIn, wRollTypeCode, wTableType,
			wPlayType, wChipCode, wCurr, wCustType, 
			wRolling,
			wDrinkGrp, wIsLocalCapital, wCommRate, wComm, wDrinkRate,
			wDrinkShare, wShowType, wIsTelbRolling, 
			wIsSCGunner, wPointSettleType,
			wCommSettleCurrCode, wIOURefNo
		)
		Select 
			rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rr.wRollTypeCode, isnull(rt.wTableType,''), 
			ISNULL(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode as wCurr, isnull(rt.wCustType,'N') as wCustType, 
			SUM(rr.wRollRatio * isnull(rd.wFxRateChip,1)) as wRolling, 
			lc.wDrinkGrp, isnull(rd.wIsLocalCapital,'N'), null as wCommRate, null as wComm, null as wDrinkRate, 
			NULL as wDrinkShare, ISNULL(rt.wShowType, ''),  (CASE WHEN (ISNULL(rt.wTelbSessionID, 0) <> 0) THEN 'Y' ELSE 'N'END) AS wIsTelbRolling , 
			ISNULL(rt.wIsSCGunner, 'N') AS wIsSCGunner, rt.wPointSettleType, 
			rd.wSettleCurrCode AS wCommSettleCurrCode, ''
		From dbo.eRollTranDtl rd
			inner join #sAgentSettleLevelList glv on glv.wAgentCodeIn=rd.wAgentCodeIn
			inner join #sLocCompList lc on lc.wCompNo= rd.wCompNo AND lc.wCageCodeIn = rd.wCageCodeIn
			Left Join dbo.eRollTran rt on rt.wCompNo=rd.wCompNo And rt.wTranNo=rd.wTranNo
			Left Join dbo.eRollTranDtlRatio rr on rr.wReferRID = rd.RowID
			Left Join dbo.mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)		
		Where rd.wYear = @sYear And rd.wMonth = @sMonth
				And g.wLineGrp is null
				And ISNULL(rt.wShowType,'') IN ('', 'E')
				AND ISNULL(rt.wProgramCentreRID, 0) = 0
		Group by rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode, isnull(rt.wCustType,'N'), lc.wDrinkGrp, 
				 isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, ''), (CASE WHEN (ISNULL(rt.wTelbSessionID, 0) <> 0) THEN 'Y' ELSE 'N'END), ISNULL(rt.wIsSCGunner, 'N'), rt.wPointSettleType, rd.wSettleCurrCode
		Having sum(rr.wRollRatio) <>0
	
		--select '#5', dbo.fnUTC8Now()
		-------------------------------------------------------------------------------------------------------------------------------------
		-- Insert APlay Rolling Commision Dtl Table
		;WITH cteCommListDtl AS (
			SELECT r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType, ra.wIsRewards, r.wCommSettleCurrCode, ra.wCommRate_IOUSpecial, r.wIOURefNo
				,SUM(r.wRolling) AS wRolling
			FROM #sRollListAPlay r
			INNER JOIN #sRateList ra ON r.wCompNo=ra.wCompNo AND ra.wCageCodeIn = r.wCageCodeIn AND r.wRollTypeCode=ra.wRollTypeCode AND r.wAgentCodeIn=ra.wAgentCodeIn AND ISNULL(ra.wType,'')=''
							AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
							AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
							AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)
			GROUP BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType, ra.wIsRewards, r.wCommSettleCurrCode, ra.wCommRate_IOUSpecial, r.wIOURefNo
		)
		INSERT into #sCommListDtlAPlay
		(
			wCompNo,
			wCageCodeIn,
			wLvlAgentCodeIn,
			wAgentCodeIn,
			wRollTypeCode,
			wTableType,
			wPlayType,
			wChipCode,
			wCurr,
			wCustType,
			wRolling,
			wDrinkGrp,
			wIsLocalCapital,
			wShowType,
			wDrinkRate,
			wCommRate,
			wIsTelbRolling,
			wIsSCGunner,
			wPointSettleType,
			wIsRewards,
			wCommSettleCurrCode,
			wCommRate_IOUSpecial,
			wIOURefNo,
			wHaveComm,
			wHoldComm,
			wExpireComm
		)
		SELECT 
			crl.wCompNo,
			crl.wCageCodeIn,
			crl.wLvlAgentCodeIn,
			crl.wAgentCodeIn,
			crl.wRollTypeCode,
			crl.wTableType,
			crl.wPlayType,
			crl.wChipCode,
			crl.wCurr,
			crl.wCustType,
			crl.wRolling,
			crl.wDrinkGrp,
			crl.wIsLocalCapital,
			crl.wShowType,
			crl.wDrinkRate,
			crl.wCommRate,
			crl.wIsTelbRolling,
			crl.wIsSCGunner,
			crl.wPointSettleType,
			crl.wIsRewards,
			crl.wCommSettleCurrCode,
			crl.wCommRate_IOUSpecial,
			crl.wIOURefNo,
			'N' AS wHaveComm, 
			'N' AS wHoldComm, 
			'N' AS wExpireComm 
		FROM cteCommListDtl crl
			
		--select '#6', dbo.fnUTC8Now()
		-------------------------------------------------------------------------------------------------------------------------------------
		-- Rolling (B/BX數)
		--/*	
		;With cteBPlayComm as (
			Select bpd.wCompNo, rd.wCageCodeIn, bps.wBPlayAgentCodeIn as wAgentCodeIn, 
				(CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM', 'CC') THEN 'C' 
					WHEN isnull(bpd.wCapitalType,'') In ('M') THEN 'MI' 
					ELSE bpd.wCapitalType END) as wRollTypeCode, 
				isnull(rt.wTableType,'') as wTableType, isnull(rt.wCustType,'N') as wCustType,isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, 
				(CASE WHEN rd.wFxRateChip<>1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END) as wCurr, rd.wFxRateChip, 
				(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wSettleCommission,0)) as wComm, 
				(bps.wDrinkRate/100) as wDrinkRate, sum(isnull(bps.wSettleDrink,0)) as wSettleDrink, lc.wDrinkGrp, 
				isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital, isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, ebpt.wSourceCurrCode
			From eBPlayTranSettle bps
				inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID
				INNER JOIN dbo.eBPlayTran ebpt ON bpd.wBPlayTranRID = ebpt.RowID
				inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
				inner join eRollTran rt on rt.wTranNo = rd.wTranNo
				inner join #sLocCompList lc on lc.wCompNo= bpd.wCompNo AND lc.wCageCodeIn = bpd.wCageCodeIn
				Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where bps.wRollTranYearMth = @sYear + @sMonth 
					And isnull(bps.wSettleInstantTranNo,'') =''
					AND bps.wType='MTHCOMM'
					And ((ISNULL(rt.wShowType,'') IN ('B','BG') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
					AND rt.wAgentCodeIn = bps.wBPlayAgentCodeIn
					And bps.wBPlayAgentCodeIn = @pAgentCodeIn
					And g.wLineGrp is null
					AND ISNULL(rt.wProgramCentreRID, 0) = 0
			Group by bpd.wCompNo, rd.wCageCodeIn, bps.wBPlayAgentCodeIn, 
			(CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM', 'CC') THEN 'C' 
				WHEN isnull(bpd.wCapitalType,'') In ('M') THEN 'MI' 
				ELSE bpd.wCapitalType END),
						isnull(rt.wTableType,''), isnull(rt.wCustType,'N'), rt.wChipCode, isnull(rt.wPlayType,'') , 
						(CASE WHEN rd.wFxRateChip<>1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END), rd.wFxRateChip, bps.wCommRate, bps.wDrinkRate, lc.wDrinkGrp, 
						isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID, ebpt.wSourceCurrCode
		)
		Insert into #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn , wRollTypeCode , wTableType , wPlayType , wChipCode , wCurr , wCustType ,  wRolling ,
				wDrinkGrp , wIsLocalCapital , wCommRate , wComm , wDrinkRate , wDrinkShare ,
				wShowType , wIsTelbRolling , wIsSCGunner , wPointSettleType, wCommSettleCurrCode
			)
		Select bpc.wCompNo, bpc.wCageCodeIn, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType,wPlayType,wChipCode, bpc.wCurr, bpc.wCustType, (bp.wRolling * bpc.wFxRateChip) as wRolling, 
			bpc.wDrinkGrp, bpc.wIsLocalCapital, bpc.wCommRate, (bpc.wComm  * bpc.wFxRateChip), bpc.wDrinkRate, bpc.wSettleDrink AS wDrinkShare
			, bpc.wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, bpc.wSourceCurrCode AS wCommSettleCurrCode
		from cteBPlayComm bpc
		inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
		
		-------------------------------------------------------------------------------------------------------------------------------------
		INSERT INTO #sCommListDtl
		SELECT r.wCompNo, r.wCageCodeIn, r.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,r.wCurr, r.wCustType, ccc.wCurrCode AS wCurrCodeLocal, 
			MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
				(CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) END),0)) AS wFxRateCurrToLocal,
			MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
				(CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END) END),0)) AS wFxRateDivideCurrToLocal,	
			(ISNULL((CASE WHEN r.wShowType IN ('','E') THEN r.wCommRate ELSE r.wCommRate END),0)), 
			(ISNULL((CASE WHEN r.wShowType IN ('','E') THEN r.wDrinkRate ELSE r.wDrinkRate END),0)),
			SUM(r.wRolling) AS wRollingOrg,
			(CASE WHEN r.wShowType IN ('','E') THEN SUM(r.wRolling) * ISNULL((r.wCommRate),0) ELSE 					
				0 END)
				/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				AS wCommOrg,
			sum((CASE WHEN r.wShowType IN ('','E') 
					--A 數
					THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE r.wDrinkRate END),0) * r.wRolling  
					--B 數
					ELSE 0 END)) as wDrinkShareOrg,
			0 AS wDrinkNonShareOrg,
			ROUND(SUM(r.wRolling)
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
				,0) AS wRolling,
			ROUND((CASE WHEN r.wShowType IN ('','E') THEN SUM(r.wRolling) * ISNULL((r.wCommRate),0) ELSE 
						0 END) 
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4)
			-  -- 減M特批佣金未還MARKER 對應的ROLLING COMMISSION
			ROUND((CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0  THEN SUM(IIF(r.wHoldComm = 'Y' OR r.wExpireComm = 'Y',r.wRolling,0)) * ISNULL((r.wCommRate_IOUSpecial),0) ELSE 0 END) 
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4)	AS wComm,
			ROUND((CASE WHEN r.wShowType IN ('','E') 
					--A 數
					THEN (SUM(r.wRolling)  
					* ISNULL(MAX((CASE WHEN r.wShowType IN ('','E') THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE r.wDrinkRate END),0) ELSE 0 END)),0))  
					--B 數
					ELSE 0 END)
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
				,4) as wDrinkShare,
			0 AS wDrinkNonShare,				 			
			0 AS wDrinkGrp, 'N' AS wIsBonus, '' AS wType, '' AS wCondition, '' AS wRollTranNo,
			NULL AS wSettleCurrCode, NULL AS wFxRateCurrToHKD, NULL AS wFxRateDivideCurrToHKD, NULL AS wFxRateLocalToHKD_Exp,
			1 AS wCommDeductPriority, r.wIsLocalCapital, r.wShowType, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType, r.wIsRewards, 
			r.wCommSettleCurrCode AS wCommSettleCurrCode, 
			ROUND((CASE WHEN r.wShowType IN ('','E') THEN SUM(r.wRolling) * ISNULL((r.wCommRate),0) ELSE 
						0 END) 
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' THEN cu1.wFxRateDaily ELSE cu1.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' THEN cu1.wFxRateDivideDaily ELSE cu1.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4) 
			-  -- 減M特批佣金未還MARKER 對應的ROLLING COMMISSION
			ROUND((CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN SUM(IIF(r.wHoldComm = 'Y' OR r.wExpireComm = 'Y',r.wRolling,0)) * ISNULL((r.wCommRate_IOUSpecial),0) ELSE 0 END) 
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' THEN cu1.wFxRateDaily ELSE cu1.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' THEN cu1.wFxRateDivideDaily ELSE cu1.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4)  AS wCommSettle,

			(ISNULL((CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN r.wCommRate_IOUSpecial ELSE 0 END),0)) AS wCommRate_IOUSpecial,
			SUM(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN IIF(r.wHaveComm = 'Y',r.wRolling,0) ELSE 0 END) AS wRollingOrg_IOUSpecial,
			SUM(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN IIF(r.wHoldComm = 'Y',r.wRolling,0) ELSE 0 END) AS wRollingOrg_HoldIOUSpecial,
			ROUND(SUM(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN IIF(r.wHaveComm = 'Y',r.wRolling,0) ELSE 0 END)
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr<>ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr<>ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
				,0) AS wRolling_IOUSpecial,
			ROUND(SUM(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN IIF(r.wHoldComm = 'Y',r.wRolling,0)ELSE 0 END)
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
				,0) AS wRolling_HoldIOUSpecial,
			(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN SUM(IIF(r.wHaveComm = 'Y',r.wRolling,0)) * ISNULL((r.wCommRate_IOUSpecial),0) ELSE 0 END)
				/ (CASE WHEN r.wCustType ='Y' AND r.wShowType<>'BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				AS wCommOrg_IOUSpecial,
			(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN SUM(IIF(r.wHoldComm = 'Y',r.wRolling,0)) * ISNULL((r.wCommRate_IOUSpecial),0) ELSE 0 END)
				/ (CASE WHEN r.wCustType ='Y' AND r.wShowType<>'BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				AS wCommOrg_HoldIOUSpecial,
			ROUND((CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN SUM(IIF(r.wHaveComm = 'Y',r.wRolling,0)) * ISNULL((r.wCommRate_IOUSpecial),0) ELSE 0 END) 
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType<>'BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4) AS wComm_IOUSpecial,
			ROUND((CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN SUM(IIF(r.wHoldComm = 'Y',r.wRolling,0)) * ISNULL((r.wCommRate_IOUSpecial),0) ELSE 0 END) 
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType<>'BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4) AS wComm_HoldIOUSpecial,
			
			SUM(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN IIF(r.wExpireComm = 'Y',r.wRolling,0) ELSE 0 END) AS wRollingOrg_ExpireIOUSpecial,
			ROUND(SUM(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN IIF(r.wExpireComm = 'Y',r.wRolling,0) ELSE 0 END)
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
				,0) AS wRolling_ExpireIOUSpecial,
			(CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN SUM(IIF(r.wExpireComm = 'Y',r.wRolling,0)) * ISNULL((r.wCommRate_IOUSpecial),0) ELSE 0 END)
				/ (CASE WHEN r.wCustType ='Y' AND r.wShowType<>'BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				AS wCommOrg_ExpireIOUSpecial,
			0 AS wCommOrg_BFIOUSpecial,
			ROUND((CASE WHEN r.wShowType IN ('','E') AND r.wCommRate_IOUSpecial > 0 THEN SUM(IIF(r.wExpireComm = 'Y',r.wRolling,0)) * ISNULL((r.wCommRate_IOUSpecial),0) ELSE 0 END) 
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType<>'BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4) AS wComm_ExpireIOUSpecial,
			0 AS wComm_BFIOUSpecial
		FROM #sCommListDtlAPlay r
		LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
		LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType AND cu.wCurr = r.wCurr AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
		LEFT JOIN #sCurrList cu1 ON cu1.wTableType = r.wTableType AND cu1.wCurr = r.wCurr AND cu1.wToCurr = r.wCommSettleCurrCode --@sLocationCurrCode
		--LEFT JOIN #sMthEndSettleAccountType smesat ON smesat.wAgentCodeIn = r.wLvlAgentCodeIn
		GROUP BY r.wCompNo, r.wCageCodeIn, r.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType, r.wIsRewards, r.wCommSettleCurrCode, r.wCommRate_IOUSpecial--, smesat.wPointType

		-------------------------------------------------------------------------------------------------------------------------------------
		-- Insert BPlay Rolling in Commision Dtl Table
		INSERT INTO #sCommListDtl
		(
			wCompNo,
			wCageCodeIn,
			wAgentCodeIn,
			wDnAgentCodeIn,
			wRollTypeCode,
			wTableType,
			wPlayType,
			wChipCode,
			wCurr,
			wCustType,
			wCurrCodeLocal,
			wFxRateCurrToLocal,
			wFxRateDivideCurrToLocal,
			wCommRate,
			wDrinkRate,
			wRollingOrg,
			wCommOrg,
			wDrinkShareOrg,
			wDrinkNonShareOrg,
			wRolling,
			wComm,
			wDrinkShare,
			wDrinkNonShare,
			wDrinkGrp,
			wIsBonus,
			wBonusType,
			wCondition,
			wRollTranNo,
			wSettleCurrCode,
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wFxRateLocalToHKD_Exp,
			wCommDeductPriority,
			wIsLocalCapital,
			wShowType,
			wIsTelbRolling,
			wIsSCGunner,
			wPointSettleType,
			wIsRewards,
			wCommSettleCurrCode,
			wCommSettle,
			wCommRate_IOUSpecial,
			wRollingOrg_IOUSpecial,
			wRollingOrg_HoldIOUSpecial,
			wRolling_IOUSpecial,
			wRolling_HoldIOUSpecial,
			wCommOrg_IOUSpecial,
			wCommOrg_HoldIOUSpecial,
			wComm_IOUSpecial,
			wComm_HoldIOUSpecial,
			wRollingOrg_ExpireIOUSpecial,
			wRolling_ExpireIOUSpecial,
			wCommOrg_ExpireIOUSpecial,
			wCommOrg_BFIOUSpecial,
			wComm_ExpireIOUSpecial,
			wComm_BFIOUSpecial
		)
		SELECT r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,r.wCurr, r.wCustType, ccc.wCurrCode AS wCurrCodeLocal, 
			MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
				(CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) END),0)) AS wFxRateCurrToLocal,
			MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
				(CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END) END),0)) AS wFxRateDivideCurrToLocal,	
			(ISNULL(r.wCommRate,0)), 
			(ISNULL(r.wDrinkRate,0)),
			SUM(r.wRolling) AS wRollingOrg,				
			SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END))
			/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
			AS wCommOrg,
			sum(CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN ISNULL(r.wDrinkShare, 0) ELSE 0 END) as wDrinkShareOrg,
			0 AS wDrinkNonShareOrg,
			ROUND(SUM(r.wRolling)
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
				,0) AS wRolling,
			ROUND(SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END))
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4)	AS wComm,
			ROUND(SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN ISNULL(r.wDrinkShare, 0) ELSE 0 END))
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
				,4) as wDrinkShare,
			0 AS wDrinkNonShare,				 			
			0 AS wDrinkGrp, 'N' AS wIsBonus, '' AS wType, '' AS wCondition, '' AS wRollTranNo,
			NULL AS wSettleCurrCode, NULL AS wFxRateCurrToHKD, NULL AS wFxRateDivideCurrToHKD, NULL AS wFxRateLocalToHKD_Exp,
			1 AS wCommDeductPriority, r.wIsLocalCapital, r.wShowType, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType, ra.wIsRewards, 
			r.wCommSettleCurrCode AS wCommSettleCurrCode, 
			ROUND(
					SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END))
					* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' THEN cu1.wFxRateDaily ELSE cu1.wFxRate END)),1)
					/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' THEN cu1.wFxRateDivideDaily ELSE cu1.wFxRateDivide END)),1)
					/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
				,4) AS wCommSettle,

			0 AS wCommRate_IOUSpecial,
			0 AS wRollingOrg_IOUSpecial,
			0 AS wRollingOrg_HoldIOUSpecial,
			0 AS wRolling_IOUSpecial,
			0 AS wRolling_HoldIOUSpecial,
			0 AS wCommOrg_IOUSpecial,
			0 AS wCommOrg_HoldIOUSpecial,
			0 AS wComm_IOUSpecial,
			0 AS wComm_HoldIOUSpecial,
			0 AS wRollingOrg_ExpireIOUSpecial,
			0 AS wRolling_ExpireIOUSpecial,
			0 AS wCommOrg_ExpireIOUSpecial,
			0 AS wCommOrg_BFIOUSpecial,
			0 AS wComm_ExpireIOUSpecial,
			0 AS wComm_BFIOUSpecial

		FROM #sRollList r
		INNER JOIN #sRateList ra ON r.wCompNo=ra.wCompNo AND ra.wCageCodeIn = r.wCageCodeIn AND r.wRollTypeCode=ra.wRollTypeCode AND r.wAgentCodeIn=ra.wAgentCodeIn AND ISNULL(ra.wType,'')=''
						AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
						AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
						AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)
						AND (ra.wIsRewards = 'N')
		INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
		LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
		LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType AND cu.wCurr = r.wCurr AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
		LEFT JOIN #sCurrList cu1 ON cu1.wTableType = r.wTableType AND cu1.wCurr = r.wCurr AND cu1.wToCurr = r.wCommSettleCurrCode --@sLocationCurrCode
		--LEFT JOIN #sMthEndSettleAccountType smesat ON smesat.wAgentCodeIn = ra.wLvlAgentCodeIn 		
	
		GROUP BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType, ra.wIsRewards, r.wCommSettleCurrCode, ra.wCommRate_IOUSpecial--, smesat.wPointType
		ORDER BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType, ra.wIsRewards, r.wCommSettleCurrCode, ra.wCommRate_IOUSpecial--, smesat.wPointType
	
		--select '#7', dbo.fnUTC8Now()
		-------------------------------------------------------------------------------------------------------------------------------------

		IF @sBeginTranCount = 0
    		BEGIN TRAN

			INSERT INTO eServiceLog (wProcessName, wLocationGrp, wTryRun, wLineGrp, wYearMth, wStartDateTime, wEndDateTime, wUpdBy, wAgentCodeIn)
			SELECT 'spa.CalAgentCurrRollComm', 'ALL', '1', '', @pYearMth, @sNow, dbo.fnUTC8Now(), 1000000000, @pAgentCodeIn

			IF ((SELECT COUNT(1) FROM eAgentCommDrinkDtl eacdd WHERE (eacdd.wAgentCodeIn = @pAgentCodeIn OR eacdd.wDnAgentCodeIn = @pAgentCodeIn) AND eacdd.wYearMth = @pYearMth) > 0)
			BEGIN
				DELETE eacdd
				FROM dbo.eAgentCommDrinkDtl eacdd
				WHERE (eacdd.wAgentCodeIn = @pAgentCodeIn OR eacdd.wDnAgentCodeIn = @pAgentCodeIn) 
					AND eacdd.wYearMth = @pYearMth
			END 
			INSERT INTO dbo.eAgentCommDrinkDtl (
				wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wYearMth, wRollTypeCode, wTableType, wPlayType, 
				wChipCode, wCurr, wCustType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wCommRate, 
				wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, wRolling, wComm, wDrinkShare, 
				wDrinkNonShare, wDrinkGrp, wIsBonus, wBonusType, wCondition, wRollTranNo, wSettleCurrCode, 
				wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommDeductPriority, wIsLocalCapital, wShowType, 
				wIsTelbRolling, wIsSCGunner, wPointSettleType, wCommSettleCurrCode, wCommSettle
				)
			SELECT --wRID,
				cld.wCompNo, cld.wCageCodeIn, cld.wAgentCodeIn, cld.wDnAgentCodeIn, @pYearMth, cld.wRollTypeCode, cld.wTableType, cld.wPlayType, 
				cld.wChipCode, cld.wCurr, cld.wCustType, cld.wCurrCodeLocal, cld.wFxRateCurrToLocal, cld.wFxRateDivideCurrToLocal, cld.wCommRate, 
				cld.wDrinkRate, cld.wRollingOrg, cld.wCommOrg, cld.wDrinkShareOrg, cld.wDrinkNonShareOrg, cld.wRolling, cld.wComm, cld.wDrinkShare, 
				cld.wDrinkNonShare, cld.wDrinkGrp, cld.wIsBonus, cld.wBonusType, cld.wCondition, cld.wRollTranNo, cld.wSettleCurrCode, 
				cld.wFxRateCurrToHKD, cld.wFxRateDivideCurrToHKD, cld.wCommDeductPriority, cld.wIsLocalCapital, cld.wShowType, 
				cld.wIsTelbRolling, cld.wIsSCGunner, cld.wPointSettleType, cld.wCommSettleCurrCode, cld.wCommSettle
			FROM #sCommListDtl cld
			WHERE cld.wAgentCodeIn = @pAgentCodeIn

		IF (@sBeginTranCount = 0) 
			COMMIT;
	
	END TRY
	BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH	
			
			
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sAgentSettleLevelList') IS NOT NULL
		DROP TABLE #sAgentSettleLevelList
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
	IF OBJECT_ID('tempdb..#sCompCurrCode') IS NOT NULL
		DROP TABLE #sCompCurrCode
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sRollListAPlay') IS NOT NULL
		DROP TABLE #sRollListAPlay
	IF OBJECT_ID('tempdb..#sCommListDtlAPlay') IS NOT NULL
		DROP TABLE #sCommListDtlAPlay			
	IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
		DROP TABLE #sCommListDtl	
END
GO
