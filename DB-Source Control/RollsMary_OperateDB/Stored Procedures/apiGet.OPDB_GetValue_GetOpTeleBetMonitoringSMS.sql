SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetValue_GetOpTeleBetMonitoringSMS]
(
    /*
	版面：2018-09-07 OP#21797,營運電投轉枱追蹤訊息, 參考sp:[spa].[SetProcessOperateTableHisSMS]
	Remark: RollsMary的 GenOpTeleBetMonitoringSMS call完Queue之後，Queue 訪問 RollsMary_Operate時用的
	*/
	@pOpRefNo VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE @sOperateTranRID			BIGINT,
			@sOperateTranDtlRID			BIGINT,
			@sCurrentSeqNo				INT,
			@sCurrentSectionNo			INT,
			@sLastUpdateRatioSeqNo		INT = 1,--最後一次修改佔成場次
			@sLastUpdateRatioSection	INT = 1,--最後一次修改佔成局數
			@sCompCapital				DECIMAL(18,4) = 0,
			@sLastAddCapitalRowID		BIGINT = -1, -- 表eOperateTranDtlCapital中最後一次加彩的RowID
			@sOnTableCapitalAmt			NUMERIC(18,4), --出碼本金
			@sCapital					NUMERIC(18,4), --本金，用於判斷需不需要顯示出碼本金
			@sCapitalCurrCode			VARCHAR(3),
			@sSettleCurrCode			VARCHAR(3),
			@sCapitalCurrCodeCName		NVARCHAR(20),
			@sSettleCurrCodeCName		NVARCHAR(20),
			@sSettleCurrCodeToHKDFxRate NUMERIC(18,4),
			@sCapitalSMS_HKDStr			VARCHAR(200),
			@sCapitalSMS_HKD_CompStr	VARCHAR(200), 
			@sCapitalFxRate				NUMERIC(18,4),--本金匯率
			@sCapitalToCompFxRate		NUMERIC(18,4),--公司匯率
			@sCommRate					NUMERIC(18,4),--佣金率
			@sMutiplyPercentage			NUMERIC(18,4),--總佔成
			@sStatusOperate				VARCHAR(5),--最後一場的營運單狀態

			@sExternalAgentCodeName		NVARCHAR(100), --外線戶口
			@sCapitalSMSStr				VARCHAR(200), --本金
			@sRolling					NUMERIC(18,4) = 0, --轉碼數
			@sWinLoss					NUMERIC(18,4) = 0, --上下數
			@sSMSType				    VARCHAR(15) --OPEN(開場),OPENCONT(續場),ADDCAPITAL(加彩),CLOSE(離場),SETTLE_CU(結算) ， 因為營運單每種狀態的計算方法都不同，所以需要這個來判斷

	--正常取eOperateTranDtlCapital到哪一局，就是發哪一局的記錄
	;WITH cteMaxStep AS(
		SELECT otdc.wOperateTranRID,MAX(otdc.wStep) AS wStep
		FROM dbo.eOperateTranDtlCapital otdc WITH(NOLOCK)
		INNER JOIN dbo.eOperateTran ot WITH(NOLOCK) ON ot.RowID = otdc.wOperateTranRID
		WHERE ot.wRefNo = @pOpRefNo
		GROUP BY otdc.wOperateTranRID
	)
	SELECT @sOperateTranDtlRID = otdc.wOperateTranDtlRID, @sCurrentSectionNo = otdc.wSectionNo
	FROM dbo.eOperateTranDtlCapital otdc
	INNER JOIN cteMaxStep ms ON ms.wOperateTranRID = otdc.wOperateTranRID AND ms.wStep = otdc.wStep

	SELECT @sOperateTranRID = otd.wOperateTranRID, @sOperateTranDtlRID = otd.RowID, @sCurrentSeqNo = otd.wSeqNo, @sCurrentSectionNo = otd.wLastSectionNo, 
			@sExternalAgentCodeName = otd.wExternalAgentCodeName,@sStatusOperate = otd.wStatusOperate, @sOnTableCapitalAmt = otd.wOnTableCapitalAmt, @sCapital = otds.wCapital,
			@sCapitalCurrCode = otd.wCapitalCurrCode, @sSettleCurrCode = otd.wSettleCurrCode, @sCommRate = otd.wCommRate, @sMutiplyPercentage = otd.wMutiplyPercentage,
			@sCapitalFxRate = dbo.fnGetCapitalFxRate(@sOperateTranDtlRID),@sCapitalToCompFxRate = dbo.fnGetCapitalToCompFxRate(@sOperateTranDtlRID)
		FROM dbo.eOperateTranDtl otd WITH(NOLOCK)
		INNER JOIN dbo.eOperateTran ot WITH(NOLOCK) ON ot.RowID = otd.wOperateTranRID
		INNER JOIN dbo.eOperateTranDtlSection otds WITH(NOLOCK) ON otds.wOperateTranDtlRID = otd.RowID AND otds.wSectionNo = @sCurrentSectionNo
		WHERE otd.RowID = @sOperateTranDtlRID

	;WITH cteOperateTranCompNew AS ( --最新一局的佔成公司和佔成
		SELECT otc.wOperateCompRID,otc.wRatio
		FROM dbo.eOperateTranComp otc WITH(NOLOCK)
		WHERE otc.wOperateTranDtlRID = @sOperateTranDtlRID AND wSectionNo = @sCurrentSectionNo
	),cteOperateTranCompAllRatio AS( --最新一局佔成公司所有局的佔成
		SELECT otd.wSeqNo,otds.wSectionNo,otcn.wOperateCompRID,ISNULL(otco.wRatio,0) AS wRatio,ROW_NUMBER() OVER(PARTITION BY otcn.wOperateCompRID ORDER BY otd.wSeqNo,otds.wSectionNo) AS wIndex
		FROM dbo.eOperateTranDtlSection otds WITH(NOLOCK)
		INNER JOIN dbo.eOperateTranDtl otd WITH(NOLOCK) ON otd.RowID = otds.wOperateTranDtlRID
		INNER JOIN cteOperateTranCompNew otcn ON 1 = 1
		LEFT JOIN dbo.eOperateTranComp otco WITH(NOLOCK) ON otco.wOperateTranDtlRID = otd.RowID AND otco.wSectionNo = otds.wSectionNo AND otco.wOperateCompRID = otcn.wOperateCompRID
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

	IF @sStatusOperate = '10'
	BEGIN
		SET @sSMSType = 'CLOSE' --已離場
	END
	ELSE IF @sStatusOperate = '11'
	BEGIN
		SET @sSMSType = 'SETTLE_CU' --結算
	END
	ELSE
	BEGIN 
		IF EXISTS (SELECT 1 		
				FROM dbo.eOperateTranDtlCapital AS otdc WITH(NOLOCK)
				WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
						otdc.wSectionNo = @sCurrentSectionNo AND
						otdc.wType = 'ADDCAPITAL')
		BEGIN
			SET @sSMSType = 'ADDCAPITAL' --加彩
		END
		ELSE
		BEGIN
			IF @sCurrentSeqNo > 1 AND @sCurrentSectionNo = 1 --離場之後的續場是續場，其他都是開場
			BEGIN
				SET @sSMSType = 'OPENCONT' --續場
			END
			ELSE
			BEGIN
				SET @sSMSType = 'OPEN' --開場
			END
		END
	END

	SELECT @sCompCapital = otds.wCompCapital
	FROM dbo.eOperateTranDtlSection otds WITH(NOLOCK)
	WHERE otds.wOperateTranDtlRID = @sOperateTranDtlRID AND otds.wSectionNo = @sCurrentSectionNo

	IF @sSMSType IN ('CLOSE','SETTLE_CU')
	BEGIN
		--2017-08-10 R#35690 SMS離場本金更改 為 加號後面只需要顯示最後一次加彩
		SELECT TOP 1 @sLastAddCapitalRowID = RowID
		FROM dbo.eOperateTranDtlCapital AS otdc WITH(NOLOCK)
		WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
				otdc.wSectionNo = @sCurrentSectionNo AND
				otdc.wType = 'ADDCAPITAL'
		ORDER BY otdc.wStep DESC  

		SELECT @sCapitalSMSStr  = [dbo].[FormatNumber] (@sCompCapital/10000,4,0)

		IF @sLastAddCapitalRowID <> -1 
		BEGIN
			SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (((@sCompCapital - ISNULL(wOpAmount,0))/10000),4,0) 
			FROM dbo.eOperateTranDtlCapital AS otdc WITH(NOLOCK)
			WHERE otdc.RowID = @sLastAddCapitalRowID

			SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (otdc.wOpAmount/10000,4,0) 	
			FROM dbo.eOperateTranDtlCapital AS otdc WITH(NOLOCK)
			WHERE otdc.RowID = @sLastAddCapitalRowID
		END

		--股東的總轉碼數和總輸贏數要從最後一次修改佔成開始累計
		SELECT @sRolling = ISNULL(SUM(otds.wRolling),0), @sWinLoss = ISNULL(SUM(otds.wWinLoss),0) 
		FROM [dbo].[eOperateTranDtlSection] AS otds WITH(NOLOCK) INNER JOIN
				[dbo].[eOperateTranDtl]  AS otd WITH(NOLOCK) ON  otds.wOperateTranDtlRID = otd.RowID
		WHERE (otds.wOperateTranRID = @sOperateTranRID) AND 
				(otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) AND 
				(otd.wSeqNo > @sLastUpdateRatioSeqNo OR (otd.wSeqNo = @sLastUpdateRatioSeqNo AND otds.wSectionNo >= @sLastUpdateRatioSection))
	END
	ELSE
	BEGIN
		SELECT @sCapitalSMSStr  = [dbo].[FormatNumber] (@sCompCapital/10000,4,0)

		SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (((@sCompCapital - ISNULL(SUM(otdc.wOpAmount),0))/10000),4,0) 
		FROM dbo.eOperateTranDtlCapital AS otdc WITH(NOLOCK)
		WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
				otdc.wSectionNo = @sCurrentSectionNo AND
				otdc.wType = 'ADDCAPITAL' 

		IF @sSMSType = 'ADDCAPITAL'
		BEGIN
			SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (otdc.wOpAmount/10000,4,0) 	
			FROM dbo.eOperateTranDtlCapital AS otdc WITH(NOLOCK)
			WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
					otdc.wSectionNo = @sCurrentSectionNo AND
					otdc.wType = 'ADDCAPITAL' 
			ORDER BY otdc.wSectionNo,otdc.wStep;
		END

		--2018-08-02 OP#20933 OPSMAN ArticleV2 SMS 修改,續場的時候，如果沒填報數，需要用累計的轉碼數和上下數
		IF NOT EXISTS(SELECT 1 FROM dbo.eOperateTableHis oth WHERE oth.wOperateTranRID = @sOperateTranRID)
		BEGIN
			SELECT @sRolling = ISNULL(SUM(otds.wRolling),0), @sWinLoss = ISNULL(SUM(otds.wWinLoss),0) 
			FROM [dbo].[eOperateTranDtlSection] AS otds WITH(NOLOCK) INNER JOIN
					[dbo].[eOperateTranDtl]  AS otd WITH(NOLOCK) ON  otds.wOperateTranDtlRID = otd.RowID
			WHERE (otds.wOperateTranRID = @sOperateTranRID) AND 
					(otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) AND 
					(otd.wSeqNo > @sLastUpdateRatioSeqNo OR (otd.wSeqNo = @sLastUpdateRatioSeqNo AND otds.wSectionNo >= @sLastUpdateRatioSection)) 
		END
	END

	SELECT @sCapitalSMS_HKDStr = [dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(@sCapitalSMSStr) * @sCapitalFxRate,0),4,0),
			@sCapitalSMS_HKD_CompStr = [dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(@sCapitalSMSStr) * @sCapitalToCompFxRate,0),4,0)

	--如果本局沒加彩，並且沒離場的話， 即是 剛開場，需要找到最開始的本金來跟出碼本金判斷
	IF @sSMSType IN ('OPEN','OPENCONT')
	BEGIN
		SELECT @sCapital = otdc.wCurCapital
		FROM dbo.eOperateTranDtlCapital AS otdc WITH(NOLOCK)
		WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND otdc.wSectionNo = @sCurrentSectionNo AND otdc.wType = 'OPEN'
	END

	----------------------------------------------------Begin 取出各公司佔成，參考sp:[spq].[GetSMSOperateShareTelLst]------------------------------------------------------------------
	DECLARE @cuCompRid BIGINT, @cuCompGrp VARCHAR(15), @cuCompKey NVARCHAR(30)
	DECLARE @cuCompName NVARCHAR(100)
	DECLARE @cuRatio NUMERIC(18,4)
	DECLARE @cuCompCommRate NUMERIC(18,4)
	DECLARE @sCompPortionStr NVARCHAR(300), @sPrevRatio NUMERIC(18,4), @sPrevCompCommRate NUMERIC(18,4), @sPrevCompRid BIGINT, @sPrevCompGrp VARCHAR(15)
	DECLARE @sCompCount INT, @sRecCount INT
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (include all company)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR LOCAL STATIC READ_ONLY		
	FOR 
		--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
		SELECT tc.wOperateCompRID, c.wCName, wRatio, tc.wCommRate FROM eOperateTranComp tc WITH(NOLOCK)
			Inner Join mOperateComp c WITH(NOLOCK) ON c.RowID = tc.wOperateCompRID
		WHERE tc.wOperateTranRID = @sOperateTranRID And (tc.wOperateTranDtlRID = @sOperateTranDtlRID or tc.wOperateTranDtlRID = -1) And (tc.wSectionNo = @sCurrentSectionNo) And c.wStatus='O'
		GROUP BY tc.wOperateCompRID, c.wCName, wRatio, tc.wCommRate
		UNION ALL SELECT 999999, '', 999999, 999999
		ORDER BY tc.wCommRate, wRatio, wCName
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	WHILE (@@FETCH_STATUS = 0)
	BEGIN			
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sCompPortionStr = @cuCompName
			SET @sPrevRatio = @cuRatio
			SET @sPrevCompCommRate = @cuCompCommRate
			SET @sCompCount =1;
		END
		ELSE BEGIN	-- Process
			IF (@sPrevRatio !=@cuRatio OR @sPrevCompCommRate != @cuCompCommRate) BEGIN
				SET @sCompPortionStr = @sCompPortionStr + (CASE WHEN @sCompCount > 1 THEN N'各' + CAST(CONVERT(FLOAT, @sPrevRatio) as varchar(10)) +'%' + (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '/' ELSE '/'+ CAST(CONVERT(FLOAT, @sPrevCompCommRate*10) as varchar(10)) End)
																WHEN @sCompCount = 1 THEN ' ' + CAST(CONVERT(FLOAT, @sPrevRatio) as varchar(10)) +'%' + (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '' ELSE '/'+ CAST(CONVERT(FLOAT, @sPrevCompCommRate*10) as varchar(10)) End) END) +
										(CASE WHEN @cuCompRid = 999999 THEN '' ELSE (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '/' ELSE  CHAR(13) + CHAR(10) END) + @cuCompName END) 				
				SET @sPrevRatio = @cuRatio;
				SET @sPrevCompCommRate = @cuCompCommRate;
				SET @sCompCount = 1;
			END
			ELSE BEGIN
				SET @sCompPortionStr = @sCompPortionStr + ', ' + @cuCompName
				SET @sCompCount +=1;
			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	----------------------------------------------------End 取出各公司佔成，參考sp:[spq].[GetSMSOperateShareTelLst]------------------------------------------------------------------

	SELECT otd.wGameSite, @sExternalAgentCodeName AS wExternalAgentCodeName, otd.wAgentCodeIn, otd.wIntroducer, 
		   @sCapitalSMSStr AS wCapitalSMSStr, otd.wCapitalCurrCode, @sOnTableCapitalAmt AS wOnTableCapitalAmt, @sCapital AS wCapital,
		   @sSMSType AS wSMSType, @sCapitalSMS_HKD_CompStr AS wCapitalSMS_HKD_CompStr, otd.wSettleCurrCode, @sCapitalToCompFxRate AS wCapitalToCompFxRate,
		   @sMutiplyPercentage AS wMutiplyPercentage, @sCommRate AS wCommRate,
		   @sCompPortionStr AS wCompPortionStr, @sWinLoss AS wWinLoss, @sRolling AS wRolling, @pOpRefNo AS wOpRefNo, CONVERT(VARCHAR(15),'') AS wOpStatus, 
		   CONVERT(VARCHAR(30),'') AS wTelbCustomerID, CONVERT(NVARCHAR(50),'') AS wTableName, CONVERT(INT,0) AS wSeatID
	FROM dbo.eOperateTranDtl otd WITH(NOLOCK)
	WHERE otd.RowID = @sOperateTranDtlRID


END

GO
