SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOpSMSShareTotalAmt]
(
	/*
		EXEC [spq].[GetOpSMSShareTotalAmt] 'SMS_OPERATE_RM_ADDCAPITAL',110578,1,0
		版面：營運管理
		Remark:R#38527 取得股東的總轉碼數/總上下數
	*/
	@pTemplateType VARCHAR(50),--SMS_OPERATE_RM_OPEN, SMS_OPERATE_RM_OPENCONT, SMS_OPERATE_RM_ADDCAPITAL, SMS_OPERATE_RM_CLOSE, SMS_OPERATE_RM_CLOSECONT,
								--SMS_OPERATE_RM_SETTLE_CU,SMS_OPERATE_RM_SETTLEPROCESS, SMS_OPERATE_RM_DAILY, SMS_OPERATE_RM_UPRATIO
    @pOperateTranDtlRID BIGINT , --100592，110578
	@pCurrentSectionNo  INT, --本局數
	@pIsUpdateRatio BIT --1,是,0,否; 是否來自修改占成/不修改佔成
)
AS	
BEGIN
	--開場,  所有場內的開場和第一場的開場都是用SMS_OPERATE_RM_OPEN
	--離場，所有場內的離場和第一場的離場都是用SMS_OPERATE_RM_CLOSE
	/*						
	轉碼數Formula: 												
	  總轉碼數							
		  1.股東最後一次修改佔成開始算						
  							
	上下數Formula:											
	  總上下數							
		  1.股東最後一次修改佔成開始算						
	*/
	DECLARE @sRtnResult TABLE(
		wOperateTranCompRID BIGINT,

		wTotalRolling  NUMERIC(18,4),
		wTotalRollingHKD  NUMERIC(18,4),
		wTotalRollingHKD_Comp  NUMERIC(18,4),

		wTotalWinLoss  NUMERIC(18,4),
		wTotalWinLossHKD  NUMERIC(18,4),
		wTotalWinLossHKD_Comp  NUMERIC(18,4),

		wCapitalSMSStr VARCHAR(200),
		wCapitalSMS_HKDStr VARCHAR(200),
		wCapitalSMS_HKD_CompStr VARCHAR(200),

		wOpenAmountSMSStr NVARCHAR(200),
		wOpenAmountSMS_HKDStr  NVARCHAR(200),
		wOpenAmountSMS_HKD_CompStr NVARCHAR(200),

		wCompSeqNo INT, --公司的場次
		wIsNewOpen VARCHAR(1), --用於公司是否修改了佔成，因為修改了佔成之後就當公司重新開場，一切重新來過
		wIsNeedSend BIT --是否需要發送
	)
	DECLARE @sOperateTranRID BIGINT,
			@sCurrentSeqNo INT,--本場
			@sTotalRolling  NUMERIC(18,4),--轉碼數Total
			@sTotalWinLoss  NUMERIC(18,4),--上下數Total
			@sCapitalFxRate NUMERIC(18,4),--本金匯率
			@sCapitalToCompFxRate NUMERIC(18,4),--公司匯率
			@sIsNeedUpdateTotalAmt CHAR(1) = 'N', --需不需要顯示顯示總轉碼數和總上下數，不需要顯示的時候都為null
			@sIsContainCurrSectionNo CHAR(1) = 'N' --是否包含單前局的轉碼數和上下數，因為離場需要，開場，加彩不需要
		
	SELECT @sOperateTranRID = wOperateTranRID,
		   @sCurrentSeqNo = wSeqNo,
		   @sCapitalFxRate = dbo.fnGetCapitalFxRate(@pOperateTranDtlRID),
		   @sCapitalToCompFxRate = dbo.fnGetCapitalToCompFxRate(@pOperateTranDtlRID) 
	FROM [dbo].[eOperateTranDtl] WHERE RowID = @pOperateTranDtlRID;

 --   --轉碼數/上下數/開工金額
	----T1.SMS_OPERATE_RM_OPEN  開場
	--IF @pTemplateType = 'SMS_OPERATE_RM_OPEN' AND  @sCurrentSeqNo = 1 AND @pCurrentSectionNo = 1 --開場(第一場第一局)
	--BEGIN
	--    SET @sIsNeedUpdateTotalAmt = 'N'
	--END
	----T2.SMS_OPERATE_RM_OPENCONT  續場開場
	--ELSE IF @pTemplateType = 'SMS_OPERATE_RM_OPENCONT' OR @pTemplateType = 'SMS_OPERATE_RM_OPEN' --續場/局 開場
	--BEGIN
	--	IF @pIsUpdateRatio = 1
	--	BEGIN
	--		SET @sIsNeedUpdateTotalAmt = 'N'
	--	END
	--	ELSE
	--	BEGIN
	--		IF @pTemplateType = 'SMS_OPERATE_RM_OPENCONT'
	--		BEGIN
	--			SET @sIsNeedUpdateTotalAmt = 'Y'
	--		END
	--	END
	--END
	--T3.SMS_OPERATE_RM_ADDCAPITAL  加彩  
	--ELSE IF @pTemplateType = 'SMS_OPERATE_RM_ADDCAPITAL' --加彩
	--BEGIN
	--    -- T3.1 加彩來自修改佔成 
	--	IF @pIsUpdateRatio = 1
	--	BEGIN
	--		SET @sIsNeedUpdateTotalAmt = 'N'
	--	END
	--	ELSE
	--	BEGIN
	--	-- T3.2 續場正常加彩 
	--		SET @sIsNeedUpdateTotalAmt = 'Y'
	--	END
	--END
	----T6.SMS_OPERATE_RM_CLOSECONT 第一場第二局或第二場后，續場或續局離場  
	--ELSE IF @pTemplateType  = 'SMS_OPERATE_RM_CLOSECONT' OR @pTemplateType = 'SMS_OPERATE_RM_CLOSE'
	--BEGIN

	--	IF @pIsUpdateRatio = 1
	--	BEGIN
	--		IF @sCurrentSeqNo > 1 AND @pCurrentSectionNo = 1 
	--		BEGIN
	--			SET @sIsNeedUpdateTotalAmt = 'Y'
	--			SET @sIsContainCurrSectionNo = 'Y'
	--		END
	--	END
	--	ELSE
	--	BEGIN
	--		SET @sIsNeedUpdateTotalAmt = 'Y'
	--		SET @sIsContainCurrSectionNo = 'Y'
	--	END
		
	--END

	;WITH cteOperateTranCompNew AS ( --最新一局的佔成公司和佔成
		SELECT otc.wOperateCompRID,otc.wRatio
		FROM dbo.eOperateTranComp otc
		WHERE otc.wOperateTranDtlRID = @pOperateTranDtlRID AND wSectionNo = @pCurrentSectionNo
	),cteOperateTranCompAllRatio AS( --最新一局佔成公司所有局的佔成
		SELECT otd.wSeqNo,otds.wSectionNo,otcn.wOperateCompRID,ISNULL(otco.wRatio,0) AS wRatio,ROW_NUMBER() OVER(PARTITION BY otcn.wOperateCompRID ORDER BY otd.wSeqNo,otds.wSectionNo) AS wIndex
		FROM dbo.eOperateTranDtlSection otds
		INNER JOIN dbo.eOperateTranDtl otd ON otd.RowID = otds.wOperateTranDtlRID
		INNER JOIN cteOperateTranCompNew otcn ON 1 = 1
		LEFT JOIN dbo.eOperateTranComp otco ON otco.wOperateTranDtlRID = otd.RowID AND otco.wSectionNo = otds.wSectionNo AND otco.wOperateCompRID = otcn.wOperateCompRID
		WHERE otds.wOperateTranRID = @sOperateTranRID AND (otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @pCurrentSectionNo)) 
	),cteOperateTranCompChange AS( --最後一次修改佔成的索引
		SELECT otcar.wOperateCompRID,MAX(otcar.wIndex) + 1 AS wIndex
		FROM cteOperateTranCompAllRatio otcar
		LEFT JOIN cteOperateTranCompNew otcn ON otcn.wOperateCompRID = otcar.wOperateCompRID
		WHERE otcar.wRatio <> otcn.wRatio
		GROUP BY otcar.wOperateCompRID
	),cteLastUpdateRatio AS( --最後一次修改佔成的場次和局號
		SELECT otcn.wOperateCompRID,ISNULL(otcar.wSeqNo,1) AS wSeqNo,ISNULL(otcar.wSectionNo,1) AS wSectionNo, (@sCurrentSeqNo - ISNULL(otcar.wSeqNo,1) + 1) AS wCompSeqNo
		FROM cteOperateTranCompNew otcn 
		LEFT JOIN cteOperateTranCompChange otcc ON otcc.wOperateCompRID = otcn.wOperateCompRID
		LEFT JOIN cteOperateTranCompAllRatio otcar ON otcar.wIndex = otcc.wIndex AND otcar.wOperateCompRID = otcc.wOperateCompRID
	),cteTotalAmt AS( --最後一次修改佔成開始計算的總轉碼數和總上下數
		SELECT lur.wOperateCompRID, SUM(otds.wRolling) AS wTotalRolling, SUM(otds.wWinLoss) AS wTotalWinLoss
		FROM cteLastUpdateRatio lur
		LEFT JOIN [dbo].[eOperateTranDtlSection] otds ON 1 = 1
		INNER JOIN [dbo].[eOperateTranDtl] otd  ON  otds.wOperateTranDtlRID = otd.RowID
		WHERE (otds.wOperateTranRID = @sOperateTranRID) AND 
				(otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND ( (otds.wSectionNo <= @pCurrentSectionNo AND @pTemplateType IN ('SMS_OPERATE_RM_CLOSECONT','SMS_OPERATE_RM_CLOSE') ) OR (otds.wSectionNo < @pCurrentSectionNo AND @pTemplateType NOT IN ('SMS_OPERATE_RM_CLOSECONT','SMS_OPERATE_RM_CLOSE'))))) AND 
				(otd.wSeqNo > lur.wSeqNo OR (otd.wSeqNo =lur.wSeqNo AND otds.wSectionNo >= lur.wSectionNo))
		GROUP BY lur.wOperateCompRID
	),cteSectionCapitalAmt AS( --所有局數開始時的本金
		SELECT eotdc.wSeqNo, eotdc.wSectionNo, eotdc.wType, eotdc.wCurCapital, eotdc.wStep, ROW_NUMBER() OVER(PARTITION BY eotdc.wSeqNo, eotdc.wSectionNo ORDER BY eotdc.wStep DESC) AS wRowNum
		FROM dbo.eOperateTranDtlCapital eotdc
		WHERE eotdc.wOperateTranRID = @sOperateTranRID AND
			  eotdc.wType IN (N'OPEN','OPEN_ADDCAPITAL')
	),cteCapitalAmtLastUpdateRatio AS( --最后一次修改佔成开始时的本金
		SELECT lur.wOperateCompRID, lur.wSeqNo, lur.wSectionNo, csca.wType, csca.wCurCapital, csca.wStep
		FROM cteLastUpdateRatio lur
		INNER JOIN cteSectionCapitalAmt csca ON csca.wSeqNo = lur.wSeqNo AND csca.wSectionNo = lur.wSectionNo AND csca.wRowNum = 1
	),cteAllCapitalAmtFromLastUpdateRatio AS( --修改佔成開始之後的本金和加彩（注意續場時候的本金，要包之前的本金和加彩，續場之後的加彩用 + 號分開）
		SELECT ccalur.wOperateCompRID, ccalur.wSeqNo, ccalur.wSectionNo, ccalur.wType, ccalur.wCurCapital AS wCapital, ccalur.wStep
		FROM cteCapitalAmtLastUpdateRatio ccalur
		
		UNION ALL

		SELECT ccalur.wOperateCompRID, eotdc.wSeqNo, eotdc.wSectionNo, eotdc.wType, eotdc.wOpAmount AS wCapital, eotdc.wStep
		FROM cteCapitalAmtLastUpdateRatio ccalur
		INNER JOIN dbo.eOperateTranDtlCapital eotdc ON eotdc.wOperateTranRID = @sOperateTranRID AND eotdc.wStep > ccalur.wStep
		WHERE (eotdc.wSeqNo < @sCurrentSeqNo OR (eotdc.wSeqNo = @sCurrentSeqNo AND eotdc.wSectionNo <= @pCurrentSectionNo)) AND
			  eotdc.wType IN ('OPEN_ADDCAPITAL','ADDCAPITAL','OPEN') AND
			  eotdc.wOpAmount <> 0
	),cteOperateCompStepRange AS( --所有公司從修改佔成開始都當前局的所有step
		SELECT cacaflur.wOperateCompRID, MIN(cacaflur.wStep) AS wMinStep, MAX(cacaflur.wStep) AS wMaxStep
		FROM cteAllCapitalAmtFromLastUpdateRatio cacaflur
		GROUP BY cacaflur.wOperateCompRID
	),cteAllCapitalAmtSplit AS( --判斷哪些金額需要用 " + " 分開， 離場的SMS比較特別，本金只有最後一個加彩需要用 + 分開
		SELECT cacaflur.wOperateCompRID, cacaflur.wCapital, cacaflur.wStep, 
			   IIF(cacaflur.wStep = cocsr.wMinStep OR cacaflur.wSeqNo < @sCurrentSeqNo OR (cacaflur.wType = 'OPEN' AND cacaflur.wSectionNo = 1) OR (@pTemplateType IN ('SMS_OPERATE_RM_CLOSECONT','SMS_OPERATE_RM_CLOSE') AND cacaflur.wStep <> cocsr.wMaxStep),'N','Y') AS wIsSplit
		FROM cteAllCapitalAmtFromLastUpdateRatio cacaflur
		INNER JOIN cteOperateCompStepRange cocsr ON cocsr.wOperateCompRID = cacaflur.wOperateCompRID
	),cteOperateCompCapitalAmtStr AS(
		SELECT cacas.wOperateCompRID, 
			   dbo.FormatNumber(SUM(IIF(cacas.wIsSplit = 'N',cacas.wCapital,0))/10000,4,0) AS wCapitalAmtStrPre,
			   (SELECT  ' + ' + dbo.FormatNumber(cacas_tmp.wCapital/10000,4,0) 
						  FROM cteAllCapitalAmtSplit cacas_tmp
						  WHERE cacas_tmp.wOperateCompRID = cacas.wOperateCompRID AND
				  				cacas_tmp.wIsSplit = 'Y' AND 
								@pTemplateType IN ('SMS_OPERATE_RM_ADDCAPITAL','SMS_OPERATE_RM_CLOSECONT','SMS_OPERATE_RM_CLOSE') --只有這三個SMS需要顯示 + 分開
						  ORDER BY cacas_tmp.wStep
						  FOR XML PATH('')) AS wCapitalAmtStrPost
		FROM cteAllCapitalAmtSplit cacas
		GROUP BY cacas.wOperateCompRID
	),cteCapitalSMSStr AS(
		SELECT coccas.wOperateCompRID, CONCAT(coccas.wCapitalAmtStrPre,coccas.wCapitalAmtStrPost) AS wCapitalSMSStr
		FROM cteOperateCompCapitalAmtStr coccas
	),cteOperateCompNextSection AS( --因為修改佔成動作的時候，離場訊息傳進來的局數不能判斷公司是否修改了佔成，需要跟下一局Compare
		SELECT eotc.wOperateCompRID, eotc.wRatio
		FROM dbo.eOperateTranComp eotc
		WHERE eotc.wOperateTranDtlRID = @pOperateTranDtlRID AND
		      eotc.wSectionNo = @pCurrentSectionNo + 1
	),cteOpenAmountFromStep AS( --最后一次修改佔成开始时的本金,如果中间有續過場，用續場的本金
		SELECT lur.wOperateCompRID, 
			   IIF(cont.wSeqNo > lur.wSeqNo, cont.wSeqNo, lur.wSeqNo) AS wSeqNo, 
			   IIF(cont.wSeqNo > lur.wSeqNo, cont.wSectionNo, lur.wSectionNo) AS wSectionNo, 
			   IIF(cont.wSeqNo > lur.wSeqNo, cont.wType,csca.wType) AS wType, 
			   IIF(cont.wSeqNo > lur.wSeqNo, cont.wCurCapital, csca.wCurCapital) AS wCurCapital, 
			   IIF(cont.wSeqNo > lur.wSeqNo, cont.wStep, csca.wStep) AS wStep
		FROM cteLastUpdateRatio lur
		INNER JOIN cteSectionCapitalAmt csca ON csca.wSeqNo = lur.wSeqNo AND csca.wSectionNo = lur.wSectionNo AND csca.wRowNum = 1
		LEFT JOIN cteSectionCapitalAmt cont ON cont.wSeqNo = @sCurrentSeqNo AND cont.wSectionNo = 1 --判斷修改佔成之後是否有續過場
	),cteAllOpenAmountFromStep AS( --最后一次修改佔成开始时的本金,如果中间有續過場，用續場的本金,    加之後的加彩用 + 號分開
		SELECT coafs.wOperateCompRID, coafs.wSeqNo, coafs.wSectionNo, coafs.wType, coafs.wCurCapital AS wCapital, coafs.wStep, 'N' AS wIsSplit
		FROM cteOpenAmountFromStep coafs
		
		UNION ALL

		SELECT coafs.wOperateCompRID, eotdc.wSeqNo, eotdc.wSectionNo, eotdc.wType, eotdc.wOpAmount AS wCapital, eotdc.wStep, 'Y' AS wIsSplit
		FROM cteOpenAmountFromStep coafs
		INNER JOIN dbo.eOperateTranDtlCapital eotdc ON eotdc.wOperateTranRID = @sOperateTranRID AND eotdc.wStep > coafs.wStep
		WHERE (eotdc.wSeqNo < @sCurrentSeqNo OR (eotdc.wSeqNo = @sCurrentSeqNo AND eotdc.wSectionNo <= @pCurrentSectionNo)) AND
			  eotdc.wType IN ('OPEN_ADDCAPITAL','ADDCAPITAL') AND
			  eotdc.wOpAmount <> 0
	),cteOperateCompOpenAmountSMSStr AS(
		SELECT caoafs.wOperateCompRID, 
			   dbo.FormatNumber(SUM(IIF(caoafs.wIsSplit = 'N',caoafs.wCapital,0))/10000,4,0) AS wCapitalAmtStrPre,
			   (SELECT  ' + ' + dbo.FormatNumber(caoafs_tmp.wCapital/10000,4,0) 
						  FROM cteAllCapitalAmtSplit caoafs_tmp
						  WHERE caoafs_tmp.wOperateCompRID = caoafs.wOperateCompRID AND
				  				caoafs_tmp.wIsSplit = 'Y' AND 
								@pTemplateType IN ('SMS_OPERATE_RM_ADDCAPITAL','SMS_OPERATE_RM_CLOSECONT','SMS_OPERATE_RM_CLOSE') --只有這三個SMS需要顯示 + 分開
						  ORDER BY caoafs_tmp.wStep
						  FOR XML PATH('')) AS wCapitalAmtStrPost
		FROM cteAllOpenAmountFromStep caoafs
		GROUP BY caoafs.wOperateCompRID
	),cteOpenAmountSMSStr AS(
		SELECT cocoass.wOperateCompRID, CONCAT(cocoass.wCapitalAmtStrPre,cocoass.wCapitalAmtStrPost) AS wOpenAmountSMSStr
		FROM cteOperateCompOpenAmountSMSStr cocoass
	)

	INSERT INTO @sRtnResult(wOperateTranCompRID,wTotalRolling,wTotalWinLoss,wCapitalSMSStr,wOpenAmountSMSStr,wCompSeqNo,wIsNewOpen,wIsNeedSend)
	SELECT otcn.wOperateCompRID,IIF(@pTemplateType <> 'SMS_OPERATE_RM_OPEN',ISNULL(ta.wTotalRolling,0),0),IIF(@pTemplateType <> 'SMS_OPERATE_RM_OPEN',ta.wTotalWinLoss,NULL), ccss.wCapitalSMSStr,
		   IIF(@pTemplateType IN ('SMS_OPERATE_RM_OPENCONT','SMS_OPERATE_RM_CLOSECONT') OR (@pTemplateType = 'SMS_OPERATE_RM_ADDCAPITAL' AND clur.wCompSeqNo > 1),coass.wOpenAmountSMSStr,NULL),
		   clur.wCompSeqNo,
		   IIF(clur.wSeqNo = @sCurrentSeqNo AND clur.wSectionNo = @pCurrentSectionNo,'Y','N'),
		   CASE WHEN @pTemplateType = 'SMS_OPERATE_RM_OPEN' AND @pIsUpdateRatio = 1 AND (clur.wSeqNo <> @sCurrentSeqNo OR clur.wSectionNo <> @pCurrentSectionNo) THEN 0 --修改佔成動作的時候，佔成不變的公司不發開場
			    WHEN @pTemplateType = 'SMS_OPERATE_RM_CLOSE' AND @pIsUpdateRatio = 1 AND cocns.wOperateCompRID IS NOT NULL THEN 0 --修改佔成動作的時候，佔成不變的公司不發離場訊息
		        WHEN @pTemplateType = 'SMS_OPERATE_RM_ADDCAPITAL' AND @pIsUpdateRatio = 1 AND clur.wSeqNo = @sCurrentSeqNo AND clur.wSectionNo = @pCurrentSectionNo THEN 0 --修改佔成動作的時候，佔成變的公司不發加彩訊息
			    ELSE 1 END 
	FROM cteOperateTranCompNew otcn
	LEFT JOIN cteTotalAmt ta ON ta.wOperateCompRID = otcn.wOperateCompRID
	LEFT JOIN cteCapitalSMSStr ccss ON ccss.wOperateCompRID = otcn.wOperateCompRID
	LEFT JOIN cteLastUpdateRatio clur ON clur.wOperateCompRID = otcn.wOperateCompRID
	LEFT JOIN cteOperateCompNextSection cocns ON cocns.wOperateCompRID = otcn.wOperateCompRID AND cocns.wRatio = otcn.wRatio
	LEFT JOIN cteOpenAmountSMSStr coass ON coass.wOperateCompRID = otcn.wOperateCompRID

	UPDATE s  
	SET 	
		wTotalRollingHKD =ROUND( s.wTotalRolling * @sCapitalFxRate,0),
		wTotalRollingHKD_Comp =ROUND(s.wTotalRolling * @sCapitalToCompFxRate,0),
		
		wTotalWinLossHKD = ROUND(s.wTotalWinLoss * @sCapitalFxRate,0) ,
		wTotalWinLossHKD_Comp =ROUND( s.wTotalWinLoss * @sCapitalToCompFxRate ,0),

		wCapitalSMS_HKDStr = [dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(s.wCapitalSMSStr) * @sCapitalFxRate,0),4,0),
		wCapitalSMS_HKD_CompStr = [dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(s.wCapitalSMSStr) * @sCapitalToCompFxRate,0),4,0),

		wOpenAmountSMS_HKDStr = [dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(s.wOpenAmountSMSStr) * @sCapitalFxRate,0),4,0),
		wOpenAmountSMS_HKD_CompStr =[dbo].[FormatNumber] ( ROUND(dbo.fnGetAmountFromString(s.wOpenAmountSMSStr) * @sCapitalToCompFxRate,0),4,0)

	FROM @sRtnResult AS s 

	SELECT 
		wOperateTranCompRID,

		wTotalRolling,
		wTotalRollingHKD,
		wTotalRollingHKD_Comp,

		wTotalWinLoss,
		wTotalWinLossHKD,
		wTotalWinLossHKD_Comp,
		
		wCapitalSMSStr,
		wCapitalSMS_HKDStr,
		wCapitalSMS_HKD_CompStr,

		wOpenAmountSMSStr,
		wOpenAmountSMS_HKDStr,
		wOpenAmountSMS_HKD_CompStr,

		wCompSeqNo,
		wIsNewOpen,
		wIsNeedSend   
	FROM @sRtnResult;
END




GO
