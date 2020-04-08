SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE PROCEDURE [spq].[GetAgentAcctTypeRollingCheckInV4]
(
/*
	OP#35026  OP#35596 OP#36096 OP#36675 取得Agent CheckIn	
*/
	@pGamblersList NVARCHAR(MAX),
	@pIsWithDownLine  CHAR(1)  = 'N',--Y/N
	@pDate  	DATETIME2(7) = null,	    
	@pTestMode  INT = 0,--0 r
	@pIsRtnDtl  CHAR(1) = 'Y',-- Y/N
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = ''  OUTPUT
/*
2020-03-17_16:31:23 OP#37363  Check In 澳門B數開工會升級(即算G01/A01所有場館B數都算)
2020-03-02_16:22:57 OP#35598.P1 升級時記錄計算用到最新的場館： 加CompNo, CageCodeIn, 找最新的
2020-02-07_11:51:10 OP#36096 澳洲場館的負轉碼數不計算在會籍 
2020-02-05_15:04:19  OP#36675 會籍計算eRollTran, mAgentBalRollingDay, mAgentBalRollingMonth, Exclude Program Rolling(Rolling/本金/輸嬴數)
2020-01-16_12:06:34 OP#35596  FEATURE[新會籍] 尊悅/尊盈開工升級條件優化 


exec sunerp.spq.GetAgentAcctTypeRollingCheckInV4 N'[{"AgentCodeIn":"2100043860","RollDateTimeEnd":"2019-12-17 10:30" },
			{"AgentCodeIn":"1000010305"},{"AgentCodeIn":"10000000010090"},{"AgentCodeIn":"10000000010093"},{"AgentCodeIn":"10000000010000"}]', 
			'N',null,0,'','Y',''

exec sunerp.spq.GetAgentAcctTypeRollingCheckInV4 N'[{"AgentCodeIn":"2100043860","RollDateTimeEnd":"2019-12-17 10:30" },
			{"AgentCodeIn":"1000010305"},{"AgentCodeIn":"10000000010090"},{"AgentCodeIn":"10000000010093"}]', 
			'Y',null,0,'','Y',''

exec sunerp.spq.GetAgentAcctTypeRollingCheckInV4 N'[{"AgentCodeIn":"1000011931"}]', 
			'N','2019-12-31',0,'','Y',''

*/
)
AS
BEGIN
/*

	OP#35596 FEATURE[新會籍] 尊悅/尊盈開工升級條件優化
	OP#35596.P1. 有 上下數, 升級為G01 / A01
	OP#35596.P2. "上下數" 是看單場單次
	OP#35596.P4.  轉碼CheckIn 
*/
	 ------------Declare Table----------------------
	 BEGIN
			DECLARE @sNow                   DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
					@sLoopMth				INT			= 10,
					@sIsCalDateInLastDayOfMonth     VARCHAR(1);--Y/N 如果@pDate是一個月最後一日,則到期日爲今天的不算, 並且有效期改爲按日對比

			SET @pDate  = ISNULL(@pDate, @sNow);
			SET @sIsCalDateInLastDayOfMonth =  IIF(DATEDIFF(DAY,EOMONTH(@pDate), @pDate) = 0, 'Y','N'); --Check是否是一個月最後一天

			--玩家AgentList
			CREATE TABLE #sGamblersList_CheckInV4
				(
					ParamInSeq                   INT  IDENTITY(1, 1),
					AgentCodeIn                  VARCHAR(14),
					ParamInRank                  INT,
					RollDateTimeEnd              DATETIME2(7)
				);
			CREATE  INDEX IDX_GamblersList_CapitalV4 ON #sGamblersList_CheckInV4(AgentCodeIn);

			--用於查最近多少個月
			CREATE TABLE #sYearMthList_CheckInV4 (
				wYearMth	VARCHAR(6),
				wMthCount	INT
			);

			-----取得開數 Agent wRatio =0, 有B數單爲偷食
			CREATE TABLE #sTelebetTranAPlayBEX_CheckInV4
			(
				AdmissionID BIGINT
			);

		
			--所有上下數記錄(未Group本金&離場)
			CREATE TABLE #sOrgPitTranWinLoss_CheckInV4(
				AgentCodeIn VARCHAR(14),
				CompNo	INT,
				CageCodeIn VARCHAR(14),
				PitTranRID BIGINT,
				YearMth VARCHAR(6),
				RecType VARCHAR(10),
				Amt		NUMERIC(18,4)
			);
		
			--上下數(Group了本金&離場,並取最大的月份)
			CREATE TABLE #sPitTranWinLoss_CheckInV4 (
				AgentCodeIn VARCHAR(14),
				PitTranRID BIGINT,
				YearMth VARCHAR(6),
				WinLoss NUMERIC(18,4)
			);	

			CREATE TABLE #sCalRollingUp_CheckInV4
			(
				RowIndex				BIGINT IDENTITY(1, 1), --用於查回自己方便一些
				AgentCodeIn				VARCHAR(14),
				RankByAgent                BIGINT,--轉碼 & 上下數同時有取月份最新的 RankByAgent = 1
				UpToAccountType         VARCHAR(10),
				YearMth                 VARCHAR(6),
				RollingMaxDateTime		DATETIME2(7),
				CheckInType				VARCHAR(10), --ROLLING/WINLOSS
				SysRemark				NVARCHAR(MAX),
				CompNo			int, --OP#35598.P1 升級時記錄計算用到最新的場館
				CageCodeIn    VARCHAR(14)
			);


			--OP#36096 Declare	
			--澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
			CREATE TABLE #sAustCompList_CheckInV4 (
				wCompNo INT,
				wCageCodeIn VARCHAR(14)
			);
	
			--轉碼月份
			CREATE TABLE #sAgentRollingYearMth_CheckInV4 (
				AgentCodeIn		VARCHAR(14),		
				YearMth         VARCHAR(6),
				IsAustComp		CHAR(1),---Y/N Y澳洲場館， N不是澳洲場館
				RollingDesc		NVARCHAR(20),	
				RollingMaxDateTime DATETIME2(7),
				CompNo			int, --OP#35598.P1 升級時記錄計算用到最新的場館
				CageCodeIn    VARCHAR(14)
			);
			--END OP#36096 Declare


	END
	------------Declare Table----------------------


	------------Param In------------------------
	BEGIN
		--取得Json Data
		INSERT INTO #sGamblersList_CheckInV4(AgentCodeIn,  RollDateTimeEnd)
			 SELECT AgentCodeIn,  RollDateTimeEnd
				FROM OPENJSON(@pGamblersList) 
				WITH(AgentCodeIn	VARCHAR(14),
					RollDateTimeEnd DATETIME2(7)
					);
     --去掉重複
		;WITH cteParamInRank  AS (
			SELECT sg.ParamInSeq, ParamInRank = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY sg.RollDateTimeEnd DESC, ParamInSeq desc)
				FROM #sGamblersList_CheckInV4 sg
		)
		UPDATE sg
			 SET sg.ParamInRank = cpr.ParamInRank
			FROM #sGamblersList_CheckInV4 AS sg
			INNER JOIN cteParamInRank cpr ON sg.ParamInSeq = cpr.ParamInSeq;

		DELETE  #sGamblersList_CheckInV4  WHERE ParamInRank > 1;
	END
	------------END Param In--------------------
	   
	------------Base Data-------------------------------
	BEGIN
		-- Get Loop Period, 用於查本月 + 前幾個月
		WHILE @sLoopMth >= 0 BEGIN
			INSERT INTO #sYearMthList_CheckInV4 (wYearMth, wMthCount)
			SELECT
				CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @pDate) AS DATETIME2), 112), 
				@sLoopMth

			SET @sLoopMth = @sLoopMth -1
		END	

		INSERT INTO #sTelebetTranAPlayBEX_CheckInV4(AdmissionID )
			SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
				FROM SUNERP.dbo.TelebetTran tt
					INNER JOIN #sGamblersList_CheckInV4 AS sgl ON   tt.AgentCodeIn = sgl.AgentCodeIn
					INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
					INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
					INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
					WHERE ebpta.wRatio = 0;
					   			 

		-- OP#36096 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		INSERT INTO #sAustCompList_CheckInV4(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';
	

	END
	------------END Base Data---------------------------



	------------End Base Data-------------------------------
		PRINT('@sIsCalDateInLastDayOfMonth=')
		PRINT(@sIsCalDateInLastDayOfMonth)
		PRINT('@sIsCalDateInLastDayOfMonth')


	    IF ISNULL(@pIsWithDownLine, '') = 'N'
		BEGIN
			----------本戶 轉碼-----------------
			BEGIN
				--mAgentBalRollingMonth 先去掉澳洲
				 ;WITH cteGamblersRollingList AS (
				 	--OP#35596.P4.  轉碼CheckIn B數場館只看(菲律賓+西港)
						SELECT  ma.wAgentCodeIn, syml.wYearMth,
						    wRollingHKD = mabrm.wRollingAPlayHKD_WithoutInstant - mabrm.wProgramRollingAPlayHKD + (mabrm.wRollingBPlayHKD_WithoutInstant - mabrm.wProgramRollingBPlayHKD)/2
						FROM #sGamblersList_CheckInV4 al
						INNER JOIN #sYearMthList_CheckInV4 syml
							ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
						INNER JOIN Rollsmary.dbo.mAgent ma
							ON ma.wAgentCodeIn = al.AgentCodeIn
						LEFT JOIN Rollsmary.dbo.mAgentBalRollingMonth mabrm
							ON mabrm.wAgentCodeIn = al.AgentCodeIn
							AND mabrm.wYearMth = syml.wYearMth
							--2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
						LEFT JOIN #sAustCompList_CheckInV4 AS sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn
						WHERE sacl.wCageCodeIn IS NULL--要先去掉澳洲的場館
			
					),cteRollingGroupYearMth AS (
						SELECT cgr.wAgentCodeIn, cgr.wYearMth
							FROM cteGamblersRollingList cgr
							WHERE cgr.wRollingHKD > 0
							GROUP BY cgr.wAgentCodeIn, cgr.wYearMth
					),cteRolling AS (
						SELECT grl.wAgentCodeIn, MAX(grl.wYearMth) AS wYearMth --最近CheckIn日期
							FROM cteRollingGroupYearMth grl
							GROUP BY grl.wAgentCodeIn
					)
					INSERT INTO #sAgentRollingYearMth_CheckInV4(AgentCodeIn, YearMth, IsAustComp, RollingDesc)
						SELECT cr.wAgentCodeIn, cr.wYearMth, 'N', N'不計澳洲'
							FROM cteRolling cr;


				--OP#35598.P1 升級時記錄計算用到最新的場館
				--場館(本戶)--先去掉澳洲
				;WITH cteAllRollTran AS (
					SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
								wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
							FROM Rollsmary.dbo.eRollTran AS ert
							LEFT JOIN #sTelebetTranAPlayBEX_CheckInV4  AS ttapb ON wTelbSessionID = ttapb.AdmissionID
				)
				UPDATE sal
					SET sal.CompNo = ertd.wCompNo,
						sal.CageCodeIn = ertd.wCageCodeIn,
						RollingMaxDateTime = ertd.wRollDateTime
					FROM #sAgentRollingYearMth_CheckInV4 sal
					OUTER APPLY(SELECT TOP 1 ertd.wCompNo, ertd.wCageCodeIn, ertd.wRollDateTime
								FROM  Rollsmary.dbo.eRollTranDtl AS ertd 
								INNER JOIN cteAllRollTran AS ert ON ertd.wTranNo = ert.wTranNo
								LEFT JOIN  #sAustCompList_CheckInV4 AS sacl ON ertd.wCageCodeIn = sacl.wCageCodeIn
								WHERE ertd.wAgentCodeIn = sal.AgentCodeIn  AND ertd.wYear + ertd.wMonth = sal.YearMth
									AND sacl.wCageCodeIn IS NULL---先去掉澳洲的場館
								ORDER BY ertd.wRollDateTime desc
					) AS ertd
					WHERE sal.IsAustComp = 'N';


				 --從eRollTran加回澳洲
				  ;WITH cteAllRollTran AS (
						SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
									wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
								FROM Rollsmary.dbo.eRollTran AS ert
								LEFT JOIN #sTelebetTranAPlayBEX_CheckInV4  AS ttapb ON wTelbSessionID = ttapb.AdmissionID
					),
					cteRolling AS (
					--澳洲(OP#37363 G01/A01所有場館B數都算)
							SELECT ertd.wAgentCodeIn, ertd.wYear + ertd.wMonth AS wYearMth,
								wRollingHKD = IIF(ISNULL(ertd.wSettleInstantTranNo, '') <> '', 0, ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip)
						FROM #sGamblersList_CheckInV4 sal
						INNER JOIN #sYearMthList_CheckInV4 AS syml ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
						INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd  ON sal.AgentCodeIn = ertd.wAgentCodeIn
						INNER JOIN cteAllRollTran rt ON ertd.wTranNo = rt.wTranNo AND  syml.wYearMth = ertd.wYear + ertd.wMonth 
						INNER JOIN  #sAustCompList_CheckInV4 AS  sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
						WHERE NOT (ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0) --eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
					)
					INSERT INTO #sAgentRollingYearMth_CheckInV4(AgentCodeIn, YearMth, IsAustComp, RollingDesc)
						SELECT cr.wAgentCodeIn,MAX(cr.wYearMth), 'Y', N'澳洲'
							FROM cteRolling cr
							WHERE cr.wRollingHKD > 0
							GROUP BY cr.wAgentCodeIn;

				--OP#35598.P1 升級時記錄計算用到最新的場館
				--場館(本戶)--澳洲
				;WITH cteAllRollTran AS (
					SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
								wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
							FROM Rollsmary.dbo.eRollTran AS ert
							LEFT JOIN #sTelebetTranAPlayBEX_CheckInV4  AS ttapb ON wTelbSessionID = ttapb.AdmissionID
				)
				UPDATE sal
					SET sal.CompNo = ertd.wCompNo,
						sal.CageCodeIn = ertd.wCageCodeIn,
						RollingMaxDateTime = ertd.wRollDateTime
					FROM #sAgentRollingYearMth_CheckInV4 sal
					OUTER APPLY(SELECT TOP 1 ertd.wCompNo, ertd.wCageCodeIn, ertd.wRollDateTime
								FROM Rollsmary.dbo.eRollTranDtl AS ertd  
								INNER JOIN cteAllRollTran AS ert ON ertd.wTranNo = ert.wTranNo
								INNER JOIN  #sAustCompList_CheckInV4 AS sacl ON ertd.wCageCodeIn = sacl.wCageCodeIn
								WHERE ertd.wAgentCodeIn = sal.AgentCodeIn AND ertd.wYear + ertd.wMonth = sal.YearMth
									AND sacl.wCageCodeIn IS NOT NULL---澳洲的場館							
								ORDER BY ertd.wRollDateTime desc
					) AS ertd 
				  WHERE sal.IsAustComp = 'Y';


				  --Mix  mAgentBalRollingMonth &  eRollTranDtl(澳洲)
					;WITH cteRolling AS (
							SELECT sary.AgentCodeIn, MAX(sary.YearMth) AS YearMth --最近CheckIn日期
								FROM #sAgentRollingYearMth_CheckInV4 AS sary
								GROUP BY sary.AgentCodeIn
						)
					INSERT INTO #sCalRollingUp_CheckInV4(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime, CheckInType, CompNo, CageCodeIn)		
					   SELECT cr.AgentCodeIn, UpToAccountType = 'G01', YearMth= cr.YearMth, RollingMaxDateTime  = t.RollingMaxDateTime, 'ROLLING' AS CheckInType, t.CompNo, t.CageCodeIn
						 FROM cteRolling cr
						 OUTER APPLY(SELECT TOP 1 sary.RollingMaxDateTime, sary.CompNo, sary.CageCodeIn --OP#35598.P1 升級時記錄計算用到最新的場館
										FROM #sAgentRollingYearMth_CheckInV4 AS sary 
										WHERE sary.AgentCodeIn = cr.AgentCodeIn AND sary.YearMth = cr.YearMth 
										ORDER BY sary.RollingMaxDateTime desc) AS t;
			END
			----------END 本戶 轉碼-----------------
			/*
			OP#35596.P1. A數場館  + (菲律賓+西港) 有 上下數, 升級為G01 / A01
			*/
			---------本戶 上下數-------------
			BEGIN
				;With cteAllRollTran AS
				(
					SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID  FROM RollsMary.arch.vwRollTran WITH (nolock) 
					UNION ALL
					SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID  FROM RollsMary.dbo.eRollTran WITH (nolock)
				),cteAllRollTranUpdShowType AS (
					SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
							wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID 
						FROM cteAllRollTran AS ert
						LEFT JOIN #sTelebetTranAPlayBEX_CheckInV4 AS  ttapb
							ON wTelbSessionID = ttapb.AdmissionID
				),
				ctePitTranOrg AS (
				 SELECT sal.AgentCodeIn, pt.CompNo, pt.CageCodeIn,
						pt.RowID AS PitTranRID, YearMth = ptc.PitYear + ptc.PitMonth,ptc.RecType,
						AmtAPlay = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN ptc.Amt ELSE 0 END),
						AmtBPlay = (CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN ptc.Amt ELSE 0 END)
					FROM #sGamblersList_CheckInV4 AS sal
					INNER JOIN  #sYearMthList_CheckInV4 syml 
						ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
					INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = sal.AgentCodeIn
					INNER JOIN SUNERP.dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = pt.RowID AND ptc.PitYear + ptc.PitMonth = syml.wYearMth
					INNER JOIN cteAllRollTranUpdShowType rt ON rt.wTranNo = pt.RollTranNo
					WHERE ptc.RecStatus = 'A' AND rt.wProgramCentreRID IS NULL --OP#36675 Exclude Program Rolling(/本金/輸嬴數)
				),
				ctePitTran AS (
					SELECT cpto.AgentCodeIn, cpto.CompNo, cpto.CageCodeIn, cpto.PitTranRID, cpto.YearMth, cpto.RecType, 
						Amt = (cpto.AmtAPlay + cpto.AmtBPlay/2)
						FROM ctePitTranOrg cpto
				)
				INSERT INTO #sOrgPitTranWinLoss_CheckInV4(AgentCodeIn, CompNo, CageCodeIn, PitTranRID, YearMth, RecType, Amt)
					SELECT cpt.AgentCodeIn, cpt.CompNo, cpt.CageCodeIn, cpt.PitTranRID, cpt.YearMth, cpt.RecType, cpt.Amt 
						FROM ctePitTran cpt;

				 --本戶上下數(Group了本金&離場,並取最大的月份)
				;WITH cteWinLoss AS (
							SELECT sptc.AgentCodeIn, PitTranRID,
									YearMth = MAX(sptc.YearMth), 
								  WinLoss = SUM(ISNULL(IIF(sptc.RecType = 'LEAVE',1,-1) *sptc.Amt,0)) * -1
								FROM #sOrgPitTranWinLoss_CheckInV4 AS sptc
								GROUP BY sptc.AgentCodeIn, PitTranRID	--OP#35596.P2. "上下數" 是看單場單次
		
						), cteWinLossResult AS (
							SELECT cw.AgentCodeIn, cw.YearMth, cw.PitTranRID, cw.WinLoss,
									WinLossRank = RANK() OVER(PARTITION BY cw.AgentCodeIn ORDER BY cw.YearMth DESC, cw.PitTranRID DESC)
								FROM cteWinLoss AS cw
								WHERE WinLoss <> 0
						)
						INSERT INTO #sPitTranWinLoss_CheckInV4(AgentCodeIn, PitTranRID, YearMth, WinLoss)			
							SELECT r.AgentCodeIn,r.PitTranRID, r.YearMth,r.WinLoss
								FROM cteWinLossResult r
								WHERE r.WinLossRank = 1

					INSERT INTO #sCalRollingUp_CheckInV4(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime, CheckInType, CompNo, CageCodeIn)		
					   SELECT ptw.AgentCodeIn, UpToAccountType = 'G01', YearMth= ptw.YearMth, RollingMaxDateTime  = pt.wRollDateTime, 'WINLOSS' AS CheckInType, pt.CompNo, pt.CageCodeIn
						 FROM #sPitTranWinLoss_CheckInV4 ptw
							 OUTER APPLY(SELECT TOP 1 pt.RowID, pt.CompNo, pt.CageCodeIn, ertd.wRollDateTime --OP#35598.P1 升級時記錄計算用到最新的場館
											FROM SUNERP.dbo.PitTran AS pt 
											INNER JOIN Rollsmary.dbo.eRollTran AS ert ON pt.RollTranNo = ert.wTranNo
											INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd ON ert.wTranNo = ertd.wTranNo
											WHERE pt.RowID  = ptw.PitTranRID
											ORDER BY ertd.wRollDateTime desc) AS pt

			END
			---------END 本戶 上下數-------------
			IF @pTestMode = 21
			BEGIN
				SELECT * FROM #sCalRollingUp_CheckInV4
				SELECT * FROM #sGamblersList_CheckInV4;
				SELECT * FROM #sYearMthList_CheckInV4
			END
		END
		ELSE 
		BEGIN
			------本戶連下線----------
			BEGIN
			 	--OP#35596.P4.  轉碼CheckIn
				--mAgentBalRollingMonth 先去掉澳洲
				;WITH cteAgentRollingList AS (
					SELECT  ma.wAgentCodeIn, syml.wYearMth,--OP#36675 Exclude Program Rolling(/本金/輸嬴數)
							wRollingHKD = mabrm.wRollingAPlayHKD_WithoutInstant - mabrm.wProgramRollingAPlayHKD + (mabrm.wRollingBPlayHKD_WithoutInstant - mabrm.wProgramRollingBPlayHKD)/2
						FROM #sGamblersList_CheckInV4  al
						INNER JOIN #sYearMthList_CheckInV4 syml
							ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
						INNER JOIN Rollsmary.dbo.mAgent ma
							ON ma.wAgentCodeIn = al.AgentCodeIn
						INNER JOIN Rollsmary.dbo.mAgentLevel mal
							ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
							AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
						LEFT JOIN Rollsmary.dbo.mAgentBalRollingMonth mabrm
							ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
							AND mabrm.wYearMth = syml.wYearMth
						LEFT JOIN #sAustCompList_CheckInV4 AS sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn
						WHERE sacl.wCageCodeIn IS NULL--要先去掉澳洲的場館
						--WHERE (ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant, 0) + ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant, 0)) > 0 --2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
						--GROUP BY
						--	ma.wAgentCodeIn, syml.wYearMth
				),cteRollingGroupYearMth AS (
						SELECT cgr.wAgentCodeIn, cgr.wYearMth
							FROM cteAgentRollingList cgr
							WHERE cgr.wRollingHKD > 0
							GROUP BY cgr.wAgentCodeIn, cgr.wYearMth
				)
				,cteRolling AS (
						SELECT carl.wAgentCodeIn, MAX(carl.wYearMth) AS wYearMth
							FROM cteRollingGroupYearMth carl
							GROUP BY carl.wAgentCodeIn
					)
				INSERT INTO #sAgentRollingYearMth_CheckInV4(AgentCodeIn, YearMth, IsAustComp, RollingDesc)
					SELECT cr.wAgentCodeIn, cr.wYearMth, 'N', N'不計澳洲'
						FROM cteRolling cr;

			--OP#35598.P1 升級時記錄計算用到最新的場館
			--場館(本戶連下線)--先去掉澳洲
			;WITH cteAllRollTran AS (
				SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
							wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
						FROM Rollsmary.dbo.eRollTran AS ert
						LEFT JOIN #sTelebetTranAPlayBEX_CheckInV4  AS ttapb ON wTelbSessionID = ttapb.AdmissionID
			)
			UPDATE sal
				SET sal.CompNo = ertd.wCompNo,
					sal.CageCodeIn = ertd.wCageCodeIn,
					RollingMaxDateTime = ertd.wRollDateTime
				FROM #sAgentRollingYearMth_CheckInV4 sal
				OUTER APPLY(SELECT TOP 1 ertd.wCompNo, ertd.wCageCodeIn, ertd.wRollDateTime
							FROM Rollsmary.dbo.mAgentLevel AS mal 
							INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd  ON mal.wAgentCodeIn = ertd.wAgentCodeIn
							INNER JOIN cteAllRollTran AS ert ON ertd.wTranNo = ert.wTranNo
							LEFT JOIN  #sAustCompList_CheckInV4 AS sacl ON ertd.wCageCodeIn = sacl.wCageCodeIn
							WHERE mal.wLvlAgentCodeIn = sal.AgentCodeIn AND mal.wEffectYearMth <= sal.YearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= sal.YearMth) AND ertd.wYear + ertd.wMonth = sal.YearMth
								AND sacl.wCageCodeIn IS NULL---先去掉澳洲的場館	
							ORDER BY ertd.wRollDateTime desc
				) AS ertd
				WHERE sal.IsAustComp = 'N';


			 --從eRollTran加回澳洲(包下線)
			;WITH cteAllRollTran AS (
				SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
							wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
						FROM Rollsmary.dbo.eRollTran AS ert
						LEFT JOIN #sTelebetTranAPlayBEX_CheckInV4  AS ttapb ON wTelbSessionID = ttapb.AdmissionID
			),
			cteRolling AS (
			--澳洲(OP#37363 Check In G01/A01所有場館B數都算))
					SELECT sal.AgentCodeIn AS wAgentCodeIn, ertd.wYear + ertd.wMonth AS wYearMth,
						wRollingHKD = IIF(ISNULL(ertd.wSettleInstantTranNo, '') <> '', 0, ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip)
				FROM #sGamblersList_CheckInV4 sal
				INNER JOIN #sYearMthList_CheckInV4 AS syml ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
				INNER JOIN  Rollsmary.dbo.mAgentLevel AS mal ON mal.wLvlAgentCodeIn = sal.AgentCodeIn AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
				INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd  ON mal.wAgentCodeIn = ertd.wAgentCodeIn
				INNER JOIN cteAllRollTran rt ON ertd.wTranNo = rt.wTranNo  AND syml.wYearMth = ertd.wYear + ertd.wMonth
				INNER JOIN  #sAustCompList_CheckInV4 AS  sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
				WHERE NOT (ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0) --eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
			)
			INSERT INTO #sAgentRollingYearMth_CheckInV4(AgentCodeIn, YearMth, IsAustComp, RollingDesc)
				SELECT cr.wAgentCodeIn,MAX(cr.wYearMth), 'Y', N'澳洲'
					FROM cteRolling cr
					WHERE cr.wRollingHKD > 0
					GROUP BY cr.wAgentCodeIn

		
			--OP#35598.P1 升級時記錄計算用到最新的場館
			--場館(本戶連下線)--澳洲
			;WITH cteAllRollTran AS (
				SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
							wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
						FROM Rollsmary.dbo.eRollTran AS ert
						LEFT JOIN #sTelebetTranAPlayBEX_CheckInV4  AS ttapb ON wTelbSessionID = ttapb.AdmissionID
			)
			UPDATE sal
				SET sal.CompNo = ertd.wCompNo,
					sal.CageCodeIn = ertd.wCageCodeIn,
					RollingMaxDateTime = ertd.wRollDateTime
				FROM #sAgentRollingYearMth_CheckInV4 sal
				OUTER APPLY(SELECT TOP 1 ertd.wCompNo, ertd.wCageCodeIn, ertd.wRollDateTime
							FROM Rollsmary.dbo.mAgentLevel AS mal 
							INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd  ON mal.wAgentCodeIn = ertd.wAgentCodeIn
							INNER JOIN cteAllRollTran AS ert ON ertd.wTranNo = ert.wTranNo
							INNER JOIN  #sAustCompList_CheckInV4 AS sacl ON ertd.wCageCodeIn = sacl.wCageCodeIn
							WHERE mal.wLvlAgentCodeIn = sal.AgentCodeIn AND mal.wEffectYearMth <= sal.YearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= sal.YearMth) AND ertd.wYear + ertd.wMonth = sal.YearMth
								AND sacl.wCageCodeIn IS NOT NULL---澳洲的場館
							ORDER BY ertd.wRollDateTime desc
				) AS ertd 
			  WHERE sal.IsAustComp = 'Y';



			--Mix  mAgentBalRollingMonth &  eRollTranDtl(澳洲)
			;WITH cteRolling AS (
					SELECT sary.AgentCodeIn, MAX(sary.YearMth) AS YearMth
						FROM #sAgentRollingYearMth_CheckInV4 AS sary
						GROUP BY sary.AgentCodeIn
				)
				INSERT INTO #sCalRollingUp_CheckInV4(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime, CheckInType, CompNo, CageCodeIn)	
					SELECT cr.AgentCodeIn, UpToAccountType = 'A01', YearMth= cr.YearMth, RollingMaxDateTime  = t.RollingMaxDateTime, 'ROLLING' AS CheckInType, t.CompNo, t.CageCodeIn
						 FROM cteRolling cr
							OUTER APPLY(SELECT TOP 1 sary.RollingMaxDateTime, sary.CompNo, sary.CageCodeIn --OP#35598.P1 升級時記錄計算用到最新的場館
								FROM #sAgentRollingYearMth_CheckInV4 AS sary 
								WHERE sary.AgentCodeIn = cr.AgentCodeIn AND sary.YearMth = cr.YearMth 
								ORDER BY sary.RollingMaxDateTime desc) AS t;
			END
		   --------END 本戶連下線---------------

		  	/*
			 OP#35596.P1. A數場館  + (菲律賓+西港) 有 上下數, 升級為G01 / A01
			*/
			---------本戶連下線 上下數-------------
			BEGIN
				;With cteAllRollTran AS
				(
					SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode,  wProgramCentreRID  FROM RollsMary.arch.vwRollTran WITH (nolock) 
					UNION ALL
					SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID  FROM RollsMary.dbo.eRollTran WITH (nolock)
				),cteAllRollTranUpdShowType AS (
					SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
							wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, ert.wProgramCentreRID
						FROM cteAllRollTran AS ert
						LEFT JOIN #sTelebetTranAPlayBEX_CheckInV4 AS  ttapb
							ON wTelbSessionID = ttapb.AdmissionID
				),
				ctePitTranOrg AS (
				 SELECT sal.AgentCodeIn, pt.CompNo, pt.CageCodeIn,
						pt.RowID AS PitTranRID, YearMth = ptc.PitYear + ptc.PitMonth,ptc.RecType,
						AmtAPlay = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN ptc.Amt ELSE 0 END),
						AmtBPlay = (CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN ptc.Amt ELSE 0 END)
					FROM #sGamblersList_CheckInV4 AS sal
					INNER JOIN  #sYearMthList_CheckInV4 syml 
						ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
					INNER JOIN Rollsmary.dbo.mAgent ma
						ON ma.wAgentCodeIn = sal.AgentCodeIn
					INNER JOIN Rollsmary.dbo.mAgentLevel mal
						ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
					INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = mal.wAgentCodeIn
					INNER JOIN SUNERP.dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = pt.RowID AND ptc.PitYear + ptc.PitMonth = syml.wYearMth
					INNER JOIN cteAllRollTranUpdShowType rt ON rt.wTranNo = pt.RollTranNo
					WHERE ptc.RecStatus = 'A' AND rt.wProgramCentreRID IS NULL --OP#36675 Exclude Program Rolling(/本金/輸嬴數)
				),
				ctePitTran AS (
					SELECT cpto.AgentCodeIn, cpto.CompNo, cpto.CageCodeIn, cpto.PitTranRID, cpto.YearMth, cpto.RecType, 
						Amt = (cpto.AmtAPlay + cpto.AmtBPlay/2)
						FROM ctePitTranOrg cpto
				)
				INSERT INTO #sOrgPitTranWinLoss_CheckInV4(AgentCodeIn, CompNo, CageCodeIn, PitTranRID, YearMth, RecType, Amt)
					SELECT cpt.AgentCodeIn, cpt.CompNo, cpt.CageCodeIn, cpt.PitTranRID, cpt.YearMth, cpt.RecType, cpt.Amt 
						FROM ctePitTran cpt;

				 --本戶連下線上下數(Group了本金&離場,並取最大的月份)
				;WITH cteWinLoss AS (
							SELECT sptc.AgentCodeIn, PitTranRID,
									YearMth = MAX(sptc.YearMth), 
								  WinLoss = SUM(ISNULL(IIF(sptc.RecType = 'LEAVE',1,-1) *sptc.Amt,0)) * -1
								FROM #sOrgPitTranWinLoss_CheckInV4 AS sptc
								GROUP BY sptc.AgentCodeIn, PitTranRID	--OP#35596.P2. "上下數" 是看單場單次
		
						), cteWinLossResult AS (
							SELECT cw.AgentCodeIn, cw.YearMth, cw.PitTranRID, cw.WinLoss,
									WinLossRank = RANK() OVER(PARTITION BY cw.AgentCodeIn ORDER BY cw.YearMth DESC, cw.PitTranRID DESC)
								FROM cteWinLoss AS cw
								WHERE WinLoss <> 0
						)
						INSERT INTO #sPitTranWinLoss_CheckInV4(AgentCodeIn, PitTranRID, YearMth, WinLoss)			
							SELECT r.AgentCodeIn,r.PitTranRID, r.YearMth,r.WinLoss
								FROM cteWinLossResult r
								WHERE r.WinLossRank = 1;

					INSERT INTO #sCalRollingUp_CheckInV4(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime, CheckInType, CompNo, CageCodeIn)		
					   SELECT ptw.AgentCodeIn, UpToAccountType = 'A01', YearMth= ptw.YearMth, RollingMaxDateTime  = pt.wRollDateTime, 'WINLOSS' AS CheckInType, pt.CompNo, pt.CageCodeIn
						 FROM #sPitTranWinLoss_CheckInV4 ptw
						  OUTER APPLY(SELECT TOP 1 pt.RowID, pt.CompNo, pt.CageCodeIn, ertd.wRollDateTime --OP#35598.P1 升級時記錄計算用到最新的場館
											FROM SUNERP.dbo.PitTran AS pt 
											INNER JOIN Rollsmary.dbo.eRollTran AS ert ON pt.RollTranNo = ert.wTranNo
											INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd ON ert.wTranNo = ertd.wTranNo
											WHERE pt.RowID  = ptw.PitTranRID
											ORDER BY ertd.wRollDateTime desc) AS pt
			END
			---------END 本戶連下線 上下數-------------

		END

		--轉碼 & 上下數都有, 取月份最新的
		;WITH cteAgentRankCalRollingUp AS (
			SELECT RowIndex, RankByAgent = RANK() OVER(PARTITION BY sg.AgentCodeIn ORDER BY sg.YearMth DESC, sg.CheckInType DESC, sg.RowIndex)
			FROM #sCalRollingUp_CheckInV4 AS sg
		)
		UPDATE r
				SET r.RankByAgent = ar.RankByAgent
			FROM #sCalRollingUp_CheckInV4 AS r
			INNER JOIN  cteAgentRankCalRollingUp AS ar ON ar.RowIndex = r.RowIndex

		IF @pTestMode = 20
		BEGIN
			SELECT '###sCalRollingUp_CheckInV4',* FROM #sCalRollingUp_CheckInV4 r ORDER BY r.AgentCodeIn, r.RankByAgent
		END


		IF @pRtnResult = 'Y'
		BEGIN
			SELECT r.AgentCodeIn, r.UpToAccountType, r.YearMth, r.RollingMaxDateTime, r.CheckInType, r.SysRemark, r.CompNo, r.CageCodeIn
				FROM #sCalRollingUp_CheckInV4 r
				WHERE r.RankByAgent = 1
		END
		ELSE 
		BEGIN
			SET @pResultJson = (
				SELECT r.AgentCodeIn, r.UpToAccountType, r.YearMth, r.RollingMaxDateTime, r.CheckInType, r.SysRemark, r.CompNo, r.CageCodeIn
					FROM #sCalRollingUp_CheckInV4 AS r
					WHERE r.RankByAgent = 1
					FOR JSON PATH
			);;
		END


		IF @pTestMode = 10
		BEGIN
			SELECT '##sGamblersList_CheckInV4',* FROM #sGamblersList_CheckInV4
		END

		IF OBJECT_ID('tempdb..#sGamblersList_CheckInV4') IS NOT NULL
			DROP TABLE #sGamblersList_CheckInV4;
		IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX_CheckInV4') IS NOT NULL
			DROP TABLE #sTelebetTranAPlayBEX_CheckInV4;
		IF OBJECT_ID('tempdb..#sYearMthList_CheckInV4') IS NOT NULL
			DROP TABLE #sYearMthList_CheckInV4;
		IF OBJECT_ID('tempdb..#sCalRollingUp_CheckInV4') IS NOT NULL
			DROP TABLE #sCalRollingUp_CheckInV4;
		IF OBJECT_ID('tempdb..#sOrgPitTranWinLoss_CheckInV4') IS NOT NULL
			DROP TABLE #sOrgPitTranWinLoss_CheckInV4;
		IF OBJECT_ID('tempdb..#sPitTranWinLoss_CheckInV4') IS NOT NULL
			DROP TABLE #sPitTranWinLoss_CheckInV4;
		IF OBJECT_ID('tempdb..#sBPlayCompList_CheckInV4') IS NOT NULL
			DROP TABLE #sBPlayCompList_CheckInV4;
		IF OBJECT_ID('tempdb..#sAustCompList_CheckInV4') IS NOT NULL
			DROP TABLE #sAustCompList_CheckInV4;
		IF OBJECT_ID('tempdb..#sAgentRollingYearMth_CheckInV4') IS NOT NULL
			DROP TABLE #sAgentRollingYearMth_CheckInV4;


END
GO
