SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOpsTotalWinLossRollingByDate](
/*
2018-07-06 OP#20377, OPSMAN 營運訊息修正 7/6
2018-07-03 OP#20207   OPSMAN 營運總匯SMS 6/29
exec [spq].[GetOpsTotalWinLossRollingByDate] NULL,  '2018-06-02 15:15', '2018-07-31 15:15'
*/
 @pFxRateXML     XML,
 @pStartDateTime DATETIME2(7), -- --從dbo.mSettlePeriod 取
 @pEndDateTime DATETIME2(7)
)
AS
BEGIN
/*
--wStatusOperate 營運單的狀態有：
1.設定中，2.要求開場， 3.要求修改， 4.要求取消 5.要求加彩 6.要求離場  7.要求修改佔成  8.已發離場信息  9.已取消  10.已離場 11.已結算
--   在場: 3,5,6,7,8 / 4(要區分第一次場或第二場后)
--     離場: 10,11
wStatusPlace: 1.等待確認  2.確認  3.不確認
 S1:如果現在最后一場的狀態 1.設定中/2.要求開場/，那本場不需要發,  如果有上一場照樣要發
 S2:第一場要求取消, 要判斷開工金額,如果沒有開工金額的話,表示沒開過場,不需要發,  第二場后,照樣發上一場的.
 S3:最后一場,如果是已取消,則整張單不需要發
 
 */
	SET NOCOUNT ON	;
	--IF 1 = 1 --OR EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_OPERATE_TABLE_HIS_SMS' AND wValue = 'Y')
	DECLARE 	@sDocHandle					INT,
	@sCurrentIndex     INT ,
	@sRefNo					VARCHAR(20),
	@sOperateTranRID			BIGINT,
	@sOperateTranDtlRID			BIGINT,
	@sCurrentSeqNo				INT,
	@sCurrentSectionNo			INT,
	@sLastUpdateRatioSeqNo		INT = 1,--最後一次修改佔成場次
	@sLastUpdateRatioSection	INT = 1,--最後一次修改佔成局數
	@sRolling					NUMERIC(18,4) = 0, --轉碼數
	@sWinLoss					NUMERIC(18,4) = 0, --上下數
	@sOpStatusType			VARCHAR(10) = 'N', --營運單的狀態 : ON 表示 未離場, OFF表示 已離場,  S表示已結算
	@sIsAddCapital				CHAR(1) = 'N', --本局是否加過彩	
	@sUpdDt						DATETIME2(7);

	CREATE TABLE #sResultWinLossRolling(
		wRefNo VARCHAR(20),
		wOperateTranRID BIGINT,
		wWinLossHKD  NUMERIC(18,4),
		wRollingHKD  NUMERIC(18,4),
		wOpStatusType VARCHAR(10) --營運單的狀態 : ON 表示 未離場, OFF表示 已離場,  S表示已結算
	);

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pFxRateXML

   	SELECT
	   *
	INTO
	    #tmpCurrRate
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wPeriodCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6)
	);

	--取得營運記錄

	--DATEADD(DAY,-1,@sDate)
	SELECT  RowID, wOperateTranRID, wOperateTranDtlRID, wSeqNo, wCurDateTime, wStatusPlace, wStatusOperate, wUpdBy, wUpdDt 
		INTO #StatusHis  
		FROM dbo.eOperateTranDtlStatusHis 
		WHERE  (@pStartDateTime IS NULL OR wCurDateTime >= @pStartDateTime) AND (@pEndDateTime IS NULL OR wCurDateTime <= @pEndDateTime);  

	WITH cteStatusHis AS ( --符合日期條件的記錄
		SELECT  RowID, wOperateTranRID, wOperateTranDtlRID, wSeqNo, wCurDateTime, wStatusPlace, wStatusOperate, wUpdBy, wUpdDt   
		FROM #StatusHis AS sh
	
	),
	cteMaxSeqNoDate AS ( --最后一場最新的信息(Max wSeqNo, Max wCurDateTime )
		SELECT sh.wOperateTranRID,sh.wOperateTranDtlRID,sh.wSeqNo AS  wMaxSeqNo,MAX(sh.wCurDateTime)   AS wMaxCurDateTime
			FROM cteStatusHis AS sh INNER JOIN 
			(SELECT  sh.wOperateTranRID,MAX(sh.wSeqNo) AS wMaxSeqNo
			FROM cteStatusHis AS sh		
			GROUP BY sh.wOperateTranRID) 
			AS m ON sh.wOperateTranRID = m.wOperateTranRID AND sh.wSeqNo = m.wMaxSeqNo
			GROUP BY sh.wOperateTranRID, sh.wOperateTranDtlRID,sh.wSeqNo
	), 
	cteMaxSeqNoStatusHis AS ( --最后一場的狀態記錄
		SELECT sh.*
		FROM cteStatusHis AS sh INNER JOIN 
				cteMaxSeqNoDate AS ms ON sh.wOperateTranDtlRID = ms.wOperateTranDtlRID AND sh.wSeqNo = ms.wMaxSeqNo AND sh.wCurDateTime = ms.wMaxCurDateTime
			WHERE sh.wSeqNo > 1
	),
	cteMaxDate  AS( --每一場最大的日期
	SELECT wOperateTranRID,wOperateTranDtlRID,  wSeqNo, MAX(wCurDateTime) AS wMaxCurDateTime
		FROM cteStatusHis AS sh
			GROUP BY sh.wOperateTranRID, sh.wOperateTranDtlRID, sh.wSeqNo
	),
	cteUniqueStatusHis AS(  --每一場最后的狀態記錄
	SELECT sh.*, mssh.wStatusPlace AS wMaxStatusPlace, mssh.wStatusOperate wMaxStatusOperate
		FROM cteStatusHis AS sh INNER JOIN 
		cteMaxDate AS m ON sh.wOperateTranDtlRID = m.wOperateTranDtlRID AND sh.wSeqNo = m.wSeqNo AND sh.wCurDateTime = m.wMaxCurDateTime LEFT JOIN
		cteMaxSeqNoStatusHis mssh ON sh.wOperateTranRID = mssh.wOperateTranRID 
	), cteResultStatusHis AS (
		SELECT *  
		FROM cteUniqueStatusHis AS ush     -- S1:如果現在最后一場的狀態 1.設定中/2.要求開場/，那本場不需要發,  如果有上一場照樣要發
		WHERE (ush.wStatusOperate IN ('3','5','6','7','8','10','11') OR 
					(ush.wStatusOperate = '4' AND EXISTS(SELECT TOP  1 RowID FROM dbo.eOperateTranDtlCapital AS otdc WHERE otdc.wOperateTranDtlRID = ush.wOperateTranDtlRID))) AND  -- S2:第一場要求取消, 要判斷開工金額,如果沒有開工金額的話,表示沒開過場,不需要發,  第二場后,照樣發上一場的.
			ISNULL(ush.wMaxStatusOperate,'') <> '9' --S3最后一場,如果是已取消,則整張單不需要發			
	)
	SELECT *
	INTO #ResultStatusHis
	FROM cteResultStatusHis AS rsh;

	WITH cteRefNo AS(
		SELECT opt.wRefNo, ROW_NUMBER() OVER(ORDER BY MAX(rsh.wUpdDt) ) AS wIndex
			FROM #ResultStatusHis AS rsh	INNER JOIN
				dbo.eOperateTran AS opt ON rsh.wOperateTranRID = opt.RowID
			GROUP BY opt.wRefNo
		)
	SELECT * 
		INTO #ResultThisMonthRefNo
		FROM cteRefNo;
		
	--SELECT * FROM #ResultThisMonthRefNo;

	SET @sCurrentIndex = 1;
	WHILE(EXISTS(SELECT 1 FROM #ResultThisMonthRefNo WHERE wIndex = @sCurrentIndex))
	BEGIN
        SELECT @sRefNo = wRefNo FROM #ResultThisMonthRefNo WHERE wIndex = @sCurrentIndex;

		--正常取eOperateTranDtlCapital到哪一局，就是發哪一局的記錄
		;WITH cteMaxStep AS(
			SELECT otdc.wOperateTranRID,MAX(otdc.wStep) AS wStep
			FROM dbo.eOperateTranDtlCapital otdc
			INNER JOIN dbo.eOperateTran ot ON ot.RowID = otdc.wOperateTranRID
			WHERE ot.wRefNo = @sRefNo
			GROUP BY otdc.wOperateTranRID
		)
		SELECT @sOperateTranDtlRID = otdc.wOperateTranDtlRID, @sCurrentSectionNo = otdc.wSectionNo
		FROM dbo.eOperateTranDtlCapital otdc
		INNER JOIN cteMaxStep ms ON ms.wOperateTranRID = otdc.wOperateTranRID AND ms.wStep = otdc.wStep

		SELECT @sOperateTranRID = otd.wOperateTranRID, @sOperateTranDtlRID = otd.RowID, @sCurrentSeqNo = otd.wSeqNo, @sCurrentSectionNo = otd.wLastSectionNo, 
			@sOpStatusType = CASE WHEN otd.wStatusOperate = '11' THEN 'S' WHEN otd.wStatusOperate = '10' THEN 'OFF' ELSE 'ON' END  -- IIF(otd.wStatusOperate IN ('10','11'), 'Y', 'N')
		FROM dbo.eOperateTranDtl otd
		INNER JOIN dbo.eOperateTran ot ON ot.RowID = otd.wOperateTranRID
		INNER JOIN dbo.eOperateTranDtlSection otds ON otds.wOperateTranDtlRID = otd.RowID AND otds.wSectionNo = @sCurrentSectionNo
		LEFT JOIN [dbo].[mCustomer]  c ON ot.wCustomerRID = c.RowID
		WHERE otd.RowID = @sOperateTranDtlRID


		;WITH cteOperateTranCompNew AS ( --最新一局的佔成公司和佔成
			SELECT otc.wOperateCompRID,otc.wRatio
			FROM dbo.eOperateTranComp otc
			WHERE otc.wOperateTranDtlRID = @sOperateTranDtlRID AND wSectionNo = @sCurrentSectionNo
		),cteOperateTranCompAllRatio AS( --最新一局佔成公司所有局的佔成
			SELECT otd.wSeqNo,otds.wSectionNo,otcn.wOperateCompRID,ISNULL(otco.wRatio,0) AS wRatio,ROW_NUMBER() OVER(PARTITION BY otcn.wOperateCompRID ORDER BY otd.wSeqNo,otds.wSectionNo) AS wIndex
			FROM dbo.eOperateTranDtlSection otds
			INNER JOIN dbo.eOperateTranDtl otd ON otd.RowID = otds.wOperateTranDtlRID
			INNER JOIN cteOperateTranCompNew otcn ON 1 = 1
			LEFT JOIN dbo.eOperateTranComp otco ON otco.wOperateTranDtlRID = otd.RowID AND otco.wSectionNo = otds.wSectionNo AND otco.wOperateCompRID = otcn.wOperateCompRID
			WHERE otds.wOperateTranRID = @sOperateTranRID AND (otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) 
		),cteOperateTranCompChange AS( --最後一次修改佔成的索引
			SELECT otcar.wOperateCompRID,MAX(otcar.wIndex) + 1 AS wIndex
			FROM cteOperateTranCompAllRatio otcar
			LEFT JOIN cteOperateTranCompNew otcn ON otcn.wOperateCompRID = otcar.wOperateCompRID
			WHERE otcar.wRatio <> otcn.wRatio
			GROUP BY otcar.wOperateCompRID
		),cteLastUpdateRatio AS( --最後一次修改佔成的場次和局號
			SELECT otcn.wOperateCompRID,ISNULL(otcar.wSeqNo,1) AS wSeqNo,ISNULL(otcar.wSectionNo,1) AS wSectionNo
			FROM cteOperateTranCompNew otcn 
			LEFT JOIN cteOperateTranCompChange otcc ON otcc.wOperateCompRID = otcn.wOperateCompRID
			LEFT JOIN cteOperateTranCompAllRatio otcar ON otcar.wIndex = otcc.wIndex AND otcar.wOperateCompRID = otcc.wOperateCompRID
		)

		SELECT TOP 1 @sLastUpdateRatioSeqNo = lur.wSeqNo, @sLastUpdateRatioSection = lur.wSectionNo --最後一個公司有修改開始算就是所有公司佔成不變的開始
		FROM cteLastUpdateRatio lur
		ORDER BY lur.wSeqNo DESC,lur.wSectionNo DESC


		IF EXISTS (SELECT 1 FROM dbo.eOperateTableHis oth WHERE oth.wOperateTranRID = @sOperateTranRID)
		BEGIN
			--case 1: 如果已離場，無報數，顯示 Mary枱號，枱紅空
			--case 2: 如果已離場，有報數，優先顯示 Mary 枱號，如果Mary枱號空，顯示報數枱號，  枱紅 顯示 報數枱紅
			--case 3: 如果未離場，有報數，顯示 報數枱號，報數枱紅
			--case 4: 如果未離場，無報數，顯示 Mary枱號，枱紅空

			SELECT TOP 1  @sRolling = ISNULL(oth.wRolling * ISNULL(curr.wFxRate, (otd.wCustFxRate / otd.wCustFxRateDiv)),0), @sWinLoss = ISNULL(oth.wWinLoss * ISNULL(curr.wFxRate, (otd.wCustFxRate / otd.wCustFxRateDiv)),0), @sUpdDt = oth.wUpdDt
			FROM dbo.eOperateTableHis oth INNER JOIN	
				[dbo].[eOperateTran] AS ot ON oth.wOperateTranRID = ot.RowID  LEFT JOIN 
				[dbo].[eOperateTranDtl] AS otd ON ot.RowID = otd.wOperateTranRID AND otd.wSeqNo = 1 LEFT JOIN
				#tmpCurrRate curr ON otd.wCustCurrCode = curr.wCurrCode AND curr.wPeriodCodeIn = ot.wPeriodCodeIn
			WHERE oth.wOperateTranRID = @sOperateTranRID
			ORDER BY oth.wUpdDt DESC
		END
		ELSE	
		BEGIN
		   --2018-08-02 OP#20933  Feature OPSMAN ArticleV2 SMS 修改   續場SMS(即時), 改用之前場數的結數 winloss and rolling 累計數
		   IF @sOpStatusType = 'ON'
		   BEGIN	
				SELECT @sRolling = SUM(otds.wRolling * ISNULL(curr.wFxRate, (otd.wCustFxRate / otd.wCustFxRateDiv))), @sWinLoss = SUM(otds.wWinLoss *  ISNULL(curr.wFxRate, (otd.wCustFxRate / otd.wCustFxRateDiv))) 
				FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
						[dbo].[eOperateTranDtl]  AS otd  ON  otds.wOperateTranDtlRID = otd.RowID INNER JOIN	
						[dbo].[eOperateTran] AS ot ON otd.wOperateTranRID = ot.RowID  LEFT JOIN 
						#tmpCurrRate curr ON otd.wCustCurrCode = curr.wCurrCode AND curr.wPeriodCodeIn = ot.wPeriodCodeIn
				WHERE (otds.wOperateTranRID = @sOperateTranRID) AND 
						(otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) AND 
						(otd.wSeqNo > @sLastUpdateRatioSeqNo OR (otd.wSeqNo = @sLastUpdateRatioSeqNo AND otds.wSectionNo >= @sLastUpdateRatioSection));


			END	
		END	


		IF @sOpStatusType IN('OFF','S')
		BEGIN
			--股東的總轉碼數和總輸贏數要從最後一次修改佔成開始累計
			SELECT @sRolling = SUM(otds.wRolling * ISNULL(curr.wFxRate, (otd.wCustFxRate / otd.wCustFxRateDiv))), @sWinLoss = SUM(otds.wWinLoss *  ISNULL(curr.wFxRate, (otd.wCustFxRate / otd.wCustFxRateDiv))) 
			FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
					[dbo].[eOperateTranDtl]  AS otd  ON  otds.wOperateTranDtlRID = otd.RowID INNER JOIN	
					[dbo].[eOperateTran] AS ot ON otd.wOperateTranRID = ot.RowID  LEFT JOIN 
					#tmpCurrRate curr ON otd.wCustCurrCode = curr.wCurrCode AND curr.wPeriodCodeIn = ot.wPeriodCodeIn
			WHERE (otds.wOperateTranRID = @sOperateTranRID) AND 
					(otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) AND 
					(otd.wSeqNo > @sLastUpdateRatioSeqNo OR (otd.wSeqNo = @sLastUpdateRatioSeqNo AND otds.wSectionNo >= @sLastUpdateRatioSection))

		END	

		INSERT INTO #sResultWinLossRolling ( wRefNo,
			                                    wOperateTranRID,
			                                    wWinLossHKD,
			                                    wRollingHKD,
			                                    wOpStatusType)
		VALUES ( @sRefNo,   -- wRefNo - varchar(20)
			        @sOperateTranRID,    -- wOperateTranRID - bigint
			        ISNULL(@sWinLoss,0), -- wWinLossHKD - numeric(18, 4)
			        ISNULL(@sRolling,0), -- wRollingHKD - numeric(18, 4)
					@sOpStatusType    -- wOpStatusType - varchar(3)
			)

		SET @sCurrentIndex = @sCurrentIndex + 1;
	END	

	;WITH cteTotal AS(
		SELECT wRefNo,wOperateTranRID, IIF(wOpStatusType = 'ON',wRollingHKD,0) AS wRollingHKD_On, IIF(wOpStatusType = 'ON',wWinLossHKD,0) AS wWinLossHKD_On,
			IIF(wOpStatusType = 'OFF',wRollingHKD,0) AS wRollingHKD_Off, IIF(wOpStatusType = 'OFF',wWinLossHKD,0) AS wWinLossHKD_Off,
			IIF(wOpStatusType = 'S',wRollingHKD,0) AS wRollingHKD_Settle, IIF(wOpStatusType = 'S',wWinLossHKD,0) AS wWinLossHKD_Settle
		FROM #sResultWinLossRolling AS rwr
	)
	SELECT ISNULL(SUM(ISNULL(c.wRollingHKD_On,0)),0) AS wTotalRollingHKD_On, 
			ISNULL(SUM(ISNULL(c.wWinLossHKD_On,0)),0) AS wTotalWinLossHKD_On,
			ISNULL(SUM(ISNULL(c.wRollingHKD_Off,0)),0) AS wTotalRollingHKD_Off, 
			ISNULL(SUM(ISNULL(c.wWinLossHKD_Off,0)),0) AS wTotalWinLossHKD_Off,
			ISNULL(SUM(ISNULL(c.wRollingHKD_Settle,0)),0) AS wTotalRollingHKD_Settle, 
			ISNULL(SUM(ISNULL(c.wWinLossHKD_Settle,0)),0) AS wTotalWinLossHKD_Settle
		FROM cteTotal AS c;
		
	IF OBJECT_ID('tempdb..#StatusHis') IS NOT NULL
        DROP TABLE #StatusHis;
	IF OBJECT_ID('tempdb..#ResultStatusHis') IS NOT NULL
        DROP TABLE #ResultStatusHis;
	IF OBJECT_ID('tempdb..#ResultThisMonthRefNo') IS NOT NULL
        DROP TABLE #ResultThisMonthRefNo;
	IF OBJECT_ID('tempdb..#sResultWinLossRolling') IS NOT NULL
		DROP TABLE #sResultWinLossRolling;
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate;

END 
GO
