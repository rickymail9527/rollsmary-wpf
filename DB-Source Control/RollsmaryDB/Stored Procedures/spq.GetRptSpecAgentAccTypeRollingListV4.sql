SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptSpecAgentAccTypeRollingListV4]
/*
--OP#35850 FEATURE [新會籍] 需要把列表內戶口的數據填補
exec RollsMary.[spq].[GetRptSpecAgentAccTypeRollingListV4] '','SHARE'  --股東
exec RollsMary.[spq].[GetRptSpecAgentAccTypeRollingListV4] '','GAMBLER'  --玩家
exec RollsMary.[spq].[GetRptSpecAgentAccTypeRollingListV4] '','AGENT'  --代理
exec RollsMary.[spq].[GetRptSpecAgentAccTypeRollingListV4] '1000010291' --查某個Agent

--2019-12-17_18:32:14
*/
(
	@pAgentCodeIn NVARCHAR(max) = '',
	@pType   VARCHAR(20) = '' -- GAMBLER/AGENT/SHARE/
)
AS
BEGIN
	DECLARE @sCurPeriod VARCHAR(6),
			 @sCurDateTime DATETIME2(7) = dbo.fnUTC8Now(),
			 @sLastUpdateAccountTypeFromDateTime DATETIME2(7), 
			 @sLastUpdateAccountTypeToDateTime DATETIME2(7)

	SET @sCurPeriod = FORMAT(DATEADD(DAY, 1, @sCurDateTime), 'yyyyMM'); --參考sp：[RollsMary].[spa].[DailyAgentAccountTypeUpDownV4]
	SET @sLastUpdateAccountTypeFromDateTime =DATEADD(HOUR,8,DATEADD(DAY,-1,CONVERT(DATETIME2,CONVERT(char(8),DATEADD(DAY, 1, @sCurDateTime),120)+'01')))  --計算上个月最后一天8点
	SET @sLastUpdateAccountTypeToDateTime = DATEADD(HOUR,8,DATEADD(DAY,-1,CONVERT(DATETIME2,CONVERT(CHAR(8),DATEADD(MONTH,1,DATEADD(DAY, 1, @sCurDateTime)),120)+'01'))) --計算本月的最后一天8点
/*

需要gen 的數據:
不做特批可達身份 (這個戶口, 原身這個戶口, 靠轉碼是達到什麼身份)
本戶連下線已過期最長天數 (欠M天期)
本月本戶轉碼
上月本戶轉碼 
上上月本戶轉碼
本月本戶連下線轉碼
上月本戶連下線轉碼
上上月本戶連下線轉碼
本月本戶單場最高轉碼
上月本戶單場最高轉碼
上上月本戶單場最高轉碼
本月下水  (本月輸的總數) - 不連下線
上月下水 (上個月 11月輸的總數)  - 不連下線
上上月下水 (上上個月 10月輸的總數)  - 不連下線
*/
DECLARE @sAgentListJson NVARCHAR(max), @sResultJson NVARCHAR(max)
CREATE TABLE #sAgentAccountTypeCal  ( [AgentCodeIn] varchar(14), [AccountTypeFm] varchar(10), [MemberDateFm] datetime2(7), [LevelDateFm] datetime2(7), 
			[AccountTypeCal] varchar(10), [MemberDateCal] datetime2(7), [LevelDateCal] datetime2(7), [AccountTypeTo] varchar(10), [MemberDateTo] datetime2(7), [LevelDateTo] datetime2(7) )
	
	CREATE TABLE #sParamInList_GetRptSpecAgentAccTypeRollingListV4
	(		
		wAgentCodeIn VARCHAR(14)
	)
