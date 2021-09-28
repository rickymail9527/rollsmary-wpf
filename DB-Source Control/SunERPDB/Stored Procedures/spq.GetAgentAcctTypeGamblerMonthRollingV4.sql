SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAcctTypeGamblerMonthRollingV4]
(
/*
OP#35026, OP#36096, OP#36675  取得玩家月轉碼
*/
@pGamblersList NVARCHAR(MAX),
@pDate  	DATETIME2(7) = NULL,
@pTestMode  INT = 0,--0 r
@pIsRtnDtl  CHAR(1) = 'N', -- Y/N
@pRtnResult CHAR(1) = 'Y',
@pResultJson NVARCHAR(max)  = '' OUTPUT
/*
2020-02-05_14:51:54 OP#36675 會籍計算eRollTran, mAgentBalRollingDay, mAgentBalRollingMonth, Exclude Program Rolling(Rolling/本金/輸嬴數)
2020-01-03_15:02:10 更新
_GRollingV4
exec  SUNERP.spq.GetAgentAcctTypeGamblerMonthRollingV4
		N'[{"AgentCodeIn":"2100043860","RollDateTimeStartGreaterThan":"2019-11-20 10:30:29","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G03", "AccountTypeMax":"G05" },
			{"AgentCodeIn":"10000000010002"},
			{"AgentCodeIn":"10000000010090"}]'
	    ,null,10,'','Y',''

exec  SUNERP.spq.GetAgentAcctTypeGamblerMonthRollingV4
		N'[{"AgentCodeIn":"9000032909","RollDateTimeStartGreaterThan":"2019-10-01 10:30:29","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G03", "AccountTypeMax":"G05" }]'
	    ,'2019-10-30',21,'','Y',''


	exec 	SUNERP.[test].[test_GetAgentAcctTypeGamblerMonthRollingV4] N'[{"AgentCodeIn":"9000032909","RollDateTimeStartGreaterThan":"2019-10-01 10:30:29","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G03", "AccountTypeMax":"G05" }]'
	    ,'2019-10-30',21,'','Y',''
*/
)
AS
BEGIN
/*
OP#36096.P2.澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
*/
   -----Declare Table----------------
	BEGIN

		DECLARE @sNow                   DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
				@sLongTermDateTime      DATETIME2(7) = '2099-12-31 23:59:59', --永久用2099
				@sNullDateUseMinCompare DATE         = '1900-01-01', --爲了方便處理包括null值的Data的對比是否相等, 加上了Min date
				@sLoopMth				INT			= 10,
				@sLastUpdNow			DATETIME2(7) = dbo.fnUTC8Now(), 
				@s10K					NUMERIC(18,4) = 10000,--萬
				@sIsCalDateInLastDayOfMonth     VARCHAR(1);--Y/N 如果@pDate是一個月最後一日,則到期日爲今天的不算, 並且有效期改爲按日對比

		 SET @pDate  = ISNULL(@pDate, @sNow);
		 SET @sIsCalDateInLastDayOfMonth =  IIF(DATEDIFF(DAY,EOMONTH(@pDate), @pDate) = 0, 'Y','N'); --Check是否是一個月最後一天
		--玩家AgentList
		CREATE TABLE #sGamblersList_GRollingV4
			(
				ParamInSeq                   INT         IDENTITY(1, 1),
				AgentCodeIn                  VARCHAR(14),
				ParamInRank                  INT,
				RollDateTimeStartGreaterThan DATETIME2(7),
				RollDateTimeEnd              DATETIME2(7),
				AccountTypeMin               VARCHAR(10)
					DEFAULT ('G02'), ---G02, 用於計算升級
				AccountTypeMax               VARCHAR(10)
					DEFAULT ('G06') --G06
			);
		
		--轉碼層級Rule
		CREATE TABLE #sAccTypeRule_GRollingV4 (
			RuleGroup VARCHAR(14),
			AccountType VARCHAR(10),
			AccountTypeRuleGade INT,
			RuleCheckType VARCHAR(50),
			RollingUpAmt NUMERIC(18,4),
			RollingUpAmtDesc NVARCHAR(50)
		);
		

		CREATE  INDEX IDX_GamblersList_GRollingV4 ON #sGamblersList_GRollingV4(AgentCodeIn);

			--用於算轉碼RollTranDtl的原始數據, 僅過濾Agent &  YearMonth
		CREATE TABLE #sOrgRollTranDtl_GRollingV4
		(
			RowID                BIGINT         NOT NULL,
			wCompNo              INT            NOT NULL,
			wCageCodeIn          VARCHAR(14)    NOT NULL,
			wTranNo              VARCHAR(14)    NOT NULL,
			wSeqNo               INT            NOT NULL,
			wDate                DATE           NULL,
			wShift               CHAR(1)        NOT NULL,
			wPeriodCodeIn        VARCHAR(14)    NULL,
			wRollDateTime        DATETIME2(7)   NOT NULL,
			wCashType            VARCHAR(5)     NOT NULL,
			wRolling             NUMERIC(22, 4) NOT NULL,
			wDailyBal            NUMERIC(22, 4) NOT NULL,
			wMthBal              NUMERIC(22, 4) NOT NULL,
			wRemark              NVARCHAR(100)  NULL,
			wSetType             VARCHAR(5)     NULL,
			wUpdBy               BIGINT         NULL,
			wUpdDt               DATETIME2(7)   NULL,
			wPrtPage             INT            NULL,
			wPrtRow              INT            NULL,
			wRollTranBal         NUMERIC(22, 4) NULL,
			wIOURefNo            VARCHAR(50)    NULL,
			wSettleInstantTranNo VARCHAR(20)    NULL,
			wYear                VARCHAR(4)     NULL,
			wMonth               VARCHAR(2)     NULL,
			wAgentCodeIn         VARCHAR(14)    NULL,
			wCageDailyBal        NUMERIC(22, 4) NULL,
			wCageMthBal          NUMERIC(22, 4) NULL,
			wCurrCode            VARCHAR(3)     NOT NULL,
			wFxRate              NUMERIC(12, 6) NOT NULL,
			wIsMthInterestRoll   CHAR(1)        NULL,
			wIsLocalCapital      CHAR(1)        NULL,
			wAuthBy              BIGINT         NULL,
			wFxRateChip          NUMERIC(12, 6) NOT NULL,
			wRollingHKD          NUMERIC(22, 4) NOT NULL,
			wTelbSessionID       VARCHAR(35)    NULL,
			wRollSource          VARCHAR(15)    NOT NULL,
			wGuid                VARCHAR(30)    NOT NULL
		 );

		CREATE TABLE #sRollTranDtl_GRollingV4
		(
			RowIndex					 INT IDENTITY(1, 1), --用於查回自己方便一些
			AgentCodeIn                  VARCHAR(14),
			RollTranDtlRid               BIGINT PRIMARY KEY,
			TranNo                       VARCHAR(14),
			WDate                        DATE,
			CompNo                       INT,
			CageCodeIn                   VARCHAR(14),
			YearMth                      VARCHAR(6),
			RollDateTime                 DATETIME2(7),
			RollingAmtHKD                NUMERIC(38, 6)
		);

		CREATE TABLE #sRollTranDtl_ExcludeUsed_GRollingV4
		(
			RowIndex					 INT IDENTITY(1, 1), --用於查回自己方便一些
			AgentCodeIn                  VARCHAR(14),
			RollTranDtlRid               BIGINT PRIMARY KEY,
			TranNo                       VARCHAR(14),
			WDate                        DATE,
			CompNo                       INT,
			CageCodeIn                   VARCHAR(14),
			YearMth                      VARCHAR(6),
			RollDateTime                 DATETIME2(7),
			RollingAmtHKD                NUMERIC(38, 6)
		);

		CREATE TABLE #sCalRollingUp_GRollingV4
		(
			RowIndex					 BIGINT IDENTITY(1, 1), --用於查回自己方便一些
			AgentCodeIn                  VARCHAR(14),
			RsIsMain					 CHAR(1) DEFAULT('N'),
			RecIsUpLevel                 CHAR(1), --Y/N
			RecIsUpMaxLevel             CHAR(1), --Y/N
			RankByAgent                  BIGINT,
			RollTranDtlRid               BIGINT,
			TranNo                       VARCHAR(14),
			WDate                        DATE,
			CompNo                       INT,
			CageCodeIn                   VARCHAR(14),
			YearMth                      VARCHAR(6),
			RollDateTime                 DATETIME2(7),
			OutDateTime					 DATETIME2(7),
			RollingAmtHKD                NUMERIC(38, 6),
			RollingAmtHKD_OneGame		 NUMERIC(38, 6),
			TotRollingAmtHKD              NUMERIC(38, 6),
			Rule_RollingUpAmt				NUMERIC(38, 6),
			UpToAccountType              VARCHAR(10),
			TotRollingAmtHKDDesc		 NVARCHAR(50),
			Rule_RollingUpAmtDesc		 NVARCHAR(50),			
			TotRollingAmtHKD_Month        NUMERIC(38, 6),
			TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
			ParamRollDateTimeStartGreaterThan DATETIME2(7),
			ParamRollDateTimeEnd              DATETIME2(7),
			ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
			ParamAccountTypeMax               VARCHAR(10) --G06
		);			   
		CREATE  INDEX IDX_RtnList_GRollingV4 ON #sCalRollingUp_GRollingV4(AgentCodeIn);
		CREATE  INDEX IDX_RtnList_GRollingV4_Rank ON #sCalRollingUp_GRollingV4(AgentCodeIn,RankByAgent); 
		CREATE  INDEX IDX_RtnList_GRollingV4_RankByAgent ON #sCalRollingUp_GRollingV4(RankByAgent); 
		CREATE  INDEX IDX_RtnList_GRollingV4_RowIndex ON #sCalRollingUp_GRollingV4(RowIndex); 

		CREATE TABLE #sTotRollingAmtHKD_Month_GRollingV4
		(
			AgentCodeIn VARCHAR(14) PRIMARY KEY,
			TotRollingAmtHKD_Month NUMERIC(38, 6)
		);

		CREATE TABLE #sTotRollingAmtHKD_Month_ExcludeUsed_GRollingV4
		(
			AgentCodeIn VARCHAR(14) PRIMARY KEY,
			TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6)
		)


		CREATE TABLE #sAgentList_HasRollTranDtl (
			AgentCodeIn  VARCHAR(14) PRIMARY KEY
		);

		--用於查最近多少個月
		CREATE TABLE #sYearMthList_GRollingV4 (
			wYearMth	VARCHAR(6),
			wMthCount	INT
		);
			

		-----取得開數 Agent wRatio =0, 有B數單爲偷食
		CREATE TABLE #sTelebetTranAPlayBEX_GRollingV4 
		(
			AdmissionID BIGINT
		);
				 
		----B數要算的公司（只計菲律賓+西港再除以2）
		CREATE TABLE #sBPlayCompList_GRollingV4(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);

		--澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		CREATE TABLE #sAustCompList_GRollingV4(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);

	END;
	-----End Declare Table----------------


   -------Param In Handle-----------------
   BEGIN
		--取得Json Data
		INSERT INTO #sGamblersList_GRollingV4(AgentCodeIn, RollDateTimeStartGreaterThan, RollDateTimeEnd, AccountTypeMin, AccountTypeMax)
			 SELECT AgentCodeIn, RollDateTimeStartGreaterThan, RollDateTimeEnd, AccountTypeMin, AccountTypeMax
				FROM OPENJSON(@pGamblersList) 
				WITH(AgentCodeIn	VARCHAR(14),
					RollDateTimeStartGreaterThan DATETIME2(7),
					RollDateTimeEnd DATETIME2(7),
					AccountTypeMin  VARCHAR(10),---G02, 用於計算升級
					AccountTypeMax  VARCHAR(10) --G06
					);

		IF @pTestMode =  10
		BEGIN
			SELECT 'VA100.3 ##sGamblersList_GRollingV4 ',* FROM #sGamblersList_GRollingV4;
		END
	
		UPDATE sg
				SET sg.AccountTypeMin = IIF(sunerp.[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER',sg.AccountTypeMin) = 'Y',sg.AccountTypeMin,'G02'),
					sg.AccountTypeMax = IIF(sunerp.[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER',sg.AccountTypeMax) = 'Y',sg.AccountTypeMax,'G06'),
					sg.RollDateTimeEnd = IIF(sg.RollDateTimeEnd IS NULL, @sNow,sg.RollDateTimeEnd)
			FROM #sGamblersList_GRollingV4 sg	
		

		--去掉重複
		;WITH cteParamInRank  AS (
			SELECT sg.ParamInSeq, ParamInRank = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY sg.AccountTypeMin DESC,sg.RollDateTimeStartGreaterThan DESC)
				FROM #sGamblersList_GRollingV4 sg
		)
		UPDATE sg
			 SET sg.ParamInRank = cpr.ParamInRank
			FROM #sGamblersList_GRollingV4 AS sg
			INNER JOIN cteParamInRank cpr ON sg.ParamInSeq = cpr.ParamInSeq;

		DELETE  #sGamblersList_GRollingV4  WHERE ParamInRank > 1;
		--End Json Data

	END

   -------End  Param In Handle-----------------

   --------取得原始Data-----------
   BEGIN

   		-- Get Loop Period, 用於查本月 + 前幾個月
		WHILE @sLoopMth >= 0 BEGIN
			INSERT INTO #sYearMthList_GRollingV4 (wYearMth, wMthCount)
			SELECT
				CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @pDate) AS DATETIME2), 112), 
				@sLoopMth

			SET @sLoopMth = @sLoopMth -1
		END


		--B數（只計菲律賓+西港再除以2）
		INSERT INTO #sBPlayCompList_GRollingV4(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

		--澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		INSERT INTO #sAustCompList_GRollingV4(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

		DELETE yh
			FROM #sYearMthList_GRollingV4 AS yh WHERE yh.wMthCount > (IIF(@sIsCalDateInLastDayOfMonth = 'Y', 1,2))
		
		IF @pTestMode = 10
		BEGIN
			SELECT * FROM #sYearMthList_GRollingV4
			SELECT '##sGamblersList_GRollingV4',* FROM #sGamblersList_GRollingV4
		END

		--轉碼Rule
		INSERT INTO #sAccTypeRule_GRollingV4(RuleGroup, AccountType, AccountTypeRuleGade, RuleCheckType, RollingUpAmt, RollingUpAmtDesc)	
		 SELECT RuleGroup, aatudr.AccountType,SUNERP.dbo.fnGetAccountTypeRuleGadeV4(aatudr.AccountType),aatudr.RuleCheckType, aatudr.RollingUpAmt10K * @s10K, SUNERP.dbo.fnFormatAmtMinV4(aatudr.RollingUpAmt10K * @s10K)
			FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr
			WHERE aatudr.RuleGroup = 'GAMBLER' AND aatudr.RuleCheckType = 'MONTH_ROLLING';



   		INSERT INTO #sTelebetTranAPlayBEX_GRollingV4(AdmissionID )
				SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
				FROM SUNERP.dbo.TelebetTran tt
				INNER JOIN #sGamblersList_GRollingV4 AS  sgl ON   tt.AgentCodeIn = sgl.AgentCodeIn
				INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
				INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
				INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
				WHERE ebpta.wRatio = 0;
		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1004';
			SET @sLastUpdNow = GETDATE();
		END

		--月轉碼原始data
		;WITH cteRollTranDtl AS (
				SELECT
					ertd.RowID, ertd.wCompNo, ertd.wCageCodeIn, ertd.wTranNo, ertd.wSeqNo, ertd.wDate, ertd.wShift, ertd.wPeriodCodeIn, ertd.wRollDateTime, ertd.wCashType,
					ertd.wRolling, ertd.wDailyBal, ertd.wMthBal, ertd.wRemark, ertd.wSetType, ertd.wUpdBy, ertd.wUpdDt, ertd.wPrtPage, ertd.wPrtRow, ertd.wRollTranBal,
					ertd.wIOURefNo, ertd.wSettleInstantTranNo, ertd.wYear, ertd.wMonth, ertd.wAgentCodeIn, ertd.wCageDailyBal, ertd.wCageMthBal, ertd.wCurrCode, ertd.wFxRate,
					ertd.wIsMthInterestRoll, ertd.wIsLocalCapital, ertd.wAuthBy, ertd.wFxRateChip, ertd.wRollingHKD, ertd.wTelbSessionID, ertd.wRollSource, ertd.wGuid
				FROM  Rollsmary.dbo.eRollTranDtl AS ertd 
				UNION ALL
				SELECT
					vrtd.RowID, vrtd.wCompNo, vrtd.wCageCodeIn, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wDate, vrtd.wShift, vrtd.wPeriodCodeIn, vrtd.wRollDateTime, vrtd.wCashType,
					vrtd.wRolling, vrtd.wDailyBal, vrtd.wMthBal, vrtd.wRemark, vrtd.wSetType, vrtd.wUpdBy, vrtd.wUpdDt, vrtd.wPrtPage, vrtd.wPrtRow, vrtd.wRollTranBal,
					vrtd.wIOURefNo, vrtd.wSettleInstantTranNo, vrtd.wYear, vrtd.wMonth, vrtd.wAgentCodeIn, vrtd.wCageDailyBal, vrtd.wCageMthBal, vrtd.wCurrCode, vrtd.wFxRate,
					vrtd.wIsMthInterestRoll, vrtd.wIsLocalCapital, vrtd.wAuthBy, vrtd.wFxRateChip, vrtd.wRollingHKD, vrtd.wTelbSessionID, vrtd.wRollSource, vrtd.wGuid
				FROM Rollsmary.arch.vwRollTranDtl AS vrtd 
			),
			cteRollTran AS (
				SELECT ert.wTranNo, ert.wProgramCentreRID
				FROM Rollsmary.dbo.eRollTran AS ert
				UNION ALL
				SELECT vrt.wTranNo, vrt.wProgramCentreRID
				FROM Rollsmary.arch.vwRollTran AS vrt
			),
			cteGamblersRollTranDtl AS (
				SELECT 
					crtd.*
					FROM cteRollTranDtl crtd
					INNER JOIN #sGamblersList_GRollingV4 al ON al.AgentCodeIn = crtd.wAgentCodeIn
					INNER JOIN #sYearMthList_GRollingV4  syml
							ON syml.wMthCount <=  IIF(@sIsCalDateInLastDayOfMonth = 'Y', 1,2) AND crtd.wYear + crtd.wMonth = syml.wYearMth --當月+向前2個月;
					INNER JOIN cteRollTran AS ert ON  crtd.wTranNo = ert.wTranNo
					WHERE ert.wProgramCentreRID IS NULL --OP#36675 Exclude Program Rolling(/本金/輸嬴數)
						--ON (syml.wYearMth BETWEEN SUNERP.dbo.fnGetAccTypeYearMthFmToV4('GAMBLER',al.RollDateTimeEnd,'Y') and  SUNERP.dbo.fnGetAccTypeYearMthFmToV4('GAMBLER',al.RollDateTimeEnd,'N')) AND crtd.wYear + crtd.wMonth = syml.wYearMth --當月+向前2個月
			)
			INSERT INTO #sOrgRollTranDtl_GRollingV4(RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, 
				wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, 
					wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid)
			SELECT RowID, cgrtd.wCompNo, cgrtd.wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, 
					wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, 
					wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid
				FROM cteGamblersRollTranDtl cgrtd
				LEFT JOIN #sAustCompList_GRollingV4 AS sacl ON sacl.wCageCodeIn = cgrtd.wCageCodeIn AND cgrtd.wSetType = 'KEY' AND cgrtd.wRolling < 0
				WHERE sacl.wCageCodeIn IS NULL--排除 澳洲兩個場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1005';
			SET @sLastUpdNow = GETDATE();
			SELECT '#sOrgRollTranDtl_GRollingV4',* FROM #sOrgRollTranDtl_GRollingV4 ORDER BY wRollDateTime;
		END
				
		;WITH cteAllRollTran AS
			(
				SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID 
					FROM Rollsmary.dbo.eRollTran AS ert WITH (NOLOCK)
				UNION ALL
				SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID 
					FROM Rollsmary.arch.vwRollTran AS vrt WITH (NOLOCK)
			),cteAllRollTranUpdShowType AS (
				SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
						wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID
					FROM cteAllRollTran AS ert
					LEFT JOIN #sTelebetTranAPlayBEX_GRollingV4 AS  ttapb
						ON wTelbSessionID = ttapb.AdmissionID
			),
			cteRollTranDtlOrg AS (
				SELECT  srtd.RowID,
						srtd.wTranNo,
						srtd.wAgentCodeIn,
						srtd.wDate,
						srtd.wCompNo,
						srtd.wCageCodeIn,
						wYearMth = srtd.wYear + srtd.wMonth,
						srtd.wRollDateTime,
						wRollingAPlayHKD_WithoutInstant = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END),
						wRollingBPlayHKD_WithoutInstant = (CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END)		
					FROM #sOrgRollTranDtl_GRollingV4 AS srtd 
					INNER JOIN cteAllRollTranUpdShowType rt ON rt.wTranNo = srtd.wTranNo 
					WHERE rt.wProgramCentreRID IS NULL --OP#36675 Exclude Program Rolling(/本金/輸嬴數)
			),
			cteRollTranDtl AS (
				SELECT crtd.RowID, crtd.wTranNo, crtd.wAgentCodeIn, crtd.wDate, crtd.wCompNo, crtd.wCageCodeIn, crtd.wYearMth, crtd.wRollDateTime, 
					(ISNULL(crtd.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,crtd.wRollingBPlayHKD_WithoutInstant / 2, 0), 0)) AS wRollingAmtHKD
				FROM cteRollTranDtlOrg crtd
				LEFT JOIN  #sBPlayCompList_GRollingV4 AS sbpcl ON sbpcl.wCageCodeIn = crtd.wCageCodeIn --B數（只計菲律賓+西港再除以2）
			)
			INSERT INTO #sRollTranDtl_GRollingV4(AgentCodeIn, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, RollingAmtHKD)
				SELECT crtd.wAgentCodeIn, RollTranDtlRid = crtd.RowID,
						 crtd.wTranNo, wDate, wCompNo, wCageCodeIn, wYearMth, wRollDateTime, wRollingAmtHKD
					FROM cteRollTranDtl crtd;

		
		INSERT INTO #sRollTranDtl_ExcludeUsed_GRollingV4(AgentCodeIn, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, RollingAmtHKD)
		   SELECT  crtd.AgentCodeIn, crtd.RollTranDtlRid, crtd.TranNo, crtd.WDate, crtd.CompNo, crtd.CageCodeIn, crtd.YearMth, crtd.RollDateTime, crtd.RollingAmtHKD
			 FROM #sRollTranDtl_GRollingV4  crtd
			 	INNER JOIN #sGamblersList_GRollingV4 AS sg ON crtd.AgentCodeIn = sg.AgentCodeIn 
							AND (sg.RollDateTimeStartGreaterThan IS NULL OR crtd.RollDateTime > sg.RollDateTimeStartGreaterThan )
							AND (crtd.RollDateTime <= sg.RollDateTimeEnd);

     

		;WITH cteRollingMonth AS (
			SELECT crtd.AgentCodeIn, TotRollingAmtHKD = SUM(ISNULL(crtd.RollingAmtHKD,0))
				FROM #sRollTranDtl_GRollingV4 AS crtd
				GROUP BY crtd.AgentCodeIn
		)
		INSERT INTO #sTotRollingAmtHKD_Month_GRollingV4(AgentCodeIn, TotRollingAmtHKD_Month)		
			SELECT cm.AgentCodeIn, cm.TotRollingAmtHKD
			 FROM cteRollingMonth cm

		IF @pTestMode = 21
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1007';
			SET @sLastUpdNow = GETDATE();
			SELECT '#sRollTranDtl_ExcludeUsed_GRollingV4',* FROM #sRollTranDtl_ExcludeUsed_GRollingV4
		END
		     
		;WITH cteRollingMonth_excludeUsed AS (
			SELECT crtd.AgentCodeIn, TotRollingAmtHKD = SUM(ISNULL(crtd.RollingAmtHKD,0))
				FROM #sRollTranDtl_ExcludeUsed_GRollingV4 AS  crtd
				GROUP BY crtd.AgentCodeIn
		)
		INSERT INTO #sTotRollingAmtHKD_Month_ExcludeUsed_GRollingV4(AgentCodeIn, TotRollingAmtHKD_Month_ExcludeUsed)		
			SELECT cm.AgentCodeIn, cm.TotRollingAmtHKD
			 FROM cteRollingMonth_excludeUsed cm
		
		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1003';
			SET @sLastUpdNow = GETDATE();
			SELECT '#sRollTranDtl_ExcludeUsed_GRollingV4',* FROM #sRollTranDtl_ExcludeUsed_GRollingV4 ORDER BY RollDateTime;
		END
		
		INSERT INTO #sCalRollingUp_GRollingV4(AgentCodeIn, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax, RankByAgent, RollTranDtlRid, 
				TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, RollingAmtHKD, UpToAccountType, RecIsUpLevel, RecIsUpMaxLevel)
			SELECT  sg.AgentCodeIn, sg.RollDateTimeStartGreaterThan, sg.RollDateTimeEnd, sg.AccountTypeMin, sg.AccountTypeMax, 0, crtd.RollTranDtlRid ,
						crtd.TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, RollingAmtHKD,'','N','N'
			FROM #sRollTranDtl_ExcludeUsed_GRollingV4 crtd
				INNER JOIN #sGamblersList_GRollingV4 AS sg ON crtd.AgentCodeIn = sg.AgentCodeIn 
					
    UPDATE scr
		  SET scr.TotRollingAmtHKD_Month = srm.TotRollingAmtHKD_Month
		FROM #sCalRollingUp_GRollingV4 scr
		INNER JOIN #sTotRollingAmtHKD_Month_GRollingV4 AS srm ON srm.AgentCodeIn = scr.AgentCodeIn
	  
    UPDATE scr
		  SET scr.TotRollingAmtHKD_Month_ExcludeUsed = srm.TotRollingAmtHKD_Month_ExcludeUsed
		FROM #sCalRollingUp_GRollingV4 scr
		INNER JOIN #sTotRollingAmtHKD_Month_ExcludeUsed_GRollingV4 AS  srm ON srm.AgentCodeIn = scr.AgentCodeIn 
	    
	  ;WITH cteAgentRank  AS (
			SELECT sg.RowIndex, RankByAgent = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY sg.RollDateTime, sg.RollTranDtlRid )
				FROM #sCalRollingUp_GRollingV4 sg
		)
		UPDATE r
			 SET r.RankByAgent = cpr.RankByAgent
			FROM #sCalRollingUp_GRollingV4 AS r
			INNER JOIN cteAgentRank cpr ON r.RowIndex = cpr.RowIndex;

		;WITH cteAgentList AS (
			SELECT AgentCodeIn
				FROM #sCalRollingUp_GRollingV4
				GROUP BY AgentCodeIn
		)
	    INSERT INTO #sAgentList_HasRollTranDtl(AgentCodeIn)
			SELECT al.AgentCodeIn FROM cteAgentList al


   END
   --------END 取得原始Data-----------

   ---------用月轉碼計算-----------------
   BEGIN
		PRINT(N'用月轉碼計算')
	
		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before rolling 1';
			SET @sLastUpdNow = GETDATE();
		END
		
		--Loop Amout

		--UPDATE cal
		--	 SET cal.TotRollingAmtHKD = tot.TotRollingAmtHKD
		--	FROM  #sCalRollingUp_GRollingV4 cal
		--	  OUTER APPLY(SELECT SUM(Tot.RollingAmtHKD) AS TotRollingAmtHKD FROM  #sCalRollingUp_GRollingV4 Tot WHERE Tot.AgentCodeIn = cal.AgentCodeIn AND Tot.RankByAgent <= cal.RankByAgent GROUP BY Tot.AgentCodeIn) tot

		;WITH cteLoopAmout AS (
			SELECT rf.RowIndex,rf.AgentCodeIn, rf.RankByAgent, rf.RollingAmtHKD, TotRollingAmtHKD = rf.RollingAmtHKD
				FROM #sCalRollingUp_GRollingV4 AS rf
				WHERE rf.RankByAgent = 1
			UNION ALL
			SELECT lop.RowIndex, lop.AgentCodeIn,lop.RankByAgent, lop.RollingAmtHKD, TotRollingAmtHKD = lop.RollingAmtHKD + pre.TotRollingAmtHKD
				FROM #sCalRollingUp_GRollingV4 AS lop
				INNER JOIN cteLoopAmout pre ON lop.AgentCodeIn = pre.AgentCodeIn AND lop.RankByAgent = pre.RankByAgent + 1
		)
		-- sunerp.dbo.fnFormatAmtMinV4(RollingAmtHKD),sunerp.dbo.fnFormatAmtMinV4(r.TotRollingAmtHKD)
		UPDATE r
			SET r.TotRollingAmtHKD = lop.TotRollingAmtHKD--,
			--	r.TotRollingAmtHKDDesc = SUNERP.dbo.fnFormatAmtMinV4(lop.TotRollingAmtHKD)
			FROM #sCalRollingUp_GRollingV4 AS r
			INNER JOIN cteLoopAmout lop ON r.RowIndex = lop.RowIndex
			OPTION(MAXRECURSION 0)
   	IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'ed rolling 2';
			SET @sLastUpdNow = GETDATE();
		END
	DECLARE @sLoop INT = 2, 
			@sLoopEnd INT = 6;

	WHILE(@sLoop <= @sLoopEnd)
	BEGIN
		PRINT(@sLoop)
		     --G02
		UPDATE r
		SET r.UpToAccountType = rul.AccountType,
			r.Rule_RollingUpAmt = rul.RollingUpAmt,
			r.Rule_RollingUpAmtDesc =  CONCAT(rul.RollingUpAmtDesc, ' - ', rul.AccountType, ''),
			r.RecIsUpLevel = 'Y'
		FROM #sCalRollingUp_GRollingV4 r
		INNER JOIN #sAccTypeRule_GRollingV4 rul ON rul.AccountTypeRuleGade BETWEEN SUNERP.dbo.fnGetAccountTypeRuleGadeV4(r.ParamAccountTypeMin) AND SUNERP.dbo.fnGetAccountTypeRuleGadeV4(r.ParamAccountTypeMax)
		WHERE rul.AccountTypeRuleGade = @sLoop AND r.TotRollingAmtHKD >= rul.RollingUpAmt;

		SET @sLoop = @sLoop + 1;
	END

   	IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'ed loop 3';
			SET @sLastUpdNow = GETDATE();
		END

	;WITH cteRtnMax AS (
		SELECT r.RowIndex, r.RankByAgent, r.AgentCodeIn, r.UpToAccountType,UpToAccountRank =  RANK() OVER (PARTITION BY r.AgentCodeIn ORDER BY r.UpToAccountType DESC,r.RankByAgent)
		  FROM #sCalRollingUp_GRollingV4 AS r
		  WHERE r.RecIsUpLevel = 'Y'
	)
	UPDATE  r
		 SET r.RecIsUpMaxLevel = 'Y',
			 r.RsIsMain = 'Y',
			 r.Rule_RollingUpAmtDesc = CONCAT(r.Rule_RollingUpAmtDesc,'(MinRoll)')
		FROM #sCalRollingUp_GRollingV4 AS r	
		   INNER JOIN cteRtnMax rm ON r.RowIndex = rm.RowIndex
		   WHERE rm.UpToAccountRank = 1

	UPDATE  r
		 SET r.UpToAccountType = ''
		FROM #sCalRollingUp_GRollingV4 AS r
		 WHERE r.RecIsUpLevel = 'Y'	 AND r.RecIsUpMaxLevel = 'N'

	 ;WITH cteAgentHasUp AS (
		 SELECT r.AgentCodeIn 
			FROM #sCalRollingUp_GRollingV4 AS r
			WHERE r.RsIsMain = 'Y'
    )
	,cteNotUpMain AS (		  
		SELECT NotUp.RowIndex, NotUp.AgentCodeIn FROM #sGamblersList_GRollingV4 AS gl
		OUTER APPLY(SELECT TOP 1 rs.RowIndex, rs.AgentCodeIn FROM  #sCalRollingUp_GRollingV4 rs WHERE rs.AgentCodeIn = gl.AgentCodeIn ORDER BY rs.RankByAgent desc) AS NotUp
		LEFT JOIN cteAgentHasUp up ON gl.AgentCodeIn = up.AgentCodeIn
		WHERE up.AgentCodeIn IS NULL
	)
	UPDATE r
			SET r.RsIsMain = 'Y'
		FROM #sCalRollingUp_GRollingV4 AS r
		INNER JOIN cteNotUpMain m ON r.RowIndex = m.RowIndex



	;WITH cteRollingNotRec AS (
		SELECT gl.ParamInSeq, gl.AgentCodeIn, gl.ParamInRank, gl.RollDateTimeStartGreaterThan, gl.RollDateTimeEnd, gl.AccountTypeMin, gl.AccountTypeMax
			FROM #sGamblersList_GRollingV4 AS gl
			LEFT JOIN #sCalRollingUp_GRollingV4 AS r ON r.RsIsMain = 'Y' AND gl.AgentCodeIn = r.AgentCodeIn
			WHERE r.RowIndex IS NULL
	)
	INSERT INTO #sCalRollingUp_GRollingV4(AgentCodeIn, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, 
			ParamAccountTypeMax, RankByAgent, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, RollingAmtHKD, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, 
			TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed)
		SELECT cr.AgentCodeIn, -- AgentCodeIn - varchar(14)
		'Y'  , -- RsIsMain - char(1)
		'N'  , -- RecIsUpLevel - char(1)
		'N'  , -- RecIsUpMaxLevel - char(1)
		cr.RollDateTimeStartGreaterThan, -- RollDateTimeStartGreaterThan - datetime2(7)
		cr.RollDateTimeEnd, -- RollDateTimeEnd - datetime2(7)
		cr.AccountTypeMin  , -- AccountTypeMin - varchar(10)
		cr.AccountTypeMax , -- AccountTypeMax - varchar(10)
		0   , -- RankByAgent - bigint
		0   , -- RollTranDtlRid - bigint
		''  , -- TranNo - varchar(14)
		@pDate, -- WDate - date
		0   , -- CompNo - int
		''  , -- CageCodeIn - varchar(14)
		''  , -- YearMth - varchar(6)
		null, -- RollDateTime - datetime2(7)
		0, -- RollingAmtHKD - numeric(38, 6)
		0, -- TotRollingAmtHKD - numeric(38, 6)
		0, -- Rule_RollingUpAmt - numeric(38, 6)
		''  , -- UpToAccountType - varchar(10)
		N'' , -- TotRollingAmtHKDDesc - nvarchar(50)
		N'' , -- Rule_RollingUpAmtDesc - nvarchar(50)
		0, -- TotRollingAmtHKD_Month - numeric(38, 6)
		0 -- TotRollingAmtHKD_Month_ExcludeUsed - numeric(38, 6)
			 FROM cteRollingNotRec cr
            



   END
   ---------用月轉碼計算-----------------
   IF @pTestMode = 5
   BEGIN
	  SELECT * FROM  #sAccTypeRule_GRollingV4 AS satrgaatgrv
   END

   IF @pTestMode = 10
   BEGIN
	SELECT COUNT(1) AS Countr FROM #sCalRollingUp_GRollingV4
	SELECT '#sBPlayCompList_GRollingV4' AS '#sBPlayCompList',* FROM #sBPlayCompList_GRollingV4
	SELECT mabrm.wRollingBPlayHKD_WithoutInstant,* FROM 
	   Rollsmary.dbo.mAgentBalRollingMonth AS mabrm 
	   LEFT JOIN #sBPlayCompList_GRollingV4 AS sbp ON sbp.wCageCodeIn = mabrm.wCageCodeIn
	   WHERE  sbp.wCageCodeIn IS not NULL AND mabrm.wRollingBPlayHKD_WithoutInstant >0 AND mabrm.wYearMth = '201910'
	   ORDER BY mabrm.wRollingBPlayHKD_WithoutInstant desc
   END 

   IF @pRtnResult = 'Y'
   BEGIN
		SELECT r.RowIndex, r.AgentCodeIn, r.RsIsMain, r.RecIsUpLevel, r.RecIsUpMaxLevel, r.RankByAgent, r.RollTranDtlRid, r.TranNo, r.WDate, r.CompNo, r.CageCodeIn, r.YearMth, r.RollDateTime,
				r.RollingAmtHKD, r.TotRollingAmtHKD, r.Rule_RollingUpAmt, r.UpToAccountType, 
				TotRollingAmtHKDDesc = SUNERP.dbo.fnFormatAmtMinV4(r.TotRollingAmtHKD), r.Rule_RollingUpAmtDesc, r.TotRollingAmtHKD_Month, r.TotRollingAmtHKD_Month_ExcludeUsed, r.ParamRollDateTimeStartGreaterThan, r.ParamRollDateTimeEnd, 
				r.ParamAccountTypeMin, r.ParamAccountTypeMax
			FROM #sCalRollingUp_GRollingV4 r
			WHERE (@pIsRtnDtl = 'Y' OR r.RsIsMain = 'Y')
			ORDER BY AgentCodeIn,RankByAgent
	END
	ELSE 
	BEGIN
		SELECT @pResultJson = (
			SELECT r.RowIndex, r.AgentCodeIn, r.RsIsMain, r.RecIsUpLevel, r.RecIsUpMaxLevel, r.RankByAgent, r.RollTranDtlRid, r.TranNo, r.WDate, r.CompNo, r.CageCodeIn, r.YearMth, r.RollDateTime,
				r.RollingAmtHKD, r.TotRollingAmtHKD, r.Rule_RollingUpAmt, r.UpToAccountType, 
				TotRollingAmtHKDDesc = SUNERP.dbo.fnFormatAmtMinV4(r.TotRollingAmtHKD), r.Rule_RollingUpAmtDesc, r.TotRollingAmtHKD_Month, r.TotRollingAmtHKD_Month_ExcludeUsed, 
				r.ParamRollDateTimeStartGreaterThan, r.ParamRollDateTimeEnd, r.ParamAccountTypeMin, r.ParamAccountTypeMax
			FROM #sCalRollingUp_GRollingV4 AS r
			WHERE (@pIsRtnDtl = 'Y' OR r.RsIsMain = 'Y')
			FOR JSON PATH
		);

	END

	IF OBJECT_ID('tempdb..#sGamblersList_GRollingV4') IS NOT NULL
		DROP TABLE #sGamblersList_GRollingV4;
	IF OBJECT_ID('tempdb..#sCalRollingUp_GRollingV4') IS NOT NULL
	   DROP TABLE #sCalRollingUp_GRollingV4;
	IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX_GRollingV4') IS NOT NULL
		DROP TABLE #sTelebetTranAPlayBEX_GRollingV4;
	IF OBJECT_ID('tempdb..#sOrgRollTranDtl_GRollingV4') IS NOT NULL
		DROP TABLE #sOrgRollTranDtl_GRollingV4;
	IF OBJECT_ID('tempdb..#sYearMthList_GRollingV4') IS NOT NULL
		DROP TABLE #sYearMthList_GRollingV4;
	IF OBJECT_ID('tempdb..#sBPlayCompList_GRollingV4') IS NOT NULL
		DROP TABLE #sBPlayCompList_GRollingV4;
     IF OBJECT_ID('tempdb..#sAccTypeRule_GRollingV4') IS NOT NULL
		DROP TABLE #sAccTypeRule_GRollingV4;
	IF OBJECT_ID('tempdb..#sAgentList_HasRollTranDtl') IS NOT NULL
		DROP TABLE #sAgentList_HasRollTranDtl;
	IF OBJECT_ID('tempdb..#sRollTranDtl_GRollingV4') IS NOT NULL
		DROP TABLE #sRollTranDtl_GRollingV4;
	IF OBJECT_ID('tempdb..#sRollTranDtl_ExcludeUsed_GRollingV4') IS NOT NULL
		DROP TABLE #sRollTranDtl_ExcludeUsed_GRollingV4;
	IF OBJECT_ID('tempdb..#sTotRollingAmtHKD_Month_GRollingV4') IS NOT NULL
		DROP TABLE #sTotRollingAmtHKD_Month_GRollingV4;
	IF OBJECT_ID('tempdb..#sTotRollingAmtHKD_Month_ExcludeUsed_GRollingV4') IS NOT NULL
		DROP TABLE #sTotRollingAmtHKD_Month_ExcludeUsed_GRollingV4;
	IF OBJECT_ID('tempdb..#sAustCompList_GRollingV4') IS NOT NULL
		DROP TABLE #sAustCompList_GRollingV4;
END
GO
