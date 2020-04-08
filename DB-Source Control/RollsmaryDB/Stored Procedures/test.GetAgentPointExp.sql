SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentPointExp] (
    /*
	exec [spq].[GetAgentPointExp] '', '201706'
	exec [spq].[GetAgentPointExp] '1000031235', '201510'
	*/
    @pAgentCodeIn AS VARCHAR(14),
    @pYearMth AS	 VARCHAR(6)   = '',
    @pLineGrp AS	 NVARCHAR(10) = N''
)
AS
BEGIN
    SET NOCOUNT ON;

	--Declare  @rtnTable TABLE(
	--   wAgentCodeIn	  VARCHAR(14),
	--   wAgentCode_Display NVARCHAR(30),
	--   wCName			  NVARCHAR(30),
	--   wType			  VARCHAR(20),
	--   wLocationGrp	  VARCHAR(15),
	--   wCurrCode		  VARCHAR(3),
	--   wAmount_Share	  DECIMAL(18, 4),
	--   wAmount_NonShare	  DECIMAL(18, 4)
 --   );

	--Select * from @rtnTable
	--return;

    DECLARE @sYear VARCHAR(4);
    DECLARE @sMonth VARCHAR(4);
    DECLARE @sBase INT;

    SET @sYear = LEFT(@pYearMth, 4);
    SET @sMonth = RIGHT(@pYearMth, 2);

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1),
				@sUseArchSettleItemSetLevel VARCHAR(1),
				@sUseArchBPlayTran VARCHAR(1),
				@sUseArchTelebetTranInfo_EasyBet VARCHAR(1),
				@sUseArchTelebetTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleItemSetLevel';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleItemSetLevel OUTPUT;	--varchar(1)

		SET @sTable = 'eBPlayTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchBPlayTran OUTPUT;	--varchar(1)

		SET @sTable = 'eTelebetTranInfo_EasyBet';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTelebetTranInfo_EasyBet OUTPUT;	--varchar(1)

		SET @sTable = 'eTelebetTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTelebetTran OUTPUT;	--varchar(1)

							

    --------------------------------------------------------------------
    CREATE TABLE #rtnTable (
	   wAgentCodeIn	  VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wCName			  NVARCHAR(30),
	   wType			  VARCHAR(20),
	   wLocationGrp	  VARCHAR(15),
	   wCurrCode		  VARCHAR(3),
	   wAmount_Share	  DECIMAL(18, 4),
	   wAmount_NonShare	  DECIMAL(18, 4)
    );
    CREATE NONCLUSTERED INDEX idx_agentCodeIn
    ON #rtnTable
    (
	   wAgentCodeIn,
	   wType,
	   wLocationGrp,
	   wCurrCode
    );

    CREATE TABLE #sExcludeRollingCurr (
	   wCompNo	INT,
	   wCageCodeIn VARCHAR(14),
	   wCurrCode	VARCHAR(3)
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

    CREATE TABLE #sRateList (
	   wRowId		    INT		    IDENTITY(1, 1) PRIMARY KEY,
	   wCompNo	    INT,
	   wCageCodeIn	    VARCHAR(14),
	   wRollTypeCode   VARCHAR(10),
	   wPlayType	    VARCHAR(10),
	   wChipCode	    VARCHAR(10),
	   wCurrCode	    VARCHAR(3),
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wCommRate	    NUMERIC(18, 6) DEFAULT 0,
	   wDrinkRate	    NUMERIC(18, 6) DEFAULT 0,
	   wType		    VARCHAR(1)	    DEFAULT '', -- B-Bonus, '' -Normal
	   UNIQUE CLUSTERED
	   (
		  wAgentCodeIn,
		  wLvlAgentCodeIn,
		  wRowId
	   )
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

    CREATE TABLE #sIOUBonus (
	   wRollTranNo VARCHAR(14),
	   wDrinkGrp	INT UNIQUE CLUSTERED (wRollTranNo)
    );

    CREATE TABLE #sRollList_Bonus (
	   wCompNo	  INT,
	   wCageCodeIn	  VARCHAR(14),
	   wRollTranNo	  VARCHAR(14),
	   wAgentCodeIn  VARCHAR(14),
	   wTableType	  VARCHAR(10),
	   wPlayType	  VARCHAR(10),
	   wRollTypeCode VARCHAR(10),
	   wCurr		  VARCHAR(3),
	   wChipCode	  VARCHAR(10),
	   wDrinkGrp	  INT,
	   wRolling	  NUMERIC(22, 4) DEFAULT 0
    );

    CREATE TABLE #sRollList (
	   wCompNo		INT,
	   wCageCodeIn		VARCHAR(14),
	   wRollTypeCode	VARCHAR(10),
	   wAgentCodeIn	VARCHAR(14),
	   wPlayType		VARCHAR(30),
	   wChipCode		VARCHAR(10),
	   wTableType		VARCHAR(10),
	   wCurr			VARCHAR(3),
	   wDrinkGrp		INT,
	   wShowType		VARCHAR(3),
	   wRolling		NUMERIC(22, 4) DEFAULT 0,
	   wDrinkShare		NUMERIC(18, 4) DEFAULT 0, -- for BPlay
	   wIsTelbRolling	CHAR(1),
	   wIsSCGunner		CHAR(1),
	   wPointSettleType VARCHAR(10)
    );

    CREATE TABLE #sCommListDtl (
	   wAgentCodeIn	 VARCHAR(14),
	   wCompNo		 INT,
	   wCageCodeIn		 VARCHAR(14),
	   wCurr			 VARCHAR(3),
	   wDrinkShareOrg	 NUMERIC(18, 4) DEFAULT 0,
	   wDrinkNonShareOrg NUMERIC(18, 4) DEFAULT 0,
	   wIsTelbRolling	 CHAR(1)
    );

	Create table #sBFDrinkList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wType VARCHAR(20),
		wBFDrinkRID bigint,
		wCompNo int,      
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14) ,  
		wCurrCode varchar(3) ,
		wFxRate NUMERIC(12,6) default 0,
		wYearMth VARCHAR(6),       
        wExpirePeriod varchar(6),
        wBFDrinkShare NUMERIC(18,4) default 0,
        wBFDrinkNonShare NUMERIC(18,4) default 0,
        wBFDrinkShareSettle NUMERIC(18,4) default 0,
        wBFDrinkNonShareSettle NUMERIC(18,4) default 0,
        wBFDRinkShareToCash NUMERIC(18,4) default 0,
		wBFDRinkShareToCashSettle NUMERIC(18,4) default 0,
        wBFDRinkNonShareToCash NUMERIC(18,4) default 0 ,
        wDrinkGrp INT ,
        wSettleRID bigint,
		wAllowToDeductCardExp varchar(1) , 		
		wDrinkCurr varchar(3) ,
		wBFDrinkShare_Org NUMERIC(18,4) default 0,
        wBFDrinkNonShare_Org NUMERIC(18,4) default 0, 
		wImportCompNo int, 
		wImportCageCodeIn varchar(14) ,
		wLocationGrp VARCHAR(15),
		UNIQUE Clustered (wType, wAgentCodeIn, wDrinkGrp, wRID)
    );    
	CREATE NONCLUSTERED INDEX IDX_BFDrink2 ON #sBFDrinkList (wRID)

	Create table #sExpSummaryList
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPriority smallint,
		wType VARCHAR(20),		-- BF_EXP, CUR_EXP, NEGPOINT_EXP, BPOINT_EXP
		wRecordRID bigint null,
		wCompNo int null,      
		wCageCodeIn VARCHAR(14) null,
        wAgentCodeIn varchar(14) ,  
		wAgentCode nvarchar(20) ,
		wCurrCode varchar(3) ,
		wFxRateLocalToHKD_Exp_OrgTran NUMERIC(12,6) default 0,
		wFxRateLocalToHKD_Exp NUMERIC(12,6) default 0,
        wExpirePeriod varchar(6),
		wExpShare_Org NUMERIC(18,4) default 0,
        wExpNonShare_Org NUMERIC(18,4) default 0,
		-----
        wExpShare NUMERIC(18,4) default 0,
        wExpNonShare NUMERIC(18,4) default 0,
        wExpShareSettle NUMERIC(18,4) default 0,
        wExpNonShareSettle NUMERIC(18,4) default 0,
		-----
        wExpShareRemain NUMERIC(18,4) default 0,
        wExpNonShareRemain NUMERIC(18,4) default 0,
		wExpShareRemain_Final NUMERIC(18,4) default 0,
        wExpNonShareRemain_Final NUMERIC(18,4) default 0,
        wDrinkGrp INT  null,
		wExpGroup varchar(10) , 
        wSubCard varchar(1) ,
        wFreeExp varchar(1) default 'N',
		wFxRateRMB NUMERIC(12,6) default 0,
		wFxRateHKD NUMERIC(12,6) default 0,
		wSettleCurrCode varchar(3) ,
		wSettleRID bigint,
		wExpTypeDeductPriority smallint NULL,
		wLocationGrp VARCHAR(15)

		UNIQUE Clustered (wType, wAgentCodeIn, wRID)	
    );

	Create table #sPointSummaryList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPriority smallint,
		wType VARCHAR(20),		-- BONUS_POINT, FREE_POINT, MTHINT_POINT, BF_TELB_POINT, BF_POINT, CURRENT_POINT, CUR_TELB_POINT
		wRecordRID bigint null,
		wCompNo int null,     
		wCageCodeIn VARCHAR(14) NULL, 
        wAgentCodeIn varchar(14) ,  
		wCurrCode nvarchar(5),
		wYearMth VARCHAR(6),
		wFxRateLocalToHKD_Point_OrgTran NUMERIC(12,6) default 0,
		wFxRateLocalToHKD_Point NUMERIC(12,6) default 0,
        wExpirePeriod varchar(6),
		wDrinkMix_Org NUMERIC(18,4) default 0,
		wDrinkShare_Org NUMERIC(18,4) default 0,
        wDrinkNonShare_Org NUMERIC(18,4) default 0,
		-----
		wDrinkMix NUMERIC(18,4) default 0,
        wDrinkShare NUMERIC(18,4) default 0,
        wDrinkNonShare NUMERIC(18,4) default 0,
		wDrinkMixSettle NUMERIC(18,4) default 0,
        wDrinkShareSettle NUMERIC(18,4) default 0,
        wDrinkNonShareSettle NUMERIC(18,4) default 0,
		-----
		wDrinkShareToCash_Point NUMERIC(18,4) default 0,
        wDrinkShareToCash NUMERIC(18,4) default 0,
        wDrinkShareToCashSettle NUMERIC(18,4) default 0,
		wDrinkNonShareToCash_Point NUMERIC(18,4) default 0,
		wDrinkNonShareToCash NUMERIC(18,4) default 0,		
		wDrinkToCashRate NUMERIC(18,4) default 0,		
        wDrinkGrp INT  null,
		wIsDrinkToCash varchar(1) default 'N',
        wSettleRID bigint,
		wAllowToDeductCardExp varchar(1) , 		
		wDrinkCurr varchar(3),
		wPointTypeDeductPriority smallint NULL,
		wLocationGrp VARCHAR(15),
		
		UNIQUE Clustered (wType, wAgentCodeIn, wDrinkGrp, wRID)	
    );    

    CREATE TABLE #sAgentSettleLevelList (wAgentCodeIn VARCHAR(14));

    DECLARE @sMthEndCount INT
    --- Check if month end exist
    ;
    WITH cteAllSettleTran AS
    (
	   SELECT est.wYearMth, est.wSettleLineGrp FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT vst.wYearMth, vst.wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
    )
    SELECT @sMthEndCount = COUNT(*)
    FROM cteAllSettleTran s
    WHERE s.wYearMth = @pYearMth
		AND s.wSettleLineGrp = @pLineGrp;

    /***** IF 卡卡灣, exclude all PHP Rolling *****/
    INSERT INTO #sExcludeRollingCurr (wCompNo, wCageCodeIn, wCurrCode) SELECT 30, '3000000001', 'PHP';
    ------------------------------------------------------------------------------
    -- Get Company List
    INSERT INTO #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
    SELECT
	   m.wCompNo, mc.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, m.wLocationGrp
    FROM dbo.mCompany m
    INNER JOIN dbo.mCage mc ON mc.wCompNo = m.wCompNo
    WHERE m.wNotForRolling = 0
		AND m.wCompNo NOT IN (62, 38); --撲克王, 晨麗撲克王

    UPDATE lc
    SET
	   lc.wCompNoMain = 33, lc.wLocationGrp = 'philip02'
    FROM #sLocCompList lc
    WHERE lc.wLocationGrp = 'philip01';
	
    ------------------------------------------------------------------------------
    IF (@sMthEndCount = 0)
    BEGIN
	   PRINT '@sMthEndCount = 0';
	   ---------------------------------------------------------------------------------	
	   --PRINT '#1:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	   -- Get Commission Rate of Rolling
	   INSERT INTO #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)
	   --EXEC dbo.spqGetCommRate 0, @pYearMth, @pAgentCodeIn, '', 'Y', 'N', 'N';
	   SELECT wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate 
	   FROM dbo.fnGetCommRate_Settlement(0, '', @pYearMth, @pAgentCodeIn, '', '', 'N', 'N');
	   
		-- Get CurrList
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
	   
	   ---------------------------------------------------------------------------------	
	   --PRINT '#2:' + convert(varchar(30), getdate(),121)
	   BEGIN
		  -- Bonus Rolling And 未離場 Rolling
		  DECLARE @sHaveBonusIOU VARCHAR(1);
		  SET @sHaveBonusIOU = 'N';
		  SELECT @sHaveBonusIOU = wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_SHOW_IOU_MARKER_M';
		  IF @sHaveBonusIOU IS NULL
		  BEGIN
			 SET @sHaveBonusIOU = 'N';
		  END;
		  --
		  IF @sHaveBonusIOU = 'Y'
		  BEGIN
			 -- Get IOU Bonus Tran (A數 Only)
			 ;WITH cteAllRollTran AS
			 (
				SELECT
				    RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wCageCodeIn, wCurrCode, wTableType, wPlayType, wChipCode, wTelbSessionID,
				    wIsSCGunner, wPointSettleType
				FROM arch.vwRollTran WITH (NOLOCK)
				WHERE @sUseArchRollTran = 'Y' AND ISNULL(wShowType, '') IN ('', 'E')
				UNION ALL
				SELECT
				    RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wCageCodeIn, wCurrCode, wTableType, wPlayType, wChipCode, wTelbSessionID,
				    wIsSCGunner, wPointSettleType
				FROM dbo.eRollTran WITH (NOLOCK)
				WHERE ISNULL(wShowType, '') IN ('', 'E')
			 ),	 cteAllIOUBonus AS
			 (
				SELECT eib.wRollTranNo, eib.wStatus, eib.wCompleteYear, eib.wCompleteMonth FROM dbo.eIOUBonus AS eib
				UNION ALL
				SELECT vib.wRollTranNo, vib.wStatus, vib.wCompleteYear, vib.wCompleteMonth FROM arch.vwIOUBonus AS vib
			 )
			 INSERT INTO #sIOUBonus (wRollTranNo, wDrinkGrp)
			 SELECT
				b.wRollTranNo, lc.wDrinkGrp
			 FROM cteAllIOUBonus b
			 INNER JOIN cteAllRollTran rt ON rt.wTranNo = b.wRollTranNo
			 INNER JOIN #sLocCompList lc ON lc.wCompNo = rt.wCompNo
									  AND lc.wCageCodeIn = rt.wCageCodeIn
			 LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
										   AND er.wCurrCode = rt.wCurrCode
			 WHERE ((	  b.wStatus IN ('C', 'I')
					  AND b.wCompleteYear = @sYear
					  AND b.wCompleteMonth = @sMonth
				   )
				   OR b.wStatus = 'P'
				  )
				  AND ISNULL(rt.wShowType, '') IN ('', 'E')
				  AND er.wCompNo IS NULL;

			 --------------------------------------------------------------------------------------------------------------
			 --PRINT '#3:' + convert(varchar(30), getdate(),121)
			 IF (SELECT COUNT(1)FROM #sIOUBonus sib) > 0
			 BEGIN
				-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
				-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
				;WITH cteAllRollTran AS
				(
				    SELECT
					   RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wCageCodeIn, wCurrCode, wTableType, wPlayType, wChipCode, wTelbSessionID,
					   wIsSCGunner, wPointSettleType
				    FROM arch.vwRollTran WITH (NOLOCK)
				    WHERE @sUseArchRollTran = 'Y' AND wCompNo IS NULL
				    UNION ALL
				    SELECT
					   RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wCageCodeIn, wCurrCode, wTableType, wPlayType, wChipCode, wTelbSessionID,
					   wIsSCGunner, wPointSettleType
				    FROM dbo.eRollTran WITH (NOLOCK)
				    WHERE wCompNo IS NULL
				),	cteAllRollTranDtl AS
				(
				    SELECT
					   rd.RowID, rd.wAgentCodeIn, rd.wTranNo, rd.wCompNo, rd.wCageCodeIn, rd.wYear, rd.wMonth, rd.wFxRateChip
				    FROM arch.vwRollTranDtl rd WITH (NOLOCK)
				    INNER JOIN cteAllRollTran ON cteAllRollTran.wTranNo = rd.wTranNo
				    WHERE @sUseArchRollTran = 'Y' AND wYear = @sYear AND wMonth = @sMonth
				    UNION ALL
				    SELECT
					   rd.RowID, rd.wAgentCodeIn, rd.wTranNo, rd.wCompNo, rd.wCageCodeIn, rd.wYear, rd.wMonth, rd.wFxRateChip
				    FROM dbo.eRollTranDtl rd WITH (NOLOCK)
				    INNER JOIN cteAllRollTran ON cteAllRollTran.wTranNo = rd.wTranNo
				    WHERE wYear = @sYear AND wMonth = @sMonth
				),	cteAllRollTranDtlRatio AS
				(
				    SELECT ertdr.wRollTypeCode, ertdr.wRollRatio, ertdr.wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
				    INNER JOIN cteAllRollTranDtl rd ON rd.RowID = ertdr.wReferRID
				    UNION ALL
				    SELECT vrtdr.wRollTypeCode, vrtdr.wRollRatio, vrtdr.wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr
				    INNER JOIN cteAllRollTranDtl rd ON rd.RowID = vrtdr.wReferRID
					WHERE @sUseArchRollTran = 'Y'
				)
				INSERT INTO #sRollList_Bonus (wCompNo, wCageCodeIn, wRollTranNo, wAgentCodeIn, wTableType, wPlayType, wRollTypeCode, wCurr, wChipCode,
										wDrinkGrp, wRolling
									    )
				SELECT
				    rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wAgentCodeIn, ISNULL(rt.wTableType, ''), ISNULL(rt.wPlayType, ''), rr.wRollTypeCode,
				    rt.wCurrCode AS wCurr, rt.wChipCode, ib.wDrinkGrp, SUM(rr.wRollRatio * rd.wFxRateChip) AS wRolling
				FROM #sIOUBonus ib
				INNER JOIN cteAllRollTran rt ON rt.wTranNo = ib.wRollTranNo
				INNER JOIN cteAllRollTranDtl rd ON rd.wTranNo = rt.wTranNo
				INNER JOIN cteAllRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
				INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = rt.wAgentCodeIn
				LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
											  AND er.wCurrCode = rt.wCurrCode
				WHERE rd.wYear = @sYear AND rd.wMonth = @sMonth
					 AND rt.wCompNo IS NULL
				GROUP BY rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wAgentCodeIn, ISNULL(rt.wTableType, ''), ISNULL(rt.wPlayType, ''), rr.wRollTypeCode,
					    rt.wCurrCode, rt.wChipCode, ib.wDrinkGrp
				HAVING SUM(rr.wRollRatio) > 0;


				--select * from  #sRollList_Bonus;return

				--------------------------------------------------------------------------------------------------------------
				-- Commission List Dtl of Bonus Tran's Commission (if Rolling status is 'O', then store upper line Commission to 月結獎金暫存卡)
				-- Cut the wBonusRate at wCommRate From Rolling Agent (eg. wBonusRate is 20 And CommRate is 90, means the CommRate is (90-20)=70)
				-- the BonusRate is zero if status is 'I'[完成轉C] (包括日結,月結), if 月結, Bonus Rate also belong to Rolling Agent, so set to zero
				--------------------------------------------------------------------------------------------------------------

				INSERT INTO #sCommListDtl (wAgentCodeIn, wCompNo, wCageCodeIn, wCurr, wDrinkShareOrg, wDrinkNonShareOrg, wIsTelbRolling)
				SELECT
				    r.wAgentCodeIn, r.wCompNo, r.wCageCodeIn, r.wCurr,
				    SUM((CASE WHEN r.wDrinkGrp = 0 THEN (ISNULL(ra.wDrinkRate, 0)) * r.wRolling ELSE 0 END)) AS wDrinkShareOrg,
				    SUM((CASE WHEN r.wDrinkGrp = 1 THEN (ISNULL(ra.wDrinkRate, 0)) * r.wRolling ELSE 0 END)) AS wDrinkNonShareOrg, 'N' AS wIsTelbRolling
				FROM #sRollList_Bonus r
				INNER JOIN #sRateList ra ON ra.wCompNo = r.wCompNo
									   AND ra.wCageCodeIn = r.wCageCodeIn
									   AND ra.wRollTypeCode = r.wRollTypeCode
									   AND ra.wAgentCodeIn = r.wAgentCodeIn --And ra.wType='B'						
									   AND (	 ra.wPlayType = ''
											 OR ra.wPlayType = r.wPlayType
										  )
									   AND (	 ra.wChipCode = ''
											 OR ra.wChipCode = r.wChipCode
										  )
									   AND (	 ra.wCurrCode = ''
											 OR ra.wCurrCode = r.wCurr
										  )
				INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
				LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType
										   AND cu.wCurr = r.wCurr
										   AND cu.wToCurr = mc.wCurrCode --@sLocationCurrCode						
				GROUP BY r.wCompNo, r.wCageCodeIn, r.wCurr, r.wAgentCodeIn
				ORDER BY r.wCompNo, r.wCageCodeIn, r.wCurr;
			 END;
		  END

		  ---------------------------------------------------------------------------------	
		  --PRINT '#4:' + convert(varchar(30), getdate(),121)
		  -- Find eSettleItemSetLevel			
		  ;
		  WITH cteAllSettleItemSetLevel AS
		  (
			 SELECT
				esisl.wAgentCodeIn, esisl.wEffectYearMth, esisl.wExpireYearMth, esisl.wLvlAgentCodeIn
			 FROM dbo.eSettleItemSetLevel AS esisl
			 UNION ALL
			 SELECT
				vsisl.wAgentCodeIn, vsisl.wEffectYearMth, vsisl.wExpireYearMth, vsisl.wLvlAgentCodeIn
			 FROM arch.vwSettleItemSetLevel AS vsisl WHERE @sUseArchSettleItemSetLevel = 'Y'
		  )
		  INSERT INTO #sAgentSettleLevelList
		  SELECT DISTINCT
			 v.wAgentCodeIn
		  FROM cteAllSettleItemSetLevel v
		  WHERE (	  @pAgentCodeIn = ''
				  OR v.wLvlAgentCodeIn = @pAgentCodeIn
			   )
			   AND v.wEffectYearMth <= @pYearMth
			   AND (	 v.wExpireYearMth = ''
					 OR v.wExpireYearMth >= @pYearMth
				  )

		  -- Rolling (A數)
		  ;
		  WITH cteAllRollTran AS
		  (
			 SELECT
				RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wCageCodeIn, wCurrCode, wTableType, wPlayType, wChipCode, wTelbSessionID, wIsSCGunner,
				wPointSettleType
			 FROM arch.vwRollTran WITH (NOLOCK)
			 WHERE @sUseArchRollTran = 'Y' AND ISNULL(wShowType, '') IN ('', 'E')
			 UNION ALL
			 SELECT
				RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wCageCodeIn, wCurrCode, wTableType, wPlayType, wChipCode, wTelbSessionID, wIsSCGunner,
				wPointSettleType
			 FROM dbo.eRollTran WITH (NOLOCK)
			 WHERE ISNULL(wShowType, '') IN ('', 'E')
		  ),	  cteAllRollTranDtl AS
		  (
			 SELECT
				RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wYear, wMonth, wFxRateChip
			 FROM arch.vwRollTranDtl rd WITH (NOLOCK)
			 WHERE @sUseArchRollTran = 'Y'
			   AND rd.wYear = @sYear
			   AND rd.wMonth = @sMonth
			 UNION ALL
			 SELECT
				RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wYear, wMonth, wFxRateChip
			 FROM dbo.eRollTranDtl rd WITH (NOLOCK)
			 WHERE rd.wYear = @sYear
			   AND rd.wMonth = @sMonth
		  ),	  cteAllRollTranDtlRatio AS
		  (
			 SELECT
				ertdr.wRollTypeCode, ertdr.wRollRatio, ertdr.wReferRID
			 FROM dbo.eRollTranDtlRatio AS ertdr WITH (INDEX(eRollTranDtlRatio_idx))
			 UNION ALL
			 SELECT vrtdr.wRollTypeCode, vrtdr.wRollRatio, vrtdr.wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr
			 WHERE @sUseArchRollTran = 'Y'
		  )
		  INSERT INTO #sRollList (wCompNo, wCageCodeIn, wRollTypeCode, wAgentCodeIn, wPlayType, wChipCode, wTableType, wCurr, wDrinkGrp, wShowType, wRolling,
							 wDrinkShare, wIsTelbRolling, wIsSCGunner, wPointSettleType
							)
		  SELECT
			 rd.wCompNo, rd.wCageCodeIn, rr.wRollTypeCode, rt.wAgentCodeIn, ISNULL(rt.wPlayType, ''), rt.wChipCode, ISNULL(rt.wTableType, ''),
			 rt.wCurrCode AS wCurr, lc.wDrinkGrp, ISNULL(rt.wShowType, ''), SUM(ISNULL(rr.wRollRatio, 0) * ISNULL(rd.wFxRateChip, 1)), NULL,
			 (CASE WHEN (ISNULL(rt.wTelbSessionID, 0) <> 0) THEN 'Y' ELSE 'N' END) AS wIsTelbRolling, ISNULL(rt.wIsSCGunner, 'N') AS wIsSCGunner,
			 rt.wPointSettleType
		  FROM cteAllRollTranDtl rd WITH (NOLOCK)
		  INNER JOIN #sAgentSettleLevelList glv ON glv.wAgentCodeIn = rd.wAgentCodeIn
		  INNER JOIN #sLocCompList lc ON lc.wCompNo = rd.wCompNo
								   AND lc.wCageCodeIn = rd.wCageCodeIn
		  LEFT JOIN cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
		  LEFT JOIN cteAllRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
		  LEFT JOIN #sRollList_Bonus erb ON erb.wRollTranNo = rd.wTranNo
									 AND erb.wRollTypeCode = rr.wRollTypeCode
		  LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
									    AND er.wCurrCode = rt.wCurrCode
		  WHERE rd.wYear = @sYear
			   AND rd.wMonth = @sMonth
			   AND ISNULL(rt.wShowType, '') IN ('', 'E')
			   AND erb.wRollTranNo IS NULL
			   AND er.wCompNo IS NULL
		  GROUP BY rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rr.wRollTypeCode, ISNULL(rt.wPlayType, ''), rt.wChipCode, ISNULL(rt.wTableType, ''),
				 rt.wCurrCode, lc.wDrinkGrp, ISNULL(rt.wShowType, ''), (CASE WHEN (ISNULL(rt.wTelbSessionID, 0) <> 0) THEN 'Y' ELSE 'N' END),
				 ISNULL(rt.wIsSCGunner, 'N'), rt.wPointSettleType
		  HAVING SUM(ISNULL(rr.wRollRatio, 0)) <> 0

		  -----
		  --PRINT '#5:' + convert(varchar(30), getdate(),121)
		  -- Rolling (B/BX數)
		  --/*
		  ;
		  WITH cteAllRollTran AS
		  (
			 SELECT
				RowID, wTranNo, wTableType, wPlayType, wChipCode, wShowType, wCompNo, wCageCodeIn
			 FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			 UNION ALL
			 SELECT
				RowID, wTranNo, wTableType, wPlayType, wChipCode, wShowType, wCompNo, wCageCodeIn
			 FROM dbo.eRollTran WITH (NOLOCK)
		  ),	  cteAllRollTranDtl AS
		  (
			 SELECT RowID, wFxRateChip, wTranNo, wCurrCode FROM arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			 UNION ALL
			 SELECT RowID, wFxRateChip, wTranNo, wCurrCode FROM dbo.eRollTranDtl WITH (NOLOCK)
		  ),	  cteBPlayTran AS
		  (
			 SELECT ebpt.RowID, ebpt.wRolling FROM dbo.eBPlayTran AS ebpt
			 UNION ALL
			 SELECT vbpt.RowID, vbpt.wRolling FROM arch.vwBPlayTran AS vbpt
		  ),	  cteAllBPlayTranDtl AS
		  (
			 SELECT ebptd.RowID, ebptd.wCompNo, ebptd.wCageCodeIn, ebptd.wCapitalType, ebptd.wBPlayTranRID FROM dbo.eBPlayTranDtl AS ebptd
			 UNION ALL
			 SELECT vbptd.RowID, vbptd.wCompNo, vbptd.wCageCodeIn, vbptd.wCapitalType, vbptd.wBPlayTranRID FROM arch.vwBPlayTranDtl AS vbptd WHERE @sUseArchBPlayTran = 'Y'
		  ),	  cteAllBPlayTranSettle AS
		  (
			 SELECT
				ebpts.RowID, ebpts.wBPlayAgentCodeIn, ebpts.wSettleCurrCode, ebpts.wSettleDrink, ebpts.wRollTranDtlRID, ebpts.wRefNo, ebpts.wRollTranYearMth, ebpts.wSettleInstantTranNo, ebpts.wType,
				ebpts.wSettleCommission
			 FROM dbo.eBPlayTranSettle AS ebpts
			 WHERE ebpts.wRollTranYearMth = @sYear + @sMonth
				  AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
				  AND ebpts.wType = 'MTHCOMM'
				  AND (	ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
						OR @pAgentCodeIn = ''
					 )
			 UNION ALL
			 SELECT
				vbpts.RowID, vbpts.wBPlayAgentCodeIn, vbpts.wSettleCurrCode, vbpts.wSettleDrink, vbpts.wRollTranDtlRID, vbpts.wRefNo, vbpts.wRollTranYearMth, vbpts.wSettleInstantTranNo, vbpts.wType,
				vbpts.wSettleCommission
			 FROM arch.vwBPlayTranSettle AS vbpts
			 WHERE @sUseArchBPlayTran = 'Y'
			 	  AND vbpts.wRollTranYearMth = @sYear + @sMonth
				  AND ISNULL(vbpts.wSettleInstantTranNo, '') = ''
				  AND vbpts.wType = 'MTHCOMM'
				  AND (	vbpts.wBPlayAgentCodeIn = @pAgentCodeIn
						OR @pAgentCodeIn = ''
					 )
		  ),	  cteAllTelebetTranInfo_EasyBet AS
		  (
			 SELECT
				ettieb.RowID, ettieb.wSessionID, ettieb.wYearMth, ettieb.wType
			 FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (NOLOCK)
			 UNION ALL
			 SELECT
				vttieb.RowID, vttieb.wSessionID, vttieb.wYearMth, vttieb.wType
			 FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (NOLOCK) WHERE @sUseArchTelebetTranInfo_EasyBet = 'Y'
		  ),	  cteAllTelebetTranDtl AS
		  (
			 SELECT
				ettd.RowID, ettd.wBPlayRefNo, ettd.wTelebetTranRid
			 FROM dbo.eTelebetTranDtl AS ettd WITH (NOLOCK)
			 UNION ALL
			 SELECT
				vttd.RowID, vttd.wBPlayRefNo, vttd.wTelebetTranRid
			 FROM arch.vwTelebetTranDtl AS vttd WITH (NOLOCK) WHERE @sUseArchTelebetTran = 'Y'
		  ),	  cteAllTelebetTran AS
		  (
			 SELECT ett.RowID, ett.wSessionID, ett.wAgentCodeIn FROM dbo.eTelebetTran AS ett WITH (NOLOCK)
			 UNION ALL
			 SELECT vtt.RowID, vtt.wSessionID, vtt.wAgentCodeIn FROM arch.vwTelebetTran AS vtt WITH (NOLOCK) WHERE @sUseArchTelebetTran = 'Y'
		  ),	  cteTelebetB AS
		  (
			 SELECT ettd.wBPlayRefNo
			 FROM cteAllTelebetTranInfo_EasyBet ettieb
			 INNER JOIN cteAllTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
			 INNER JOIN cteAllTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
			 WHERE ettieb.wType = 'MTH_END_SETTLE'
				  AND ettd.wBPlayRefNo <> ''
				  AND ettieb.wYearMth = @pYearMth
				  AND (	ett.wAgentCodeIn = @pAgentCodeIn
						OR @pAgentCodeIn = ''
					 )
			 GROUP BY ettd.wBPlayRefNo
		  ),	  cteAllRollTranDtlBPlay AS
		  (
			 SELECT
				ertdbp.wReferRID, ertdbp.wBPlayTranRefNo, ertdbp.wBPlayTranDtlRID
			 FROM dbo.eRollTranDtlBPlay AS ertdbp
			 UNION ALL
			 SELECT
				vrtdbp.wReferRID, vrtdbp.wBPlayTranRefNo, vrtdbp.wBPlayTranDtlRID
			 FROM arch.vwRollTranDtlBPlay AS vrtdbp WHERE @sUseArchRollTran = 'Y'
		  ),	  cteBPlayComm AS
		  (
			 SELECT
				bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn AS wAgentCodeIn,
				(CASE WHEN ISNULL(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END) AS wRollTypeCode,
				ISNULL(rt.wTableType, '') AS wTableType, ISNULL(rt.wPlayType, '') AS wPlayType, rt.wChipCode, bpd.wBPlayTranRID,
				(CASE WHEN rd.wFxRateChip <> 1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END) AS wCurr, lc.wDrinkGrp,
				ISNULL(rt.wShowType, '') AS wShowType, rd.wFxRateChip, SUM(ISNULL(bps.wSettleDrink, 0)) AS wSettleDrink
			 FROM cteAllBPlayTranSettle bps
			 INNER JOIN cteAllRollTranDtlBPlay rbp ON rbp.wReferRID = bps.wRollTranDtlRID
											  AND rbp.wBPlayTranRefNo = bps.wRefNo
			 INNER JOIN cteAllBPlayTranDtl bpd ON bpd.RowID = rbp.wBPlayTranDtlRID
			 INNER JOIN cteAllRollTranDtl rd WITH (NOLOCK) ON rd.RowID = bps.wRollTranDtlRID
			 INNER JOIN cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
			 INNER JOIN #sLocCompList lc ON lc.wCompNo = bpd.wCompNo
									  AND lc.wCageCodeIn = bpd.wCageCodeIn
			 LEFT JOIN dbo.mAgent m ON m.wAgentCodeIn = bps.wBPlayAgentCodeIn
			 LEFT JOIN cteTelebetB ctb ON bps.wRefNo = ctb.wBPlayRefNo
			 WHERE bps.wRollTranYearMth = @sYear + @sMonth
				  AND ISNULL(bps.wSettleInstantTranNo, '') = ''
				  AND bps.wType = 'MTHCOMM'
				  AND ((	 ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE')
						 AND bps.wSettleCommission <> 0
					  )
					  OR ISNULL(rt.wShowType, '') = 'BX'
					 )
				  AND (	bps.wBPlayAgentCodeIn = @pAgentCodeIn
						OR @pAgentCodeIn = ''
					 )
				  AND ctb.wBPlayRefNo IS NULL -- 不要好E投B月結出數
			 GROUP BY bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn,
					(CASE WHEN ISNULL(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END), ISNULL(rt.wTableType, ''),
					ISNULL(rt.wPlayType, ''), rt.wChipCode, bpd.wBPlayTranRID,
					(CASE WHEN rd.wFxRateChip <> 1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END), lc.wDrinkGrp, ISNULL(rt.wShowType, ''), rd.wFxRateChip
		  )
		  INSERT INTO #sRollList (wCompNo, wCageCodeIn, wRollTypeCode, wAgentCodeIn, wPlayType, wChipCode, wTableType, wCurr, wDrinkGrp, wShowType, wRolling,
							 wDrinkShare, wIsTelbRolling, wIsSCGunner, wPointSettleType
							)
		  SELECT
			 bpc.wCompNo, bpc.wCageCodeIn, bpc.wRollTypeCode, bpc.wAgentCodeIn, bpc.wPlayType, bpc.wChipCode, bpc.wTableType, bpc.wCurr, bpc.wDrinkGrp,
			 bpc.wShowType, (bp.wRolling * bpc.wFxRateChip) AS wRolling, bpc.wSettleDrink AS wDrinkShare, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner,
			 '' AS wPointSettleType
		  FROM cteBPlayComm bpc
		  INNER JOIN cteBPlayTran bp ON bp.RowID = bpc.wBPlayTranRID;

		  --PRINT '#6:' + convert(varchar(30), getdate(),121)
		  ----------------------------------------------------------------------------------------------
		  INSERT INTO #sCommListDtl (wAgentCodeIn, wCompNo, wCageCodeIn, wCurr, wDrinkShareOrg, wDrinkNonShareOrg, wIsTelbRolling)
		  SELECT
			 r.wAgentCodeIn, r.wCompNo, r.wCageCodeIn, r.wCurr,
			 SUM(   (CASE
					   WHEN r.wDrinkGrp = 0
						   AND r.wShowType IN ('', 'E')
				   --A 數
				   THEN
						  ISNULL(
								  (CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),
								  0
							   ) * r.wRolling
					   --B 數
					   ELSE ISNULL(r.wDrinkShare, 0)
				   END
				   )
			    ) AS wDrinkShareOrg,
			 SUM(   (CASE
					   WHEN r.wDrinkGrp = 1
						   AND r.wShowType IN ('', 'E') THEN
						  ISNULL(
								  (CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),
								  0
							   ) * r.wRolling
					   ELSE 0
				   END
				   )
			    ) AS wDrinkNonShareOrg, r.wIsTelbRolling
		  FROM #sRollList r
		  INNER JOIN #sRateList ra ON r.wCompNo = ra.wCompNo
								AND ra.wCageCodeIn = r.wCageCodeIn
								AND r.wRollTypeCode = ra.wRollTypeCode
								AND r.wAgentCodeIn = ra.wAgentCodeIn
								AND ISNULL(ra.wType, '') = ''
								AND (   ra.wPlayType = ''
									   OR ra.wPlayType = r.wPlayType
								    )
								AND (   ra.wChipCode = ''
									   OR ra.wChipCode = r.wChipCode
								    )
								AND (   ra.wCurrCode = ''
									   OR ra.wCurrCode = r.wCurr
								    )
		  INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
		  LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType
									AND cu.wCurr = r.wCurr
									AND cu.wToCurr = mc.wCurrCode
		  GROUP BY r.wCompNo, r.wCageCodeIn, r.wCurr, r.wIsTelbRolling, r.wAgentCodeIn
		  ORDER BY r.wCompNo, r.wCageCodeIn, r.wCurr, r.wIsTelbRolling;
	    END;

	    ----------------------------------------------------------------------------------
		INSERT INTO #sExpSummaryList (
			wPriority,
			wType,
			wRecordRID,
			wCompNo,
			wCageCodeIn,
			wAgentCodeIn,
			wCurrCode,
			wFxRateLocalToHKD_Exp_OrgTran,
			wFxRateLocalToHKD_Exp,
			wExpShare_Org,
			wExpNonShare_Org,
			wExpShare,
			wExpNonShare,
			wExpShareSettle,
			wExpNonShareSettle,
			wExpGroup,
			wSettleRID,
			wDrinkGrp,
			wExpTypeDeductPriority,
			wLocationGrp
			)
		SELECT 2,
			'BF_EXP',
			e.RowID,
			e.wCompNo,
			e.wCageCodeIn,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wFxRate AS wFxRateLocalToHKD_Exp_OrgTran,
			isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1) AS wFxRateLocalToHKD_Exp,
			(e.wInAmt - isnull(e.wTotSetAmt, 0)) AS wExpShare_Org,
			0 AS wExpNonShare_Org,
			(e.wInAmt - isnull(e.wTotSetAmt, 0)) AS wExpShare,
			0 AS wExpNonShare,
			0 AS wExpShareSettle,
			0 AS wExpNonShareSettle,
			ISNULL(e.wExpGroup, '') AS wExpGroup,
			0 AS wSettleRID,
			0 AS wDrinkGrp,
			NULL AS wExpTypeDeductPriority,
			lc.wLocationGrp
		FROM eBFTran e
		INNER JOIN #sLocCompList lc
			ON lc.wCompNo = e.wCompNo
				AND lc.wCageCodeIn = e.wCageCodeIn
		INNER JOIN mSettlePeriod m
			ON m.wPeriodCodeIn = e.wPeriodCodeIn
		INNER JOIN #sCurrList cl
			ON e.wCurrCode = cl.wCurr
				AND wToCurr = 'HKD'
		WHERE (
				m.wYear < @sYear
				OR (
					m.wYear = @sYear
					AND m.wMonth <= @sMonth
					)
				)
			AND e.wActionType = ''
			AND e.wItemGrp = 'BFEXP'
			AND e.wStatus = 'O'
			AND e.wAgentCodeIn = @pAgentCodeIn
			
	    ----------------------------------------------------------------------------------
		Insert into #sExpSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wCurrCode, wFxRateLocalToHKD_Exp, wExpShare_Org, wExpNonShare_Org, wExpShare, wExpNonShare,
			 wExpShareSettle, wExpNonShareSettle, wExpShareRemain, wExpNonShareRemain, wExpShareRemain_Final, wExpNonShareRemain_Final,
			 wDrinkGrp, wExpGroup, wSubCard, wFreeExp, wFxRateRMB, wFxRateHKD, wSettleCurrCode, wExpTypeDeductPriority,wLocationGrp)
		Select 3, 'CUR_EXP', max(e.RowID), e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, a.wAgentCode, lc.wCurr,
			isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) as wFxRateLocalToHKD_Exp,
			round(sum((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare_Org,
			round(sum((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare_Org, 
			round(sum((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare,
			round(sum((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare, 
			0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wExpShareRemain, 0 as wExpNonShareRemain, 0 as wExpShareRemain_Final, 0 as wExpNonShareRemain_Final,
			lc.wDrinkGrp, (CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END) as wExpGroup, 
			'N' as wSubCard, 'N' as wFreeExp, e.wFxRateRMB, e.wFxRateHKD, 
			null as wSettleCurrCode, null as wExpTypeDeductPriority, lc.wLocationGrp
		From mSettlePeriod s
			INNER JOIN eExpTran e on e.wCompNo = s.wCompNo And e.wPeriodCodeIn = s.wPeriodCodeIn
			INNER JOIN #sLocCompList lc on lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
			INNER JOIN mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
			INNER JOIN #sCurrList cl ON e.wCurCode = cl.wCurr AND wToCurr= 'HKD'				
		Where  s.wYear = @sYear And s.wMonth = @sMonth	And isnull(e.wDeductType, '') !='X' 
			And (e.wAgentCodeIn=@pAgentCodeIn)	
		Group by e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, a.wAgentCode, lc.wCurr, lc.wDrinkGrp, e.wFxRateRMB, e.wFxRateHKD, cl.wFxRateDaily, cl.wFxRateDivideDaily,
					(CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END), lc.wLocationGrp
		Having sum(isnull(e.wAmount,0))<>0
	    		
		--- Find Free Expense
		Update #sExpSummaryList set wFreeExp='Y' 
			Where wType='CUR_EXP' And wExpGroup != 'UO' And (wExpShare <0 Or wExpNonShare <0)
		--- Find SubCard and Change to MainCard AgentCodeIn
		--Update #sExpSummaryList set wSubCard='Y' 
		--	Where wType='CUR_EXP' And right(wAgentCode,1) between 'a' and 'z'
		UPDATE sesl
		SET sesl.wSubCard='Y' 
		FROM #sExpSummaryList sesl
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = sesl.wAgentCodeIn
		WHERE sesl.wType='CUR_EXP' And right(ma.wAgentCode,1) between 'a' and 'z' AND ma.wType = 'AGNET'

		Update #sExpSummaryList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) 
			Where wType='CUR_EXP' And wSubCard='Y'
		Update #sExpSummaryList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) 
			Where wType='CUR_EXP' And wSubCard='Y' and right(wAgentCode,1) between 'a' and 'z'
		Update e set wAgentCodeIn=m.wAgentCodeIn 
			From #sExpSummaryList e
				inner join mAgent m on m.wAgentCode=e.wAgentCode And m.wType='AGENT'
			Where e.wType='CUR_EXP' And wSubCard='Y'
	    ----------------------------------------------------------------------------------
		Insert into #sBFDrinkList
			(wType, wBFDrinkRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRate, wYearMth, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, wBFDrinkShareSettle, wBFDrinkNonShareSettle,
			 wBFDRinkShareToCash, wBFDRinkShareToCashSettle, wBFDRinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToDeductCardExp, wDrinkCurr,
			 wBFDrinkShare_Org, wBFDrinkNonShare_Org, wLocationGrp)
		Select (CASE WHEN ISNULL(e.wPointType,'') = 'MTHINT_POINT' THEN 'MTHINT_POINT' 
					 WHEN ISNULL(e.wPointType,'') = 'TELEBET_POINT' THEN 'BF_TELB_POINT' 
					 ELSE 'BF_POINT' END) as wType, 
				e.RowID, (CASE WHEN lc.wDrinkGrp = 0 THEN lc.wMainCompNo_Share ELSE lc.wMainCompNo_NonShare END) as wCompNo, 
				(CASE WHEN lc.wDrinkGrp = 0 THEN lc.wMainCageCodeIn_Share ELSE lc.wMainCageCodeIn_NonShare END) AS wCageCodeIn, 
				e.wAgentCodeIn, e.wCurrCode, e.wFxRate, (m.wYear + m.wMonth), e.wExpirePeriod,
				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare,
				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare, 
				0 as wBFDrinkShareSettle, 0 as wBFDrinkShareSettle, 0 as wBFDRinkShareToCash, 0 as wBFDRinkShareToCashSettle, 0 as wBFDRinkNonShareToCash, lc.wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToDeductCardExp, lc.wCurr as wDrinkCurr, 
				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,
				lc.wLocationGrp 
			From eBFTran e
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				inner join mSettlePeriod m2 on m2.wPeriodCodeIn=e.wPeriodCodeIn_Process
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn	
				--LEFT Join dbo.eMonthlyInterest mi ON mi.wPointID = e.RowID
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
				AND (m2.wYear < @sYear Or (m2.wYear = @sYear And m2.wMonth<=@sMonth))
				And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
				And e.wExpirePeriod >= @sYear+@sMonth
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)

	    --PRINT '#7:' + convert(varchar(30), getdate(),121)
	    -- CUR_TELB_POINT, CURRENT_POINT
		/*
		INSERT INTO #rtnTable (
			wAgentCodeIn,
			wType,
			wLocationGrp,
			wCurrCode,
			wAmount_Share,
			wAmount_NonShare
			)
		SELECT scl.wAgentCodeIn,
			(CASE WHEN scl.wIsTelbRolling = 'Y' THEN 'CUR_TELB_POINT' ELSE 'CURRENT_POINT' END),
			lc.wLocationGrp,
			scl.wCurr,
			SUM(scl.wDrinkShareOrg),
			SUM(scl.wDrinkNonShareOrg)
		FROM #sCommListDtl scl
		INNER JOIN #sLocCompList lc
			ON lc.wCompNo = scl.wCompNo
				AND lc.wCageCodeIn = scl.wCageCodeIn
		WHERE ROUND(scl.wDrinkShareOrg + scl.wDrinkNonShareOrg, 0, 1) > 0
		GROUP BY (CASE WHEN scl.wIsTelbRolling = 'Y' THEN 'CUR_TELB_POINT' ELSE 'CURRENT_POINT' END),
			lc.wLocationGrp,
			scl.wCurr,
			scl.wAgentCodeIn;

		-- BF_POINT,  MTHINT_POINT, BF_TELB_POINT
		WITH cteAllBFTran AS
		(
			SELECT
				ebt.RowID, ebt.wPointType, ebt.wCurrCode, ebt.wInAmt, ebt.wTotSetAmt, ebt.wPeriodCodeIn, ebt.wPeriodCodeIn_Process, ebt.wCompNo, ebt.wCageCodeIn, ebt.wAgentCodeIn, ebt.wActionType,
				ebt.wItemGrp, ebt.wStatus, ebt.wExpirePeriod
			FROM dbo.eBFTran AS ebt
			UNION ALL
			SELECT
				vbt.RowID, vbt.wPointType, vbt.wCurrCode, vbt.wInAmt, vbt.wTotSetAmt, vbt.wPeriodCodeIn, vbt.wPeriodCodeIn_Process, vbt.wCompNo, vbt.wCageCodeIn, vbt.wAgentCodeIn, vbt.wActionType,
				vbt.wItemGrp, vbt.wStatus, vbt.wExpirePeriod
			FROM arch.vwBFTran AS vbt WHERE @sUseArch = 'Y'
		)
		INSERT INTO #rtnTable (wAgentCodeIn, wType, wLocationGrp, wCurrCode, wAmount_Share, wAmount_NonShare)
		SELECT
			e.wAgentCodeIn, (CASE
							WHEN ISNULL(e.wPointType, '') = 'MTHINT_POINT' THEN 'MTHINT_POINT'
							WHEN ISNULL(e.wPointType, '') = 'TELEBET_POINT' THEN 'BF_TELB_POINT'
							ELSE 'BF_POINT'
						END
						) AS wType, lc.wLocationGrp, e.wCurrCode,
			SUM((CASE WHEN lc.wDrinkGrp = 0 THEN ISNULL(e.wInAmt, 0) - ISNULL(e.wTotSetAmt, 0)ELSE 0 END)) AS wBFDrinkShare,
			SUM((CASE WHEN lc.wDrinkGrp = 1 THEN ISNULL(e.wInAmt, 0) - ISNULL(e.wTotSetAmt, 0)ELSE 0 END)) AS wBFDrinkNonShare
		FROM cteAllBFTran e
		INNER JOIN dbo.mSettlePeriod m ON m.wPeriodCodeIn = e.wPeriodCodeIn
		INNER JOIN dbo.mSettlePeriod m2 ON m2.wPeriodCodeIn = e.wPeriodCodeIn_Process
		INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
								AND lc.wCageCodeIn = e.wCageCodeIn
		INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = e.wAgentCodeIn
		WHERE (   m.wYear < @sYear
				OR (	m.wYear = @sYear
					AND m.wMonth <= @sMonth
			)
			)
			AND (	  m2.wYear < @sYear
					OR (   m2.wYear = @sYear
						AND m2.wMonth <= @sMonth
				)
				)
			AND e.wActionType = ''
			AND e.wItemGrp = 'DRINK'
			AND e.wStatus = 'O'
			AND e.wExpirePeriod >= @sYear + @sMonth
			AND (	  e.wAgentCodeIn = @pAgentCodeIn
					OR @pAgentCodeIn = ''
				)
		GROUP BY (CASE
					WHEN ISNULL(e.wPointType, '') = 'MTHINT_POINT' THEN 'MTHINT_POINT'
					WHEN ISNULL(e.wPointType, '') = 'TELEBET_POINT' THEN 'BF_TELB_POINT'
					ELSE 'BF_POINT'
				END
				), lc.wLocationGrp, e.wCurrCode, e.wAgentCodeIn

	   -- Get Free Expense
	   ;WITH cteAllExpTran AS
	   (
		  SELECT
			 eet.wCurCode, eet.wAmount, eet.wCompNo, eet.wDeductType, eet.wAgentCodeIn, eet.wCageCodeIn, eet.wPeriodCodeIn
		  FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT
			 vet.wCurCode, vet.wAmount, vet.wCompNo, vet.wDeductType, vet.wAgentCodeIn, vet.wCageCodeIn, vet.wPeriodCodeIn
		  FROM arch.vwExpTran AS vet WHERE @sUseArch = 'Y'
	   )
	   INSERT INTO #rtnTable (wAgentCodeIn, wType, wLocationGrp, wCurrCode, wAmount_Share, wAmount_NonShare)
	   SELECT
		  eet.wAgentCodeIn, 'FREE_POINT', mc.wLocationGrp, eet.wCurCode, SUM(CASE WHEN (mc.wDrinkGrp = 0) THEN eet.wAmount * -1 ELSE 0 END),
		  SUM(CASE WHEN (mc.wDrinkGrp = 1) THEN eet.wAmount * -1 ELSE 0 END)
	   FROM dbo.mSettlePeriod msp
	   INNER JOIN cteAllExpTran eet ON eet.wCompNo = msp.wCompNo
								AND eet.wPeriodCodeIn = msp.wPeriodCodeIn
	   INNER JOIN #sLocCompList mc ON mc.wCompNo = eet.wCompNo
							    AND mc.wCageCodeIn = eet.wCageCodeIn
	   WHERE msp.wYear = @sYear
		    AND msp.wMonth = @sMonth
		    AND ISNULL(eet.wDeductType, '') != 'X'
		    AND (	  eet.wAgentCodeIn = @pAgentCodeIn
				  OR @pAgentCodeIn = ''
			   )
		    AND eet.wAmount < 0
	   GROUP BY mc.wLocationGrp, eet.wCurCode, eet.wAgentCodeIn;

	   -----------------------------------------------------------------------------------------------
	   -- BF Expense
	   WITH cteAllBFTran AS
	   (
		  SELECT
			 ebt.RowID, ebt.wCurrCode, ebt.wInAmt, ebt.wTotSetAmt, ebt.wCompNo, ebt.wCageCodeIn, ebt.wPeriodCodeIn, ebt.wAgentCodeIn, ebt.wActionType, ebt.wItemGrp, ebt.wStatus, ebt.wExpGroup
		  FROM dbo.eBFTran AS ebt
		  UNION ALL
		  SELECT
			 vbt.RowID, vbt.wCurrCode, vbt.wInAmt, vbt.wTotSetAmt, vbt.wCompNo, vbt.wCageCodeIn, vbt.wPeriodCodeIn, vbt.wAgentCodeIn, vbt.wActionType, vbt.wItemGrp, vbt.wStatus, vbt.wExpGroup
		  FROM arch.vwBFTran AS vbt
	   )
	   INSERT INTO #rtnTable (wAgentCodeIn, wType, wLocationGrp, wCurrCode, wAmount_Share, wAmount_NonShare)
	   SELECT
		  ebt.wAgentCodeIn, CASE WHEN (ebt.wExpGroup = 'UO') THEN 'BF_EXP_CARD' ELSE 'BF_EXP' END, mc.wLocationGrp, ebt.wCurrCode,
		  SUM(CASE WHEN (mc.wDrinkGrp = 0) THEN ebt.wInAmt - ISNULL(ebt.wTotSetAmt, 0)ELSE 0 END),
		  SUM(CASE WHEN (mc.wDrinkGrp = 1) THEN ebt.wInAmt - ISNULL(ebt.wTotSetAmt, 0)ELSE 0 END)
	   FROM cteAllBFTran ebt
	   INNER JOIN #sLocCompList mc ON mc.wCompNo = ebt.wCompNo
							    AND mc.wCageCodeIn = ebt.wCageCodeIn
	   INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
	   WHERE (   msp.wYear < @sYear
			   OR (	msp.wYear = @sYear
					AND msp.wMonth <= @sMonth
			)
		    )
		    AND (	  ebt.wAgentCodeIn = @pAgentCodeIn
				  OR @pAgentCodeIn = ''
			   )
		    AND ebt.wActionType = ''
		    AND ebt.wItemGrp = 'BFEXP'
		    AND ebt.wStatus = 'O'
	   GROUP BY mc.wLocationGrp, ebt.wCurrCode, ebt.wAgentCodeIn;

	   -- Current Expense
	   INSERT INTO #rtnTable (wAgentCodeIn, wType, wLocationGrp, wCurrCode, wAmount_Share, wAmount_NonShare)
	   SELECT
		  eet.wAgentCodeIn, (CASE WHEN (eet.wExpGroup = 'UO') THEN 'CUR_EXP_CARD' ELSE 'CUR_EXP' END), mc.wLocationGrp, eet.wCurCode,
		  SUM(CASE WHEN (mc.wDrinkGrp = 0) THEN eet.wAmount ELSE 0 END), SUM(CASE WHEN (mc.wDrinkGrp = 1) THEN eet.wAmount ELSE 0 END)
	   FROM dbo.mSettlePeriod msp
	   INNER JOIN dbo.eExpTran eet ON eet.wCompNo = msp.wCompNo
							    AND eet.wPeriodCodeIn = msp.wPeriodCodeIn
	   INNER JOIN #sLocCompList mc ON mc.wCompNo = eet.wCompNo
							    AND mc.wCageCodeIn = eet.wCageCodeIn
	   WHERE msp.wYear = @sYear
		    AND msp.wMonth = @sMonth
		    AND ISNULL(eet.wDeductType, '') != 'X'
		    AND (	  eet.wAgentCodeIn = @pAgentCodeIn
				  OR @pAgentCodeIn = ''
			   )
		    AND eet.wAmount > 0
	   GROUP BY (CASE WHEN (eet.wExpGroup = 'UO') THEN 'CUR_EXP_CARD' ELSE 'CUR_EXP' END), mc.wLocationGrp, eet.wCurCode, eet.wAgentCodeIn

	   -- B分消費 (From eBPlayTranSettle)
	   ;
	   WITH cteAllBPlayTranSettle AS
	   (
		  SELECT
			 ebpts.RowID, ebpts.wCompNo, ebpts.wBPlayAgentCodeIn, ebpts.wSettleCurrCode, ebpts.wSettleDrink, ebpts.wType, ebpts.wRollTranYearMth, ebpts.wSettleInstantTranNo
		  FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT
			 vbpts.RowID, vbpts.wCompNo, vbpts.wBPlayAgentCodeIn, vbpts.wSettleCurrCode, vbpts.wSettleDrink, vbpts.wType, vbpts.wRollTranYearMth, vbpts.wSettleInstantTranNo
		  FROM arch.vwBPlayTranSettle AS vbpts WHERE @sUseArch = 'Y'
	   ),   ctcBPointExpList AS
	   (
		  SELECT
			 ebpts.wCompNo, ebpts.wBPlayAgentCodeIn, ebpts.wSettleCurrCode, SUM(ebpts.wSettleDrink) AS wSettleDrink
		  FROM cteAllBPlayTranSettle ebpts
		  WHERE ebpts.wType = 'POINTPAY'
			   AND ebpts.wRollTranYearMth = @pYearMth
			   AND (	 @pAgentCodeIn = ''
					 OR ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
				  )
			   AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
		  GROUP BY ebpts.wCompNo, ebpts.wBPlayAgentCodeIn, ebpts.wSettleCurrCode
	   )
	   INSERT INTO #rtnTable (wAgentCodeIn, wType, wLocationGrp, wCurrCode, wAmount_Share, wAmount_NonShare)
	   SELECT
		  ebpts.wBPlayAgentCodeIn, 'BPOINT_EXP', mc.wLocationGrp, ebpts.wSettleCurrCode,
		  SUM(CASE WHEN (mc.wDrinkGrp = 0) THEN ebpts.wSettleDrink ELSE 0 END), SUM(CASE WHEN (mc.wDrinkGrp = 1) THEN ebpts.wSettleDrink ELSE 0 END)
	   FROM ctcBPointExpList ebpts
	   INNER JOIN dbo.mCompany mc ON mc.wCompNo = ebpts.wCompNo
	   INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
	   GROUP BY mc.wLocationGrp, ebpts.wSettleCurrCode, ebpts.wBPlayAgentCodeIn;

	   -- 負積分 (From #sCommList)
	   INSERT INTO #rtnTable (wAgentCodeIn, wType, wLocationGrp, wCurrCode, wAmount_Share, wAmount_NonShare)
	   SELECT
		  e.wAgentCodeIn, 'NEGPOINT_EXP', lc.wLocationGrp, e.wCurr, SUM(CASE WHEN (lc.wDrinkGrp = 0) THEN e.wDrinkShareOrg ELSE 0 END),
		  SUM(CASE WHEN (lc.wDrinkGrp = 0) THEN e.wDrinkNonShareOrg ELSE 0 END)
	   FROM #sCommListDtl e
	   INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
							    AND lc.wCageCodeIn = e.wCageCodeIn
	   WHERE (e.wDrinkShareOrg + e.wDrinkNonShareOrg) < 0
	   GROUP BY lc.wLocationGrp, e.wCurr, e.wAgentCodeIn;
	   */
    END;
    ELSE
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
		  FROM arch.vwSettleTranDtlSum AS vstds WITH (NOLOCK) WHERE @sUseArchSettleTran = 'Y'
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
    END;


    ----------------------------------------------------------------------------
    --PRINT '#8:' + convert(varchar(30), getdate(),121)
    -- Return Table list
    SELECT
	   ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, r.wType, r.wLocationGrp, r.wCurrCode, r.wAmount_Share, r.wAmount_NonShare
    FROM #rtnTable r
    INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = r.wAgentCodeIn
    ORDER BY wAgentCodeIn, wType, r.wLocationGrp, r.wCurrCode;

    ----------------------------------------------------------------------------

    IF OBJECT_ID('tempdb..#sIOUBonus') IS NOT NULL
	   DROP TABLE #sIOUBonus;
    IF OBJECT_ID('tempdb..#sRollList_Bonus') IS NOT NULL
	   DROP TABLE #sRollList_Bonus;
    IF OBJECT_ID('tempdb..#sRollList_Temp') IS NOT NULL
	   DROP TABLE #sRollList_Temp;
    IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
	   DROP TABLE #sRollList;
    IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
	   DROP TABLE #sCommListDtl;
    IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
	   DROP TABLE #sSettleCurrList;
    IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
	   DROP TABLE #sRateList;
    IF OBJECT_ID('tempdb..#sAgentSettleLevelList') IS NOT NULL
	   DROP TABLE #sAgentSettleLevelList;
    IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
	   DROP TABLE #sLocCompList;
    IF OBJECT_ID('tempdb..#sExcludeRollingCurr') IS NOT NULL
	   DROP TABLE #sExcludeRollingCurr;
    IF OBJECT_ID('tempdb..#rtnTable') IS NOT NULL
	   DROP TABLE #rtnTable;
END;
GO
