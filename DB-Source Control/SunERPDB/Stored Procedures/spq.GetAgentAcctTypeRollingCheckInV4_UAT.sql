SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spq].[GetAgentAcctTypeRollingCheckInV4_UAT]
(
/*
	OP#35026 OP#35026 OP#36096 OP#36675 取得Agent CheckIn	
*/
	@pGamblersList NVARCHAR(MAX),
	@pIsWithDownLine  CHAR(1)  = 'N',--Y/N
	@pDate  	DATETIME2(7) = null,	    
	@pTestMode  INT = 0,--0 r
	@pIsRtnDtl  CHAR(1) = 'Y',-- Y/N
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = ''  OUTPUT
/*
2020-03-12_14:36:32 Check in B數只計菲律賓+西港再除以2）
2020-02-07_11:51:10 OP#36096 澳洲場館的負轉碼數不計算在會籍 
2020-02-05_15:04:19  OP#36675 會籍計算eRollTran, mAgentBalRollingDay, mAgentBalRollingMonth, Exclude Program Rolling(Rolling/本金/輸嬴數)
2019-12-30_16:01:09  更新 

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
		DECLARE @sNow                   DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
				@sLoopMth				INT			= 10,
				@sIsCalDateInLastDayOfMonth     VARCHAR(1);--Y/N 如果@pDate是一個月最後一日,則到期日爲今天的不算, 並且有效期改爲按日對比

		SET @pDate  = ISNULL(@pDate, @sNow);
		SET @sIsCalDateInLastDayOfMonth =  IIF(DATEDIFF(DAY,EOMONTH(@pDate), @pDate) = 0, 'Y','N'); --Check是否是一個月最後一天

		--玩家AgentList
		CREATE TABLE #sGamblersList_GetAgentAcctTypeRollingCheckInV4
			(
				ParamInSeq                   INT         IDENTITY(1, 1),
				AgentCodeIn                  VARCHAR(14),
				ParamInRank                  INT,
				RollDateTimeEnd              DATETIME2(7)
			);

		----B數要算的公司（只計菲律賓+西港再除以2）
		CREATE TABLE #sBPlayCompList_GetAgentAcctTypeRollingCheckInV4(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);

		--OP#36096 Declare	
		--澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		CREATE TABLE #sAustCompList_GetAgentAcctTypeRollingCheckInV4 (
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);

		-----取得開數 Agent wRatio =0, 有B數單爲偷食
		CREATE TABLE #sTelebetTranAPlayBEX_GetAgentAcctTypeRollingCheckInV4 (
			AdmissionID BIGINT
		);
		--轉碼月份
		CREATE TABLE #sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4 (
			AgentCodeIn		VARCHAR(14),		
			YearMth         VARCHAR(6),
			RollingDesc		NVARCHAR(20)	        
		);
		--END OP#36096 Declare


		--用於查最近多少個月
		CREATE TABLE #sYearMthList_GetAgentAcctTypeRollingCheckInV4 (
			wYearMth	VARCHAR(6),
			wMthCount	INT
		);

		CREATE  INDEX IDX_GamblersList_GetAgentAcctTypeRollingCheckInV4 ON #sGamblersList_GetAgentAcctTypeRollingCheckInV4(AgentCodeIn);


		-- OP#36096 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		INSERT INTO #sAustCompList_GetAgentAcctTypeRollingCheckInV4(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';
	
	
		INSERT INTO #sTelebetTranAPlayBEX_GetAgentAcctTypeRollingCheckInV4(AdmissionID )
						SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
						FROM SUNERP.dbo.TelebetTran tt
						INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
						INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
						INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
						WHERE ebpta.wRatio = 0;



		--取得Json Data
		INSERT INTO #sGamblersList_GetAgentAcctTypeRollingCheckInV4(AgentCodeIn,  RollDateTimeEnd)
			 SELECT AgentCodeIn,  RollDateTimeEnd
				FROM OPENJSON(@pGamblersList) 
				WITH(AgentCodeIn	VARCHAR(14),
					RollDateTimeEnd DATETIME2(7)
					);
     --去掉重複
		;WITH cteParamInRank  AS (
			SELECT sg.ParamInSeq, ParamInRank = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY sg.RollDateTimeEnd DESC, ParamInSeq desc)
				FROM #sGamblersList_GetAgentAcctTypeRollingCheckInV4 sg
		)
		UPDATE sg
			 SET sg.ParamInRank = cpr.ParamInRank
			FROM #sGamblersList_GetAgentAcctTypeRollingCheckInV4 AS sg
			INNER JOIN cteParamInRank cpr ON sg.ParamInSeq = cpr.ParamInSeq;

		DELETE  #sGamblersList_GetAgentAcctTypeRollingCheckInV4  WHERE ParamInRank > 1;


		-- Get Loop Period, 用於查本月 + 前幾個月
		WHILE @sLoopMth >= 0 BEGIN
			INSERT INTO #sYearMthList_GetAgentAcctTypeRollingCheckInV4 (wYearMth, wMthCount)
			SELECT
				CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @pDate) AS DATETIME2), 112), 
				@sLoopMth

			SET @sLoopMth = @sLoopMth -1
		END

		--B數（只計菲律賓+西港再除以2）
		INSERT INTO #sBPlayCompList_GetAgentAcctTypeRollingCheckInV4(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

		CREATE TABLE  #sCalRollingUp_GetAgentAcctTypeRollingCheckInV4
		(
				AgentCodeIn				VARCHAR(14),
				UpToAccountType         VARCHAR(10),
				YearMth                 VARCHAR(6),
				RollingMaxDateTime		DATETIME2(7)
		)

		PRINT('@sIsCalDateInLastDayOfMonth=')
		PRINT(@sIsCalDateInLastDayOfMonth)
		PRINT('@sIsCalDateInLastDayOfMonth')


	    IF ISNULL(@pIsWithDownLine, '') = 'N'
		BEGIN
			--只看自己
			--mAgentBalRollingMonth 先去掉澳洲
			;WITH cteGamblersRollingList AS (
					SELECT 
						ma.wAgentCodeIn,
						syml.wYearMth
					FROM #sGamblersList_GetAgentAcctTypeRollingCheckInV4 al
					INNER JOIN #sYearMthList_GetAgentAcctTypeRollingCheckInV4 syml
						ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
					INNER JOIN Rollsmary.dbo.mAgent ma
						ON ma.wAgentCodeIn = al.AgentCodeIn
					LEFT JOIN Rollsmary.dbo.mAgentBalRollingMonth mabrm
						ON mabrm.wAgentCodeIn = al.AgentCodeIn
							AND mabrm.wYearMth = syml.wYearMth
					LEFT JOIN  #sBPlayCompList_GetAgentAcctTypeRollingCheckInV4 AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn --B數（只計菲律賓+西港再除以2）
					LEFT JOIN #sAustCompList_GetAgentAcctTypeRollingCheckInV4 AS sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn
						--2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
						--OP#36675 Exclude Program Rolling(/本金/輸嬴數)
					WHERE (ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant - mabrm.wProgramRollingAPlayHKD, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,(mabrm.wRollingBPlayHKD_WithoutInstant - mabrm.wProgramRollingBPlayHKD) /2,0), 0) ) > 0--因爲是算CheckIn, B數不用除2
						AND sacl.wCageCodeIn IS NULL--要先去掉澳洲的場館
					GROUP BY
						ma.wAgentCodeIn,  syml.wYearMth
				)
				,cteRolling AS (
					SELECT grl.wAgentCodeIn, MAX(grl.wYearMth) AS wYearMth --最近CheckIn日期
						FROM cteGamblersRollingList grl
						GROUP BY grl.wAgentCodeIn
				)
				INSERT INTO #sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4(AgentCodeIn, YearMth, RollingDesc)
				SELECT cr.wAgentCodeIn, cr.wYearMth, N'不計澳洲'
					FROM cteRolling cr
				
			 --從eRollTran加回澳洲
			;WITH cteAllRollTran AS (
				SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
							wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
						FROM Rollsmary.dbo.eRollTran AS ert
						LEFT JOIN #sTelebetTranAPlayBEX_GetAgentAcctTypeRollingCheckInV4  AS ttapb ON wTelbSessionID = ttapb.AdmissionID
			),
			cteRolling AS (
			--澳洲只計A數(因為B數只計菲律賓+西港)
					SELECT ertd.wAgentCodeIn, ertd.wYear + ertd.wMonth AS wYearMth,
					  wRollingAPlayHKD_WithoutInstant = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(ertd.wSettleInstantTranNo, '') <> '', 0, ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) ELSE 0 END)
				FROM #sGamblersList_GetAgentAcctTypeRollingCheckInV4 sal
				INNER JOIN #sYearMthList_GetAgentAcctTypeRollingCheckInV4 AS syml ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
				INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd  ON sal.AgentCodeIn = ertd.wAgentCodeIn
				INNER JOIN cteAllRollTran rt ON ertd.wTranNo = rt.wTranNo AND  syml.wYearMth = ertd.wYear + ertd.wMonth 
				INNER JOIN  #sAustCompList_GetAgentAcctTypeRollingCheckInV4 AS  sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
				WHERE NOT (ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0) --eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
			)
			INSERT INTO #sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4(AgentCodeIn, YearMth, RollingDesc)
				SELECT cr.wAgentCodeIn,MAX(cr.wYearMth), N'澳洲'
					FROM cteRolling cr
					WHERE cr.wRollingAPlayHKD_WithoutInstant > 0
					GROUP BY cr.wAgentCodeIn

			--Mix  mAgentBalRollingMonth &  eRollTranDtl(澳洲)
			;WITH cteRolling AS (
					SELECT sary.AgentCodeIn, MAX(sary.YearMth) AS YearMth --最近CheckIn日期
						FROM #sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4 AS sary
						GROUP BY sary.AgentCodeIn
				)
				INSERT INTO #sCalRollingUp_GetAgentAcctTypeRollingCheckInV4(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime)		
				   SELECT cr.AgentCodeIn, UpToAccountType = 'G01', YearMth= cr.YearMth, RollingMaxDateTime  = CAST(cr.YearMth + '01' AS DATETIME2(7))
					 FROM cteRolling cr;

				IF @pTestMode = 21
				BEGIN
					SELECT * FROM #sCalRollingUp_GetAgentAcctTypeRollingCheckInV4
					SELECT * FROM #sGamblersList_GetAgentAcctTypeRollingCheckInV4;
					SELECT * FROM #sYearMthList_GetAgentAcctTypeRollingCheckInV4
				END
		END
		ELSE 
		BEGIN
			--包括下線

			--mAgentBalRollingMonth 先去掉澳洲
			;WITH cteAgentRollingList AS (
				SELECT 
					ma.wAgentCodeIn,
					syml.wYearMth
				FROM #sGamblersList_GetAgentAcctTypeRollingCheckInV4  al
				INNER JOIN #sYearMthList_GetAgentAcctTypeRollingCheckInV4 syml
					ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
				INNER JOIN Rollsmary.dbo.mAgent ma
					ON ma.wAgentCodeIn = al.AgentCodeIn
				INNER JOIN Rollsmary.dbo.mAgentLevel mal
					ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
					AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
				LEFT JOIN Rollsmary.dbo.mAgentBalRollingMonth mabrm
					ON mabrm.wAgentCodeIn = mal.wAgentCodeIn
					AND mabrm.wYearMth = syml.wYearMth
				LEFT JOIN  #sBPlayCompList_GetAgentAcctTypeRollingCheckInV4 AS sbpcl ON sbpcl.wCageCodeIn = mabrm.wCageCodeIn --B數（只計菲律賓+西港再除以2）
				LEFT JOIN #sAustCompList_GetAgentAcctTypeRollingCheckInV4 AS sacl ON sacl.wCageCodeIn = mabrm.wCageCodeIn
					--OP#36675 Exclude Program Rolling(/本金/輸嬴數)
				WHERE (ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant - mabrm.wProgramRollingAPlayHKD, 0) + + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,(mabrm.wRollingBPlayHKD_WithoutInstant - mabrm.wProgramRollingBPlayHKD) /2,0), 0)) > 0 --2019-10-29_16:11:42  計算轉碼數那個LOGIC,拿走整個FOREIGN ROLLING, 不算海外單的轉碼
					AND sacl.wCageCodeIn IS NULL --要先去掉澳洲的場館
				GROUP BY
					ma.wAgentCodeIn, syml.wYearMth
			)
			,cteRolling AS (
					SELECT carl.wAgentCodeIn, MAX(carl.wYearMth) AS wYearMth
						FROM cteAgentRollingList carl
						GROUP BY carl.wAgentCodeIn
				)
			INSERT INTO #sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4(AgentCodeIn, YearMth, RollingDesc)
				SELECT cr.wAgentCodeIn, cr.wYearMth, N'不計澳洲'
					FROM cteRolling cr;


			 --從eRollTran加回澳洲
			;WITH cteAllRollTran AS (
				SELECT wShowType = (CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END), 
							wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode 
						FROM Rollsmary.dbo.eRollTran AS ert
						LEFT JOIN #sTelebetTranAPlayBEX_GetAgentAcctTypeRollingCheckInV4  AS ttapb ON wTelbSessionID = ttapb.AdmissionID
			),
			cteRolling AS (
			--澳洲只計A數(因為B數只計菲律賓+西港)
					SELECT sal.AgentCodeIn AS wAgentCodeIn, ertd.wYear + ertd.wMonth AS wYearMth,
						wRollingAPlayHKD_WithoutInstant = (CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(ertd.wSettleInstantTranNo, '') <> '', 0, ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) ELSE 0 END)
				FROM #sGamblersList_GetAgentAcctTypeRollingCheckInV4 sal
				INNER JOIN #sYearMthList_GetAgentAcctTypeRollingCheckInV4 AS syml ON syml.wMthCount <= IIF(@sIsCalDateInLastDayOfMonth = 'Y',5, 6) --當月+向前6個月, 如果是本月最後一日, 有效期到今天, 所以要算少一個月
				INNER JOIN  Rollsmary.dbo.mAgentLevel AS mal ON mal.wLvlAgentCodeIn = sal.AgentCodeIn AND (mal.wEffectYearMth <= syml.wYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= syml.wYearMth))
				INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd  ON mal.wAgentCodeIn = ertd.wAgentCodeIn
				INNER JOIN cteAllRollTran rt ON ertd.wTranNo = rt.wTranNo  AND syml.wYearMth = ertd.wYear + ertd.wMonth
				INNER JOIN  #sAustCompList_GetAgentAcctTypeRollingCheckInV4 AS  sacl ON sacl.wCageCodeIn = ertd.wCageCodeIn
				WHERE NOT (ISNULL(ertd.wSetType,'') = 'KEY'  AND ertd.wRolling < 0) --eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
			)
			INSERT INTO #sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4(AgentCodeIn, YearMth, RollingDesc)
				SELECT cr.wAgentCodeIn,MAX(cr.wYearMth), N'澳洲'
					FROM cteRolling cr
					WHERE cr.wRollingAPlayHKD_WithoutInstant > 0
					GROUP BY cr.wAgentCodeIn



			--Mix  mAgentBalRollingMonth &  eRollTranDtl(澳洲)
			;WITH cteRolling AS (
					SELECT sary.AgentCodeIn, MAX(sary.YearMth) AS YearMth
						FROM #sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4 AS sary
						GROUP BY sary.AgentCodeIn
				)
			INSERT INTO #sCalRollingUp_GetAgentAcctTypeRollingCheckInV4(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime)	
			    SELECT cr.AgentCodeIn, UpToAccountType = 'A01', YearMth= cr.YearMth, RollingMaxDateTime  = CAST(cr.YearMth + '01' AS DATETIME2(7))
					 FROM cteRolling cr;

		END

		IF @pRtnResult = 'Y'
		BEGIN
			SELECT r.AgentCodeIn, r.UpToAccountType, r.YearMth, r.RollingMaxDateTime 
				FROM #sCalRollingUp_GetAgentAcctTypeRollingCheckInV4 r
		END
		ELSE 
		BEGIN
			SET @pResultJson = (
				SELECT r.AgentCodeIn, r.UpToAccountType, r.YearMth, r.RollingMaxDateTime
					FROM #sCalRollingUp_GetAgentAcctTypeRollingCheckInV4 AS r
					FOR JSON PATH
			);;
		END


		IF @pTestMode = 10
		BEGIN
			SELECT '##sGamblersList_GetAgentAcctTypeRollingCheckInV4',* FROM #sGamblersList_GetAgentAcctTypeRollingCheckInV4
		END

		IF OBJECT_ID('tempdb..#sGamblersList_GetAgentAcctTypeRollingCheckInV4') IS NOT NULL
			DROP TABLE #sGamblersList_GetAgentAcctTypeRollingCheckInV4;
		IF OBJECT_ID('tempdb..#sYearMthList_GetAgentAcctTypeRollingCheckInV4') IS NOT NULL
			DROP TABLE #sYearMthList_GetAgentAcctTypeRollingCheckInV4;
		IF OBJECT_ID('tempdb..#sCalRollingUp_GetAgentAcctTypeRollingCheckInV4') IS NOT NULL
			DROP TABLE #sCalRollingUp_GetAgentAcctTypeRollingCheckInV4;
		IF OBJECT_ID('tempdb..#sAustCompList_GetAgentAcctTypeRollingCheckInV4') IS NOT NULL
			DROP TABLE #sAustCompList_GetAgentAcctTypeRollingCheckInV4;
		IF OBJECT_ID('tempdb..#sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4') IS NOT NULL
			DROP TABLE #sAgentRollingYearMth_GetAgentAcctTypeRollingCheckInV4;
		IF OBJECT_ID('tempdb..#sBPlayCompList_GetAgentAcctTypeRollingCheckInV4') IS NOT NULL
			DROP TABLE #sBPlayCompList_GetAgentAcctTypeRollingCheckInV4;


END
GO
