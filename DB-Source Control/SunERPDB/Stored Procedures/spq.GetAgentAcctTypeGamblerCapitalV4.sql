SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAcctTypeGamblerCapitalV4]
 (
	/*
		OP#35474, OP#36675   [新會籍] 尊悅更新條件 (明星 G02)連續兩個月, 在每個月內, 有一場場本金30萬 (包加彩)  --TWO_MONTH_CAPITAL
		舊的數不需要計算, 上線時只會計算新數.
		場館是所有場館  | 場面本金需要兌換番 HKD

	*/
	@pGamblersList NVARCHAR(MAX),
	@pDate  	DATETIME2(7) = null,	    
	@pTestMode  INT = 0,--0 r
	@pIsRtnDtl  CHAR(1) = 'Y',-- Y/N
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT
/*

2020-02-05_11:48:56 OP#36675 會籍計算eRollTran, mAgentBalRollingDay, mAgentBalRollingMonth, Exclude Program Rolling(Rolling/本金/輸嬴數)
2020-02-04_15:24:43 更新


exec  [spq].[GetAgentAcctTypeGamblerCapitalV4]
		N'[{"AgentCodeIn":"2100036139","RollDateTimeStartGreaterThan":"2019-11-20 10:30:29","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G03", "AccountTypeMax":"G05" },
			{"AgentCodeIn":"1600044585"},
			{"AgentCodeIn":"2100022300"},
			{"AgentCodeIn":"10000000010090"}]'
	    ,'Y',null,0,'','Y',''

exec  [spq].[GetAgentAcctTypeGamblerCapitalV4]
		N'[{"AgentCodeIn":"2100036139","RollDateTimeStartGreaterThan":"2019-11-20 10:30:29","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G03", "AccountTypeMax":"G05" },
			{"AgentCodeIn":"1600044585"},
			{"AgentCodeIn":"2100022300"},
			{"AgentCodeIn":"10000000010090"}]'
	    ,'Y','2019-10-30',0,'','Y',''

exec  [spq].[GetAgentAcctTypeGamblerCapitalV4]
		N'[{"AgentCodeIn":"2100036139","RollDateTimeStartGreaterThan":"2019-11-20 10:30:29","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G03", "AccountTypeMax":"G05" },
			{"AgentCodeIn":"1600044585"},
			{"AgentCodeIn":"2100022300"},
			{"AgentCodeIn":"10000000010090"},
			{"AgentCodeIn":"9500027722"}]'
	    ,'Y','2019-09-20',0,'','Y',''
			
*/
 )
