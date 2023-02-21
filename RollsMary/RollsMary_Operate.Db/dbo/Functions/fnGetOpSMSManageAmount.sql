CREATE FUNCTION [dbo].[fnGetOpSMSManageAmount]
(
/*
	取得管理層或股東的本金/轉碼數/總轉碼數/上下數/總上下數/開工金額
	 SELECT * FROM [dbo].[fnGetOpSMSManageAmount] ('SMS_OPERATE_RM_ADDCAPITAL',110578,1,0)
	 SELECT * FROM [dbo].[fnGetOpSMSManageAmount] ('SMS_OPERATE_RM_OPEN',100592,2,0)
*/
	@pTemplateType VARCHAR(50),--SMS_OPERATE_RM_OPEN, SMS_OPERATE_RM_OPENCONT, SMS_OPERATE_RM_ADDCAPITAL, SMS_OPERATE_RM_CLOSE, SMS_OPERATE_RM_CLOSECONT,
								--SMS_OPERATE_RM_SETTLE_CU,SMS_OPERATE_RM_SETTLEPROCESS, SMS_OPERATE_RM_DAILY, SMS_OPERATE_RM_UPRATIO
    @pOperateTranDtlRID BIGINT , --100592，110578
	@pCurrentSectionNo  INT, --本局數
	@pIsUpdateRatio BIT --1,是,0,否; 是否來自修改占成/不修改佔成
)
 -- wCapitalSMSStr, wCapitalSMS_HKDStr,wCapitalSMS_HKD_CompStr,  本金/本金港幣 /本金港幣 公司
 --wOpenAmountSMSStr,wOpenAmountSMS_HKDStr,wOpenAmountSMS_HKD_CompStr，開工金額/開工金額港幣 /開工金額港幣公司
/*
要加上貨幣匯率&公司匯率
e.g. ROUND(ISNULL(otsd.wRolling,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) AS wRollingHKD,
公司匯率
ROUND(ISNULL(otsd.wRolling,0) * 
dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv), 0) AS wRollingHKD_Comp,
*/
RETURNS @sRtnResult  TABLE(
		wOperateTranRID BIGINT,
		wOperateTranDtlRID BIGINT,
		wSectionNo  BIGINT,
		wTemplateType  VARCHAR(50),
		wIsUpdateRatio  BIT,
		
		wCapitalSMSStr VARCHAR(200),
		wCapitalSMS_HKDStr VARCHAR(200),
		wCapitalSMS_HKD_CompStr  VARCHAR(200),

		wRolling NUMERIC(18,4),
		wRollingHKD NUMERIC(18,4),
		wRollingHKD_Comp NUMERIC(18,4),

		wTotalRolling  NUMERIC(18,4),
		wTotalRollingHKD  NUMERIC(18,4),
		wTotalRollingHKD_Comp  NUMERIC(18,4),

		wWinLoss	NUMERIC(18,4),
		wWinLossHKD	NUMERIC(18,4),
		wWinLossHKD_Comp	NUMERIC(18,4),

		wTotalWinLoss  NUMERIC(18,4),
		wTotalWinLossHKD  NUMERIC(18,4),
		wTotalWinLossHKD_Comp  NUMERIC(18,4),

		wOpenAmountSMSStr  VARCHAR(200),			
		wOpenAmountSMS_HKDStr  VARCHAR(200),
		wOpenAmountSMS_HKD_CompStr  VARCHAR(200),

		wOnTableCapitalAmt  NUMERIC(18,4),   --2017-3-15  32.修成數後, 來貨人出碼本金100, 但股東因已結算, 出碼本金應為90

		wPreSectionSeqNo  INT,
		wPreSectionNo	INT,
	    wIsNeedSend BIT,
		wIsNeedSendAdmin BIT
	)
