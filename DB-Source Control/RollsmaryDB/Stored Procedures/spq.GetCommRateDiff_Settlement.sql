SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCommRateDiff_Settlement](
/*
	DECLARE @pXML  XML,--傳XML 進來 <DataSet><Record wCompNo="10" wCageCodeIn="1000000001" wAgentCodeIn="7000037111" wRollTypeCode="CI"/></DataSet>
		 @pYearMth varchar(6) = '201809',
		 @sEndDateStr VARCHAR(8) = '20180931';
 SET @pXML = N'<DataSet><Record wCompNo="10" wCageCodeIn="1000000001" wAgentCodeIn="7000037111" wRollTypeCode="CI"/></DataSet>';
*/
@pXML XML,
@pYearMth varchar(6),
@sEndDateStr VARCHAR(8)
)
AS
BEGIN

	 DECLARE @sDocHandle    INT;

	 EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	 SELECT
           *
       INTO
          #sAgentList_Fn
       FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
       WITH (
            wCompNo INT,wCageCodeIn VARCHAR(14), wAgentCodeIn VARCHAR(14),wRollTypeCode varchar(10)
			);

	--SELECT 'ParamIn',* FROM #sAgentList_Fn;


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


	CREATE TABLE #sRateList_Fn
    (	wKey  INT IDENTITY(1,1),
		wLevel INT,--用于算佣差
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wPlayType varchar(5) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,			
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDiffRate NUMERIC(18,6) default 0,
		wStatus VARCHAR(1) DEFAULT 'O'
    );	

	Declare @sBase int, @sYear varchar(4), @sMonth varchar(2)
	SET @sBase = 10000;
	SET @sYear = LEFT(@pYearMth, 4)
	SET @sMonth = RIGHT(@pYearMth, 2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sUseArcheSettleItemSet VARCHAR(1),
			@sUseArcheSettleItemSetLevel VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 

	SET @sTable = 'eSettleItemSet';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSet OUTPUT;

	SET @sTable = 'eSettleItemSetLevel';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSetLevel OUTPUT;


		--demo start
	 --INSERT INTO #sAgentList_Fn ( wCompNo,
	 --                             wCageCodeIn,
	 --                             wAgentCodeIn,
	 --                             wRollTypeCode )
	 --VALUES ( 10,  -- wCompNo - int
	 --         '1000000001', -- wCageCodeIn - varchar(14)
	 --         '7000037111', -- wAgentCodeIn - varchar(14)
	 --         'CI'  -- wRollTypeCode - varchar(10)
	 --    );


		 WITH cteAllSettleItemSet AS (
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
					wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn, vsis.wRewardsCodeIn01, vsis.wRewardsCommRate01, vsis.wRewardsDrinkRate01
			 FROM arch.vwSettleItemSet AS vsis WHERE @sUseArcheSettleItemSet = 'Y'
		)
		Insert into #sSettleItemSet_Fn
			Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wCageCodeIn, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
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
			From #sAgentList_Fn as r
				inner Join cteAllSettleItemSet v on v.wCompNo = r.wCompNo AND v.wCageCodeIn = r.wCageCodeIn AND v.wRollTypeCode = r.wRollTypeCode And v.wAgentCodeIn = r.wAgentCodeIn				
			Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth) --And v.wStatus='C'	
  
    --demo
	--SELECT '#sSettleItemSet_Fn',*  FROM #sSettleItemSet_Fn;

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
	)
	INSERT INTO  #sAgentDefaultRateList ( wAgentCodeIn,
	                                     wCompNo,
	                                     wCageCodeIn,
	                                     wRollTypeCode,
	                                     wCurrCode,
	                                     wChipCode,
	                                     wPlayType,
	                                     wCommRate )
	SELECT esis.wAgentCodeIn,
			esis.wCompNo,
           esis.wCageCodeIn,
		   esis.wRollTypeCode,
			CASE WHEN wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01') AND wLocationGrp <> 'mac01' THEN '' ELSE  esis.wCurrCode END AS wCurrCode,
			CASE WHEN wLocationGrp NOT IN ('philip01', 'philip02', 'viet01', 'camb01') THEN '' ELSE esis.wChipCode END AS wChipCode,
		  	ISNULL(esis.wPlayType,'') AS wPlayType,
           (CASE WHEN hcpt.wAgentCodeInCapital IS NOT NULL THEN csis.wShareCommRate ELSE csis.wCommRate10 END)/@sBase AS wCommRate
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

	--SELECT '##sAgentDefaultRateList',* FROM #sAgentDefaultRateList;

  -- Level 0
	Insert into #sRateList_Fn
		select 0,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wCompCodeIn, isnull(wCompCommRate,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wCompCodeIn != '' --And (wCompCommRate <> 0  or wCompDrinkRate <>0)
	-- Level 1
	Insert into #sRateList_Fn
		select 1,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn01, isnull(wCommRate01,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn01 != '' --And (wCommRate01 <> 0  or wDrinkRate01 <>0)
	-- Level 2
	Insert into #sRateList_Fn
		select 2,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn02, isnull(wCommRate02,0)/@sBase,0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn02 != '' --And (wCommRate02 <> 0  or wDrinkRate02 <>0)
	-- Level 3
	Insert into #sRateList_Fn
		select 3,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn03, isnull(wCommRate03,0)/@sBase,0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn03 != '' --And (wCommRate03 <> 0  or wDrinkRate03 <>0)
	-- Level 4
	Insert into #sRateList_Fn
		select 4,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn04, isnull(wCommRate04,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn04 != '' --And (wCommRate04 <> 0  or wDrinkRate04 <>0)
	-- Level 5
	Insert into #sRateList_Fn
		select 5,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn05, isnull(wCommRate05,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn05 != '' --And (wCommRate05 <> 0  or wDrinkRate05 <>0)
	-- Level 6
	Insert into #sRateList_Fn
		select 6,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn06, isnull(wCommRate06,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn06 != '' --And (wCommRate06 <> 0  or wDrinkRate06 <>0)
	-- Level 7
	Insert into #sRateList_Fn
		select 7,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn07, isnull(wCommRate07,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn07 != '' --And (wCommRate07 <> 0  or wDrinkRate07 <>0)
	-- Level 8
	Insert into #sRateList_Fn
		select 8,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn08, isnull(wCommRate08,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn08 != ''
	-- Level 9
	Insert into #sRateList_Fn
		select 9,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn09, isnull(wCommRate09,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn09 != ''
	-- Level 10
	Insert into #sRateList_Fn
		select 10,wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn10, isnull(wCommRate10,0)/@sBase, 0, wStatus
			From #sSettleItemSet_Fn Where wAgentCodeIn10 != ''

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
	     SET @sLevel = 11;
		 WHILE @sLevel >= 0
		 BEGIN
			 SELECT TOP 1 @sKey = r.wKey, @sSubCommRate = r.wCommRate,@sLevel = r.wLevel
				FROM #sRateList_Fn AS r
				WHERE r.wAgentCodeIn = @sAgentCodeIn AND r.wCompNo = @sCompNo AND r.wCageCodeIn = @sCageCodeIn AND r.wRollTypeCode = @sRollTypeCode AND r.wPlayType = @sPlayType
					AND r.wChipCode = @sChipCode AND r.wCurrCode = @sCurrCode AND 
					r.wLevel < @sLevel
					ORDER BY r.wLevel desc;
               
			  UPDATE r
				SET r.wDiffRate = wCommRate - IIF(@sDefaultCommRate < 0, 0,@sDefaultCommRate)
				FROM #sRateList_Fn AS r
				WHERE wKey = @sKey

				SET @sDefaultCommRate = @sDefaultCommRate - @sSubCommRate;

			 
				IF ISNULL(@sLevel,0) = 0 
				BEGIN	
					SET @sLevel = -1
				END	


		END
		SET @sLoop = @sLoop + 1;
   END


    SELECT * FROM #sRateList_Fn  WHERE  wDiffRate > 0
	IF OBJECT_ID('tempdb..#sAgentList_Fn') IS NOT NULL
		DROP TABLE #sAgentList_Fn;

	IF OBJECT_ID('tempdb..#sSettleItemSet_Fn') IS NOT NULL
		DROP TABLE #sSettleItemSet_Fn;

	IF OBJECT_ID('tempdb..#sRateList_Fn') IS NOT NULL
		DROP TABLE #sRateList_Fn;

	IF OBJECT_ID('tempdb..#sDefaultRateList') IS NOT NULL
		DROP TABLE #sDefaultRateList;

	IF OBJECT_ID('tempdb..#sAgentDefaultRateList') IS NOT NULL
		DROP TABLE #sAgentDefaultRateList;


END
GO