--取得RuleGroup
	CREATE TABLE #sAgentRuleGroupList_GetRptSpecAgentAccTypeRollingListV4
	(		
		AgentCodeIn	   VARCHAR(14),
		RuleGroup		VARCHAR(14),
		RuleGroupDesc	NVARCHAR(300),
		AgentLevel	    INT,
		HasFind		  CHAR(1) DEFAULT 'N'
	);

	IF LEFT(LTRIM(@pAgentCodeIn),1) = '{' OR LEFT(LTRIM(@pAgentCodeIn),1) =  '[' BEGIN
		INSERT #sParamInList_GetRptSpecAgentAccTypeRollingListV4(wAgentCodeIn)
		SELECT AgentCodeIn
		FROM OPENJSON(@pAgentCodeIn)
		WITH(AgentCodeIn varchar(14));
	END 
	ELSE BEGIN
			INSERT #sParamInList_GetRptSpecAgentAccTypeRollingListV4(wAgentCodeIn)
			SELECT @pAgentCodeIn
	END

	IF EXISTS(SELECT 1 FROM #sParamInList_GetRptSpecAgentAccTypeRollingListV4)
	BEGIN
		SET @sAgentListJson = ''
			SELECT @sAgentListJson =  (
				SELECT AgentCodeIn = ma.wAgentCodeIn
				FROM dbo.mAgent ma  
				INNER JOIN  #sParamInList_GetRptSpecAgentAccTypeRollingListV4 v ON ma.wAgentCodeIn = v.wAgentCodeIn
				WHERE ma.wType = 'AGENT' 
				FOR JSON PATH
			);
	END
	ELSE 
	BEGIN
	  SET @sAgentListJson = ''
			SELECT @sAgentListJson =  (
				SELECT AgentCodeIn = ma.wAgentCodeIn
				FROM dbo.mAgent ma  
				WHERE ma.wType = 'AGENT' 
				FOR JSON PATH
			);
   END
		INSERT INTO #sAgentRuleGroupList_GetRptSpecAgentAccTypeRollingListV4(AgentCodeIn, RuleGroup, RuleGroupDesc,AgentLevel, HasFind)
			EXEC SUNERP.spq.GetAgentRuleGroupV4  @sAgentListJson,  'N'

  IF ISNULL(@pType,'') <> ''
  BEGIN
	DELETE  FROM #sAgentRuleGroupList_GetRptSpecAgentAccTypeRollingListV4 WHERE RuleGroup <> @pType
  END


/*	@pAgentList NVARCHAR(max),
	@pUpdDataAction VARCHAR(20),
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT*/
	SET @sAgentListJson = ''
	SELECT @sAgentListJson = (
		SELECT wAgentCodeIn   = ma.AgentCodeIn 
		 FROM #sAgentRuleGroupList_GetRptSpecAgentAccTypeRollingListV4  ma 
		--INNER JOIN SUNERP_Log.dbo.SpecAccountTypeCal20191217 spec ON ma.wAgentCodeIn = spec.AgentCodeIn
		--WHERE ma.wType = 'AGENT' AND (ISNULL(@pAgentCodeIn,'')  = '' OR ma.wAgentCodeIn = @pAgentCodeIn)
		FOR JSON PATH
	);
	EXEC SUNERP.spq.GetAgentAccTypeCalAccountTypeV4 @pAgentList=@sAgentListJson, -- nvarchar(max)
		@pUpdDataAction='MANUAL_RECAL', -- char(1)
		@pRtnResult='N', -- char(1)
		@pResultJson=@sResultJson OUTPUT -- nvarchar(max)


	INSERT INTO #sAgentAccountTypeCal(AgentCodeIn, AccountTypeFm, MemberDateFm, LevelDateFm,AccountTypeCal, MemberDateCal, LevelDateCal, AccountTypeTo, MemberDateTo, LevelDateTo)
		SELECT AgentCodeIn, AccountTypeFm, MemberDateFm, LevelDateFm,AccountTypeCal, MemberDateCal, LevelDateCal, AccountTypeTo, MemberDateTo, LevelDateTo
			FROM OPENJSON(@sResultJson)
			WITH(
			[AgentCodeIn] varchar(14), [AccountTypeFm] varchar(10), [MemberDateFm] datetime2(7), [LevelDateFm] datetime2(7), 
			[AccountTypeCal] varchar(10), [MemberDateCal] datetime2(7), [LevelDateCal] datetime2(7), [AccountTypeTo] varchar(10), [MemberDateTo] datetime2(7), [LevelDateTo] datetime2(7)
			);
		
	

	CREATE TABLE #sRtnAgentAccountType(
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wAgentStatus CHAR(1),
		wAgentAccountType VARCHAR(10),
		wSnapShotAccountType VARCHAR(10),
		wLastUpdateAccountType VARCHAR(10),
		wMthEndAccountType VARCHAR(10),
		wMthEndAccountTypeCodeCName NVARCHAR(50),
		wAgentCName NVARCHAR(50),--戶主名稱	
		wAccountType_Cal VARCHAR(10),--不做特批可達身份 
		wAccountTypeName_Cal NVARCHAR(30), ----不做特批可達身份 CName 
		wIOUOverDayWithDownline INT DEFAULT 0,--本戶連下線已過期最長天數 (欠M天期)
		wRollingAmtHKD_ThisMonth NUMERIC(22,4) DEFAULT 0, --本戶本月轉碼	
		wRollingAmtHKD_Pre1Month NUMERIC(22,4) DEFAULT 0, --上月本戶轉碼	
		wRollingAmtHKD_Pre2Month NUMERIC(22,4) DEFAULT 0,--上上月本戶轉碼	
		wRollingAmtWithDownlineHKD_ThisMonth NUMERIC(22,4) DEFAULT 0, --本月本戶連下線轉碼		
		wRollingAmtWithDownlineHKD_Pre1Month NUMERIC(22,4) DEFAULT 0, --上月本戶連下線轉碼	
		wRollingAmtWithDownlineHKD_Pre2Month NUMERIC(22,4) DEFAULT 0,--上上月本戶連下線轉碼
		wRollingAmtOnGameMaxHKD_ThisMonth NUMERIC(22,4) DEFAULT 0, --本月本戶單場最高轉碼
		wRollingAmtOnGameMaxHKD_Pre1Month NUMERIC(22,4) DEFAULT 0,--上月本戶單場最高轉碼
		wRollingAmtOnGameMaxHKD_Pre2Month NUMERIC(22,4) DEFAULT 0, --上上月本戶單場最高轉碼
		wWinLossHKD_ThisMonth NUMERIC(22,4) DEFAULT 0, --本月下水  (本月輸的總數) - 不連下線
		wWinLossHKD_Pre1Month NUMERIC(22,4) DEFAULT 0,--上月下水 (上個月 11月輸的總數)  - 不連下線
		wWinLossHKD_Pre2Month NUMERIC(22,4) DEFAULT 0 --上上月下水 (上上個月 10月輸的總數)  - 不連下線

	)
	CREATE INDEX index_AgentCodeIn ON #sRtnAgentAccountType(wAgentCodeIn)

	CREATE TABLE #sYearMthList (
		wYearMth VARCHAR(6),
		wMthCount int
	);

	----B數（只計菲律賓+西港再除以2）
	CREATE TABLE #sBPlayCompList(
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
	);

	-----取得開數 Agent wRatio =0, 有B數單爲偷食
	CREATE TABLE #TelebetTranAPlayBEX_Cal
	(
			AdmissionID BIGINT
	)


	--本戶轉碼
	CREATE TABLE #sAgentRollingList  (
		wAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wMthCount INT,
		wRollingAmtHKD NUMERIC(22,4)
	);

	--本戶連下線轉碼
	CREATE TABLE #sAgentRollingWithDownlineList  (
		wAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wMthCount INT,
		wRollingAmtWithDownlineHKD NUMERIC(22,4)
	);

	--單場最高轉碼
	CREATE TABLE #sAgentRollTranOneGame (
		wAgentCodeIn VARCHAR(14),
		wTranNo VARCHAR(14),
		wYearMth VARCHAR(6),
		wMthCount INT,
		wOutDateTime DATETIME2(7),
		wRollingAmtHKD_OneGameMax NUMERIC(18,4)
	);

	--本月上下數
	 CREATE TABLE #sAgentWinLoss (
		wAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wMthCount INT,
		wWinLossHKD NUMERIC(18,4)
	);

	
	CREATE TABLE #sOrgPitTranCapital(
		AgentCodeIn VARCHAR(14),
		PitTranRID BIGINT,
		wYearMth VARCHAR(6),
		wMthCount INT,
		RecType VARCHAR(10),
		Amt NUMERIC(18,4),
		PlayType VARCHAR(1)
	)
  --  用於算欠M天期
	CREATE TABLE #sAgentMarkerDownLineAgent(
			wAgentCodeIn		VARCHAR(14),
			wLvlAgentCodeIn		VARCHAR(14)
		);

	--用於算欠M, 查沒有壞賬的戶口List
	CREATE TABLE #sAgentNonBadDebtLst (
			wAgentCodeIn		VARCHAR(14)
		);


	--B數（只計菲律賓+西港再除以2）
	INSERT INTO #sBPlayCompList(wCompNo, wCageCodeIn)
		SELECT mc.wCompNo,mc.wCageCodeIn		
			FROM dbo.mCage AS mc INNER JOIN		
			dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
			WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';


	INSERT INTO #sYearMthList(wYearMth, wMthCount)
		VALUES('201912', -- wYearMth - varchar(6)
		0   -- wMthCount - int
			),('201911', -- wYearMth - varchar(6)
		1   -- wMthCount - int
			),('201910', -- wYearMth - varchar(6)
		2   -- wMthCount - int
			),('201909', -- wYearMth - varchar(6)
		3   -- wMthCount - int
			)


	  INSERT INTO #TelebetTranAPlayBEX_Cal(AdmissionID )
				SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
				FROM SUNERP.dbo.TelebetTran tt
				INNER JOIN #sRtnAgentAccountType AS sgl ON   tt.AgentCodeIn = sgl.wAgentCodeIn
				INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
				INNER JOIN dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
				INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
				WHERE ebpta.wRatio = 0;




	;WITH cteAgentAccountType AS (
		SELECT ma.wAgentCodeIn,ma.wAgentCode,ma.wStatus, ma.wAccountType,ma.wCName
		FROM dbo.mAgent ma  
		INNER JOIN #sAgentRuleGroupList_GetRptSpecAgentAccTypeRollingListV4 sag ON ma.wAgentCodeIn = sag.AgentCodeIn
		--INNER JOIN SUNERP_Log.dbo.SpecAccountTypeCal20191217 spec ON ma.wAgentCodeIn = spec.AgentCodeIn
		WHERE ma.wType = 'AGENT' 
	)
	INSERT INTO #sRtnAgentAccountType
	(
		wAgentCodeIn,
		wAgentCode,
		wAgentStatus,
		wAgentAccountType,
		wSnapShotAccountType,
		wLastUpdateAccountType,
		wMthEndAccountType,
		wMthEndAccountTypeCodeCName,
		wAgentCName
	)
	SELECT caat.wAgentCodeIn,caat.wAgentCode,caat.wStatus, caat.wAccountType, aats.AccountType,NULL,NULL,'',caat.wCName
	FROM cteAgentAccountType caat
	LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot aats ON aats.AgentCodeIn = caat.wAgentCodeIn AND aats.YearMth = @sCurPeriod 

 ;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.arch.vwRollTran WITH (nolock) 
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.dbo.eRollTran WITH (nolock)
	),
	ctePitWinLoss AS (
	SELECT pt.AgentCodeIn, pt.RowID AS PitTranRID, wYearMth = ptc.PitYear + ptc.PitMonth,wMthCount = MAX(syml.wMthCount), ptc.RecType, SUM(ptc.Amt) AS Amt,
	       PlayType = IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
	FROM #sRtnAgentAccountType AS  ma WITH(NOLOCK)
		INNER JOIN #sYearMthList syml ON  syml.wMthCount <= 3
	INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN SUNERP.dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = pt.RowID AND ptc.PitYear + ptc.PitMonth = syml.wYearMth
	INNER JOIN cteAllRollTran cart ON cart.wTranNo = pt.RollTranNo
	LEFT JOIN #TelebetTranAPlayBEX_Cal tttab ON tttab.AdmissionID = pt.AdmissionID
	WHERE   ptc.RecStatus = 'A' 
	GROUP BY pt.AgentCodeIn, pt.RowID, ptc.PitYear, ptc.PitMonth, ptc.RecType,IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
	)
	INSERT INTO #sOrgPitTranCapital(AgentCodeIn, PitTranRID, wYearMth, wMthCount, RecType, Amt, PlayType)
		 SELECT pw.AgentCodeIn, pw.PitTranRID, pw.wYearMth, pw.wMthCount, pw.RecType, pw.Amt, pw.PlayType
			FROM ctePitWinLoss pw;

  --WinLoss
	;WITH cteWinLoss AS (
		SELECT sptc.AgentCodeIn,sptc.wYearMth,wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList WHERE wYearMth =sptc.wYearMth),
		WinLoss = SUM(ISNULL(IIF(sptc.RecType = 'LEAVE',1,-1) *sptc.Amt,0)) * -1
			FROM #sOrgPitTranCapital sptc
			GROUP BY sptc.AgentCodeIn,sptc.wYearMth
	)
	INSERT INTO #sAgentWinLoss(wAgentCodeIn, wYearMth, wMthCount, wWinLossHKD)
		 SELECT cw.AgentCodeIn, cw.wYearMth, cw.wMthCount, cw.WinLoss
			FROM cteWinLoss cw;



	--本戶轉碼
	;WITH cteCurrentAgentRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				mabrm.wYearMth,
				wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList  WHERE wYearMth = mabrm.wYearMth),
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + IIF(sbpcl.wCageCodeIn IS NOT NULL,ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant,0)/2,0)) AS wRollingAmtHKD
			FROM #sRtnAgentAccountType AS  al
			--INNER JOIN #sYearMthList syml
			--	ON syml.wMthCount <= 3
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = al.wAgentCodeIn
				AND mabrm.wYearMth IN(SELECT syml.wYearMth FROM #sYearMthList syml WHERE wMthCount<=3)
			LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn
			GROUP BY
				ma.wAgentCodeIn, mabrm.wYearMth--, syml.wMthCount
	)
	INSERT INTO #sAgentRollingList(wAgentCodeIn, wYearMth,wMthCount, wRollingAmtHKD)
	  SELECT c.wAgentCodeIn,c.wYearMth,wMthCount,c.wRollingAmtHKD FROM cteCurrentAgentRollingList c;

	 --連下線轉碼
	;WITH cteAgentRollingList AS (
			SELECT 
				ma.wAgentCodeIn,
				mabrm.wYearMth,
				wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList  WHERE wYearMth = mabrm.wYearMth),
				SUM(ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + IIF(sbpcl.wCageCodeIn IS NOT NULL,ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant,0)/2,0)) AS wRollingAmtWithDownlineHKD
			FROM #sRtnAgentAccountType AS  al
			INNER JOIN #sYearMthList syml
				ON syml.wMthCount <= 3
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN dbo.mAgentLevel mal
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
				AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
				AND mabrm.wYearMth  = syml.wYearMth
			LEFT JOIN  #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn
			GROUP BY
				ma.wAgentCodeIn, mabrm.wYearMth--,syml.wMthCount
		)
	INSERT INTO #sAgentRollingWithDownlineList(wAgentCodeIn, wYearMth, wMthCount, wRollingAmtWithDownlineHKD)
		SELECT c.wAgentCodeIn,c.wYearMth, c.wMthCount, c.wRollingAmtWithDownlineHKD FROM cteAgentRollingList c;


		--單場原始Data
			;WITH cteAllRollTran AS
			(
				SELECT CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, 
				wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wOutDateTime
				FROM dbo.eRollTran AS ert WITH (NOLOCK)
				LEFT JOIN #TelebetTranAPlayBEX_Cal ttapb
					ON wTelbSessionID = ttapb.AdmissionID
				UNION ALL
				SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wOutDateTime FROM arch.vwRollTran AS vrt WITH (NOLOCK)
			), cteTranNoOneGame AS (
				SELECT ertd.wTranNo, ertd.wAgentCodeIn
					FROM Rollsmary.dbo.eRollTranDtl AS ertd
					INNER JOIN Rollsmary.dbo.eRollTran AS ert ON ertd.wTranNo = ert.wTranNo
					INNER JOIN  #sRtnAgentAccountType AS sgl ON sgl.wAgentCodeIn =  ertd.wAgentCodeIn
					INNER JOIN #sYearMthList AS syml ON ertd.wYear + ertd.wMonth = syml.wYearMth

					WHERE ert.wStatus = 'C'--已經離場的
					GROUP BY ertd.wTranNo, ertd.wAgentCodeIn
			)
			,cteRollingOneGame AS(
					SELECT srtd.wAgentCodeIn, srtd.wTranNo,MAX(srtd.wYear + srtd.wMonth) AS wYearMth,wOutDateTime = MAX(rt.wOutDateTime),
	    			wRollingAPlayHKD_WithoutInstant = SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END)),
						wRollingBPlayHKD_WithoutInstant =SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END))
				FROM Rollsmary.dbo.eRollTranDtl AS srtd 
				INNER JOIN cteTranNoOneGame ctog ON ctog.wAgentCodeIn = srtd.wAgentCodeIn AND ctog.wTranNo = srtd.wTranNo
				INNER JOIN cteAllRollTran rt ON rt.wTranNo = srtd.wTranNo 
				GROUP BY srtd.wAgentCodeIn, srtd.wTranNo
			)
			SELECT *
			   INTO #sOrgRollingOneGame
				 FROM cteRollingOneGame;


			;WITH cteRollingOneGameMax AS (
				SELECT crog.wAgentCodeIn,  crog.wYearMth, wMthCount = (SELECT TOP 1 wMthCount FROM #sYearMthList WHERE wYearMth = crog.wYearMth),
						wRollingAmtHKD_OneGameMax = max(crog.wRollingAPlayHKD_WithoutInstant + crog.wRollingBPlayHKD_WithoutInstant)
					FROM #sOrgRollingOneGame crog
					INNER JOIN  #sYearMthList AS syml ON syml.wYearMth = crog.wYearMth AND syml.wMthCount <= 3
					GROUP BY crog.wAgentCodeIn,crog.wYearMth
			)
			INSERT INTO #sAgentRollTranOneGame(wAgentCodeIn, wTranNo, wYearMth,wMthCount, wOutDateTime, wRollingAmtHKD_OneGameMax)		
			SELECT cm.wAgentCodeIn,cr.wTranNo,cm.wYearMth, cm.wMthCount,cr.wOutDateTime,cm.wRollingAmtHKD_OneGameMax
		     				FROM cteRollingOneGameMax cm
				OUTER APPLY(SELECT TOP  1 * FROM #sOrgRollingOneGame c WHERE c.wAgentCodeIn = cm.wAgentCodeIn AND c.wYearMth = cm.wYearMth AND 
						(c.wRollingAPlayHKD_WithoutInstant + c.wRollingBPlayHKD_WithoutInstant) = cm.wRollingAmtHKD_OneGameMax) AS cr


		;WITH cteDirectCreditAccLst AS (
				SELECT ma.wAgentCodeIn
				FROM mAgent ma
				INNER JOIN #sRtnAgentAccountType  ssal ON ma.wAgentCodeIn = ssal.wAgentCodeIn
				WHERE ma.wIsDirectCreditAcc = 'Y'
		),
		cteBadDebtLst AS (
			SELECT mae.wAgentCodeIn
				FROM dbo.mAgentExt AS mae
				INNER JOIN  cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
				WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
		)
		INSERT INTO #sAgentNonBadDebtLst(wAgentCodeIn)
		SELECT cdca.wAgentCodeIn 
			FROM cteDirectCreditAccLst AS cdca
			LEFT JOIN  cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
			WHERE cbd.wAgentCodeIn IS  NULL  -- 除了信貸黑名單的戶口

		INSERT INTO #sAgentMarkerDownLineAgent(wAgentCodeIn, wLvlAgentCodeIn)
			SELECT dcl.wAgentCodeIn,dcl.wLvlAgentCodeIn 
				FROM dbo.fnGetDirectCreditAccAgentList('', 'Y')  dcl
				INNER JOIN #sAgentNonBadDebtLst snbdl ON dcl.wLvlAgentCodeIn = snbdl.wAgentCodeIn


		CREATE TABLE #sAgentIOUOverDayLst (
			wAgentCodeIn VARCHAR(14),
			wIOUOverDay int
		);

		;WITH cteAgentOverdueLst AS (
			SELECT DISTINCT dla.wLvlAgentCodeIn AS wAgentCodeIn
			FROM dbo.mAgentIOU iou
			INNER JOIN #sAgentMarkerDownLineAgent dla
				ON iou.wAgentCodeIn = dla.wAgentCodeIn
			WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
			AND iou.wOverdue = 'Y'
			AND ISNULL(iou.wMType,'') <> 'CH' --欠M天數 扣除個人借貸 --2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 

		)
		--Agent欠M天數
		INSERT INTO #sAgentIOUOverDayLst(wAgentCodeIn,  wIOUOverDay)
			SELECT 
				dla.wLvlAgentCodeIn,
				MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sCurDateTime) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
			FROM dbo.mAgentIOU iou	
			INNER JOIN #sAgentMarkerDownLineAgent dla
				ON iou.wAgentCodeIn = dla.wAgentCodeIn
			INNER JOIN cteAgentOverdueLst saol
				ON saol.wAgentCodeIn = dla.wLvlAgentCodeIn
			WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
			    AND ISNULL(iou.wMType,'') <> 'CH' --欠M天數 扣除個人借貸 --2019-10-28_11:03:43  欠M及天數扣除"個人借貸" 參考spq.GetAgentCreditLabel OP#34768 
			GROUP BY 
				dla.wLvlAgentCodeIn;

  UPDATE saat
	   SET	saat.wAccountType_Cal = COALESCE(cal.AccountTypeCal,cal.AccountTypeTo,cal.AccountTypeFm)
	FROM #sRtnAgentAccountType AS saat
	INNER JOIN #sAgentAccountTypeCal cal ON saat.wAgentCodeIn = cal.AgentCodeIn
	

 UPDATE taat
	SET taat.wAccountTypeName_Cal = mlu.wTitle
	FROM #sRtnAgentAccountType taat
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = taat.wAccountType_Cal;


   UPDATE staat
		  SET staat.wIOUOverDayWithDownline = saiodl.wIOUOverDay
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentIOUOverDayLst AS saiodl ON saiodl.wAgentCodeIn = staat.wAgentCodeIn
	
  --單場
	UPDATE staat
		 SET staat.wRollingAmtOnGameMaxHKD_ThisMonth =sarl.wRollingAmtHKD_OneGameMax 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollTranOneGame AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 0;


	UPDATE staat
		 SET staat.wRollingAmtOnGameMaxHKD_Pre1Month=sarl.wRollingAmtHKD_OneGameMax 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollTranOneGame AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 1;

	UPDATE staat
		 SET staat.wRollingAmtOnGameMaxHKD_Pre2Month=sarl.wRollingAmtHKD_OneGameMax 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollTranOneGame AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 2;
	
	UPDATE staat
		 SET staat.wRollingAmtHKD_ThisMonth =sarl.wRollingAmtHKD 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollingList AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 0;

	UPDATE staat
		 SET staat.wRollingAmtHKD_Pre1Month = sarl.wRollingAmtHKD 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollingList AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 1;
	
	UPDATE staat
		 SET staat.wRollingAmtHKD_Pre2Month = sarl.wRollingAmtHKD 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollingList AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 2;



	UPDATE staat
		 SET staat.wRollingAmtWithDownlineHKD_ThisMonth =sarl.wRollingAmtWithDownlineHKD 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollingWithDownlineList AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 0;

	UPDATE staat
		 SET staat.wRollingAmtWithDownlineHKD_Pre1Month = sarl.wRollingAmtWithDownlineHKD 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollingWithDownlineList AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 1;
	
	UPDATE staat
		 SET staat.wRollingAmtWithDownlineHKD_Pre2Month = sarl.wRollingAmtWithDownlineHKD 
		FROM #sRtnAgentAccountType AS staat
		INNER JOIN #sAgentRollingWithDownlineList AS sarl ON sarl.wAgentCodeIn = staat.wAgentCodeIn AND sarl.wMthCount = 2;


	--WinLoss
	UPDATE staat
		 SET staat.wWinLossHKD_ThisMonth = sawl.wWinLossHKD
		FROM  #sRtnAgentAccountType AS staat
		INNER JOIN  #sAgentWinLoss AS sawl ON sawl.wAgentCodeIn = staat.wAgentCodeIn AND sawl.wMthCount = 0;

	UPDATE staat
		 SET staat.wWinLossHKD_Pre1Month = sawl.wWinLossHKD
		FROM  #sRtnAgentAccountType AS staat
		INNER JOIN  #sAgentWinLoss AS sawl ON sawl.wAgentCodeIn = staat.wAgentCodeIn AND sawl.wMthCount = 1;


	UPDATE staat
		 SET staat.wWinLossHKD_Pre2Month = sawl.wWinLossHKD
		FROM  #sRtnAgentAccountType AS staat
		INNER JOIN  #sAgentWinLoss AS sawl ON sawl.wAgentCodeIn = staat.wAgentCodeIn AND sawl.wMthCount = 2;


	/*			wAccountType_Cal VARCHAR(10),--不做特批可達身份 
		wAccountTypeName_Cal NVARCHAR(30), ----不做特批可達身份 CName 
		wIOUOverDayWithDownline INT,--本戶連下線已過期最長天數 (欠M天期)
		wRollingAmtHKD_ThisMonth NUMERIC(22,4) DEFAULT 0, --本戶本月轉碼	
		wRollingAmtHKD_Pre1Month NUMERIC(22,4) DEFAULT 0, --上月本戶轉碼	
		wRollingAmtHKD_Pre2Month NUMERIC(22,4) DEFAULT 0,--上上月本戶轉碼	
		wRollingAmtWithDownlineHKD_ThisMonth NUMERIC(22,4) DEFAULT 0, --本月本戶連下線轉碼		
		wRollingAmtWithDownlineHKD_Pre1Month NUMERIC(22,4) DEFAULT 0, --上月本戶連下線轉碼	
		wRollingAmtWithDownlineHKD_Pre2Month NUMERIC(22,4) DEFAULT 0,--上上月本戶連下線轉碼
		wRollingAmtOnGameMaxHKD_ThisMonth NUMERIC(22,4) DEFAULT 0, --本月本戶單場最高轉碼
		wRollingAmtOnGameMaxHKD_Pre1Month NUMERIC(22,4) DEFAULT 0,--上月本戶單場最高轉碼
		wRollingAmtOnGameMaxHKD_Pre2Month NUMERIC(22,4) DEFAULT 0, --上上月本戶單場最高轉碼
		wWinLossHKD_ThisMonth NUMERIC(22,4) DEFAULT 0, --本月下水  (本月輸的總數) - 不連下線
		wWinLossHKD_Pre1Month NUMERIC(22,4) DEFAULT 0,--上月下水 (上個月 11月輸的總數)  - 不連下線
		wWinLossHKD_Pre2Month NUMERIC(22,4) DEFAULT 0 --上上月下水 (上上個月 10月輸的總數)  - 不連下線
		*/
	SELECT 
		staat.wAgentCodeIn AS AgentCodeIn,
		CASE WHEN aat.RuleGroup = 'SHARE' THEN N'股東' WHEN aat.RuleGroup = 'AGENT' THEN N'代理' WHEN aat.RuleGroup = 'GAMBLER' THEN N'玩家' 
		WHEN aat.RuleGroup = 'N01_OTHER' THEN N'外線' 
		WHEN aat.RuleGroup = 'N01_COMP_ACC' THEN N'公司戶口' 
		WHEN ma.wStatus = 'T' THEN N'停用戶口' 
		WHEN aat.RuleGroup  = 'N01_NEWROLLING' THEN N'新轉碼' 
		ELSE aat.RuleGroup END AS N'戶口類型',
		--spec.SeqNo AS N'序',
		 ma.wAgentCode AS N'戶口號', 
		 ma.wAgentCode_Old AS N'舊戶口號',
		 ma.wCName AS N'姓名',
		--  spec.AgentBoss AS N'幕後老闆',
		  mlu.wTitle AS N'現時層級',
		 -- staat.wAccountType_Cal AS N'不做特批可達身份Type',
		  ISNULL(staat.wAccountTypeName_Cal,mlu.wTitle) AS N'不做特批可達身份',
		  aat.LevelDate AS '層級到期日',
		  eaattv.wRemark,
		  staat.wIOUOverDayWithDownline AS N'本戶連下線已過期最長天數',
		    staat.wRollingAmtHKD_ThisMonth AS N'本戶本月轉碼', 
		  staat.wRollingAmtHKD_Pre1Month AS N'上月本戶轉碼', 
		  staat.wRollingAmtHKD_Pre2Month AS N'上上月本戶轉碼', 
		  staat.wRollingAmtWithDownlineHKD_ThisMonth AS N'本月本戶連下線轉碼', 
		  staat.wRollingAmtWithDownlineHKD_Pre1Month AS N'上月本戶連下線轉碼', 
		  staat.wRollingAmtWithDownlineHKD_Pre2Month AS N'上上月本戶連下線轉碼',
		  wRollingAmtOnGameMaxHKD_ThisMonth AS N'本月本戶單場最高轉碼',
		  wRollingAmtOnGameMaxHKD_Pre1Month AS N'上月本戶單場最高轉碼',
		  wRollingAmtOnGameMaxHKD_Pre2Month AS N'上上月本戶單場最高轉碼',
		  wWinLossHKD_ThisMonth AS N'本月下水',
		  wWinLossHKD_Pre1Month AS N'上月下水',
		  wWinLossHKD_Pre2Month AS N'上上月下水'
	FROM #sRtnAgentAccountType staat
	--INNER JOIN SUNERP_Log.dbo.SpecAccountTypeCal20191217 spec ON staat.wAgentCodeIn = spec.AgentCodeIn
	INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = staat.wAgentCodeIn
	INNER JOIN sunerp.dbo.AgentAccType AS aat ON staat.wAgentCodeIn = aat.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = aat.AccountType
	LEFT JOIN Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv ON aat.LastTranV2Rid = eaattv.RowID
	ORDER BY ma.wAgentCode


	IF OBJECT_ID('tempdb..#sRtnAgentAccountType') IS NOT NULL
		DROP TABLE #sRtnAgentAccountType;
	IF OBJECT_ID('tempdb..#sYearMthList') IS NOT NULL
		DROP TABLE #sYearMthList;
	IF OBJECT_ID('tempdb..#sBPlayCompList') IS NOT NULL
		DROP TABLE #sBPlayCompList;
	IF OBJECT_ID('tempdb..#sAgentRollingList') IS NOT NULL
		DROP TABLE #sAgentRollingList;
	IF OBJECT_ID('tempdb..#sAgentRollingWithDownlineList') IS NOT NULL
		DROP TABLE #sAgentRollingWithDownlineList;
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX_Cal') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX_Cal;
	IF OBJECT_ID('tempdb..#sAgentRollTranOneGame') IS NOT NULL
		DROP TABLE #sAgentRollTranOneGame;
	IF OBJECT_ID('tempdb..#sOrgRollingOneGame') IS NOT NULL
		DROP TABLE #sOrgRollingOneGame;
	IF OBJECT_ID('tempdb..#sOrgPitTranCapital') IS NOT NULL
		DROP TABLE #sOrgPitTranCapital
	IF OBJECT_ID('tempdb..#sAgentWinLoss') IS NOT NULL
		DROP TABLE #sAgentWinLoss;
	IF OBJECT_ID('tempdb..#sAgentMarkerDownLineAgent') IS NOT NULL
		DROP TABLE #sAgentMarkerDownLineAgent;
	IF OBJECT_ID('tempdb..#sAgentNonBadDebtLst') IS NOT NULL
		DROP TABLE #sAgentNonBadDebtLst;
	IF OBJECT_ID('tempdb..#sAgentIOUOverDayLst') IS NOT NULL
		DROP TABLE #sAgentIOUOverDayLst;
	IF OBJECT_ID('tempdb..#sAgentAccountTypeCal') IS NOT NULL
		DROP TABLE #sAgentAccountTypeCal
	IF OBJECT_ID('tempdb..#sAgentRuleGroupList_GetRptSpecAgentAccTypeRollingListV4') IS NOT NULL
		DROP TABLE #sAgentRuleGroupList_GetRptSpecAgentAccTypeRollingListV4;
	IF OBJECT_ID('tempdb..#sParamInList_GetRptSpecAgentAccTypeRollingListV4') IS NOT NULL
		DROP TABLE #sParamInList_GetRptSpecAgentAccTypeRollingListV4;
END
GO