AS	
BEGIN
--開場,  所有場內的開場和第一場的開場都是用SMS_OPERATE_RM_OPEN
--離場，所有場內的離場和第一場的離場都是用SMS_OPERATE_RM_CLOSE
/*
本金Formula: 改局數/成數(開場)后的Capital + 加彩(Loop) 							
轉碼數Formula: 							
  轉碼數							
	  1.第一局改成數離場=本局轉碼數						
	  2.改成數后開場= NULL.						
	  3.離場，開場 =改成數后離場的轉碼數						
	  4.正常加彩：改成數后未離場如果有加彩=NULL，有離場，則為離場轉碼數						
  總轉碼數							
	  1.改成數中間有離場，才有總轉碼數 						
	  2.總轉碼數=改成數轉碼+上次離場轉碼						
  							
上下數Formula:							
  上下數							
	  1.第一局改成數離場=本局上下數						
	  2.改成數后開場= NULL.						
	  3.離場，開場 =改成數后離場的上下數						
	  4.正常加彩：改成數后未離場如果有加彩=NULL，有離場，則為離場上下數						
  總上下數							
	  1.改成數中間有離場，才有總上下數 						
	  2.總上下數=改成數上下數+上次離場上下數						
							
開工金額Formula:							
    續場時才有開工金額，開工金額=本場開工Capital + 本場加彩(Loop).改成數后即沒有開工金額.						

*/

	DECLARE @sOperateTranRID BIGINT,
			@sCurrentSeqNo INT,--本場
			@sPreSectionSeqNo	INT,--上一局所在的場,
			@sPreSectionNo INT,--上一局
			@sCapitalSMSStr  VARCHAR(200),
			@sCapitalSMS NUMERIC(18,4),--用于有些情況要SUM本金(即不用加號)
			@sRolling  NUMERIC(18,4),---轉碼數
			@sTotalRolling  NUMERIC(18,4),--轉碼數Total
			@sWinLoss  NUMERIC(18,4),--上下數
			@sOpenAmountSMSStr VARCHAR(200),--開工金額 
			@sOnTableCapitalAmt  NUMERIC(18,4),--出碼本金
			@sTotalWinLoss  NUMERIC(18,4),--上下數Total
			@sExIncludeOtdcRowID  BIGINT,--後面算的本金，要除開開場加彩
			@sCnt INT,
			@sIsNeedSend  BIT,
			@sIsNeedSendAdmin BIT,
			@sCapitalFxRate NUMERIC(18,4),--本金匯率
			@sCapitalToCompFxRate NUMERIC(18,4),--公司匯率
			@sEndSeqNo  INT,--結束局數,根據@pOperateTranDtlRID 取得 
			@sModifyOpenAmountStr NVARCHAR(1000);--手動修改后的開工金額 R#31279 2017-05-09
		
	SELECT @sOperateTranRID = wOperateTranRID,@sCurrentSeqNo = wSeqNo,@sCapitalFxRate = dbo.fnGetCapitalFxRate(@pOperateTranDtlRID),@sCapitalToCompFxRate = dbo.fnGetCapitalToCompFxRate(@pOperateTranDtlRID) FROM [dbo].[eOperateTranDtl] WHERE RowID = @pOperateTranDtlRID;
	SELECT @sModifyOpenAmountStr = otds.wOpenAmountStr --手動修改后的開工金額 R#31279 2017-05-09
	FROM dbo.eOperateTranDtlSection otds
	WHERE otds.wOperateTranDtlRID = @pOperateTranDtlRID AND wSectionNo = @pCurrentSectionNo
	/*
		1.如果本局數@pCurrentSectionNo >1，則@pPreSectionSeqNo = @sCurrentSeqNo,
		2.如果本局數@pCurrentSectionNo = 1並且@sCurrentSeqNo>1，則@pPreSectionSeqNo = @sCurrentSeqNo - 1,@pPreSectionNo = 上一場最大局
		3.如果是第一場第一局，則上一局也是一樣。
	*/
	IF @pCurrentSectionNo > 1
	BEGIN
		SET @sPreSectionSeqNo = @sCurrentSeqNo;
		SET @sPreSectionNo = @pCurrentSectionNo -1;
		--SELECT TOP 1 @sOnTableCapitalAmt = wCurCapital 
		--	FROM [dbo].[eOperateTranDtlCapital] WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND wSectionNo  = @pCurrentSectionNo AND wType IN('OPEN','OPEN_ADDCAPITAL') ORDER BY wStep DESC;
	END
	ELSE IF @pCurrentSectionNo = 1 AND @sCurrentSeqNo >1
	BEGIN
		SET @sPreSectionSeqNo = @sCurrentSeqNo - 1;
		SELECT @sPreSectionNo  = MAX(otdc.wSectionNo)
			FROM  [dbo].[eOperateTranDtl] AS otd INNER JOIN
				 [dbo].[eOperateTranDtlCapital] AS otdc ON otd.RowID = otdc.wOperateTranDtlRID
			WHERE otd.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sPreSectionSeqNo;
	END
	ELSE
	BEGIN
		SET @sPreSectionSeqNo = @sCurrentSeqNo;
		SET @sPreSectionNo = @pCurrentSectionNo;
	END


	--本金Formula: 改局數(開場)后的Capital + 加彩(Loop) 
	--取得改局數后的Capital
	IF (@pTemplateType = 'SMS_OPERATE_RM_OPENCONT' AND @pIsUpdateRatio = 1 ) OR (@pTemplateType = 'SMS_OPERATE_RM_CLOSECONT') OR (@pTemplateType = 'SMS_OPERATE_RM_CLOSE')
	BEGIN
		SELECT TOP 1 @sCapitalSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0),@sExIncludeOtdcRowID = otdc.RowID
		FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
						 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
					WHERE otdc.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sCurrentSeqNo  AND otdc.wSectionNo = @pCurrentSectionNo  AND wType IN('OPEN','OPEN_ADDCAPITAL') ORDER BY wStep DESC;

	END
	ELSE
	BEGIN
		 
		SELECT TOP 1 @sCapitalSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0),@sExIncludeOtdcRowID = otdc.RowID
			FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
						 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
					WHERE otdc.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sPreSectionSeqNo  AND otdc.wSectionNo = @sPreSectionNo  AND wType IN('OPEN','OPEN_ADDCAPITAL') ORDER BY wStep DESC;
	END

  --加上加彩(Loop)
	SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 
					FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
						 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
					WHERE otdc.wOperateTranRID = @sOperateTranRID AND 
							((@pCurrentSectionNo = 1 AND otd.wSeqNo = @sPreSectionSeqNo AND otdc.wSectionNo = @sPreSectionNo) OR  (otd.wSeqNo = @sCurrentSeqNo AND otdc.wSectionNo = @pCurrentSectionNo))  AND wType = 'ADDCAPITAL'
							AND otdc.RowID <> @sExIncludeOtdcRowID;
	
	SELECT TOP 1 @sOnTableCapitalAmt = wOnTableCapitalAmt 
			FROM [dbo].[eOperateTranDtlSection] WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND wSectionNo  = @pCurrentSectionNo

    --轉碼數/上下數/開工金額
	--T1.SMS_OPERATE_RM_OPEN  開場
	IF @pTemplateType = 'SMS_OPERATE_RM_OPEN' AND  @sCurrentSeqNo = 1 AND @pCurrentSectionNo = 1 --開場(第一場第一局)
	BEGIN
	 --剛開場沒有轉碼/上下數/開工金額
	  --PRINT(N'剛開場沒有轉碼/上下數/開工金額');
         SET @scnt = 1;
	END
	--T2.SMS_OPERATE_RM_OPENCONT  續場開場
	ELSE IF @pTemplateType = 'SMS_OPERATE_RM_OPENCONT' OR @pTemplateType = 'SMS_OPERATE_RM_OPEN' --續場/局 開場
	BEGIN
		--
		IF @pIsUpdateRatio = 1
		BEGIN
			--改成后NULL( 轉碼數/上下數/)
			SET @sCnt = 1;
			-- 開工金額
			SELECT TOP 1 @sCapitalSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0),@sExIncludeOtdcRowID = otdc.RowID
			FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
							[dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
					WHERE otdc.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sCurrentSeqNo  AND otdc.wSectionNo = @pCurrentSectionNo  AND wType IN('OPEN','OPEN_ADDCAPITAL') ORDER BY wStep DESC;

		END
		ELSE
		BEGIN
			--續場開場, @sRolling =  上一場離場Rolling的金額,  @sWinLoss = 上一場離場wWinLoss的金額
			SELECT  @sRolling = otds.wRolling, @sWinLoss = otds.wWinLoss 		
				FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
					 [dbo].[eOperateTranDtl] AS otd ON otds.wOperateTranDtlRID = otd.RowID
				WHERE otds.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sPreSectionSeqNo AND otds.wSectionNo = @sPreSectionNo;

		    --續場開場，開工金額= 開場本金
			SELECT @sOpenAmountSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
				FROM [dbo].[eOperateTranDtlCapital] AS otdc
				WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND otdc.wSectionNo = @pCurrentSectionNo AND wType = 'OPEN';


	        --本金(續場/局 開場，不用加號)
			SELECT TOP 1 @sCapitalSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
				FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
							 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
						WHERE otdc.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sPreSectionSeqNo  AND otdc.wSectionNo = @sPreSectionNo  AND wType IN('OPEN','OPEN_ADDCAPITAL','ADDCAPITAL') ORDER BY wStep DESC;

			
		END
	END
	--T3.SMS_OPERATE_RM_ADDCAPITAL  加彩  
	ELSE IF @pTemplateType = 'SMS_OPERATE_RM_ADDCAPITAL' --加彩
	BEGIN
	    -- T3.1 加彩來自修改佔成 
		IF @pIsUpdateRatio = 1
		BEGIN
			-- 不收
			SET @sCnt = 1;
		END
		ELSE
		BEGIN
		-- T3.2 續場正常加彩 
			--正常加彩，如果開場后沒有改局數=1, @sRolling =  上一場離場Rolling的金額,  @sWinLoss = 上一場離場wWinLoss的金額
			IF  @sCurrentSeqNo > 1 AND @pCurrentSectionNo = 1
			BEGIN
				SELECT  @sRolling = otds.wRolling, @sWinLoss = otds.wWinLoss 
					FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
						 [dbo].[eOperateTranDtl] AS otd ON otds.wOperateTranDtlRID = otd.RowID
					WHERE otds.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sPreSectionSeqNo AND otds.wSectionNo = @sPreSectionNo;

				--開工金額= 開場本金 + 加彩(loop)
				SELECT @sOpenAmountSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
					FROM [dbo].[eOperateTranDtlCapital] AS otdc
					WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND otdc.wSectionNo = @pCurrentSectionNo AND wType = 'OPEN';

				 --加上加彩(loop)
				 SELECT @sOpenAmountSMSStr  += ' + ' + [dbo].[FormatNumber] (wOpAmount/10000,4,0)
					FROM [dbo].[eOperateTranDtlCapital] AS otdc
					WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND otdc.wSectionNo = @pCurrentSectionNo AND wType = 'ADDCAPITAL' 
					ORDER BY wStep;

			   --本金			 
				SELECT TOP 1 @sCapitalSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0),@sExIncludeOtdcRowID = otdc.RowID
					FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
								 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
							WHERE otdc.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sPreSectionSeqNo  AND otdc.wSectionNo = @sPreSectionNo  AND wType IN('OPEN','OPEN_ADDCAPITAL','ADDCAPITAL') ORDER BY wStep DESC;
			  --加上加彩(Loop)
				SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 
								FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
									 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
								WHERE otdc.wOperateTranRID = @sOperateTranRID AND 
										(otd.wSeqNo = @sCurrentSeqNo AND otdc.wSectionNo = @pCurrentSectionNo)
										AND wType = 'ADDCAPITAL'
										AND otdc.RowID <> @sExIncludeOtdcRowID;
			END
			ELSE IF(@pCurrentSectionNo > 1)
			BEGIN
				 --本金			 
				SELECT TOP 1 @sCapitalSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0),@sExIncludeOtdcRowID = otdc.RowID
					FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
								 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
							WHERE otdc.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sCurrentSeqNo  AND otdc.wSectionNo = @pCurrentSectionNo  AND wType IN('OPEN','OPEN_ADDCAPITAL') ORDER BY wStep DESC;
			  --加上加彩(Loop)
				SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 
								FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
									 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
								WHERE otdc.wOperateTranRID = @sOperateTranRID AND 
										(otd.wSeqNo = @sCurrentSeqNo AND otdc.wSectionNo = @pCurrentSectionNo)
										AND wType = 'ADDCAPITAL'
										AND otdc.RowID <> @sExIncludeOtdcRowID;
			END
		END
	END
	-- T4.SMS_OPERATE_RM_UPRATIO 修改佔成 Hold
	ELSE IF @pTemplateType = 'SMS_OPERATE_RM_UPRATIO' --修改佔成 Hold
	BEGIN
		SET @sCnt = 1;
		 --本金			 
		SELECT TOP 1 @sCapitalSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0),@sExIncludeOtdcRowID = otdc.RowID
			FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
							[dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
					WHERE otdc.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sCurrentSeqNo  AND otdc.wSectionNo = @pCurrentSectionNo  AND wType IN('OPEN','OPEN_ADDCAPITAL') ORDER BY wStep DESC;

	END
	--開場,  所有場內的開場和第一場的開場都是用 SMS_OPERATE_RM_OPEN
	--離場，所有場內的離場和第一場的離場都是用  SMS_OPERATE_RM_CLOSE
	--T5.SMS_OPERATE_RM_CLOSE     第一場第一局離場  
	ELSE IF @pTemplateType = 'SMS_OPERATE_RM_CLOSE' AND  @sCurrentSeqNo = 1 AND @pCurrentSectionNo = 1 --首場離場
	BEGIN
		--轉碼數/上下數/開工金額
		 --第一場第一局離場  
		SELECT  @sRolling = otds.wRolling, @sWinLoss = otds.wWinLoss 
			FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
					[dbo].[eOperateTranDtl] AS otd ON otds.wOperateTranDtlRID = otd.RowID
			WHERE otds.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo = @pCurrentSectionNo;
		--開工金額 = NULL
	END
	--T6.SMS_OPERATE_RM_CLOSECONT 第一場第二局或第二場后，續場或續局離場  
	ELSE IF @pTemplateType  = 'SMS_OPERATE_RM_CLOSECONT' OR @pTemplateType = 'SMS_OPERATE_RM_CLOSE'
	BEGIN
		-- T6.1 第一場第二局或第二場后，修改佔成的續場（或續局離場）  
		-- T6.2 第一場第二局或第二場后，正常的續場或續局離場
		IF @pIsUpdateRatio = 1
		BEGIN
			IF @sCurrentSeqNo > 1 AND @pCurrentSectionNo = 1 
			BEGIN
				--第二場后，並且是第一局才需要總轉碼數& 總上下數
				SELECT  @sRolling = otds.wRolling, @sWinLoss = otds.wWinLoss 
					FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
						 [dbo].[eOperateTranDtl] AS otd ON otds.wOperateTranDtlRID = otd.RowID
					WHERE otds.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo = @pCurrentSectionNo;

				SELECT  @sTotalRolling = SUM(ISNULL(otds.wRolling,0)), @sTotalWinLoss = SUM(ISNULL(otds.wWinLoss,0))
					FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
						 [dbo].[eOperateTranDtl] AS otd ON otds.wOperateTranDtlRID = otd.RowID
					WHERE otds.wOperateTranRID = @sOperateTranRID AND 
						((otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo = @pCurrentSectionNo) OR (otd.wSeqNo = @sPreSectionSeqNo AND otds.wSectionNo = @sPreSectionNo));


				--開工金額= 開場本金 + 加彩(loop)
				SELECT @sOpenAmountSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
					FROM [dbo].[eOperateTranDtlCapital] AS otdc
					WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND otdc.wSectionNo = @pCurrentSectionNo AND wType = 'OPEN';

				 --加上加彩(loop)
				 SELECT @sOpenAmountSMSStr  += ' + ' + [dbo].[FormatNumber] (wOpAmount/10000,4,0)
					FROM [dbo].[eOperateTranDtlCapital] AS otdc
					WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND otdc.wSectionNo = @pCurrentSectionNo AND wType = 'ADDCAPITAL' 
					ORDER BY wStep;



				--本金			 
				SELECT TOP 1 @sCapitalSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0),@sExIncludeOtdcRowID = otdc.RowID
					FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
								 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
							WHERE otdc.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sPreSectionSeqNo  AND otdc.wSectionNo = @sPreSectionNo  AND wType IN('OPEN','OPEN_ADDCAPITAL','ADDCAPITAL') ORDER BY wStep DESC;
			  --加上加彩(Loop)
				SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 
								FROM [dbo].[eOperateTranDtlCapital] AS otdc	INNER JOIN
									 [dbo].[eOperateTranDtl]  AS otd  ON  otdc.wOperateTranDtlRID = otd.RowID
								WHERE otdc.wOperateTranRID = @sOperateTranRID AND 
										 (otd.wSeqNo = @sCurrentSeqNo AND otdc.wSectionNo = @pCurrentSectionNo)
										AND wType = 'ADDCAPITAL'
										AND otdc.RowID <> @sExIncludeOtdcRowID;
			END
			ELSE
			BEGIN
				SELECT  @sRolling = otds.wRolling, @sWinLoss = otds.wWinLoss 
					FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
						 [dbo].[eOperateTranDtl] AS otd ON otds.wOperateTranDtlRID = otd.RowID
					WHERE otds.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo = @pCurrentSectionNo ;
			END
		END
		ELSE
		BEGIN
			--正常離場
			SELECT  @sRolling = otds.wRolling, @sWinLoss = otds.wWinLoss 
				FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
					 [dbo].[eOperateTranDtl] AS otd ON otds.wOperateTranDtlRID = otd.RowID
				WHERE otds.wOperateTranRID = @sOperateTranRID AND otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo = @pCurrentSectionNo;
		END
		
	END
	--  T7.SMS_OPERATE_RM_SETTLE_CU  結算
	ELSE IF @pTemplateType = 'SMS_OPERATE_RM_SETTLE_CU'
	BEGIN
		SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (SUM(ISNULL(otd.wCapital,0))/10000,4,0)
			FROM dbo.eOperateTranDtl otd
			WHERE otd.RowID = @pOperateTranDtlRID

		--所有場的總轉碼數,所有場的總上下數
		SELECT @sTotalRolling = SUM(otds.wRolling),@sTotalWinLoss = SUM(otds.wWinLoss)
			FROM dbo.eOperateTranDtlSection otds
			WHERE otds.wOperateTranRID = @sOperateTranRID
	END


	--是需要收
	SET @sIsNeedSend = 1;
	SET @sIsNeedSendAdmin = 1;
	--改成數(加彩) 不需要收
	IF(@pTemplateType = 'SMS_OPERATE_RM_ADDCAPITAL' AND @pIsUpdateRatio = 1)
	BEGIN
		SET @sIsNeedSend = 0
		SET @sIsNeedSendAdmin = 0;
	END



	INSERT INTO @sRtnResult(wOperateTranRID,wOperateTranDtlRID,wSectionNo,wTemplateType,wIsUpdateRatio,
			wCapitalSMSStr,wRolling,wTotalRolling,wWinLoss,wTotalWinLoss,wOpenAmountSMSStr,wOnTableCapitalAmt,wPreSectionSeqNo,wPreSectionNo,wIsNeedSend, wIsNeedSendAdmin)
	   VALUES(@sOperateTranRID,@pOperateTranDtlRID,@pCurrentSectionNo,@pTemplateType,@pIsUpdateRatio,
		    @sCapitalSMSStr,@sRolling,@sTotalRolling,@sWinLoss,@sTotalWinLoss,@sOpenAmountSMSStr,@sOnTableCapitalAmt, @sPreSectionSeqNo, @sPreSectionNo,@sIsNeedSend,@sIsNeedSendAdmin);
	
	UPDATE @sRtnResult SET wOpenAmountSMSStr = (CASE WHEN ISNULL(@sModifyOpenAmountStr,'') = '' OR ISNULL(wOpenAmountSMSStr,'') = '' THEN wOpenAmountSMSStr ELSE @sModifyOpenAmountStr END);--2017-05-09 如果有手動修改開工金額就用手動修改的,用wOpenAmountSMSStr是否为null来判断需不需要顯示開工金額

	UPDATE s  SET 	
			wCapitalSMS_HKDStr = [dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(s.wCapitalSMSStr) * @sCapitalFxRate,0),4,0),
			wCapitalSMS_HKD_CompStr =[dbo].[FormatNumber] ( ROUND(dbo.fnGetAmountFromString(s.wCapitalSMSStr) * @sCapitalToCompFxRate,0),4,0), 

			wRollingHKD = ROUND(s.wRolling * @sCapitalFxRate ,0),
			wRollingHKD_Comp = ROUND( s.wRolling * @sCapitalToCompFxRate,0) ,

			wTotalRollingHKD =ROUND( s.wTotalRolling * @sCapitalFxRate,0),
			wTotalRollingHKD_Comp =ROUND(s.wTotalRolling * @sCapitalToCompFxRate,0),
		
			wWinLossHKD =ROUND(s.wWinLoss * @sCapitalFxRate,0),  
			wWinLossHKD_Comp =ROUND(s.wWinLoss * @sCapitalToCompFxRate,0) ,

			wTotalWinLossHKD = ROUND(s.wTotalWinLoss * @sCapitalFxRate,0) ,
			wTotalWinLossHKD_Comp =ROUND( s.wTotalWinLoss * @sCapitalToCompFxRate ,0),
			
			wOpenAmountSMS_HKDStr =[dbo].[FormatNumber] (ROUND( dbo.fnGetAmountFromString(s.wOpenAmountSMSStr) * @sCapitalFxRate,0),4,0),
			wOpenAmountSMS_HKD_CompStr =[dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(s.wOpenAmountSMSStr) * @sCapitalToCompFxRate,0),4,0) 
		
		FROM @sRtnResult AS s 
		INNER JOIN dbo.eOperateTranDtl AS otd ON s.wOperateTranDtlRID = otd.RowID


	--SELECT *  FROM @sRtnResult;
	--select * from @sRtnResult
	RETURN;
END