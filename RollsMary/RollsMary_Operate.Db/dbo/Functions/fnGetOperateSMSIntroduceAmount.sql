-- =============================================
-- Author:		周偉元
-- Create date: 2017-2-25
-- Description:	營運管理SMS來貨人的本金、轉碼數和上下數
-- =============================================
CREATE FUNCTION [dbo].[fnGetOperateSMSIntroduceAmount]
(
    @pTemplateType  VARCHAR(50),
    @pOperateTranDtlRID BIGINT,
	@pSectionNo	INT,
	@pIsUpdateRatio BIT
)
RETURNS @sList TABLE(
	wOperateTranRID BIGINT,
	wOperateTranDtlRID BIGINT,
	wSectionNo  BIGINT,
	wTemplateType  VARCHAR(50),
	wIsUpdateRatio  BIT,
		
	wCapitalSMSStr VARCHAR(200), --本金
	wCapitalSMS_HKDStr VARCHAR(200),
	wCapitalSMS_HKD_CompStr  VARCHAR(200),

	wRolling NUMERIC(18,4),
	wRollingHKD NUMERIC(18,4),
	wRollingHKD_Comp NUMERIC(18,4),

	wWinLoss NUMERIC(18,4),
	wWinLossHKD	NUMERIC(18,4),
	wWinLossHKD_Comp	NUMERIC(18,4),

	wTotalRolling NUMERIC(18,4), --有一些在轉碼數後面加上括號填總轉碼數
	wTotalRollingHKD  NUMERIC(18,4),
	wTotalRollingHKD_Comp  NUMERIC(18,4),

	wTotalWinLoss NUMERIC(18,4), --有一些在轉碼數後面加上括號填總上下數
	wTotalWinLossHKD  NUMERIC(18,4),
	wTotalWinLossHKD_Comp  NUMERIC(18,4),

	wOpenAmountSMSStr VARCHAR(200), --開工金額
	wOpenAmountSMS_HKDStr  VARCHAR(200),
	wOpenAmountSMS_HKD_CompStr  VARCHAR(200),
	
	wPreSectionSeqNo  INT,
	wPreSectionNo	INT,
	wIsNeedSeed BIT
)
AS
BEGIN
	DECLARE @sCapitalSMSStr VARCHAR(200),
			@sOpenAmountSMSStr VARCHAR(200), --開工金額
			@sSeqNo INT,
			@sPreSectionSeqNo	INT,--上一局所在的場,
			@sPreSectionNo INT,--上一局
			@sOperateTranRID BIGINT,
			@sAllSeqNoRolling NUMERIC(18,4),--所有場的轉碼數
			@sAllSeqNoWinLoss NUMERIC(18,4), --所有場的上下數
			@sAllSectionRolling NUMERIC(18,4),--本場所有的轉碼數
			@sAllSectionWinLoss NUMERIC(18,4), --本場所有的上下數
			@sCapitalFxRate NUMERIC(18,4),--本金匯率
			@sCapitalToCompFxRate NUMERIC(18,4),--公司匯率
			@sModifyOpenAmountStr NVARCHAR(1000) --手動修改后的開工金額 R#31279 2017-05-09

	SELECT @sSeqNo = otd.wSeqNo,@sOperateTranRID = otd.wOperateTranRID,@sCapitalFxRate = dbo.fnGetCapitalFxRate(@pOperateTranDtlRID),@sCapitalToCompFxRate = dbo.fnGetCapitalToCompFxRate(@pOperateTranDtlRID)
	FROM dbo.eOperateTranDtl otd
	WHERE otd.RowID = @pOperateTranDtlRID

	SELECT @sModifyOpenAmountStr = otds.wOpenAmountStr
	FROM dbo.eOperateTranDtlSection otds
	WHERE otds.wOperateTranDtlRID = @pOperateTranDtlRID AND otds.wSectionNo = @pSectionNo

	--開場 包括  第一場第一局的開場  和    每一場修改佔成時的續局
	IF @pTemplateType = 'SMS_OPERATE_RM_OPEN'
	BEGIN
		IF @pIsUpdateRatio = 1  --每一場修改佔成時的續局
		BEGIN
			INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wIsNeedSeed)
			VALUES  ('', 0, 0, 0)
		END
		ELSE
		BEGIN  
			--第一場第一局的開場
			--開始本金
			SELECT @sCapitalSMSStr =   [dbo].[FormatNumber] (wCurCapital/10000,4,0)
			FROM [dbo].[eOperateTranDtlCapital] AS otdc 
			WHERE otdc.wOperateTranRID = @sOperateTranRID AND otdc.wStep = 1

            INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wIsNeedSeed)
			VALUES  (@sCapitalSMSStr, 0, 0, 1)
		END
	END

	IF @pTemplateType = 'SMS_OPERATE_RM_ADDCAPITAL'
	BEGIN
		-- 本金：SUM(第一場第一局的本金 + 以前所有場的加彩(不包括當前場)） +　本場所有的加彩（用+隔開）
		-- 轉碼數：所有場的總轉碼數
		-- 上下數：所有場的上下數
		
		--SUM(第一場第一局的本金 + 以前所有場的加彩(不包括當前場)）
		SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (SUM(ISNULL(otdc.wOpAmount,0))/10000,4,0)
		FROM dbo.eOperateTranDtlCapital otdc
		WHERE otdc.wOperateTranRID = @sOperateTranRID AND
			  ((otdc.wSeqNo < @sSeqNo AND otdc.wType LIKE '%ADDCAPITAL') OR otdc.wStep = 1)

		 --加上本場所有加彩
		SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 	
		FROM dbo.eOperateTranDtlCapital AS otdc 
		WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND
		      otdc.wSectionNo < = @pSectionNo AND
			  wType LIKE '%ADDCAPITAL' ORDER BY wSectionNo,wStep;
			  
        --所有場的總轉碼數,所有場的總上下數
		SELECT @sAllSeqNoRolling = ISNULL(SUM(otd.wRolling),0),@sAllSeqNoWinLoss = ISNULL(SUM(otd.wWinLoss),0)
		FROM dbo.eOperateTranDtl otd
		WHERE otd.wOperateTranRID = @sOperateTranRID AND
		      otd.wSeqNo < @sSeqNo

		IF @sSeqNo > 1 --從第二場開始需要開工金額
		BEGIN
			SELECT TOP 1 @sOpenAmountSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
			FROM [dbo].[eOperateTranDtlCapital] AS otdc
			WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND wType = 'OPEN'
			ORDER BY otdc.wStep

			SELECT @sOpenAmountSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 	
			FROM dbo.eOperateTranDtlCapital AS otdc 
			WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND
				  otdc.wSectionNo < = @pSectionNo AND
				  wType LIKE '%ADDCAPITAL' ORDER BY wSectionNo,wStep;
        END

		INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wOpenAmountSMSStr, wIsNeedSeed)
		VALUES  (@sCapitalSMSStr, @sAllSeqNoRolling, @sAllSeqNoWinLoss, @sOpenAmountSMSStr, 1)
	END

	-- 離場 包括 第一場的離場  和  修改佔成時的離場
	IF @pTemplateType = 'SMS_OPERATE_RM_CLOSE'
	BEGIN
		-- 如果是修改佔成的離場則不收
		-- 否則：
		-- 本金：第一場第一局的本金 + 本場所有的加彩（用+隔開）
		-- 轉碼數：本場的總轉碼數
		-- 上下數：本場的總上下數
		IF @pIsUpdateRatio = 1  --每一場修改佔成時的離場
		BEGIN
			INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wIsNeedSeed)
			VALUES  ('', 0, 0, 0)
		END
		ELSE
		BEGIN  
			--第一場的離場
			--開始本金
			SELECT @sCapitalSMSStr =   [dbo].[FormatNumber] (wCurCapital/10000,4,0)
			FROM [dbo].[eOperateTranDtlCapital] AS otdc 
			WHERE otdc.wOperateTranRID = @sOperateTranRID AND otdc.wStep = 1

			SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 	
			FROM dbo.eOperateTranDtlCapital AS otdc 
			WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND
					otdc.wSectionNo < = @pSectionNo AND
					wType LIKE '%ADDCAPITAL' ORDER BY wSectionNo,wStep;

			--本場的總轉碼數,本場的總轉碼數
			SELECT @sAllSectionRolling = SUM(otds.wRolling),@sAllSectionWinLoss = SUM(otds.wWinLoss)
			FROM dbo.eOperateTranDtlSection otds
			WHERE otds.wOperateTranDtlRID = @pOperateTranDtlRID AND
			      otds.wSectionNo <= @pSectionNo

            INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wIsNeedSeed)
			VALUES  (@sCapitalSMSStr, @sAllSectionRolling, @sAllSectionWinLoss, 1)
		END
	END

	-- 修改佔成 包括  修改佔成時的修改佔成 和 續場時的修改佔成
	IF @pTemplateType = 'SMS_OPERATE_RM_UPRATIO'
	BEGIN
		-- 如果是修改佔成時修改佔成則不收
		-- 否則：
		-- 本金：SUM(第一場第一局的本金 + 以前所有場的加彩(不包括當前場)） +　本場所有的加彩（用+隔開）
		-- 轉碼數：所有場的總轉碼數
		-- 上下數：所有場的總上下數
		IF @pIsUpdateRatio = 1  --每一場修改佔成時的離場
		BEGIN
			INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wIsNeedSeed)
			VALUES  ('', 0, 0, 0)
		END
		ELSE
		BEGIN  
			--SUM(第一場第一局的本金 + 以前所有場的加彩(不包括當前場)）
			SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (SUM(ISNULL(otdc.wOpAmount,0))/10000,4,0)
			FROM dbo.eOperateTranDtlCapital otdc
			WHERE otdc.wOperateTranRID = @sOperateTranRID AND
			      ((otdc.wSeqNo < @sSeqNo AND otdc.wType LIKE '%ADDCAPITAL') OR otdc.wStep = 1)

			--所有場的總轉碼數,所有場的總上下數
			--所有場的總轉碼數,所有場的總上下數
			SELECT @sAllSeqNoRolling = SUM(otd.wRolling),@sAllSeqNoWinLoss = SUM(otd.wWinLoss)
			FROM dbo.eOperateTranDtl otd
			WHERE otd.wOperateTranRID = @sOperateTranRID AND
				  otd.wSeqNo < @sSeqNo

			IF @sSeqNo > 1 --從第二場開始需要開工金額
			BEGIN
				SELECT TOP 1 @sOpenAmountSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
				FROM [dbo].[eOperateTranDtlCapital] AS otdc
				WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND wType = 'OPEN'
				ORDER BY otdc.wStep
			END

			INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wOpenAmountSMSStr, wIsNeedSeed)
			VALUES  (@sCapitalSMSStr, @sAllSeqNoRolling, @sAllSeqNoWinLoss, @sOpenAmountSMSStr, 1)
		END
	END

	-- 續場： 手動續場
	IF @pTemplateType = 'SMS_OPERATE_RM_OPENCONT'
	BEGIN
		--SUM(第一場第一局的本金 + 以前所有場的加彩(不包括當前場)） +　本場所有的加彩（用+隔開）
		SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (SUM(ISNULL(otdc.wOpAmount,0))/10000,4,0)
		FROM dbo.eOperateTranDtlCapital otdc
		WHERE otdc.wOperateTranRID = @sOperateTranRID AND
			    ((otdc.wSeqNo < @sSeqNo AND otdc.wType LIKE '%ADDCAPITAL') OR otdc.wStep = 1)

		--所有場的總轉碼數,所有場的總上下數
		SELECT @sAllSeqNoRolling = SUM(otd.wRolling),@sAllSeqNoWinLoss = SUM(otd.wWinLoss)
		FROM dbo.eOperateTranDtl otd
		WHERE otd.wOperateTranRID = @sOperateTranRID AND
		      otd.wSeqNo < @sSeqNo

		IF @sSeqNo > 1 --從第二場開始需要開工金額
		BEGIN
			SELECT TOP 1 @sOpenAmountSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
			FROM [dbo].[eOperateTranDtlCapital] AS otdc
			WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND wType = 'OPEN'
			ORDER BY otdc.wStep
		END

		INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wOpenAmountSMSStr,wIsNeedSeed)
		VALUES  (@sCapitalSMSStr, @sAllSeqNoRolling, @sAllSeqNoWinLoss, @sOpenAmountSMSStr, 1)
	END

	-- 包括 除了第一場的離場 後面所有場的手動離場
	IF @pTemplateType = 'SMS_OPERATE_RM_CLOSECONT'
	BEGIN
		--本金 ：SUM(第一場第一局的本金 + 以前所有場的加彩(不包括當前場)） +　本場所有的加彩（用+隔開）
		--轉碼數：本場的總轉碼數(總:所有場的總轉碼數)
		--上下數：本場的總上下數(總:所有場的總上下數)

		--SUM(第一場第一局的本金 + 以前所有場的加彩(不包括當前場)）
		SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (SUM(ISNULL(otdc.wOpAmount,0))/10000,4,0)
		FROM dbo.eOperateTranDtlCapital otdc
		WHERE otdc.wOperateTranRID = @sOperateTranRID AND
			    ((otdc.wSeqNo < @sSeqNo AND otdc.wType LIKE '%ADDCAPITAL') OR otdc.wStep = 1)

		--加上本場所有加彩
		SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 	
		FROM dbo.eOperateTranDtlCapital AS otdc 
		WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND
				otdc.wSectionNo < = @pSectionNo AND
				wType LIKE '%ADDCAPITAL' ORDER BY wSectionNo,wStep;

		--本場的總轉碼數,本場的總轉碼數
		SELECT @sAllSectionRolling = SUM(otds.wRolling),@sAllSectionWinLoss = SUM(otds.wWinLoss)
		FROM dbo.eOperateTranDtlSection otds
		WHERE otds.wOperateTranDtlRID = @pOperateTranDtlRID AND
			    otds.wSectionNo <= @pSectionNo
			  
		--所有場的總轉碼數,所有場的總上下數
		SELECT @sAllSeqNoRolling = SUM(otds.wRolling),@sAllSeqNoWinLoss = SUM(otds.wWinLoss)
		FROM dbo.eOperateTranDtlSection otds
		WHERE otds.wOperateTranRID = @sOperateTranRID

		IF @sSeqNo > 1 --從第二場開始需要開工金額
		BEGIN
			SELECT TOP 1 @sOpenAmountSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
			FROM [dbo].[eOperateTranDtlCapital] AS otdc
			WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND wType = 'OPEN'
			ORDER BY otdc.wStep

			SELECT @sOpenAmountSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 	
			FROM dbo.eOperateTranDtlCapital AS otdc 
			WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND
					otdc.wSectionNo < = @pSectionNo AND
					wType LIKE '%ADDCAPITAL' ORDER BY wSectionNo,wStep;
		END

		INSERT INTO @sList(wCapitalSMSStr, wRolling, wWinLoss, wTotalRolling, wTotalWinLoss, wOpenAmountSMSStr, wIsNeedSeed)
		VALUES  (@sCapitalSMSStr, @sAllSectionRolling, @sAllSectionWinLoss, @sAllSeqNoRolling, @sAllSeqNoWinLoss, @sOpenAmountSMSStr, 1)
	END

	-- 結算
	IF @pTemplateType = 'SMS_OPERATE_RM_SETTLE_CU'
	BEGIN
		--本金 ：最後一場最後一局的本金
		--轉碼數：所有場的總轉碼數
		--上下數：所有場的總上下數
		SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (SUM(ISNULL(otd.wCapital,0))/10000,4,0)
		FROM dbo.eOperateTranDtl otd
		WHERE otd.RowID = @pOperateTranDtlRID

		--所有場的總轉碼數,所有場的總上下數
		SELECT @sAllSeqNoRolling = SUM(otds.wRolling),@sAllSeqNoWinLoss = SUM(otds.wWinLoss)
		FROM dbo.eOperateTranDtlSection otds
		WHERE otds.wOperateTranRID = @sOperateTranRID

		INSERT INTO @sList(wOperateTranRID,wOperateTranDtlRID,wSectionNo,wTemplateType,wIsUpdateRatio,wCapitalSMSStr, wRolling, wWinLoss,wPreSectionSeqNo,wPreSectionNo, wIsNeedSeed)
		VALUES  (@sOperateTranRID,@pOperateTranDtlRID,@pSectionNo,@pTemplateType,@pIsUpdateRatio,@sCapitalSMSStr, @sAllSeqNoRolling, @sAllSeqNoWinLoss,@sPreSectionSeqNo, @sPreSectionNo, 1)


	END


		UPDATE @sList SET wOperateTranDtlRID = @pOperateTranDtlRID,wOpenAmountSMSStr = (CASE WHEN ISNULL(@sModifyOpenAmountStr,'') = '' THEN wOpenAmountSMSStr ELSE @sModifyOpenAmountStr END);
		
		UPDATE s  SET 	
			wOperateTranRID = otd.wOperateTranRID,
			wOperateTranDtlRID = @pOperateTranDtlRID,
			wSectionNo = @pSectionNo,
			wTemplateType = @pTemplateType,
			wIsUpdateRatio = @pIsUpdateRatio,
			wPreSectionSeqNo = @sPreSectionNo,
			wPreSectionNo = @sPreSectionNo,
			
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
		FROM @sList AS s 
		INNER JOIN dbo.eOperateTranDtl AS otd ON s.wOperateTranDtlRID = otd.RowID



	RETURN
END