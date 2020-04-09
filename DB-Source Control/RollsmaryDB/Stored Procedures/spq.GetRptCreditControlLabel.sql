SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCreditControlLabel]
    (
	/*
		版面： 信貸監控標籤報表

		EXEC spq.GetRptCreditControlLabel
			@pAgentCodeIn = '', 
			@pLabels = N'STOPM,BADDEBT,60NORETURN,IOU_OVER100DAYS,HOLDGIFT，HOLDSERVICE，30NORETURNROLLING,30NORETURNNOROLLING,REOWEM,30RETURNROLLING,30RETURNNOROLLING,REDUCEM,NEWCREDITEXPIRED',
			@pLineGrp= ''
		--2019-11-12 OP#34653添加凍結禮遇服務label
		--2019-12-24 去掉凍結禮遇服務label->改成凍結禮遇label和凍結服務label
	*/
      @pAgentCodeIn VARCHAR(14) ,
      @pLabels NVARCHAR(1000),
	  @pLineGrp		VARCHAR(10)		--20170516 R#30577 加上wLineGrp處理
    )
AS
    BEGIN
       SET NOCOUNT ON;

       DECLARE  @Result TABLE
            (
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Display NVARCHAR(60) ,			--戶口
              wCName NVARCHAR(60) ,						--姓名
              wType VARCHAR(60) ,
              wCreditDate DATETIME2(7) ,				--批額日
              wCreditAmtHKD NUMERIC(18, 4) ,			--額度
              wOldCreditAmtHKD NUMERIC(18, 4) ,			--原額度
              wNewCreditAmtHKD NUMERIC(18, 4) ,			--現額度
              wIOUAmtHKD NUMERIC(18, 4) ,				--過面
              wOperateAmtHKD NUMERIC(18, 4) ,			--過營
              wForeignAmtHKD NUMERIC(18, 4) ,			--過海
              wFreezeAmtHKD NUMERIC(18, 4) ,			--凍結數
              wNetAmtHKD NUMERIC(18, 4) ,				--總欠(減凍結數)
              wDayPassed INT ,							--最長天期
              wSolution NVARCHAR(2000) ,				--方案
              wFollowDateTime DATETIME2(7) ,			--跟進日期
              wResponse NVARCHAR(2000) ,				--回應
              wRemark NVARCHAR(2000) ,					--備註
              wStopMRecoverCount INT ,					--復M次數
              wRolling2MthB4HKD NUMERIC(22, 4) ,		--3個月內Rolling(1st)
              wRolling1MthB4HKD NUMERIC(22, 4) ,		--3個月內Rolling(2nd)
              wRollingThisMthHKD NUMERIC(22, 4) ,		--3個月內Rolling(3rd)
              wCashPercentage NUMERIC(12, 6) ,			--現金轉碼
              wCreditPercentage NUMERIC(12, 6) 			--批額轉碼
            )

		--dbml
		--SELECT * FROM @Result 
		--RETURN;

        CREATE TABLE #tmpLabelData
            (
              wAgentCodeIn VARCHAR(14) ,
			  wType VARCHAR(60) ,
              wAgentCode_Display NVARCHAR(60) ,			--戶口
              wCName NVARCHAR(60) ,						--姓名
              wCreditDate DATETIME2(7) ,				--批額日
              wCreditAmtHKD NUMERIC(18, 4) ,			--額度
              wOldCreditAmtHKD NUMERIC(18, 4) ,			--原額度
              wNewCreditAmtHKD NUMERIC(18, 4) ,			--現額度
              wIOUAmtHKD NUMERIC(18, 4) ,				--過面
              wOperateAmtHKD NUMERIC(18, 4) ,			--過營
              wForeignAmtHKD NUMERIC(18, 4) ,			--過海
              wFreezeAmtHKD NUMERIC(18, 4) ,			--凍結數
              wNetAmtHKD NUMERIC(18, 4) ,				--總欠(減凍結數)
              wDayPassed INT ,							--最長天期
              wSolution NVARCHAR(2000) ,				--方案
              wFollowDateTime DATETIME2(7) ,			--跟進日期
              wResponse NVARCHAR(2000) ,				--回應
              wRemark NVARCHAR(2000) ,					--備註
              wStopMRecoverCount INT ,					--復M次數
              wRolling2MthB4HKD NUMERIC(22, 4) ,		--3個月內Rolling(1st)
              wRolling1MthB4HKD NUMERIC(22, 4) ,		--3個月內Rolling(2nd)
              wRollingThisMthHKD NUMERIC(22, 4) ,		--3個月內Rolling(3rd)
              wCashPercentage NUMERIC(12, 6) ,			--現金轉碼
              wCreditPercentage NUMERIC(12, 6) ,		--批額轉碼
            );

		--------------------------------------------------------------------------------------------
		DECLARE @sNow DATETIME2 = dbo.fnUTC8Now()

		CREATE TABLE #tmpCurrRate
		(
			wCurrCode VARCHAR(3)
			,wCName NVARCHAR(30)
			,wEName VARCHAR(30)
			,wFxRate DECIMAL(18,6)
			,wFxRateDivide DECIMAL(18,6)
			,wFxRate_Mth DECIMAL(18,6)
			,wFxRateDivide_Mth DECIMAL(18,6)
			,wToCurrCode VARCHAR(3)
			,wCurrCodeAvailable CHAR(1)
		)

		INSERT INTO #tmpCurrRate        
		exec [spq].[GetCurrList] '', 'HKD', '', ''

		--------------------------------------------------------------------------------------------
        CREATE TABLE #tmpLabels ( Labels VARCHAR(30) );

		INSERT INTO #tmpLabels
		SELECT fs.item FROM dbo.fnSplit(@pLabels,',') fs
		--------------------------------------------------------------------------------------------

        CREATE TABLE #tmpDirectCreditAcc
            (
              wAgentCodeIn VARCHAR(14),
			  wHasIOU CHAR(1),
			  wSPIOURtnMinDateDiff INT,
			  wIOURtnMinDateDiff INT,
			  wDayPassed INT,
			  wRollingwithinDayPassed NUMERIC(22,4),
			  wRollingThisMthHKD NUMERIC(22,4),
			  wRolling1MthB4HKD NUMERIC(22,4),
			  wRolling2MthB4HKD NUMERIC(22,4),
			  wRollingCashHKD NUMERIC(22,4),
			  wRollingIOUHKD NUMERIC(22,4)
            );
		
		CREATE INDEX #tmpDirectCreditAcc_idx ON #tmpDirectCreditAcc (wAgentCodeIn ASC)

        CREATE TABLE #tmpDownLineAgent
            (
              wlvlAgentCodeIn VARCHAR(14) ,
              wAgentCodeIn VARCHAR(14)
            );	
		
		CREATE INDEX #tmpDownLineAgent_idx ON #tmpDownLineAgent (wlvlAgentCodeIn ASC,wAgentCodeIn ASC)
			
		--------------------------------------------------------------------------------------------

		--直接授信Agent (如果Param有AgentCodeIn就Filter埋)
        INSERT  INTO #tmpDirectCreditAcc (wAgentCodeIn)									
        SELECT  ma.wAgentCodeIn
        FROM    dbo.mAgent AS ma
        WHERE   ma.wIsDirectCreditAcc = 'Y'
                AND ma.wStatus = 'A'
				AND ma.wType = 'AGENT'
				AND ma.wAgentLevel > 2
                AND ( ISNULL(@pAgentCodeIn,'') = ''
                        OR ma.wAgentCodeIn = @pAgentCodeIn
                    );	

		WITH cteDirectLevel AS (
			SELECT mal.wAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
			FROM #tmpDirectCreditAcc dca
			INNER JOIN dbo.mAgentLevel mal 
			ON dca.wAgentCodeIn = mal.wLvlAgentCodeIn
			AND ISNULL(mal.wExpireYearMth,'') = ''
			INNER JOIN dbo.mAgentLevel mal2
			ON mal.wAgentCodeIn = mal2.wAgentCodeIn
			AND ISNULL(mal2.wExpireYearMth,'') = ''
			INNER JOIN dbo.mAgent ma2 
			ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
			AND ma2.wIsDirectCreditAcc = 'Y'
			GROUP BY mal.wAgentCodeIn			
		)
		
		--直接授信Agent的下線,排除其他直接授信或其下線...
		INSERT INTO #tmpDownLineAgent												
		SELECT mal.wLvlAgentCodeIn,dl.wAgentCodeIn
		FROM cteDirectLevel dl
		INNER JOIN mAgentLevel mal
		ON dl.wAgentCodeIn = mal.wAgentCodeIn
		AND dl.wDirectLevel = mal.wAgentLevel
		AND ISNULL(mal.wExpireYearMth,'') = ''
	

		----------------------------------------------------------------------------------------------

		CREATE TABLE #tmpDirectCreditAccWithLabels
        (
            wAgentCodeIn VARCHAR(14) ,
            wLabels VARCHAR(1000)
        );

		--停M、壞帳、復M次數

		IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels IN ('STOPM', 'BADDEBT', 'REOWEM')) > 0
		BEGIN
			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT tmp.wAgentCodeIn,
				tl.Labels
			FROM #tmpDirectCreditAcc tmp
			INNER JOIN mAgentExt mae
				ON mae.wAgentCodeIn = tmp.wAgentCodeIn
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1
					AND tl.Labels IN ('STOPM', 'BADDEBT', 'REOWEM')
			WHERE 
				(
					mae.wStopM = 'Y'
					AND tl.Labels = 'STOPM'
					)
				OR (
					mae.wCreditBlackList = 'Y'
					AND tl.Labels = 'BADDEBT'
					)
				OR (
					mae.wStopMRecoverCount > 0
					AND tl.Labels = 'REOWEM'
					);

			--;WITH cteStopM AS (SELECT * FROM dbo.eCreditTran ect WHERE ect.wStatus = 'O' AND ect.wURemark like '%PAUSE%')

			--INSERT INTO #tmpDirectCreditAccWithLabels
			--SELECT tmp.wAgentCodeIn,
			--	tl.Labels
			--FROM #tmpDirectCreditAcc tmp
			--INNER JOIN cteStopM mae
			--	ON mae.wAgentCodeIn = tmp.wAgentCodeIn
			--LEFT JOIN #tmpLabels AS tl
			--	ON 1 = 1
			--	AND tl.Labels IN ('STOPM')

		END 

		----------------------------------------------------------------------------------------------
	  
		--減M
		
		IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels = 'REDUCEM') > 0
		BEGIN
			WITH cteAllCreditTran AS (
			    SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmtDiff, wCreditCapitalAmtDiff, wCreditAmt, wStatus, wCreditCapitalAmt,
			    wCurrCode
			    FROM dbo.eCreditTran AS ect WITH (nolock)
			    -- UNION ALL
			    -- SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmtDiff, wCreditCapitalAmtDiff, wCreditAmt, wStatus, wCreditCapitalAmt,
			    -- wCurrCode
			    -- FROM arch.vwCreditTran AS vct WITH (nolock)
		     )
			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT DISTINCT tmp.wAgentCodeIn,
				tl.Labels
			FROM #tmpDirectCreditAcc tmp
			INNER JOIN cteAllCreditTran AS ect
				ON tmp.wAgentCodeIn = ect.wAgentCodeIn
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1
					AND tl.Labels = 'REDUCEM'
			WHERE ect.wStatus = 'O'
				AND (
					tl.Labels = 'REDUCEM'
					AND (
						ect.wCreditAmtDiff < 0
						OR ect.wCreditCapitalAmtDiff < 0
						)
					)
		END

		------------------------------------------------------------------------------------------------------

		--新批額過期  新批額後首次簽碼已出現過期戶口 (如此次簽碼清數後取消標籤)

		IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels = 'NEWCREDITEXPIRED') > 0
		BEGIN
			CREATE TABLE #tmpNewCreditExpired
			(	wAgentCodeIn VARCHAR(14),
				wIsNewCredit CHAR(1),
				wFirstIOU DATETIME2,
				wFirstIOUStatus CHAR(1),
				wFirstIOUOverDue CHAR(1)
			)
			CREATE INDEX #tmpNewCreditExpired_idx ON #tmpNewCreditExpired (wAgentCodeIn ASC)


			;WITH cteAllCreditTran AS (
			    SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmtDiff, wCreditCapitalAmtDiff, wCreditAmt, wStatus, wCreditCapitalAmt,
			    wCurrCode
			    FROM dbo.eCreditTran AS ect WITH (nolock)
			    UNION ALL
			    SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmtDiff, wCreditCapitalAmtDiff, wCreditAmt, wStatus, wCreditCapitalAmt,
			    wCurrCode
			    FROM arch.vwCreditTran AS vct WITH (nolock)
		     ), cteFirstCredit
			AS (
				SELECT tmp.wAgentCodeIn,
					COUNT(ect.wCreateDate) AS wCreditCnt
				FROM #tmpDirectCreditAcc tmp
				INNER JOIN cteAllCreditTran ect
				ON tmp.wAgentCodeIn = ect.wAgentCodeIn
				WHERE ect.wCreditAmt > 0
				GROUP BY tmp.wAgentCodeIn
				)

			INSERT INTO #tmpNewCreditExpired
			SELECT fc.wAgentCodeIn, CASE WHEN fc.wCreditCnt = 1 THEN 'Y' ELSE 'N' END ,NULL,'N','N' FROM cteFirstCredit fc

			--SELECT * FROM #tmpNewCreditExpired

			;WITH cteAllIOUTran AS (
				SELECT wCurDateTime, wAgentCodeIn, wStatus, wCheckOutDateTime, wCreditDay FROM dbo.eIOUTran AS eit
				UNION ALL
				SELECT wCurDateTime, wAgentCodeIn, wStatus, wCheckOutDateTime, wCreditDay FROM arch.vwIOUTran AS vit
			),
			cteFirstIOU
			AS (
				SELECT nce.wAgentCodeIn, 
				MIN(eit.wCurDateTime) AS wCurDateTime
				FROM #tmpNewCreditExpired nce
				INNER JOIN cteAllIOUTran eit
				ON eit.wAgentCodeIn = nce.wAgentCodeIn
				AND nce.wIsNewCredit = 'Y'
				GROUP BY nce.wAgentCodeIn
			)
		
			UPDATE nce SET 
			wFirstIOU = eit.wCurDateTime
			,wFirstIOUStatus = eit.wStatus
			,nce.wFirstIOUOverDue = CASE WHEN eit.wStatus = 'O'
						AND (DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sNow) - ISNULL(eit.wCreditDay, 0) + 1
							) > 0 THEN 'Y' ELSE 'N' END
			FROM  #tmpNewCreditExpired nce
			INNER JOIN cteAllIOUTran eit
			ON eit.wAgentCodeIn = nce.wAgentCodeIn
			AND nce.wIsNewCredit = 'Y'
			INNER JOIN cteFirstIOU fiou 
			ON fiou.wAgentCodeIn = eit.wAgentCodeIn
			AND fiou.wCurDateTime = eit.wCurDateTime
		
			--SELECT * FROM #tmpNewCreditExpired

			;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wCurDateTime, wAgentCodeIn, wCheckOutDateTime, wStatus, wCreditDay FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wCurDateTime, wAgentCodeIn, wCheckOutDateTime, wStatus, wCreditDay FROM arch.vwSpecialIOUTran AS vsit
			), cteFirstSPIOU
			AS (
				SELECT nce.wAgentCodeIn, 
				MIN(eit.wCurDateTime) AS wCurDateTime
				FROM #tmpNewCreditExpired nce
				INNER JOIN cteAllSpecialIOUTran eit
				ON eit.wAgentCodeIn = nce.wAgentCodeIn
				AND nce.wIsNewCredit = 'Y'
				GROUP BY nce.wAgentCodeIn
			)

			UPDATE nce SET 
			wFirstIOU = ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime)
			,wFirstIOUStatus = eit.wStatus
			,nce.wFirstIOUOverDue = CASE WHEN eit.wStatus = 'O'
						AND (DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sNow) - ISNULL(eit.wCreditDay, 0) + 1
							) > 0 THEN 'Y' ELSE 'N' END
			FROM  #tmpNewCreditExpired nce
			INNER JOIN cteAllSpecialIOUTran eit
			ON eit.wAgentCodeIn = nce.wAgentCodeIn
			AND nce.wIsNewCredit = 'Y'
			INNER JOIN cteFirstSPIOU fiou 
			ON fiou.wAgentCodeIn = eit.wAgentCodeIn
			AND fiou.wCurDateTime = eit.wCurDateTime
			WHERE ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < nce.wFirstIOU 
			OR nce.wFirstIOU IS NULL
		
			--SELECT * FROM #tmpNewCreditExpired

			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT nce.wAgentCodeIn,
				'NEWCREDITEXPIRED' AS Labels
			FROM #tmpNewCreditExpired nce
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1
					AND tl.Labels = 'NEWCREDITEXPIRED'
			WHERE nce.wIsNewCredit = 'Y'
			AND nce.wFirstIOUStatus = 'O'
			AND nce.wFirstIOUOverDue = 'Y'

			--SELECT * FROM #tmpDirectCreditAccWithLabels
		END
			
		
		------------------------------------------------------------------------------------------------------

		-- Add Has IOU, DayPassed

		;WITH cteHasIOU AS (
			SELECT dla.wlvlAgentCodeIn AS wAgentCodeIn
			, COUNT(iou.wAgentCodeIn) AS wCnt
			, MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
			FROM #tmpDownLineAgent dla
			INNER JOIN dbo.mAgentIOU iou 
			ON iou.wAgentCodeIn = dla.wAgentCodeIn
			AND iou.wOutstanding - iou.wFreezeAmt > 0
			AND iou.wOverdue = 'Y'
			GROUP BY dla.wlvlAgentCodeIn
		)

		UPDATE dca SET dca.wHasIOU = CASE WHEN ISNULL(iou.wAgentCodeIn,'') = '' THEN 'N' ELSE 'Y' END
		, dca.wDayPassed = iou.wDayPassed
		FROM #tmpDirectCreditAcc dca 
		LEFT JOIN cteHasIOU iou 
		ON dca.wAgentCodeIn = iou.wAgentCodeIn

		-- Add Rtn DateDiff

		;WITH  cteAllIOUTran AS (
		  SELECT wCurDateTime, wAgentCodeIn, wTranType, wLastSettleDate, wIsVoid, wReturnType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wCurDateTime, wAgentCodeIn, wTranType, wLastSettleDate, wIsVoid, wReturnType FROM arch.vwIOUTran AS vit
		),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wCurDateTime, wAgentCodeIn, wTranType, wLastSettleDate, wIsVoid, wReturnType FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCurDateTime, wAgentCodeIn, wTranType, wLastSettleDate, wIsVoid, wReturnType FROM arch.vwSpecialIOUTran AS vsit
		),
		cteRtnDateDiff AS (
			SELECT dla.wlvlAgentCodeIn AS wAgentCodeIn,  
			ISNULL(MIN(DATEDIFF(DAY, esit.wCurDateTime, @sNow)),9999) AS wSPIOURtnMinDateDiff,
			ISNULL(MIN(DATEDIFF(DAY, eit.wCurDateTime, @sNow)),9999) AS wIOURtnMinDateDiff
			FROM #tmpDownLineAgent dla
			LEFT JOIN cteAllIOUTran eit
			ON eit.wAgentCodeIn = dla.wAgentCodeIn
			AND RIGHT(eit.wTranType, 1) = 'R'
			AND eit.wLastSettleDate IS NOT NULL
			AND ISNULL(eit.wIsVoid, 'N') = 'N'
			AND eit.wReturnType = 'C'

			LEFT JOIN cteAllSpecialIOUTran esit
			ON esit.wAgentCodeIn = dla.wAgentCodeIn
			AND RIGHT(esit.wTranType, 1) = 'R'
			AND esit.wLastSettleDate IS NOT NULL
			AND ISNULL(esit.wIsVoid, 'N') = 'N'
			AND esit.wReturnType = 'C'
			GROUP BY dla.wlvlAgentCodeIn
		)

		UPDATE dca SET 
		dca.wSPIOURtnMinDateDiff = dd.wSPIOURtnMinDateDiff,
		dca.wIOURtnMinDateDiff = dd.wIOURtnMinDateDiff
		FROM #tmpDirectCreditAcc dca
		INNER JOIN cteRtnDateDiff dd
		ON dca.wAgentCodeIn = dd.wAgentCodeIn

		DECLARE @sBefore100Date DATETIME
		SELECT @sBefore100Date = DATEADD(DAY, -100, @sNow)

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@sBefore100Date)
		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);


		SET @sTable = 'eRollTran';
		SET @sDateTime = @sBefore100Date;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
		
		-- Add Rolling Data
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wMonth, wDate, wFxRate, wFxRateChip from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wMonth, wDate, wFxRate, wFxRateChip from dbo.eRollTranDtl WITH (nolock)
		), cteAllRollTranDtlRatio AS (
		     SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		     UNION ALL
		     SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	     ), cteRolling AS (
			SELECT dla.wlvlAgentCodeIn AS wAgentCodeIn
			,SUM(CASE WHEN DATEDIFF(DAY, ertd.wDate, @sNow) <= ISNULL(dca.wDayPassed,0) THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRollingwithinDayPassed
			,SUM(CASE WHEN ertd.wMonth = MONTH(@sNow) THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRollingThisMthHKD
			,SUM(CASE WHEN ertd.wMonth = MONTH(DATEADD(MONTH,-1,@sNow)) THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRolling1MthB4HKD
			,SUM(CASE WHEN ertd.wMonth = MONTH(DATEADD(MONTH,-2,@sNow)) THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRolling2MthB4HKD
			,SUM(CASE WHEN ertd.wMonth = MONTH(@sNow) OR ertd.wMonth = MONTH(DATEADD(MONTH,-1,@sNow)) OR ertd.wMonth = MONTH(DATEADD(MONTH,-2,@sNow)) AND ertdr.wRollTypeCode IN ('MI','S','C') THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRollingCashHKD
			,SUM(CASE WHEN ertd.wMonth = MONTH(@sNow) OR ertd.wMonth = MONTH(DATEADD(MONTH,-1,@sNow)) OR ertd.wMonth = MONTH(DATEADD(MONTH,-2,@sNow)) AND ertdr.wRollTypeCode IN ('I','CI') THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRollingIOUHKD
			FROM #tmpDownLineAgent dla
			INNER JOIN cteAllRollTranDtl ertd
			ON ertd.wAgentCodeIn = dla.wAgentCodeIn
			AND ertd.wDate >= @sBefore100Date
			INNER JOIN cteAllRollTranDtlRatio ertdr
			ON ertd.RowID = ertdr.wReferRID
			AND ertdr.wRollRatio != 0
			LEFT JOIN #tmpDirectCreditAcc dca
			ON dla.wlvlAgentCodeIn = dca.wAgentCodeIn
			GROUP BY dla.wlvlAgentCodeIn	
		)


		UPDATE dca SET 
		dca.wRollingwithinDayPassed = ISNULL(cr.wRollingwithinDayPassed,0),
		dca.wRollingThisMthHKD = ISNULL(cr.wRollingThisMthHKD,0),
		dca.wRolling1MthB4HKD = ISNULL(cr.wRolling1MthB4HKD,0),
		dca.wRolling2MthB4HKD = ISNULL(cr.wRolling2MthB4HKD,0),
		dca.wRollingCashHKD = ISNULL(cr.wRollingCashHKD,0),
		dca.wRollingIOUHKD = ISNULL(cr.wRollingIOUHKD,0)
		FROM #tmpDirectCreditAcc dca
		LEFT JOIN cteRolling cr
		ON dca.wAgentCodeIn = cr.wAgentCodeIn
		
		--SELECT * FROM #tmpDirectCreditAcc

		------------------------------------------------------------------------------------------------------

		-- 欠M100天或以上：過期天數已超過100天或以上戶口

		IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels = 'IOU_OVER100DAYS') > 0
		BEGIN

			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT dca.wAgentCodeIn,
				'IOU_OVER100DAYS' AS Labels
			FROM #tmpDirectCreditAcc dca
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1
					AND tl.Labels = 'IOU_OVER100DAYS'
			WHERE dca.wDayPassed >= 100

		END

		------------------------------------------------------------------------------------------------------
		--2019-11-12 OP#34653添加凍結禮遇服務label

		-- 凍結禮遇服務：過期天數已超過100天或以上戶口

		--IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels = 'HOLDBENEFITSERVICE') > 0
		--BEGIN

		--	INSERT INTO #tmpDirectCreditAccWithLabels
		--	SELECT dca.wAgentCodeIn,
		--		'HOLDBENEFITSERVICE' AS Labels
		--	FROM #tmpDirectCreditAcc dca
		--	LEFT JOIN #tmpLabels AS tl
		--		ON 1 = 1
		--			AND tl.Labels = 'HOLDBENEFITSERVICE'
		--	WHERE dca.wDayPassed >= 100

		--END


		--2019-12-24 去掉凍結禮遇服務label->改成凍結禮遇label和凍結服務label
		IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels = 'HOLDGIFT') > 0
		BEGIN

			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT dca.wAgentCodeIn,
				'HOLDGIFT' AS Labels
			FROM #tmpDirectCreditAcc dca
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1
					AND tl.Labels = 'HOLDGIFT'
			OUTER APPLY (SELECT mai.wAgentCodeIn FROM dbo.mAgentIdentity mai 
			                       INNER JOIN dbo.mAgentLabel ml ON ml.wLabelCode = mai.wType 
								   INNER JOIN dbo.mDepartment dm ON mai.wDeptRid = dm.RowID AND dm.wCode = 'MEMBER' 
								   WHERE  mai.wAgentCodeIn = dca.wAgentCodeIn AND  mai.wType =  'DE_FREEZE_GIFT' AND mai.wValue = 'Y') AS  maidf
			WHERE dca.wDayPassed >= 100 AND maidf.wAgentCodeIn IS NULL 

		END

		IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels = 'HOLDSERVICE') > 0
		BEGIN

			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT dca.wAgentCodeIn,
				'HOLDSERVICE' AS Labels
			FROM #tmpDirectCreditAcc dca
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1
					AND tl.Labels = 'HOLDSERVICE'
		    OUTER APPLY (SELECT mai.wAgentCodeIn FROM dbo.mAgentIdentity mai 
			                       INNER JOIN dbo.mAgentLabel ml ON ml.wLabelCode = mai.wType 
								   INNER JOIN dbo.mDepartment dm ON mai.wDeptRid = dm.RowID AND dm.wCode = 'MEMBER' 
								   WHERE  mai.wAgentCodeIn = dca.wAgentCodeIn AND  mai.wType =  'DE_FREEZE_SERVICE' AND mai.wValue = 'Y') AS  maids
			WHERE dca.wDayPassed >= 100 AND maids.wAgentCodeIn IS NULL

		END

		------------------------------------------------------------------------------------------------------
		
		-- 欠M60天無回數：有欠M戶口, 超過60天無現碼回M戶口			

		IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels = '60NORETURN') > 0
		BEGIN			
			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT dca.wAgentCodeIn,
				'60NORETURN' AS Labels
			FROM #tmpDirectCreditAcc dca
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1
					AND tl.Labels = '60NORETURN'
			WHERE dca.wHasIOU = 'Y'
			AND CASE WHEN dca.wIOURtnMinDateDiff < dca.wSPIOURtnMinDateDiff THEN dca.wIOURtnMinDateDiff ELSE dca.wSPIOURtnMinDateDiff END > 60
			AND wDayPassed >= 60
		END;

		------------------------------------------------------------------------------------------------------

		--OP#4283
		--3) 欠M+有轉碼且30天有回數：有欠M戶口, 30天內有轉碼而且有現碼回M
		--4) 欠M+有轉碼且30天無回數：有欠M戶口, 30天內有轉碼而且無現碼回M
		--5) 欠M+無轉碼且30天無回數：有欠M戶口, 30天內無轉碼而且無現碼回M
		--6) 欠M+無轉碼且30天有回數：有欠M戶口, 30天內無轉碼而且有現碼回M

		--OP#4730 
		--補充定義: 欠M為30天或以上,過期期間沒有轉碼,及無安排回數。睇最長天期 (數據需扣除本戶及連下線的凍結)

		IF (SELECT COUNT(*) FROM #tmpLabels WHERE Labels IN ('30NORETURNROLLING','30NORETURNNOROLLING','30RETURNROLLING','30RETURNNOROLLING')) > 0
		BEGIN			
			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT dca.wAgentCodeIn, 
			 '30NORETURNROLLING' AS Labels
			FROM #tmpDirectCreditAcc dca
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1 AND tl.Labels = '30NORETURNROLLING'	
			WHERE dca.wDayPassed >= 30 AND 
			dca.wIOURtnMinDateDiff > dca.wDayPassed AND 
			dca.wSPIOURtnMinDateDiff > dca.wDayPassed AND 
			dca.wRollingwithinDayPassed > 0 AND dca.wHasIOU = 'Y'			
			
			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT dca.wAgentCodeIn, 
			 '30NORETURNNOROLLING' AS Labels
			FROM #tmpDirectCreditAcc dca
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1 AND tl.Labels = '30NORETURNNOROLLING'	
			WHERE dca.wDayPassed >= 30 AND 
			dca.wIOURtnMinDateDiff > dca.wDayPassed AND 
			dca.wSPIOURtnMinDateDiff > dca.wDayPassed AND 
			dca.wRollingwithinDayPassed = 0 AND dca.wHasIOU = 'Y'
			
			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT dca.wAgentCodeIn, 
			 '30RETURNROLLING' AS Labels
			FROM #tmpDirectCreditAcc dca
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1 AND tl.Labels = '30RETURNROLLING'	
			WHERE dca.wDayPassed >= 30 AND 
			(dca.wIOURtnMinDateDiff <= dca.wDayPassed OR dca.wSPIOURtnMinDateDiff <= dca.wDayPassed) 
			AND dca.wRollingwithinDayPassed > 0 AND dca.wHasIOU = 'Y'
			
			INSERT INTO #tmpDirectCreditAccWithLabels
			SELECT dca.wAgentCodeIn, 
			 '30RETURNNOROLLING' AS Labels
			FROM #tmpDirectCreditAcc dca
			LEFT JOIN #tmpLabels AS tl
				ON 1 = 1 AND tl.Labels = '30RETURNNOROLLING'	
			WHERE dca.wDayPassed >= 30 AND 
			(dca.wIOURtnMinDateDiff <= dca.wDayPassed OR dca.wSPIOURtnMinDateDiff <= dca.wDayPassed) 
			AND dca.wRollingwithinDayPassed = 0 AND dca.wHasIOU = 'Y'	 
		END;

		
		------------------------------------------------------------------------------------------------------
		--SELECT * FROM #tmpDirectCreditAccWithLabels 

		--Call 唱M
		SELECT DISTINCT IDENTITY(INT) AS TmpID, mal.wLvlAgentCodeIn AS wAgentCodeIn
		INTO #tmpTopAgentlst
		FROM #tmpDirectCreditAccWithLabels tdcawl 
		INNER JOIN dbo.mAgentLevel mal
		ON mal.wAgentCodeIn = tdcawl.wAgentCodeIn
		AND mal.wAgentLevel = 1
		
		CREATE TABLE #GetAgentSummaryCredit_ResultData -- 未扣自己CREDIT
		(
			wAgentCodeIn VARCHAR(14)
			,wAgentCode NVARCHAR(40)
			,wAgentCode_Display NVARCHAR(60)
			,wAgentCName NVARCHAR(60)
			,wAgentLevel INT
		
			,wUpLvlAgentCodeIn VARCHAR(14)
			,wUpLvlAgentCode_Display NVARCHAR(60)
			,wUpLvlCName NVARCHAR(60)

			,wCreditAmt NUMERIC(18,4)					
			,wCapitalAmt NUMERIC(18,4)					
			,wMthInterestAmt NUMERIC(18,4)				
			,wCreditCapitalAmt NUMERIC(18,4)			
			,wCashLoanAmt NUMERIC(18,4)					
			,wMasterCasinoCreditAmt NUMERIC(18,4)		
			,wEXPCreditAmt NUMERIC(18,4)				
			,wTTLEXPCreditAmt NUMERIC(18,4)				
			,wCreditAmtYellow NUMERIC(18,4)				
			,wCreditAmtForeign NUMERIC(18,4)	
			,wPokerCreditAmt NUMERIC(18,4)			

			,wFreezeAmt NUMERIC(18,4)					
			,wTTLFreezeAmt NUMERIC(18,4)				

			--凍M(自己)
			,wIOUFreezeAmt NUMERIC(18,4)				
			,wIOUFreezeAmt_OD NUMERIC(18,4)				
		
			--凍M(下線)
			,wTTLIOUFreezeAmt NUMERIC(18,4)				
			,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			

			--個人 未扣凍M 借貸
			,wOutstanding_CAP NUMERIC(18,4)				
			,wOutstanding_MTH NUMERIC(18,4)				
			,wOutstanding_MASTER NUMERIC(18,4)			
			,wOutstanding_CREDIT NUMERIC(18,4)			
			,wOutstanding_IOU NUMERIC(18,4)				
			,wOutstanding_CIO NUMERIC(18,4)				
			,wOutstanding_CH NUMERIC(18,4)				
			,wOutstanding_Y NUMERIC(18,4)				
			,wOutstanding_Y_loan NUMERIC(18,4)			
			,wOutstanding_Y_Store NUMERIC(18,4)			
			,wOutstanding_Y_NSettle NUMERIC(18,4)		
			,wOutstanding_F NUMERIC(18,4)				
			,wOutstanding_F_loan NUMERIC(18,4)			
			,wOutstanding_F_Store NUMERIC(18,4)			
			,wOutstanding_F_NSettle NUMERIC(18,4)		
			,wOutstanding_POKER NUMERIC(18,4)		

			--個人 未扣凍M 借貸 -- 未過期
			,wOutstanding_CAP_N NUMERIC(18,4)			
			,wOutstanding_MTH_N NUMERIC(18,4)			
			,wOutstanding_MASTER_N NUMERIC(18,4)		
			,wOutstanding_CREDIT_N NUMERIC(18,4)		
			,wOutstanding_IOU_N NUMERIC(18,4)			
			,wOutstanding_CIO_N NUMERIC(18,4)			
			,wOutstanding_CH_N NUMERIC(18,4)			
			,wOutstanding_Y_N NUMERIC(18,4)				
			,wOutstanding_Y_N_loan NUMERIC(18,4)		
			,wOutstanding_F_N NUMERIC(18,4)				
			,wOutstanding_F_N_loan NUMERIC(18,4)		
			,wOutstanding_POKER_N NUMERIC(18,4)	

			--個人 未扣凍M 借貸 -- 已過期
			,wOutstanding_CAP_OD NUMERIC(18,4)			
			,wOutstanding_MTH_OD NUMERIC(18,4)			
			,wOutstanding_MASTER_OD NUMERIC(18,4)		
			,wOutstanding_CREDIT_OD NUMERIC(18,4)		
			,wOutstanding_IOU_OD NUMERIC(18,4)			
			,wOutstanding_CIO_OD NUMERIC(18,4)			
			,wOutstanding_CH_OD NUMERIC(18,4)			
			,wOutstanding_Y_OD NUMERIC(18,4)			
			,wOutstanding_Y_OD_loan NUMERIC(18,4)		
			,wOutstanding_F_OD NUMERIC(18,4)			
			,wOutstanding_F_OD_loan NUMERIC(18,4)	
			,wOutstanding_POKER_OD NUMERIC(18,4)		

		--------------------------------------------	

			--連下線 總 借貸
			,wTTLOutstanding_CAP NUMERIC(18,4)			
			,wTTLOutstanding_MTH NUMERIC(18,4)			
			,wTTLOutstanding_MASTER NUMERIC(18,4)		
			,wTTLOutstanding_CREDIT NUMERIC(18,4)		
			,wTTLOutstanding_IOU NUMERIC(18,4)			
			,wTTLOutstanding_CIO NUMERIC(18,4)			
			,wTTLOutstanding_CH NUMERIC(18,4)			
			,wTTLOutstanding_Y NUMERIC(18,4)			
			,wTTLOutstanding_Y_loan NUMERIC(18,4)		
			,wTTLOutstanding_Y_Store NUMERIC(18,4)		
			,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	
			,wTTLOutstanding_F NUMERIC(18,4)			
			,wTTLOutstanding_F_loan NUMERIC(18,4)		
			,wTTLOutstanding_F_Store NUMERIC(18,4)		
			,wTTLOutstanding_F_NSettle NUMERIC(18,4)	
			,wTTLOutstanding_POKER NUMERIC(18,4)			
	
			--連下線 總 借貸 -- 未過期
			,wTTLOutstanding_CAP_N NUMERIC(18,4)		
			,wTTLOutstanding_MTH_N NUMERIC(18,4)		
			,wTTLOutstanding_MASTER_N NUMERIC(18,4)		
			,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		
			,wTTLOutstanding_IOU_N NUMERIC(18,4)		
			,wTTLOutstanding_CIO_N NUMERIC(18,4)		
			,wTTLOutstanding_CH_N NUMERIC(18,4)			
			,wTTLOutstanding_Y_N NUMERIC(18,4)			
			,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		
			,wTTLOutstanding_F_N NUMERIC(18,4)			
			,wTTLOutstanding_F_N_loan NUMERIC(18,4)	
			,wTTLOutstanding_POKER_N NUMERIC(18,4)			

			--連下線 總 借貸 -- 已過期
			,wTTLOutstanding_CAP_OD NUMERIC(18,4)		
			,wTTLOutstanding_MTH_OD NUMERIC(18,4)		
			,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	
			,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	
			,wTTLOutstanding_IOU_OD NUMERIC(18,4)		
			,wTTLOutstanding_CIO_OD NUMERIC(18,4)		
			,wTTLOutstanding_CH_OD NUMERIC(18,4)		
			,wTTLOutstanding_Y_OD NUMERIC(18,4)			
			,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	
			,wTTLOutstanding_F_OD NUMERIC(18,4)			
			,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	
			,wTTLOutstanding_POKER_OD NUMERIC(18,4)		

		------------------------------------------------

			--連下線 已扣凍M 借貸
			,wRealOutstanding_CAP NUMERIC(18,4)			
			,wRealOutstanding_MTH NUMERIC(18,4)			
			,wRealOutstanding_MASTER NUMERIC(18,4)		
			,wRealOutstanding_CREDIT NUMERIC(18,4)		
			,wRealOutstanding_IOU NUMERIC(18,4)			
			,wRealOutstanding_CIO NUMERIC(18,4)			
			,wRealOutstanding_CH NUMERIC(18,4)			
			,wRealOutstanding_Y NUMERIC(18,4)			
			,wRealOutstanding_F NUMERIC(18,4)		
			,wRealOutstanding_POKER NUMERIC(18,4)			
	
			--連下線 已扣凍M 借貸 -- 未過期
			,wRealOutstanding_CAP_N NUMERIC(18,4)		
			,wRealOutstanding_MTH_N NUMERIC(18,4)		
			,wRealOutstanding_MASTER_N NUMERIC(18,4)	
			,wRealOutstanding_CREDIT_N NUMERIC(18,4)	
			,wRealOutstanding_IOU_N NUMERIC(18,4)		
			,wRealOutstanding_CIO_N NUMERIC(18,4)		
			,wRealOutstanding_CH_N NUMERIC(18,4)		
			,wRealOutstanding_Y_N NUMERIC(18,4)			
			,wRealOutstanding_F_N NUMERIC(18,4)		
			,wRealOutstanding_POKER_N NUMERIC(18,4)			

			--連下線 已扣凍M 借貸 -- 已過期
			,wRealOutstanding_CAP_OD NUMERIC(18,4)		
			,wRealOutstanding_MTH_OD NUMERIC(18,4)		
			,wRealOutstanding_MASTER_OD NUMERIC(18,4)	
			,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	
			,wRealOutstanding_IOU_OD NUMERIC(18,4)		
			,wRealOutstanding_CIO_OD NUMERIC(18,4)		
			,wRealOutstanding_CH_OD NUMERIC(18,4)		
			,wRealOutstanding_Y_OD NUMERIC(18,4)		
			,wRealOutstanding_F_OD NUMERIC(18,4)	
			,wRealOutstanding_POKER_OD NUMERIC(18,4)			

		)

		DECLARE @sloopCnt INT = 1, @sTopAgentCodeIn VARCHAR(14)

		WHILE @sloopCnt <= (SELECT COUNT(*) FROM #tmpTopAgentlst)
		BEGIN
			SELECT @sTopAgentCodeIn = wAgentCodeIn FROM #tmpTopAgentlst WHERE TmpID = @sloopCnt

			INSERT INTO #GetAgentSummaryCredit_ResultData
			(
			    wAgentCodeIn,
			    wAgentCode,
			    wAgentCode_Display,
			    wAgentCName,
			    wAgentLevel,
			    wUpLvlAgentCodeIn,
			    wUpLvlAgentCode_Display,
			    wUpLvlCName,
			    wCreditAmt,
			    wCapitalAmt,
			    wMthInterestAmt,
			    wCreditCapitalAmt,
			    wCashLoanAmt,
			    wMasterCasinoCreditAmt,
			    wEXPCreditAmt,
			    wTTLEXPCreditAmt,
			    wCreditAmtYellow,
			    wCreditAmtForeign,
			    wPokerCreditAmt,
			    wFreezeAmt,
			    wTTLFreezeAmt,
			    wIOUFreezeAmt,
			    wIOUFreezeAmt_OD,
			    wTTLIOUFreezeAmt,
			    wTTLIOUFreezeAmt_OD,
			    wOutstanding_CAP,
			    wOutstanding_MTH,
			    wOutstanding_MASTER,
			    wOutstanding_CREDIT,
			    wOutstanding_IOU,
			    wOutstanding_CIO,
			    wOutstanding_CH,
			    wOutstanding_Y,
			    wOutstanding_Y_loan,
			    wOutstanding_Y_Store,
			    wOutstanding_Y_NSettle,
			    wOutstanding_F,
			    wOutstanding_F_loan,
			    wOutstanding_F_Store,
			    wOutstanding_F_NSettle,
			    wOutstanding_POKER,
			    wOutstanding_CAP_N,
			    wOutstanding_MTH_N,
			    wOutstanding_MASTER_N,
			    wOutstanding_CREDIT_N,
			    wOutstanding_IOU_N,
			    wOutstanding_CIO_N,
			    wOutstanding_CH_N,
			    wOutstanding_Y_N,
			    wOutstanding_Y_N_loan,
			    wOutstanding_F_N,
			    wOutstanding_F_N_loan,
			    wOutstanding_POKER_N,
			    wOutstanding_CAP_OD,
			    wOutstanding_MTH_OD,
			    wOutstanding_MASTER_OD,
			    wOutstanding_CREDIT_OD,
			    wOutstanding_IOU_OD,
			    wOutstanding_CIO_OD,
			    wOutstanding_CH_OD,
			    wOutstanding_Y_OD,
			    wOutstanding_Y_OD_loan,
			    wOutstanding_F_OD,
			    wOutstanding_F_OD_loan,
			    wOutstanding_POKER_OD,
			    wTTLOutstanding_CAP,
			    wTTLOutstanding_MTH,
			    wTTLOutstanding_MASTER,
			    wTTLOutstanding_CREDIT,
			    wTTLOutstanding_IOU,
			    wTTLOutstanding_CIO,
			    wTTLOutstanding_CH,
			    wTTLOutstanding_Y,
			    wTTLOutstanding_Y_loan,
			    wTTLOutstanding_Y_Store,
			    wTTLOutstanding_Y_NSettle,
			    wTTLOutstanding_F,
			    wTTLOutstanding_F_loan,
			    wTTLOutstanding_F_Store,
			    wTTLOutstanding_F_NSettle,
			    wTTLOutstanding_POKER,
			    wTTLOutstanding_CAP_N,
			    wTTLOutstanding_MTH_N,
			    wTTLOutstanding_MASTER_N,
			    wTTLOutstanding_CREDIT_N,
			    wTTLOutstanding_IOU_N,
			    wTTLOutstanding_CIO_N,
			    wTTLOutstanding_CH_N,
			    wTTLOutstanding_Y_N,
			    wTTLOutstanding_Y_N_loan,
			    wTTLOutstanding_F_N,
			    wTTLOutstanding_F_N_loan,
			    wTTLOutstanding_POKER_N,
			    wTTLOutstanding_CAP_OD,
			    wTTLOutstanding_MTH_OD,
			    wTTLOutstanding_MASTER_OD,
			    wTTLOutstanding_CREDIT_OD,
			    wTTLOutstanding_IOU_OD,
			    wTTLOutstanding_CIO_OD,
			    wTTLOutstanding_CH_OD,
			    wTTLOutstanding_Y_OD,
			    wTTLOutstanding_Y_OD_loan,
			    wTTLOutstanding_F_OD,
			    wTTLOutstanding_F_OD_loan,
			    wTTLOutstanding_POKER_OD,
			    wRealOutstanding_CAP,
			    wRealOutstanding_MTH,
			    wRealOutstanding_MASTER,
			    wRealOutstanding_CREDIT,
			    wRealOutstanding_IOU,
			    wRealOutstanding_CIO,
			    wRealOutstanding_CH,
			    wRealOutstanding_Y,
			    wRealOutstanding_F,
			    wRealOutstanding_POKER,
			    wRealOutstanding_CAP_N,
			    wRealOutstanding_MTH_N,
			    wRealOutstanding_MASTER_N,
			    wRealOutstanding_CREDIT_N,
			    wRealOutstanding_IOU_N,
			    wRealOutstanding_CIO_N,
			    wRealOutstanding_CH_N,
			    wRealOutstanding_Y_N,
			    wRealOutstanding_F_N,
			    wRealOutstanding_POKER_N,
			    wRealOutstanding_CAP_OD,
			    wRealOutstanding_MTH_OD,
			    wRealOutstanding_MASTER_OD,
			    wRealOutstanding_CREDIT_OD,
			    wRealOutstanding_IOU_OD,
			    wRealOutstanding_CIO_OD,
			    wRealOutstanding_CH_OD,
			    wRealOutstanding_Y_OD,
			    wRealOutstanding_F_OD,
			    wRealOutstanding_POKER_OD
			)
			EXEC spq.GetAgentSummaryCredit_Dtl_V3 @pAgentCodeIn = @sTopAgentCodeIn, @pDeduction = 'N', @pCreditType = 'ALL', @pAddToTop = 'N', @pCurrCode = 'HKD'		        

			SET @sloopCnt = @sloopCnt + 1
		END

		------------------------------------------------------------------------------------------------------

		;WITH cteAllCreditTran AS (
			    SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmtDiff, wCreditCapitalAmtDiff, wCreditAmt, wStatus, wCreditCapitalAmt,
			    wCurrCode
			    FROM dbo.eCreditTran AS ect WITH (nolock)
			    -- UNION ALL
			    -- SELECT RowID, wAgentCodeIn, wCreateDate, wCreditAmtDiff, wCreditCapitalAmtDiff, wCreditAmt, wStatus, wCreditCapitalAmt,
			    -- wCurrCode
			    -- FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAgent AS (
			SELECT DISTINCT wAgentCodeIn
			FROM #tmpDirectCreditAccWithLabels
		), cteCredit AS (
			SELECT ect.wAgentCodeIn
			, MAX(ect.wCreateDate) AS wCreateDate
			, SUM((ect.wCreditAmt + ect.wCreditCapitalAmt) * curr.wFxRate ) AS wCreditAmtHKD			
			, SUM(((ect.wCreditAmt - ect.wCreditAmtDiff) + (ect.wCreditCapitalAmt - ect.wCreditCapitalAmtDiff)) * curr.wFxRate ) AS wOldCreditAmtHKD
			FROM cteAllCreditTran ect
			INNER JOIN cteAgent ag
			ON ag.wAgentCodeIn = ect.wAgentCodeIn
			AND ect.wStatus = 'O'
			INNER JOIN #tmpCurrRate curr
			ON curr.wCurrCode = ect.wCurrCode
			GROUP BY ect.wAgentCodeIn
		), cteAllCreditControlContact AS (
			SELECT RowID, wAgentCodeIn, wSeq, wSolution, wResponse, wRemark, wFollowDateTime FROM dbo.eCreditControlContact AS eccc WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSeq, wSolution, wResponse, wRemark, wFollowDateTime FROM arch.vwCreditControlContact AS vccc WITH (nolock)
		), cteControlContact_lstSeq AS (
			SELECT eccc.wAgentCodeIn,MAX(eccc.wSeq) AS wSeq 
			FROM cteAllCreditControlContact eccc
			INNER JOIN cteAgent ag 
			ON ag.wAgentCodeIn = eccc.wAgentCodeIn
			GROUP BY eccc.wAgentCodeIn
		), cteControlContact AS (
			SELECT eccc.wAgentCodeIn
			,eccc.wSolution
			,eccc.wResponse
			,eccc.wRemark
			,eccc.wFollowDateTime
			FROM cteAllCreditControlContact eccc
			INNER JOIN cteControlContact_lstSeq ls 
			ON ls.wAgentCodeIn = eccc.wAgentCodeIn
			AND ls.wSeq = eccc.wSeq
		)


        INSERT  INTO #tmpLabelData
                ( wAgentCodeIn ,
				  wType,
                  wAgentCode_Display ,
                  wCName ,
                  wCreditDate ,
                  wCreditAmtHKD ,
                  wOldCreditAmtHKD ,
                  wNewCreditAmtHKD ,
                  wIOUAmtHKD ,
                  wOperateAmtHKD ,
                  wForeignAmtHKD ,
                  wFreezeAmtHKD ,
                  wNetAmtHKD ,
                  wDayPassed ,
                  wSolution ,
                  wFollowDateTime ,
                  wResponse ,
                  wRemark ,
                  wStopMRecoverCount ,
                  wRolling2MthB4HKD ,
                  wRolling1MthB4HKD ,
                  wRollingThisMthHKD ,
                  wCashPercentage ,
                  wCreditPercentage
		        )
        SELECT 
            tdcawl.wAgentCodeIn ,													-- wAgentCodeIn - varchar(14)
			tdcawl.wLabels,
            ma.wAgentCode_Display ,													-- wAgentCode_Display - nvarchar(60)
            ma.wCName ,																-- wCName - nvarchar(60)
            cc.wCreateDate ,														-- wCreditDate - datetime2
			ISNULL(cc.wCreditAmtHKD,0) ,											-- wCreditAmtHKD - numeric
            ISNULL(cc.wOldCreditAmtHKD,0) ,											-- wOldCreditAmtHKD - numeric
            ISNULL(cc.wCreditAmtHKD,0) ,											-- wNewCreditAmtHKD - numeric
            crd.wRealOutstanding_CAP_OD + crd.wRealOutstanding_MTH_OD + 
			crd.wRealOutstanding_MASTER_OD + crd.wRealOutstanding_CREDIT_OD + 
			crd.wRealOutstanding_CH_OD +
			crd.wTTLOutstanding_IOU_OD + crd.wTTLOutstanding_CIO_OD ,				-- wIOUAmtHKD - numeric
            crd.wTTLOutstanding_Y_OD ,												-- wOperateAmtHKD - numeric
            crd.wTTLOutstanding_F_OD ,												-- wForeignAmtHKD - numeric
            crd.wTTLIOUFreezeAmt_OD ,												-- wFreezeAmtHKD - numeric
            crd.wRealOutstanding_CAP + crd.wRealOutstanding_MTH + 
			crd.wRealOutstanding_MASTER + crd.wRealOutstanding_CREDIT + 
			crd.wRealOutstanding_CH + 
			crd.wRealOutstanding_IOU + crd.wRealOutstanding_CIO + 
			crd.wRealOutstanding_Y + crd.wRealOutstanding_F ,						-- wNetAmtHKD - numeric
            dca.wDayPassed ,														-- wDayPassed - int
            ISNULL(ccc.wSolution,'') ,												-- wSolution - nvarchar(2000)
            ISNULL(ccc.wFollowDateTime,'') ,										-- wFollowDateTime - datetime2
            ISNULL(ccc.wResponse,'') ,												-- wResponse - nvarchar(2000)
            ISNULL(ccc.wRemark,'') ,												-- wRemark - nvarchar(2000)
            ISNULL(ext.wStopMRecoverCount,0) ,										-- wStopMRecoverCount - int
            dca.wRolling2MthB4HKD ,													-- wRolling2MthB4HKD - numeric
            dca.wRolling1MthB4HKD ,													-- wRolling1MthB4HKD - numeric
            dca.wRollingThisMthHKD ,												-- wRollingThisMthHKD - numeric
            CASE WHEN dca.wRollingCashHKD + dca.wRollingIOUHKD = 0 THEN 0 ELSE dca.wRollingCashHKD / (dca.wRollingCashHKD + dca.wRollingIOUHKD) END ,		-- wCashPercentage - numeric
            CASE WHEN dca.wRollingCashHKD + dca.wRollingIOUHKD = 0 THEN 0 ELSE dca.wRollingIOUHKD / (dca.wRollingCashHKD + dca.wRollingIOUHKD) END		-- wCreditPercentage - numeric
        FROM #tmpDirectCreditAccWithLabels tdcawl
		INNER JOIN mAgent ma ON ma.wAgentCodeIn = tdcawl.wAgentCodeIn
		INNER JOIN #tmpDirectCreditAcc dca ON dca.wAgentCodeIn = tdcawl.wAgentCodeIn
		LEFT JOIN mAgentExt ext ON ext.wAgentCodeIn = tdcawl.wAgentCodeIn
		LEFT JOIN cteCredit cc ON cc.wAgentCodeIn = tdcawl.wAgentCodeIn
		LEFT JOIN cteControlContact ccc ON ccc.wAgentCodeIn = tdcawl.wAgentCodeIn
		LEFT JOIN #GetAgentSummaryCredit_ResultData crd ON crd.wAgentCodeIn = tdcawl.wAgentCodeIn



		SELECT dsa.* FROM #tmpLabelData dsa
		LEFT JOIN #tmpLabelData dsb
		ON dsb.wType = 'BADDEBT'
		AND dsa.wAgentCodeIn = dsb.wAgentCodeIn
		LEFT JOIN dbo.mAgent AS ma 
		ON dsa.wAgentCodeIn = ma.wAgentCodeIn
		WHERE (dsb.wType IS NULL
		OR (dsa.wType = 'BADDEBT' AND dsb.wType = 'BADDEBT'))
		AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp) --20170516 R#30577 加上wLineGrp處理

		      		
        IF OBJECT_ID('tempdb..#tmpDownLineAgent') IS NOT NULL
            DROP TABLE #tmpDownLineAgent;
        IF OBJECT_ID('tempdb..#tmpLabelData') IS NOT NULL
            DROP TABLE #tmpLabelData;			
        IF OBJECT_ID('tempdb..#tmpDirectCreditAcc') IS NOT NULL
            DROP TABLE #tmpDirectCreditAcc;
        IF OBJECT_ID('tempdb..#tmpDirectCreditAccWithLabels') IS NOT NULL
            DROP TABLE #tmpDirectCreditAccWithLabels;
        IF OBJECT_ID('tempdb..#Result') IS NOT NULL
            DROP TABLE #Result;
        IF OBJECT_ID('tempdb..#tmpLabels') IS NOT NULL
            DROP TABLE #tmpLabels;
        IF OBJECT_ID('tempdb..#tmpLatestReturnDate') IS NOT NULL
            DROP TABLE #tmpLatestReturnDate;
        IF OBJECT_ID('tempdb..#Rolling') IS NOT NULL
            DROP TABLE #Rolling;
        IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
            DROP TABLE #tmpCurrRate;
		IF OBJECT_ID('tempdb..#tmpNewCreditExpired') IS NOT NULL
			DROP TABLE #tmpNewCreditExpired;
		IF OBJECT_ID('tempdb..#tmpTopAgentlst') IS NOT NULL
			DROP TABLE #tmpTopAgentlst
		IF OBJECT_ID('tempdb..#GetAgentSummaryCredit_ResultData') IS NOT NULL
			DROP TABLE #GetAgentSummaryCredit_ResultData
		
    END;







GO