AS
BEGIN
/*
OP#35474 要點:
OP#35474.P1.連續兩個月, 所以只需要看本月 &上個月兩個月
OP#35474.P2.本金要轉為港幣算, 即折算30萬港幣
OP#35474.P3.現時會籍計算的場館， 所以只用A數  +B數(B數只計菲律賓+西港)的場館
OP#35474.P4.加上澳洲場館(澳洲 - 悉尼星城 & 澳洲 - 墨爾本皇冠): 按點計算  參考SP: Rollsmary.spq.GetForeignTranDtlV2
OP#35474.P5.以上場館(會籍場館 + 澳洲), 只要兩個月有即可, 不用相同的場館.

*/

   -----Declare Table----------------
	BEGIN

		DECLARE @sNow                   DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
				@sLongTermDateTime      DATETIME2(7) = '2099-12-31 23:59:59', --永久用2099
				@sNullDateUseMinCompare DATE         = '1900-01-01', --爲了方便處理包括null值的Data的對比是否相等, 加上了Min date
				@sLoopMth				INT			= 1,--OP#35474.P1.連續兩個月, 所以只需要看本月 &上個月兩個月
				@sLastUpdNow			DATETIME2(7) = dbo.fnUTC8Now(), 
				@s10K					NUMERIC(18,4) = 10000,--萬
				@sIsCalDateInLastDayOfMonth     VARCHAR(1),--Y/N 如果@pDate是一個月最後一日,則到期日爲今天的不算, 並且有效期改爲按日對比
				@sMinCapitalAmtHKD		NUMERIC(18,4) = 300000;--30萬

		 SET @pDate  = ISNULL(@pDate, @sNow);
		 SET @sIsCalDateInLastDayOfMonth =  IIF(DATEDIFF(DAY,EOMONTH(@pDate), @pDate) = 0, 'Y','N'); --Check是否是一個月最後一天
		--玩家AgentList
		CREATE TABLE #sGamblersList_CapitalV4
			(
				ParamInSeq                   INT         IDENTITY(1, 1),
				AgentCodeIn                  VARCHAR(14),
				ParamInRank                  INT,
				RollDateTimeStartGreaterThan DATETIME2(7),
				RollDateTimeEnd              DATETIME2(7),
				AccountTypeOrg				 VARCHAR(10),
				AccountTypeMin               VARCHAR(10)
					DEFAULT ('G02'), ---G02, 用於計算升級
				AccountTypeMax               VARCHAR(10)
					DEFAULT ('G06') --G06
			);
		CREATE  INDEX IDX_GamblersList_CapitalV4 ON #sGamblersList_CapitalV4(AgentCodeIn);
		
		
		CREATE TABLE #sCalRollingUp_CapitalV4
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
			RollingAmtHKD                NUMERIC(38, 6)  DEFAULT(0),
			RollingAmtHKD_OneGame		 NUMERIC(38, 6),
			SysRemark					 NVARCHAR(max),
			TotRollingAmtHKD              NUMERIC(38, 6)  DEFAULT(0),
			Rule_RollingUpAmt				NUMERIC(38, 6),
			UpToAccountType              VARCHAR(10),
			TotRollingAmtHKDDesc		 NVARCHAR(50),
			Rule_RollingUpAmtDesc		 NVARCHAR(50) ,			
			TotRollingAmtHKD_Month        NUMERIC(38, 6)  DEFAULT(0),
			TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6) DEFAULT(0),
			ParamRollDateTimeStartGreaterThan DATETIME2(7),
			ParamRollDateTimeEnd              DATETIME2(7),
			ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
			ParamAccountTypeMax               VARCHAR(10) --G06
		);
		CREATE  INDEX IDX_RtnList_CapitalV4 ON #sCalRollingUp_CapitalV4(AgentCodeIn);
		CREATE  INDEX IDX_RtnList_CapitalV4_Rank ON #sCalRollingUp_CapitalV4(AgentCodeIn,RankByAgent); 
		CREATE  INDEX IDX_RtnList_CapitalV4_RankByAgent ON #sCalRollingUp_CapitalV4(RankByAgent); 
		CREATE  INDEX IDX_RtnList_CapitalV4_RowIndex ON #sCalRollingUp_CapitalV4(RowIndex); 

		CREATE TABLE #sCageList_CapitalV4 (
			CompNo INT,
			CageCodeIn VARCHAR(14)
		);

		
		--用於查最近多少個月
		CREATE TABLE #sYearMthList_CapitalV4 (
			wYearMth	VARCHAR(6),
			wMthCount	INT
		);

		--轉碼層級Rule
		CREATE TABLE #sAccTypeRule_CapitalV4  (
			RuleGroup VARCHAR(14),
			AccountType VARCHAR(10),
			AccountTypeRuleGade INT,
			RuleCheckType VARCHAR(50),
			RollingUpAmt NUMERIC(18,4),
			RollingUpAmtDesc NVARCHAR(50)
		);
		

		-----取得開數 Agent wRatio =0, 有B數單爲偷食
		CREATE TABLE #sTelebetTranAPlayBEX_CapitalV4 
		(
			AdmissionID BIGINT
		);
	
		 
		----B數要算的公司（只計菲律賓+西港再除以2）
		CREATE TABLE #sBPlayCompList_CapitalV4(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);

		--大於30萬港幣本金List
		CREATE TABLE #sCapitalList_CapitalV4 (
			AgentCodeIn VARCHAR(14),
			CapitalType  VARCHAR(10),--PIT/FOREIGN
			TranRID BIGINT, --PitTranRID/wForeignTranRID
			YearMth VARCHAR(6),
			RecType VARCHAR(10),
			AmtHKD NUMERIC(18, 4),
			PlayType VARCHAR(3)
		);


	END;
	-----End Declare Table----------------


   -------Param In Handle-----------------
   BEGIN
    
		--取得Json Data
		INSERT INTO #sGamblersList_CapitalV4(AgentCodeIn, RollDateTimeStartGreaterThan, RollDateTimeEnd, AccountTypeMin, AccountTypeMax)
			 SELECT AgentCodeIn, RollDateTimeStartGreaterThan, RollDateTimeEnd, AccountTypeMin, AccountTypeMax
				FROM OPENJSON(@pGamblersList) 
				WITH(AgentCodeIn	VARCHAR(14),
					RollDateTimeStartGreaterThan DATETIME2(7),
					RollDateTimeEnd DATETIME2(7),
					AccountTypeMin  VARCHAR(10),---G02, 用於計算升級
					AccountTypeMax  VARCHAR(10) --G06
					);


		UPDATE sg
				SET sg.AccountTypeMin = IIF(sunerp.[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER',sg.AccountTypeMin) = 'Y',sg.AccountTypeMin,'G02'),
					sg.AccountTypeMax = IIF(sunerp.[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER',sg.AccountTypeMax) = 'Y',sg.AccountTypeMax,'G06'),
					sg.RollDateTimeEnd = IIF(sg.RollDateTimeEnd IS NULL, @sNow,sg.RollDateTimeEnd)
			FROM #sGamblersList_CapitalV4 sg	
		

		--去掉重複
		;WITH cteParamInRank  AS (
			SELECT sg.ParamInSeq, ParamInRank = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY sg.AccountTypeMin DESC,sg.RollDateTimeStartGreaterThan DESC)
				FROM #sGamblersList_CapitalV4 sg
		)
		UPDATE sg
			 SET sg.ParamInRank = cpr.ParamInRank
			FROM #sGamblersList_CapitalV4 AS sg
			INNER JOIN cteParamInRank cpr ON sg.ParamInSeq = cpr.ParamInSeq;

		DELETE  #sGamblersList_CapitalV4  WHERE ParamInRank > 1;

		
		--End Json Data

	END

   -------End  Param In Handle-----------------

   --------取得原始Data-----------
   BEGIN

   		-- Get Loop Period, 用於查本月 + 前幾個月
		WHILE @sLoopMth >= 0 BEGIN
			INSERT INTO #sYearMthList_CapitalV4 (wYearMth, wMthCount)
			SELECT
				CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @pDate) AS DATETIME2), 112), 
				@sLoopMth

			SET @sLoopMth = @sLoopMth -1
		END

		--B數（只計菲律賓+西港再除以2）
		INSERT INTO #sBPlayCompList_CapitalV4(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

		DELETE yh
			FROM #sYearMthList_CapitalV4 AS yh WHERE yh.wMthCount > (IIF(@sIsCalDateInLastDayOfMonth = 'Y', 1,2))
		
		IF @pTestMode = 20
		BEGIN
			SELECT * FROM #sYearMthList_CapitalV4
		END

		--轉碼Rule
		INSERT INTO #sAccTypeRule_CapitalV4(RuleGroup, AccountType, AccountTypeRuleGade, RuleCheckType, RollingUpAmt, RollingUpAmtDesc)	
		 SELECT 'GAMBLER', 'G02', 2, 'TWO_MONTH_CAPITAL',@sMinCapitalAmtHKD, N'連續兩個月, 在每個月內, 有一場場本金30萬 (包加彩)'



   		INSERT INTO #sTelebetTranAPlayBEX_CapitalV4(AdmissionID )
				SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
				FROM SUNERP.dbo.TelebetTran tt
				INNER JOIN #sGamblersList_CapitalV4 AS  sgl ON   tt.AgentCodeIn = sgl.AgentCodeIn
				INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
				INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
				INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
				WHERE ebpta.wRatio = 0;

		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1004';
			SET @sLastUpdNow = GETDATE();
			SELECT * from #sBPlayCompList_CapitalV4;
		END

		--OP#35474.P3.現時會籍計算的場館， 所以只用A數  +B數(B數只計菲律賓+西港)的場館
		;With cteAllRollTranOrg AS
		 (
			SELECT RowID, wAgentCodeIn, wTranNo, wTelbSessionID, wShowType, wProgramCentreRID FROM RollsMary.arch.vwRollTran WITH (nolock) 
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wTelbSessionID, wShowType, wProgramCentreRID FROM RollsMary.dbo.eRollTran WITH (nolock)
		 ),cteAllRollTranUpd AS (
		 	SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
						wTranNo,  wTelbSessionID, wAgentCodeIn, wProgramCentreRID
				FROM cteAllRollTranOrg AS ert
				LEFT JOIN #sTelebetTranAPlayBEX_CapitalV4 AS  ttapb ON wTelbSessionID = ttapb.AdmissionID
				WHERE ert.wProgramCentreRID IS NULL --OP#36675 Exclude Program Rolling(/本金/輸嬴數)
		 ),
		 cteCapitalList AS (
			 SELECT pt.AgentCodeIn, pt.RowID AS PitTranRID, wYearMth = ptc.PitYear + ptc.PitMonth, ptc.RecType, 
					SUM(IIF(ISNULL(crt.wShowType, '') IN ('', 'BX', 'BEX', 'E') OR sbpc.wCageCodeIn IS NOT NULL, ptc.Amt * pt.FxRate,0)) AS AmtHKD,
					   PlayType = IIF(crt.wShowType IN( '', 'BX', 'E' ) OR (crt.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
				--INTO #sAgentCapitalList
				FROM #sGamblersList_CapitalV4 AS  sal WITH(NOLOCK)
					INNER JOIN #sYearMthList_CapitalV4 syml ON  syml.wMthCount <= 1 --OP#35474.P1.連續兩個月, 所以只需要看本月 &上個月兩個月
					INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = sal.AgentCodeIn
					INNER JOIN SUNERP.dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = pt.RowID AND ptc.PitYear + ptc.PitMonth = syml.wYearMth
					INNER JOIN cteAllRollTranUpd crt ON crt.wTranNo = pt.RollTranNo
					LEFT JOIN #sTelebetTranAPlayBEX_CapitalV4 tttab ON tttab.AdmissionID = pt.AdmissionID
					LEFT JOIN  #sBPlayCompList_CapitalV4  sbpc ON pt.CageCodeIn = sbpc.wCageCodeIn
					WHERE   ptc.RecStatus = 'A'  AND 
							ptc.RecType IN ('CAPITAL') 
					GROUP BY pt.AgentCodeIn, pt.RowID, ptc.PitYear, ptc.PitMonth, ptc.RecType,IIF(crt.wShowType IN( '', 'BX', 'E' ) OR (crt.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
					HAVING(SUM( ptc.Amt * pt.FxRate) >= @sMinCapitalAmtHKD) --OP#35474.P2.本金要轉為港幣算, 即折算30萬港幣
		)
		--OP#35474.P3. 最近2個月, 本金30萬 (包加彩)的Record
		INSERT INTO #sCapitalList_CapitalV4(AgentCodeIn,CapitalType,TranRID, YearMth, RecType, AmtHKD, PlayType)
			SELECT c.AgentCodeIn, 'PIT', c.PitTranRID, c.wYearMth, c.RecType, c.AmtHKD, c.PlayType
				FROM cteCapitalList c;


		--OP#35474.P4.加上澳洲場館(澳洲 - 悉尼星城 & 澳洲 - 墨爾本皇冠): 按點計算  參考SP: Rollsmary.spq.GetForeignTranDtlV2
		;WITH cteAllForeignTran AS (
		   SELECT eft.RowID,  eft.wGameSiteCode, eft.wAgentCodeIn, eft.wCurDateTime, eft.wPeriodCodeIn, eft.wCageCodeIn FROM Rollsmary.dbo.eForeignTran AS eft
		   UNION ALL
		   SELECT vft.RowID,  vft.wGameSiteCode, vft.wAgentCodeIn,  vft.wCurDateTime, vft.wPeriodCodeIn, vft.wCageCodeIn  FROM Rollsmary.arch.vwForeignTran AS vft 
		),
		cteAllForeignTranDtl AS (
			SELECT eftd.RowID, eftd.wForeignTranRID, eftd.wSeqNo, eftd.wCurDateTime, eftd.wAgentCodeIn, eftd.wCapital, eftd.wCapitalFxRate, eftd.wCapitalFxRateDiv,eftd.wCapitalCurrCode FROM Rollsmary.dbo.eForeignTranDtl AS eftd
			UNION ALL
			SELECT vftd.RowID, vftd.wForeignTranRID, vftd.wSeqNo, vftd.wCurDateTime, vftd.wAgentCodeIn,  vftd.wCapital,  vftd.wCapitalFxRate, vftd.wCapitalFxRateDiv,  vftd.wCapitalCurrCode FROM Rollsmary.arch.vwForeignTranDtl AS vftd 
		),
		cteAllForeignTranDtlRoll AS (
			  SELECT  eftdr.wCapital,  eftdr.wForeignTranDtlRID FROM Rollsmary.dbo.eForeignTranDtlRoll AS eftdr
			  UNION ALL
			  SELECT vftdr.wCapital,  vftdr.wForeignTranDtlRID FROM Rollsmary.arch.vwForeignTranDtlRoll AS vftdr 
		),
		cteForeignTranDtlMaxSeq AS (
			SELECT 
				eftd.wForeignTranRID, 
				MAX(eftd.wSeqNo) AS wMaxSeqNo,
				SUM(ISNULL(eftdr.wCapital, 0)) AS wCapital
			FROM cteAllForeignTranDtl eftd
			LEFT JOIN cteAllForeignTranDtlRoll eftdr
				ON eftd.RowID = eftdr.wForeignTranDtlRID
			GROUP BY eftd.wForeignTranRID
		),  
		cteForeignTranRoll AS (
			SELECT 	eftdr.wForeignTranDtlRID,
				SUM(eftdr.wCapital) AS wCapital
			FROM cteAllForeignTranDtlRoll eftdr
			GROUP BY eftdr.wForeignTranDtlRID
		),
		cteForeignTranCapitalList AS (
			SELECT
				eftd.wAgentCodeIn,
				eftd.wForeignTranRID,
				msp.wYear +msp.wMonth AS wYearMth,		
				ISNULL(cftr.wCapital, eftd.wCapital) AS wCapital, 
				Rollsmary.dbo.fnZeroThanOneElseValue(eftd.wCapitalFxRate) / Rollsmary.dbo.fnZeroThanOneElseValue(eftd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate
			FROM cteAllForeignTranDtl eftd
				INNER JOIN #sGamblersList_CapitalV4 AS sgl ON eftd.wAgentCodeIn = sgl.AgentCodeIn
				INNER JOIN cteAllForeignTran eft ON eftd.wForeignTranRID = eft.RowID
				INNER JOIN cteForeignTranDtlMaxSeq cftd ON cftd.wForeignTranRID = eft.RowID
				INNER JOIN Rollsmary.dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = eft.wPeriodCodeIn
				INNER JOIN #sYearMthList_CapitalV4 AS syml ON syml.wYearMth  = msp.wYear +msp.wMonth
				LEFT JOIN cteForeignTranRoll cftr ON cftr.wForeignTranDtlRID = eftd.RowID
			WHERE eft.wGameSiteCode IN('203','205') --澳洲 - 悉尼星城  & 澳洲 - 墨爾本皇冠
				AND (eftd.wSeqNo = cftd.wMaxSeqNo)				
	
		)
		----CapitalType: PIT/FOREIGN
		INSERT INTO #sCapitalList_CapitalV4(AgentCodeIn, CapitalType, TranRID, YearMth, RecType, AmtHKD, PlayType)
			SELECT cftc.wAgentCodeIn, 'FOREIGN', cftc.wForeignTranRID, cftc.wYearMth, 'FOREIGN', cftc.wCapital *  wLastSeqCapitalFxRate, ''
				FROM cteForeignTranCapitalList cftc
				WHERE (cftc.wCapital *  wLastSeqCapitalFxRate) >=@sMinCapitalAmtHKD


       IF @pTestMode = 20
	   BEGIN
			SELECT '###sCapitalList_CapitalV4',* FROM #sCapitalList_CapitalV4
	   END

	 

		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1007';
			SET @sLastUpdNow = GETDATE();
		END
	
		
		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1003';
			SET @sLastUpdNow = GETDATE();
		END
	


   END
   --------END 取得原始Data-----------

   ---------本金30萬-----------------
   BEGIN
	   PRINT(N'本金30萬')
	  ;WITH cteCapitalByMonthList AS (
			SELECT AgentCodeIn,c.YearMth,
					AmtHKD = MIN(c.AmtHKD),
					SysRemark = LEFT(STRING_AGG(CONCAT(c.CapitalType,',TranRID=',c.TranRID,', AmtHKD=',c.AmtHKD),','),28)
				FROM #sCapitalList_CapitalV4 c
				GROUP BY AgentCodeIn,c.YearMth
		),cteCapitalList AS (
			SELECT cm.AgentCodeIn,COUNT(1) AS CapitalMonth, YearMth = MAX(cm.YearMth),
				AmtHKD = MIN(cm.AmtHKD), 
				SysRemark =STRING_AGG(CONCAT('YearMth=',cm.YearMth,' ',cm.SysRemark), ',')
			FROM cteCapitalByMonthList cm
			GROUP BY cm.AgentCodeIn
			HAVING(COUNT(1) > 1) --OP#35474.P5.以上場館(會籍場館 + 澳洲), 只要兩個月有即可, 不用相同的場館.
		)
		INSERT INTO #sCalRollingUp_CapitalV4(AgentCodeIn, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, 
			ParamAccountTypeMin, ParamAccountTypeMax, RankByAgent,  TranNo, WDate, CompNo, CageCodeIn, YearMth,  RollDateTime, OutDateTime,  
			RollingAmtHKD_OneGame,  Rule_RollingUpAmt, UpToAccountType,  Rule_RollingUpAmtDesc, SysRemark
		 )
		SELECT	
				ccl.AgentCodeIn, -- AgentCodeIn - varchar(14)
			'Y'  , -- RsIsMain - char(1)
			'Y'  , -- RecIsUpLevel - char(1)
			'Y'  , -- RecIsUpMaxLevel - char(1)
			NULL, -- RollDateTimeStartGreaterThan - datetime2(7)
			null, -- RollDateTimeEnd - datetime2(7)
			sg.AccountTypeMin  , -- AccountTypeMin - varchar(10)
			sg.AccountTypeMax  , -- AccountTypeMax - varchar(10)
			1   , -- RankByAgent - bigint
			null  , -- TranNo - varchar(14)
			@pDate, -- WDate - date
			0   , -- CompNo - int
			''  , -- CageCodeIn - varchar(14)
			ccl.YearMth  , -- YearMth - varchar(6)
			null, -- OutDateTime - datetime2(7)
			null, 
			ccl.AmtHKD, -- RollingAmtHKD_OneGame - numeric(38, 6)
			atr.RollingUpAmt, -- Rule_RollingUpAmt - numeric(38, 6)
			atr.AccountType  , -- UpToAccountType - varchar(10)
			atr.RollingUpAmtDesc,  -- Rule_RollingUpAmtDesc - nvarchar(50)
			ccl.SysRemark
		FROM cteCapitalList AS ccl
		INNER JOIN  #sGamblersList_CapitalV4 sg ON sg.AgentCodeIn = ccl.AgentCodeIn
		LEFT JOIN	#sAccTypeRule_CapitalV4 atr ON 1 = 1
			   		 
	;WITH cteRollingNotRec AS (
		SELECT gl.ParamInSeq, gl.AgentCodeIn, gl.ParamInRank, gl.RollDateTimeStartGreaterThan, gl.RollDateTimeEnd, gl.AccountTypeMin, gl.AccountTypeMax
			FROM #sGamblersList_CapitalV4 AS gl
			LEFT JOIN #sCalRollingUp_CapitalV4 AS r ON r.RsIsMain = 'Y' AND gl.AgentCodeIn = r.AgentCodeIn
			WHERE r.RowIndex IS NULL
	)
	INSERT INTO #sCalRollingUp_CapitalV4(AgentCodeIn, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax, RankByAgent, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, RollingAmtHKD, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed)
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
	  SELECT * FROM  #sAccTypeRule_CapitalV4 AS satrgaatgrv
   END

   IF @pTestMode = 10
   BEGIN
   SELECT COUNT(1) AS Countr FROM #sCalRollingUp_CapitalV4
   END 

   IF @pRtnResult = 'Y'
   BEGIN
		SELECT r.*
			FROM #sCalRollingUp_CapitalV4 r
			WHERE @pIsRtnDtl = 'Y' OR r.RsIsMain = 'Y'
			ORDER BY AgentCodeIn,RankByAgent
	END
	ELSE 
	BEGIN
		SELECT @pResultJson = (
			SELECT *
				FROM #sCalRollingUp_CapitalV4 AS r
				WHERE @pIsRtnDtl = 'Y' OR r.RsIsMain = 'Y'
				FOR JSON PATH
		);

	END

	IF OBJECT_ID('tempdb..#sGamblersList_CapitalV4') IS NOT NULL
		DROP TABLE #sGamblersList_CapitalV4;
	IF OBJECT_ID('tempdb..#sCalRollingUp_CapitalV4') IS NOT NULL
	   DROP TABLE #sCalRollingUp_CapitalV4;
	IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX_CapitalV4') IS NOT NULL
		DROP TABLE #sTelebetTranAPlayBEX_CapitalV4;
	IF OBJECT_ID('tempdb..#sYearMthList_CapitalV4') IS NOT NULL
		DROP TABLE #sYearMthList_CapitalV4;
	IF OBJECT_ID('tempdb..#sBPlayCompList_CapitalV4') IS NOT NULL
		DROP TABLE #sBPlayCompList_CapitalV4;
    IF OBJECT_ID('tempdb..#sAccTypeRule_CapitalV4') IS NOT NULL
		DROP TABLE #sAccTypeRule_CapitalV4;
	IF OBJECT_ID('tempdb..#sCapitalList_CapitalV4') IS NOT NULL
		DROP TABLE #sCapitalList_CapitalV4;
	IF OBJECT_ID('tempdb..#sCageList_CapitalV4') IS NOT NULL
		DROP TABLE #sCageList_CapitalV4;

END
GO
