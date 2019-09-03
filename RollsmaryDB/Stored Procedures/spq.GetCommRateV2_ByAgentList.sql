SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCommRateV2_ByAgentList]
(
	/*
		DECLARE @sYearMth VARCHAR(6), @sAgentListXML XML
		SET @sYearMth = '201810'
		SELECT @sAgentListXML = (SELECT '1000010180' AS wAgentCodeIn
								 FOR XML RAW('Record'), ROOT('DataSet'));		
		
		EXEC [spq].[GetCommRateV2_ByAgentList] @sYearMth,@sAgentListXML

		***要1齊改的SP***
		***
		[dbo].[fnGetCommRate_Settlement] 係1樣, 要1齊改（沒有特批佣金差額)
		[spq].[GetCommRateV2_Settlement] 系1樣，要1齊改 (有特批佣金差額)
		[spq].[GetCommRateV2_ByAgentList] 系1樣，要1齊改 (有特批佣金差額，用於查某些Agent)
		***


		Remark:參考sp：spq.GetCommRateV2_Settlement,改為只獲取Agent List的佣金差
	*/
    @pYearMth VARCHAR(6),
    @pAgentListXML XML
)
AS
BEGIN
	SET NOCOUNT ON

    CREATE TABLE #sAgentList
    (
    	wAgentCodeIn varchar(14)
    );	

    CREATE TABLE #sSettleItemSet_Fn
    (
		[RowID] [bigint] NOT NULL,
		[wItemSetCodeIn] [varchar](14)  NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14)  NOT NULL,
		[wPeriodCodeIn] [varchar](14)  NOT NULL,
		[wPlayType] [varchar](10) NULL,
		[wChipCode] [varchar](10) NULL,
		[wCurrCode] [varchar](3) NULL,		
		[wSettleType] [varchar](10)  NOT NULL,
		[wType] [varchar](5) NULL,
		[wAgentCodeIn] [varchar](14) NULL,
		[wCompCodeIn] [varchar](14)  NULL,
		[wAgentCodeIn01] [varchar](14)  NULL,
		[wAgentCodeIn02] [varchar](14)  NULL,
		[wAgentCodeIn03] [varchar](14)  NULL,
		[wAgentCodeIn04] [varchar](14)  NULL,
		[wAgentCodeIn05] [varchar](14)  NULL,
		[wAgentCodeIn06] [varchar](14)  NULL,
		[wAgentCodeIn07] [varchar](14)  NULL,
		[wAgentCodeIn08] [varchar](14)  NULL,
		[wAgentCodeIn09] [varchar](14)  NULL,
		[wAgentCodeIn10] [varchar](14)  NULL,
		[wIntroducerCodeIn01] [varchar](14)  NULL,
		[wIntroducerCodeIn02] [varchar](14)  NULL,
		[wRollTypeCode] [varchar](10)  NULL,
		[wCompCommRate] NUMERIC(18,6) NULL,
		[wCommRate01] NUMERIC(18,6) NULL,
		[wCommRate02] NUMERIC(18,6) NULL,
		[wCommRate03] NUMERIC(18,6) NULL,
		[wCommRate04] NUMERIC(18,6) NULL,
		[wCommRate05] NUMERIC(18,6) NULL,
		[wCommRate06] NUMERIC(18,6) NULL,
		[wCommRate07] NUMERIC(18,6) NULL,
		[wCommRate08] NUMERIC(18,6) NULL,
		[wCommRate09] NUMERIC(18,6) NULL,
		[wCommRate10] NUMERIC(18,6) NULL,
		[wIntroCommRate01] NUMERIC(18,6) NULL,
		[wIntroCommRate02] NUMERIC(18,6) NULL,
		[wCompDrinkRate] NUMERIC(18,6) NULL,
		[wDrinkRate01] NUMERIC(18,6) NULL,
		[wDrinkRate02] NUMERIC(18,6) NULL,
		[wDrinkRate03] NUMERIC(18,6) NULL,
		[wDrinkRate04] NUMERIC(18,6) NULL,
		[wDrinkRate05] NUMERIC(18,6) NULL,
		[wDrinkRate06] NUMERIC(18,6) NULL,
		[wDrinkRate07] NUMERIC(18,6) NULL,
		[wDrinkRate08] NUMERIC(18,6) NULL,
		[wDrinkRate09] NUMERIC(18,6) NULL,
		[wDrinkRate10] NUMERIC(18,6) NULL,
		[wIntroDrinkRate01] NUMERIC(18,6) NULL,
		[wIntroDrinkRate02] NUMERIC(18,6) NULL,
		[wLineGrp] nvarchar(10)  NULL,
		[wStatus] varchar(10)  NULL,
		[wRewardsCodeIn01] [varchar](14)  NULL,
		[wRewardsCommRate01] NUMERIC(18,6) NULL,
		[wRewardsDrinkRate01] NUMERIC(18,6) NULL
	);
	CREATE TABLE #sRateList_Fn
    (
		wKey  INT IDENTITY(1,1),--2018-10-05
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wPlayType varchar(10) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,			
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1) DEFAULT 'N',
		wStatus VARCHAR(1) DEFAULT 'O',
		wLevel INT,--2018-10-05用于算佣差
		wDiffRate NUMERIC(18,6) default 0 --2018-10-05
    );

	CREATE TABLE #sRateList_Fn_filter
    (
		wKey int ,--2018-10-05
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wPlayType varchar(10) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,			
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1) DEFAULT 'N',
		wStatus VARCHAR(1) DEFAULT 'O',
		wLevel INT,--2018-10-05用于算佣差
		wDiffRate NUMERIC(18,6) default 0 --2018-10-05
    );


	CREATE TABLE #sAgentDefaultRateList
	(
		wIndex  INT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14),
		wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,	
		wChipCode VARCHAR(10) NULL,
		wPlayType VARCHAR(10) NULL,
		wCommRate NUMERIC(18,6) default 0
	);

	CREATE TABLE #sRateList_AgentList(
		wIndex INT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14)
	)

	/* For edmx
	DECLARE @sRateList Table
    (
    	wCompNo int,
    	wRollTypeCode nvarchar(10) NULL,
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0
    );
	Select wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate
		from @sRateList;return;
	*/
		
	--------------------------------------------------------------------------------------
	DECLARE @sBase INT, @sYear VARCHAR(4), @sMonth VARCHAR(2), @sDocHandle INT
	SET @sBase = 10000;
	SET @sYear = LEFT(@pYearMth, 4)
	SET @sMonth = RIGHT(@pYearMth, 2)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML

	INSERT INTO #sAgentList (wAgentCodeIn)
	SELECT
	    wAgentCodeIn
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn VARCHAR(14)
	)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleItemSet VARCHAR(1),
			@sUseArcheSettleItemSetLevel VARCHAR(1);

	SET @sTable = 'eSettleItemSet';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSet OUTPUT;

	SET @sTable = 'eSettleItemSetLevel';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSetLevel OUTPUT;

    --------------------------------------------------------------------------------------
	-- Get All Level Setting
	;WITH cteAllSettleItemSetLevel AS (
		SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM dbo.eSettleItemSetLevel AS esisl
		UNION ALL
		SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM arch.vwSettleItemSetLevel AS vsisl WHERE @sUseArcheSettleItemSetLevel = 'Y'
	),
	TmpAgentList as (
		Select s.wAgentCodeIn 
		FROM cteAllSettleItemSetLevel s
		INNER JOIN #sAgentList sal ON sal.wAgentCodeIn = s.wAgentCodeIn
		Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
		Group by s.wAgentCodeIn
	),
	cteAllSettleItemSet AS (
		SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02,
				wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, esis.wRewardsCodeIn01, esis.wRewardsCommRate01, esis.wRewardsDrinkRate01
		FROM dbo.eSettleItemSet AS esis
		UNION ALL
		SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02,
				wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
		FROM arch.vwSettleItemSet AS vsis WHERE @sUseArcheSettleItemSet = 'Y'
	)
	INSERT INTO #sSettleItemSet_Fn
	SELECT v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wCageCodeIn, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
			v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, 
			v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
			v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
			v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
			v.wCommRate08, v.wCommRate09, v.wCommRate10, 
			v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
			v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
			v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
			v.wIntroDrinkRate01, v.wIntroDrinkRate02,
			v.wLineGrp, v.wStatus, v.wRewardsCodeIn01, v.wRewardsCommRate01, v.wRewardsDrinkRate01
	FROM TmpAgentList AS r
		inner Join cteAllSettleItemSet v ON v.wAgentCodeIn = r.wAgentCodeIn
	WHERE v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth = '' or v.wExpireYearMth>= @pYearMth)
	-----------------------------------------------------------------------------------------------------------------------------------------


	--- Set all Rate Setting to zero if Status is 'O'
	Update #sSettleItemSet_Fn Set 
		wCompCommRate=0, 
		wCommRate01=0, wCommRate02=0, wCommRate03=0, wCommRate04=0, wCommRate05=0, wCommRate06=0, wCommRate07=0, wCommRate08=0, wCommRate09=0, wCommRate10=0,   
		wIntroCommRate01=0, wIntroCommRate02=0,
		wCompDrinkRate=0, 
		wDrinkRate01=0, wDrinkRate02=0, wDrinkRate03=0, wDrinkRate04=0, wDrinkRate05=0, wDrinkRate06=0, wDrinkRate07=0, wDrinkRate08=0, wDrinkRate09=0, wDrinkRate10=0,  
		wIntroDrinkRate01=0, wIntroDrinkRate02=0, wRewardsCommRate01=0, wRewardsDrinkRate01=0
	Where wStatus='O'
    
	------------------------------------------------------------------------------------------------------
	-- Level 0
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wCompCodeIn, isnull(wCompCommRate,0)/@sBase, isnull(wCompDrinkRate,0)/@sBase, 'N', wStatus,-10,0
			From #sSettleItemSet_Fn Where wCompCodeIn != '' --And (wCompCommRate <> 0  or wCompDrinkRate <>0)
	-- Level 1
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn01, isnull(wCommRate01,0)/@sBase, isnull(wDrinkRate01,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn01 THEN 14 ELSE 12 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn01 != '' --And (wCommRate01 <> 0  or wDrinkRate01 <>0)
	-- Level 2
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn02, isnull(wCommRate02,0)/@sBase, isnull(wDrinkRate02,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn02 THEN 14 ELSE 11 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn02 != '' --And (wCommRate02 <> 0  or wDrinkRate02 <>0)
	-- Level 3
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn03, isnull(wCommRate03,0)/@sBase, isnull(wDrinkRate03,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn03 THEN 14 ELSE 10 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn03 != '' --And (wCommRate03 <> 0  or wDrinkRate03 <>0)
	-- Level 4
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn04, isnull(wCommRate04,0)/@sBase, isnull(wDrinkRate04,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn04 THEN 14 ELSE 9 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn04 != '' --And (wCommRate04 <> 0  or wDrinkRate04 <>0)
	-- Level 5
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn05, isnull(wCommRate05,0)/@sBase, isnull(wDrinkRate05,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn05 THEN 14 ELSE 8 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn05 != '' --And (wCommRate05 <> 0  or wDrinkRate05 <>0)
	-- Level 6
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn06, isnull(wCommRate06,0)/@sBase, isnull(wDrinkRate06,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn06 THEN 14 ELSE 7 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn06 != '' --And (wCommRate06 <> 0  or wDrinkRate06 <>0)
	-- Level 7
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn07, isnull(wCommRate07,0)/@sBase, isnull(wDrinkRate07,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn07 THEN 14 ELSE 6 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn07 != '' --And (wCommRate07 <> 0  or wDrinkRate07 <>0)
	-- Level 8
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn08, isnull(wCommRate08,0)/@sBase, isnull(wDrinkRate08,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn08 THEN 14 ELSE 5 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn08 != ''
	-- Level 9
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn09, isnull(wCommRate09,0)/@sBase, isnull(wDrinkRate09,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn09 THEN 14 ELSE 4 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn09 != ''
	-- Level 10
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn10, isnull(wCommRate10,0)/@sBase, isnull(wDrinkRate10,0)/@sBase, 'N', wStatus,CASE WHEN wAgentCodeIn = wAgentCodeIn10 THEN 14 ELSE 3 END,0
			From #sSettleItemSet_Fn Where wAgentCodeIn10 != ''
	-- Introducer 01
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn01, isnull(wIntroCommRate01,0)/@sBase, isnull(wIntroDrinkRate01,0)/@sBase, 'N', wStatus,2,0
			From #sSettleItemSet_Fn Where wIntroducerCodeIn01 != '' --And (wIntroCommRate01 <> 0  or wIntroDrinkRate01 <>0)
	-- Introducer 02
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn02, isnull(wIntroCommRate02,0)/@sBase, isnull(wIntroDrinkRate02,0)/@sBase, 'N', wStatus,1,0
			From #sSettleItemSet_Fn Where wIntroducerCodeIn02 != '' --And (wIntroCommRate02 <> 0  or wIntroDrinkRate02 <>0)
	-- Rewards 01
	Insert into #sRateList_Fn
		select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wRewardsCodeIn01, isnull(wRewardsCommRate01,0)/@sBase, isnull(wRewardsDrinkRate01,0)/@sBase, 'Y', wStatus,-10,0
			From #sSettleItemSet_Fn Where wRewardsCodeIn01 != '' And (isnull(wRewardsCommRate01,0) <> 0  or isnull(wRewardsDrinkRate01,0) <>0)
	---
	------------------------------------------------------------------------------------------------------
	-- Update #sRateList_Fn set wCommRate = (isnull(wCommRate,0)/@sBase), wDrinkRate = (isnull(wDrinkRate,0)/@sBase)
	Delete srlf
	FROM #sRateList_Fn srlf
	LEFT JOIN #sAgentList sal ON sal.wAgentCodeIn = srlf.wAgentCodeIn
	WHERE sal.wAgentCodeIn IS NULL OR 
		  srlf.wAgentCodeIn <> srlf.wLvlAgentCodeIn
	---	
	
	UPDATE fn
	SET wPlayType = '',
		wChipCode = '',
		wCurrCode = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurrCode ELSE '' END
	FROM #sRateList_Fn fn
	INNER JOIN dbo.mCompany mc
		ON fn.wCompNo = mc.wCompNo
	WHERE wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01')


	DELETE
	FROM #sRateList_Fn  WHERE wCompNo IN (SELECT wCompNo FROM  dbo.mCompany WHERE wLocationGrp IN ('philip01','philip02','viet01','camb01'))
	AND ISNULL(wPlayType,'') = ''
	--WHERE wLocationGrp = 'mac01'

	--2018-10-05 处理佣差
	DECLARE @sEndDateStr VARCHAR(8)--, @pYearMth VARCHAR(6) = '201809'--, @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

	SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
		FROM mSettlePeriod 
		 WHERE wCompNo=95 AND wCageCodeIn = '9500000001' And wYear + wMonth = @pYearMth


	;WITH cteSettleItemSet AS (
	 SELECT 
			esis.wCompNo,
			esis.wCageCodeIn,
			esis.wCurrCode,
			esis.wRollTypeCode,
			--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
			esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,
			esis.wCommRate10
		FROM dbo.eSettleItemSet esis
		WHERE esis.wType = 'D'
			AND esis.wExpireYearMth = ''
			AND esis.wLineGrp = ''
			AND esis.wRollTypeCode <> 'C'
	),cteHasCapital AS( --2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
	 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
       FROM dbo.eCreditTran e
       INNER JOIN (
              SELECT wAgentCodeIn,
                     e.wCurrCode,
                     max(wCurDateTime) AS wInputDateTime
              FROM dbo.eCreditTran e
              WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
              GROUP BY wAgentCodeIn,
                     e.wCurrCode
              ) c
              ON e.wAgentCodeIn = c.wAgentCodeIn
                     AND e.wCurrCode = c.wCurrCode
                     AND e.wCurDateTime = c.wInputDateTime
       WHERE (
                     e.wCapitalAmt > 0
                     OR e.wForeignCapitalAmt > 0
                     )
              AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
       GROUP BY e.wAgentCodeIn
	),
	cteFilter AS(
		SELECT esis.wAgentCodeIn,
			esis.wCompNo,
           esis.wCageCodeIn,
		   esis.wRollTypeCode,
			CASE WHEN wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01') AND wLocationGrp <> 'mac01' THEN '' ELSE  esis.wCurrCode END AS wCurrCode,
			CASE WHEN wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01') THEN '' ELSE esis.wChipCode END AS wChipCode,
		  	ISNULL(esis.wPlayType,'') AS wPlayType,
           (CASE WHEN hcpt.wAgentCodeInCapital IS NOT NULL THEN csis.wShareCommRate ELSE csis.wCommRate10 END)/@sBase AS wCommRate,
		   ISNULL(esis.wCommRate01,0) +  ISNULL(esis.wCommRate02,0) +  ISNULL(esis.wCommRate03,0) +  ISNULL(esis.wCommRate04,0) +  ISNULL(esis.wCommRate05,0) +  
			ISNULL(esis.wCommRate06,0) +  ISNULL(esis.wCommRate07,0) +  ISNULL(esis.wCommRate08,0) +  ISNULL(esis.wCommRate09,0) +  ISNULL(esis.wCommRate10,0) +  ISNULL(esis.wIntroCommRate01,0) +  ISNULL(esis.wIntroCommRate02,0)  AS wLineCommRate
		FROM #sSettleItemSet_Fn AS esis
		LEFT JOIN cteSettleItemSet csis --為了處理原有貨幣的,后來刪除了,所以改為LEFT JOIN
			ON esis.wCompNo = csis.wCompNo
				AND esis.wCageCodeIn = csis.wCageCodeIn
				AND esis.wRollTypeCode = csis.wRollTypeCode
				AND esis.wCurrCode = csis.wCurrCode
		LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
		  ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
		INNER JOIN dbo.mCompany mc
			ON esis.wCompNo = mc.wCompNo
	  WHERE  esis.wRollTypeCode <> 'C'
			AND esis.wType = 'I'
			AND esis.wStatus = 'C'
			AND esis.wRollTypeCode IN ('I','CI','S') 		
	)
	INSERT INTO  #sAgentDefaultRateList ( wAgentCodeIn,
	                                     wCompNo,
	                                     wCageCodeIn,
	                                     wRollTypeCode,
	                                     wCurrCode,
	                                     wChipCode,
	                                     wPlayType,
	                                     wCommRate )
					SELECT f.wAgentCodeIn,
                           f.wCompNo,
                           f.wCageCodeIn,
                           f.wRollTypeCode,
                           f.wCurrCode,
                           f.wChipCode,
                           f.wPlayType,
                           f.wCommRate
					  FROM cteFilter f
					  WHERE wLineCommRate > wCommRate
					  

--Loop Agent Default & 算佣差
   DECLARE @sLoop INT ,
			@sRunRecord INT,
			@sKey INT,
			@sLevel int;
   DECLARE @sAgentCodeIn VARCHAR(14),
			@sCompNo INT,
			@sCageCodeIn  VARCHAR(14),
			@sRollTypeCode VARCHAR(10),
			@sPlayType VARCHAR(10),
			@sChipCode VARCHAR(10),
			@sCurrCode VARCHAR(3),
			@sDefaultCommRate  DECIMAL(18,6),
			@sSubCommRate  DECIMAL(18,6);


   SELECT @sLoop = 1, @sRunRecord = COUNT(1) FROM #sAgentDefaultRateList;
  -- SELECT @sRunRecord , COUNT(1) FROM #sRateList_Fn;
   INSERT INTO #sRateList_Fn_filter ( wKey,wCompNo,
                                      wCageCodeIn,
                                      wRollTypeCode,
                                      wPlayType,
                                      wChipCode,
                                      wCurrCode,
                                      wAgentCodeIn,
                                      wLvlAgentCodeIn,
                                      wCommRate,
                                      wDrinkRate,
                                      wIsRewards,
                                      wStatus,
                                      wLevel,
                                      wDiffRate )
							SELECT	f.wKey,f.wCompNo,
								f.wCageCodeIn,
								f.wRollTypeCode,
								wPlayType,
								wChipCode,
								f.wCurrCode,
								f.wAgentCodeIn,
								f.wLvlAgentCodeIn,
								wCommRate,
								wDrinkRate,
								wIsRewards,
								f.wStatus,
								f.wLevel,
								wDiffRate 
							FROM #sRateList_Fn AS f
							INNER JOIN	dbo.mAgent ma ON f.wAgentCodeIn = ma.wAgentCodeIn
							 WHERE wCommRate <> 0 AND wIsRewards = 'N' AND   ma.wLineGrp NOT IN ('C','G','M','K')
   --demo
  -- SET @sRunRecord = 10
   --SELECT TOP 10 * FROM #sAgentDefaultRateList
   declare @sLastRunTime AS datetime2 = dbo.fnUTC8Now();
   WHILE @sLoop <= @sRunRecord
   BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn,
				@sCompNo = wCompNo,
				@sCageCodeIn = wCageCodeIn,
				@sRollTypeCode = wRollTypeCode,
				@sPlayType = wPlayType,
				@sChipCode = wChipCode,
				@sCurrCode = wCurrCode,
				@sDefaultCommRate = wCommRate
			FROM #sAgentDefaultRateList
			WHERE wIndex  = @sLoop;
	     SET @sLevel = 15;
		 WHILE @sLevel >= 0
		 BEGIN
			SET @sKey = NULL;
			 SELECT TOP 1 @sKey = r.wKey, @sSubCommRate = r.wCommRate,@sLevel = r.wLevel
				FROM #sRateList_Fn_filter AS r
				WHERE r.wAgentCodeIn = @sAgentCodeIn AND r.wCompNo = @sCompNo AND r.wCageCodeIn = @sCageCodeIn AND r.wRollTypeCode = @sRollTypeCode AND r.wPlayType = @sPlayType
					AND r.wChipCode = @sChipCode AND r.wCurrCode = @sCurrCode AND 
					r.wLevel < @sLevel AND r.wCommRate <> 0 AND r.wLevel >=0
					ORDER BY r.wLevel desc;
               
			  -- SELECT @sLevel,@sKey, * FROM #sRateList_Fn AS r WHERE r.wAgentCodeIn = @sAgentCodeIn AND r.wCompNo = @sCompNo AND r.wCageCodeIn = @sCageCodeIn AND r.wRollTypeCode = @sRollTypeCode AND r.wPlayType = @sPlayType
					--AND r.wChipCode = @sChipCode AND r.wCurrCode = @sCurrCode ;

			  UPDATE r
				SET r.wDiffRate = CASE WHEN wCommRate > IIF(@sDefaultCommRate < 0, 0,@sDefaultCommRate) THEN  wCommRate - IIF(@sDefaultCommRate < 0, 0,@sDefaultCommRate) ELSE 0 END 
				FROM #sRateList_Fn_filter AS r
				WHERE wKey = @sKey AND r.wLevel >=0

				SET @sDefaultCommRate = @sDefaultCommRate - @sSubCommRate;

			 
				IF ISNULL(@sLevel,0) = 0  OR @sKey IS NULL
				BEGIN	
					SET @sLevel = -1
				END	


		END
		SET @sLoop = @sLoop + 1;
   END

   UPDATE r
	   SET r.wDiffRate =  f.wDiffRate
	  FROM #sRateList_Fn AS r
	  INNER JOIN #sRateList_Fn_filter AS f ON r.wKey = f.wKey
	  WHERE r.wIsRewards = 'N'
 
	--// OP#20069 股東組佣金食津設定表   ---------------
	IF EXISTS(SELECT 1 FROM #sRateList_Fn)
	BEGIN
		DECLARE @sShareCommSet VARCHAR(14) = ''

		INSERT INTO #sRateList_AgentList(wAgentCodeIn)
		SELECT srlf.wAgentCodeIn
		FROM #sRateList_Fn srlf
		GROUP BY srlf.wAgentCodeIn

		SELECT @sLoop = 1, @sRunRecord = COUNT(1) FROM #sRateList_AgentList;
		WHILE @sLoop <= @sRunRecord
		BEGIN
			SET @sShareCommSet = '';
			SET @sAgentCodeIn = '';

			SELECT @sAgentCodeIn = wAgentCodeIn
			FROM #sRateList_AgentList
			WHERE wIndex = @sLoop

			;WITH    cteAgentLevel 
						AS ( SELECT   wAgentCodeIn ,
									mal.wAgentLevel ,
									mal.wLvlAgentCodeIn ,
									mal.wIsShareGrp
							FROM     dbo.mAgentLevel mal WITH ( NOLOCK )
							WHERE    mal.wAgentCodeIn = @sAgentCodeIn
									AND mal.wEffectYearMth <= @pYearMth
									AND ( mal.wExpireYearMth = ''
											OR mal.wExpireYearMth >= @pYearMth
										)
							),
					cteSettleItemDrinkSet
						AS ( SELECT   esids.wAgentCodeIn
							FROM     dbo.eSettleItemDrinkSet esids WITH ( NOLOCK )
									INNER JOIN cteAgentLevel l ON l.wLvlAgentCodeIn = esids.wAgentCodeIn
																	AND esids.wStatus = 'O'
							GROUP BY esids.wAgentCodeIn
							),
					cteSettleItemSet
						AS ( SELECT   l.wAgentCodeIn ,
									l.wLvlAgentCodeIn ,
									CASE WHEN l.wIsShareGrp = 'Y' THEN (100 - l.wAgentLevel) * -1
											ELSE l.wAgentLevel
									END AS wSort
							FROM     cteAgentLevel l
									INNER JOIN cteSettleItemDrinkSet esids ON l.wLvlAgentCodeIn = esids.wAgentCodeIn
							)
				SELECT TOP 1
						@sShareCommSet = wLvlAgentCodeIn
				FROM    cteSettleItemSet
				ORDER BY wSort DESC;

			IF ISNULL(@sShareCommSet, '') <> ''
			BEGIN
				WITH    cteItemDrinkSet
							AS ( SELECT   esids.wCageCodeIn ,
										esids.wCompNo ,
										esids.wCurrCode ,
										esids.wRollTypeCode ,
										esids.wDefaultCommRate ,
										esids.wDefaultPoint
								FROM     dbo.eSettleItemDrinkSet esids WITH ( NOLOCK )
								WHERE    esids.wStatus = 'O'
										AND esids.wAgentCodeIn = @sShareCommSet
								)
					UPDATE  srlf
					SET     srlf.wCommRate = s.wDefaultCommRate / @sBase ,
							srlf.wDrinkRate = s.wDefaultPoint / @sBase
					FROM    #sRateList_Fn srlf
							INNER JOIN cteItemDrinkSet s ON s.wCompNo = srlf.wCompNo
															AND s.wCageCodeIn = srlf.wCageCodeIn
															AND s.wCompNo = srlf.wCompNo
															AND s.wCurrCode = srlf.wCurrCode
															AND s.wRollTypeCode = srlf.wRollTypeCode
					WHERE   srlf.wAgentCodeIn = @sAgentCodeIn
							AND srlf.wStatus = 'O';			
			END;

			SET @sLoop = @sLoop + 1;
		END 
	END
	--//-------------------------------


	Select wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate,wDiffRate, wDrinkRate, wIsRewards
		from #sRateList_Fn 
		--WHERE wDiffRate <> 0

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
	IF OBJECT_ID('tempdb..#sSettleitemset_Fn') IS NOT NULL
		DROP TABLE #sSettleitemset_Fn
	IF OBJECT_ID('tempdb..#sRateList_Fn') IS NOT NULL
		DROP TABLE #sRateList_Fn

	IF OBJECT_ID('tempdb..#sAgentDefaultRateList') IS NOT NULL
		DROP TABLE #sAgentDefaultRateList;
	IF OBJECT_ID('tempdb..#sRateList_Fn_filter') IS NOT NULL
		DROP TABLE #sRateList_Fn_filter;
	IF OBJECT_ID('tempdb..#sRateList_AgentList') IS NOT NULL
		DROP TABLE #sRateList_AgentList;

END




GO
