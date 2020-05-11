SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetSMSOperateCustStatus_Resend]
(
	/*
		版面：營運-->營運管理操作之後發送SMS(重發)

		exec [spq].[GetSMSOperateCustStatus] 'SMS_OPERATE_RM_OPENCONT',110741, 2, 0
		exec [spq].[GetSMSOperateCustStatus] 30074
		exec [spq].[GetSMSOperateCustStatus] 1

		--2020-02-05 R#67922,OP#36187,營運代理佣金率及SMS修改
	*/
	@pTemplateType VARCHAR(50),
	@pOperateTranDtlRID  AS			BIGINT,		--- eOperateTranDtl RowID
	@pSectionNo AS      INT = 0,
	@pIsUpdateRatio BIT --1,是,0,否; 是否來自修改占成/不修改佔成
)
AS
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @tmpResult TABLE(
		wOperateCompany NVarChar(2),
		wOperateStatus NVarChar(6),
		wStatusOperate VarChar(5),
		wSeqNo Int,
		wAgentCodeIn VarChar(14),
		wIntroducerCodeIn VarChar(14),
		wCustomerRID BigInt,
		wGameSite VarChar(30),
		wTableName NVarChar(50),
		wSeatID INT,
		wRefNo VarChar(20),
		wCapitalCurrCode VarChar(3),
		wCapitalFxRate numeric(12,6),
		wCapitalFxRateDiv numeric(12,6),
		wCustCurrCode VarChar(3),
		wCustFxRate numeric(12,6),
		wCustFxRateDiv numeric(12,6),
		wCapitalToCompFxRate numeric(12,6),
		wCapitalToCompFxRateDiv numeric(12,6),
		wCustToCompFxRate numeric(12,6),
		wCustToCompFxRateDiv numeric(12,6),
		wOnTableCapitalAmt numeric(18,4),
		wRecipientType Int,
		wIsNeedSend Bit,
		wIsNeedSendAdmin Bit,
		wCapitalSMSStr VarChar(200),
		wCapitalSMS_HKDStr VarChar(200),
		wCapitalSMS_HKD_CompStr VarChar(200),
		wRolling numeric(18,4),
		wRollingHKD numeric(18,4),
		wRollingHKD_Comp numeric(18,4),
		wTotalRolling numeric(18,4),
		wTotalRollingHKD numeric(18,4),
		wTotalRollingHKD_Comp numeric(18,4),
		wWinLoss numeric(18,4),
		wWinLossHKD numeric(18,4),
		wWinLossHKD_Comp numeric(18,4),
		wTotalWinLoss numeric(18,4),
		wTotalWinLossHKD numeric(18,4),
		wTotalWinLossHKD_Comp numeric(18,4),
		wOpenAmountSMSStr NVarChar(200),
		wOpenAmountSMS_HKDStr NVarChar(200),
		wOpenAmountSMS_HKD_CompStr NVarChar(200),
		wHaveExchangeDiff VarChar(1),
		wCapitalHKD_Comp numeric(38,6),
		wCapital numeric(18,4),
		wCapitalHKD numeric(38,6),
		wOnTableCapitalAmtHKD numeric(38,6),
		wAmount numeric(18,4),
		wCompPortion NVarChar(300),
		wMutiplyPercentage numeric(18,4),
		wCommRate numeric(18,4),
		wPlayType VarChar(10),
		wOpenBalance numeric(18,4),
		wOpenBalanceRemark NVarChar(500),
		wCapitalTempSMS numeric(18,4),
		wGunterLogin VarChar(30),
		wGunterPassword VarChar(30),
		wExternalAgentCodeName NVarChar(100),
		wFollowStaff NVarChar(100),
		wCapitalTempRemark NVarChar(100),
		wCompCommRate numeric(18,4),
		wBFRollingTotal numeric(18,4),
		wBFWinLossTotal numeric(18,4),
		wBFWinLossTotalHKD numeric(18,4),
		wBFWinLossTotalHKD_Comp numeric(18,4),
		wRealWinLossHKD_CustSettle numeric(18,4),
		wRemark NVarChar(1000),
		wCapitalTempSMSStr VarChar(100),
		wSettleCurrCode VarChar(3),
		wUpdByRowID BigInt,
		wGameSiteName VarChar(1),
		wSectionNo Int,
		wTotSectionNo Int,
		wTotCapitalTempSMS numeric(18,4),
		wCustCName NVarChar(30),
		wCommType VARCHAR(5),
		wComm NUMERIC(18,4)
	)
	SELECT * FROM @tmpResult tr RETURN
	*/

	--Create Table #OperateSmsAmount(
	CREATE TABLE #tmpResult(
		wOperateCompany NVarChar(2),
		wOperateStatus NVarChar(6),
		wStatusOperate VarChar(5),
		wSeqNo Int,
		wAgentCodeIn VarChar(14),
		wIntroducerCodeIn VarChar(14),
		wCustomerRID BigInt,
		wGameSite VarChar(30),
		wTableName NVarChar(50),
		wSeatID  INT,     --OP#23439, OPSMAN 的場面訊息, 增加一個"座位" 的數據
		wRefNo VarChar(20),
		wCapitalCurrCode VarChar(3),
		wCapitalFxRate numeric(12,6),
		wCapitalFxRateDiv numeric(12,6),
		wCustCurrCode VarChar(3),
		wCustFxRate numeric(12,6),
		wCustFxRateDiv numeric(12,6),
		wCapitalToCompFxRate numeric(12,6),
		wCapitalToCompFxRateDiv numeric(12,6),
		wCustToCompFxRate numeric(12,6),
		wCustToCompFxRateDiv numeric(12,6),
		wOnTableCapitalAmt numeric(18,4),
		wRecipientType Int,
		wIsNeedSend Bit,
		wIsNeedSendAdmin Bit,
		wCapitalSMSStr VarChar(200),
		wCapitalSMS_HKDStr VarChar(200),
		wCapitalSMS_HKD_CompStr VarChar(200),
		wRolling numeric(18,4),
		wRollingHKD numeric(18,4),
		wRollingHKD_Comp numeric(18,4),
		wTotalRolling numeric(18,4),
		wTotalRollingHKD numeric(18,4),
		wTotalRollingHKD_Comp numeric(18,4),
		wWinLoss numeric(18,4),
		wWinLossHKD numeric(18,4),
		wWinLossHKD_Comp numeric(18,4),
		wTotalWinLoss numeric(18,4),
		wTotalWinLossHKD numeric(18,4),
		wTotalWinLossHKD_Comp numeric(18,4),
		wOpenAmountSMSStr NVarChar(200),
		wOpenAmountSMS_HKDStr NVarChar(200),
		wOpenAmountSMS_HKD_CompStr NVarChar(200),
		wHaveExchangeDiff VarChar(1),
		wCapitalHKD_Comp numeric(38,6),
		wCapital numeric(18,4),
		wCapitalHKD numeric(38,6),
		wOnTableCapitalAmtHKD numeric(38,6),
		wAmount numeric(18,4),
		wCompPortion NVarChar(300),
		wMutiplyPercentage numeric(18,4),
		wCommRate numeric(18,4),
		wPlayType VarChar(10),
		wOpenBalance numeric(18,4),
		wOpenBalanceRemark NVarChar(500),
		wCapitalTempSMS numeric(18,4),
		wGunterLogin VarChar(30),
		wGunterPassword VarChar(30),
		wExternalAgentCodeName NVarChar(100),
		wFollowStaff NVarChar(100),
		wCapitalTempRemark NVarChar(100),
		wCompCommRate numeric(18,4),
		wBFRollingTotal numeric(18,4),
		wBFWinLossTotal numeric(18,4),
		wBFWinLossTotalHKD numeric(18,4),
		wBFWinLossTotalHKD_Comp numeric(18,4),
		wRealWinLossHKD_CustSettle numeric(18,4),
		wRemark NVarChar(1000),
		wCapitalTempSMSStr VarChar(100),
		wSettleCurrCode VarChar(3),
		wUpdByRowID BigInt,
		wGameSiteName VarChar(1),
		wSectionNo Int,
		wTotSectionNo Int,
		wTotCapitalTempSMS numeric(18,4),
		wCustCName NVarChar(30),
		wCommType VARCHAR(5),
		wComm NUMERIC(18,4)
	)

	declare @sOperateSmsAmount table (
	    wOperateTranRID bigint,
		wBFRollingTotal numeric(18,4) default 0,
		wBFWinLossTotal numeric(18,4) default 0,
		wBFWinLossTotalHKD numeric(18,4) default 0,
		wBFWinLossTotalHKD_Comp numeric(18,4) default 0,
		wTotRollingHKD_Comp numeric(18,4) default 0,
		wTotWinLossHKD_Comp numeric(18,4) default 0
	)

	declare @sOpSMSRtnAmountResult  TABLE(
		wRecipientType  INT, --3 INTRODUCER 來貨人, 5 MANAGEMENT 管理層/股東， 注：股東與管理層用同樣的金額數據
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

		wOpenAmountSMSStr  NVARCHAR(200),			
		wOpenAmountSMS_HKDStr  NVARCHAR(200),
		wOpenAmountSMS_HKD_CompStr  NVARCHAR(200),

		wOnTableCapitalAmt  NUMERIC(18,4),   --2017-3-15  32.修成數後, 來貨人出碼本金100, 但股東因已結算, 出碼本金應為90

		wPreSectionSeqNo  INT,
		wPreSectionNo	INT,
		wIsNeedSend BIT,
		wIsNeedSendAdmin  BIT
	);

	--來貨人
	
	INSERT INTO @sOpSMSRtnAmountResult(
				wRecipientType,
				wOperateTranRID, wOperateTranDtlRID, wSectionNo, wTemplateType, wIsUpdateRatio,
				wCapitalSMSStr,wCapitalSMS_HKDStr,wCapitalSMS_HKD_CompStr,
				wRolling, wRollingHKD,wRollingHKD_Comp,
				wTotalRolling, wTotalRollingHKD, wTotalRollingHKD_Comp, 
				wWinLoss, wWinLossHKD, wWinLossHKD_Comp,
				wTotalWinLoss, wTotalWinLossHKD, wTotalWinLossHKD_Comp,
				wOpenAmountSMSStr, wOpenAmountSMS_HKDStr, wOpenAmountSMS_HKD_CompStr,
				wIsNeedSend)
		SELECT   '3',wOperateTranRID, wOperateTranDtlRID, wSectionNo, wTemplateType, wIsUpdateRatio,
				  wCapitalSMSStr,wCapitalSMS_HKDStr,wCapitalSMS_HKD_CompStr,
				  wRolling, wRollingHKD,wRollingHKD_Comp,
				  wTotalRolling, wTotalRollingHKD, wTotalRollingHKD_Comp, 
				  wWinLoss, wWinLossHKD, wWinLossHKD_Comp,
				  wTotalWinLoss, wTotalWinLossHKD, wTotalWinLossHKD_Comp,
				  wOpenAmountSMSStr, wOpenAmountSMS_HKDStr, wOpenAmountSMS_HKD_CompStr,
				  wIsNeedSeed
			  FROM [dbo].[fnGetOperateSMSIntroduceAmount_Resend](@pTemplateType,@pOperateTranDtlRID,@pSectionNo,@pIsUpdateRatio);


	--管理層/股東
	INSERT INTO @sOpSMSRtnAmountResult(
				  wRecipientType,
				  wOperateTranRID, wOperateTranDtlRID, wSectionNo, wTemplateType, wIsUpdateRatio,
				  wCapitalSMSStr,wCapitalSMS_HKDStr,wCapitalSMS_HKD_CompStr,
				  wRolling, wRollingHKD,wRollingHKD_Comp,
				  wTotalRolling, wTotalRollingHKD, wTotalRollingHKD_Comp, 
				  wWinLoss, wWinLossHKD, wWinLossHKD_Comp,
				  wTotalWinLoss, wTotalWinLossHKD, wTotalWinLossHKD_Comp,
				  wOpenAmountSMSStr, wOpenAmountSMS_HKDStr, wOpenAmountSMS_HKD_CompStr,wOnTableCapitalAmt,
				  wIsNeedSend,wIsNeedSendAdmin)
		SELECT   '5',wOperateTranRID, wOperateTranDtlRID, wSectionNo, wTemplateType, wIsUpdateRatio,
				  wCapitalSMSStr,wCapitalSMS_HKDStr,wCapitalSMS_HKD_CompStr,
				  wRolling, wRollingHKD,wRollingHKD_Comp,
				  wTotalRolling, wTotalRollingHKD, wTotalRollingHKD_Comp, 
				  wWinLoss, wWinLossHKD, wWinLossHKD_Comp,
				  wTotalWinLoss, wTotalWinLossHKD, wTotalWinLossHKD_Comp,
				  wOpenAmountSMSStr, wOpenAmountSMS_HKDStr, wOpenAmountSMS_HKD_CompStr,wOnTableCapitalAmt,
				  wIsNeedSend,wIsNeedSendAdmin
			  FROM [dbo].[fnGetOpSMSManageAmount_Resend](@pTemplateType,@pOperateTranDtlRID,@pSectionNo,@pIsUpdateRatio);


	--SELECT *  FROM @sOpSMSRtnAmountResult;
	declare @pOperateTranRID bigint
	declare @pOperateStatus varchar(5)
	declare @pSeqNo int
    declare @pTotSectionNo int

	select @pOperateStatus = wStatusOperate,@pSeqNo = wSeqNo from eOperateTranDtl where RowId = @pOperateTranDtlRID 
	select @pOperateTranRID = wOperateTranRID from eOperateTranDtl where RowId = @pOperateTranDtlRID 
	--結算SMS需要顯示總局數
	select @pTotSectionNo = SUM(ISNULL(wLastSectionNo,0)) from dbo.eOperateTranDtl where wOperateTranRID = @pOperateTranRID;


	--返回

	--print @pOperateTranRID 
	--print @pSeqNo		
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create All Company Rate Portion
	declare @cuCompRId bigint
	declare @cuCompName nvarchar(100)
	declare @cuRatio numeric(18,4)
	declare @pCompPortionStr nvarchar(300), @pPrevRatio numeric(18,4), @pCompCount int, @pRecCount int
	SET @pCompCount = 0
	SET @pRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
		Select tc.wOperateCompRID, c.wCName, wRatio from eOperateTranComp tc 
			Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
		Where tc.wOperateTranRID = @pOperateTranRID AND ( tc.wOperateTranDtlRID = @pOperateTranDtlRID  OR tc.wOperateTranDtlRID = -1 ) AND tc.wSectionNo = @pSectionNo AND c.wStatus='O'
		group by tc.wOperateCompRID, c.wCName, wRatio 
		UNION ALL Select 999999, '', 999999
		Order by wRatio, wCName
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuCompRId, @cuCompName, @cuRatio
	WHILE (@@FETCH_STATUS = 0)
	BEGIN			
		IF (@pRecCount = 0) BEGIN	-- Start Record
			SET @pCompPortionStr = @cuCompName
			SET @pPrevRatio = @cuRatio
			SET @pCompCount = 1;
		END
		ELSE BEGIN	-- Process
			IF (@pPrevRatio !=@cuRatio) BEGIN
				SET @pCompPortionStr = @pCompPortionStr + (CASE WHEN @pCompCount > 1 THEN N'各' + CAST(convert(int, @pPrevRatio) as varchar(10)) +'%'
																WHEN @pCompCount = 1 THEN ' ' + CAST(convert(int, @pPrevRatio) as varchar(10)) +'%' END) +
										(CASE WHEN @cuCompRId = 999999 THEN '' ELSE ', ' + @cuCompName END)				
				SET @pPrevRatio = @cuRatio;
				SET @pCompCount = 1;
			END
			ELSE BEGIN
				SET @pCompPortionStr = @pCompPortionStr + ', ' + @cuCompName
				SET @pCompCount += 1;
			END
		END
		SET @pRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuCompRId, @cuCompName, @cuRatio
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	--print @pCompPortionStr
		INSERT INTO #tmpResult
		(
		    wOperateCompany,
		    wOperateStatus,
		    wStatusOperate,
		    wSeqNo,
		    wAgentCodeIn,
		    wIntroducerCodeIn,
		    wCustomerRID,
		    wGameSite,
		    wTableName,
			wSeatID,
		    wRefNo,
		    wCapitalCurrCode,
		    wCapitalFxRate,
		    wCapitalFxRateDiv,
		    wCustCurrCode,
		    wCustFxRate,
		    wCustFxRateDiv,
		    wCapitalToCompFxRate,
		    wCapitalToCompFxRateDiv,
		    wCustToCompFxRate,
		    wCustToCompFxRateDiv,
		    wOnTableCapitalAmt,
		    wRecipientType,
		    wIsNeedSend,
		    wIsNeedSendAdmin,
		    wCapitalSMSStr,
		    wCapitalSMS_HKDStr,
		    wCapitalSMS_HKD_CompStr,
		    wRolling,
		    wRollingHKD,
		    wRollingHKD_Comp,
		    wTotalRolling,
		    wTotalRollingHKD,
		    wTotalRollingHKD_Comp,
		    wWinLoss,
		    wWinLossHKD,
		    wWinLossHKD_Comp,
		    wTotalWinLoss,
		    wTotalWinLossHKD,
		    wTotalWinLossHKD_Comp,
		    wOpenAmountSMSStr,
		    wOpenAmountSMS_HKDStr,
		    wOpenAmountSMS_HKD_CompStr,
		    wHaveExchangeDiff,
		    wCapitalHKD_Comp,
		    wCapital,
		    wCapitalHKD,
		    wOnTableCapitalAmtHKD,
		    wAmount,
		    wCompPortion,
		    wMutiplyPercentage,
		    wCommRate,
		    wPlayType,
		    wOpenBalance,
		    wOpenBalanceRemark,
		    wCapitalTempSMS,
		    wGunterLogin,
		    wGunterPassword,
		    wExternalAgentCodeName,
		    wFollowStaff,
		    wCapitalTempRemark,
		    wCompCommRate,
		    wBFRollingTotal,
		    wBFWinLossTotal,
		    wBFWinLossTotalHKD,
		    wBFWinLossTotalHKD_Comp,
		    wRealWinLossHKD_CustSettle,
		    wRemark,
		    wCapitalTempSMSStr,
		    wSettleCurrCode,
		    wUpdByRowID,
		    wGameSiteName,
		    wSectionNo,
		    wTotSectionNo,
		    wTotCapitalTempSMS,
		    wCustCName,
			wCommType,
			wComm
		)
		SELECT  DISTINCT  N'營運' AS wOperateCompany,
			( (CASE WHEN  @pOperateStatus = '1' AND @pSeqNo = 1 THEN  N'開場'  ELSE
		   (CASE WHEN  @pOperateStatus = '5' AND @pSeqNo = 1 THEN  N'離場'  ELSE
		   (CASE WHEN  @pOperateStatus = '1' AND @pSeqNo <> 1 THEN N'開場(續場)' ELSE N'離場(續場)' END ) END) END )) AS wOperateStatus,
		   eDtl.wStatusOperate, eDtl.wSeqNo,
		   e.wAgentCodeIn, 
		   e.wIntroducer AS wIntroducerCodeIn,
		   ISNULL(e.wCustomerRID,'') AS wCustomerRID,
		   eDtl.wGameSite,  eDtl.wTableName,eDtl.wSeatID, ISNULL(e.wRefNo,'') AS wRefNo, 
		   ----
		   eDtl.wCapitalCurrCode AS wCapitalCurrCode, 
		   ISNULL(eDtl.wCapitalFxRate,0) AS wCapitalFxRate, ISNULL(eDtl.wCapitalFxRateDiv,0) AS wCapitalFxRateDiv,
		   eDtl.wCustCurrCode AS wCustCurrCode, 
		   ISNULL(eDtl.wCustFxRate,0) AS wCustFxRate, ISNULL(eDtl.wCustFxRateDiv,0) AS wCustFxRateDiv,
		   ----		   
		   ISNULL(eDtl.wCapitalToCompFxRate, 0) AS wCapitalToCompFxRate, ISNULL(eDtl.wCapitalToCompFxRateDiv, 0) AS wCapitalToCompFxRateDiv,
		   ISNULL(eDtl.wCustToCompFxRate, 0) AS wCustToCompFxRate, ISNULL(eDtl.wCustToCompFxRateDiv, 0) AS wCustToCompFxRateDiv,
		   ----
		    wOnTableCapitalAmt = ISNULL(osrn.wOnTableCapitalAmt,ISNULL(eDtl.wOnTableCapitalAmt,0)),
		   osrn.wRecipientType,
		   osrn.wIsNeedSend,
		   osrn.wIsNeedSendAdmin,
			--wCapital本金
		   osrn.wCapitalSMSStr,
		   osrn.wCapitalSMS_HKDStr,
		   osrn.wCapitalSMS_HKD_CompStr,
		   --wRolling轉碼
		  osrn.wRolling, 
		  osrn.wRollingHKD,
		  osrn.wRollingHKD_Comp,

		  --TotalRolling
		  osrn.wTotalRolling,
		  osrn.wTotalRollingHKD, 
		  osrn.wTotalRollingHKD_Comp,

          --WinLoss上下數
		  osrn.wWinLoss, 
		  osrn.wWinLossHKD,	
		  osrn.wWinLossHKD_Comp,	
  
		   ----TotalWinLoss 
		  osrn.wTotalWinLoss,
		  osrn.wTotalWinLossHKD, 
		  osrn.wTotalWinLossHKD_Comp, 

		   --OpenAmountSMSStr
		   osrn.wOpenAmountSMSStr,
		   osrn.wOpenAmountSMS_HKDStr,
		   osrn.wOpenAmountSMS_HKD_CompStr,
		    
		   (CASE WHEN (wCapitalFxRate <> wCapitalToCompFxRate) OR (wCustFxRate <> wCustToCompFxRate) OR
					  (wCapitalFxRateDiv <> wCapitalToCompFxRateDiv) OR (wCustFxRateDiv <> wCustToCompFxRateDiv) THEN 'Y' ELSE 'N' END) AS wHaveExchangeDiff,

		   ROUND(ISNULL((CASE WHEN otsd.RowID IS NULL THEN ISNULL(eDtl.wCapital,0) ELSE ISNULL(IIF(@pTemplateType IN ('SMS_OPERATE_RM_OPEN','SMS_OPERATE_RM_OPENCONT'),otdc.wCurCapital,otsd.wCapital),0) END),0) * --2017-07-28重發SMS開場和續場的本金得用一開始的本金
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv), 0) AS wCapitalHKD_Comp,
 		   (CASE WHEN otsd.RowID IS NULL THEN ISNULL(eDtl.wCapital,0) ELSE ISNULL(IIF(@pTemplateType IN ('SMS_OPERATE_RM_OPEN','SMS_OPERATE_RM_OPENCONT'),otdc.wCurCapital,otsd.wCapital),0) END) AS wCapital,  --2017-07-28重發SMS開場和續場的本金得用一開始的本金

		   ROUND(ISNULL((CASE WHEN otsd.RowID IS NULL THEN ISNULL(eDtl.wCapital,0) ELSE ISNULL(IIF(@pTemplateType IN ('SMS_OPERATE_RM_OPEN','SMS_OPERATE_RM_OPENCONT'),otdc.wCurCapital,otsd.wCapital),0) END),0) *  --2017-07-28重發SMS開場和續場的本金得用一開始的本金
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) AS wCapitalHKD,
		   ROUND(ISNULL(osrn.wOnTableCapitalAmt,ISNULL(eDtl.wOnTableCapitalAmt,0)) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) AS wOnTableCapitalAmtHKD,

		
		   ----
		   ISNULL(eDtl.wAmount,0) AS wAmount, @pCompPortionStr AS wCompPortion, 
		   ISNULL(eDtl.wMutiplyPercentage,0) AS wMutiplyPercentage, ISNULL(eDtl.wCommRate,0) AS wCommRate, eDtl.wPlayType, 
		   ISNULL(eDtl.wOpenBalance,0) AS wOpenBalance, ISNULL(eDtl.wOpenBalanceRemark,'') AS wOpenBalanceRemark, ISNULL(eDtl.wCapitalTempSMS,0) AS wCapitalTempSMS,
		   ISNULL(wGunterLogin, '') AS wGunterLogin, ISNULL(otds.wGunterPassword, '') AS wGunterPassword, 
		   ISNULL(wExternalAgentCodeName,'') AS wExternalAgentCodeName,
		    --ISNULL(wFollowStaff, '') AS wFollowStaff, 
			--(SELECT TOP 1 flw.wFollowBy
			--FROM dbo.eOperateTranStaff flw 
			--WHERE (flw.wStatus = 'O' OR flw.wStatus = 'C' OR flw.wStatus = 'S') AND flw.wOperateTranDtlRID = eDtl.RowID
			--ORDER BY flw.wStartDt DESC))AS wFollowStaff,
			
			--OP#2323 營運跟單員工改為可以同時多人跟單
			--CAST((SELECT  CAST( t.wFollowBy AS VARCHAR(200) ) + ',' FROM (SELECT wFollowBy  FROM eOperateTranStaff flw WHERE  (flw.wStatus = 'O' OR flw.wStatus = 'F' OR flw.wStatus = 'S') AND wOperateTranDtlRID = eDtl.RowID )
			--AS t FOR XML PATH('')) AS VARCHAR(200)) AS wFollowStaff,
			ISNULL(eDtl.wFollowStaff,'') AS wFollowStaff,

		   ISNULL(wCapitalTempRemark, '') AS wCapitalTempRemark,
		   ----
		   ISNULL(e.wCompCommRate,0) AS wCompCommRate,		  
		   CONVERT(NUMERIC(18,4), ISNULL(t.wBFRollingTotal,0)) AS wBFRollingTotal, 
		   CONVERT(NUMERIC(18,4), ISNULL(t.wBFWinLossTotal,0)) AS wBFWinLossTotal, 
		   ----
		   ISNULL(t.wBFWinLossTotalHKD,0) AS wBFWinLossTotalHKD,
		   ISNULL(t.wBFWinLossTotalHKD_Comp,0) AS wBFWinLossTotalHKD_Comp,
		   ----
		   ISNULL(os.wRealWinLossHKD,0) AS wRealWinLossHKD_CustSettle,
		   CASE WHEN osrn.wRecipientType = '3' THEN otds.wIntroduceRemark ELSE otds.wRemark END AS wRemark, eDtl.wCapitalTempSMSStr,eDtl.wSettleCurrCode,
		   eDtl.wUpdBy AS wUpdByRowID, '' AS wGameSiteName, @pSectionNo AS wSectionNo, @pTotSectionNo  AS wTotSectionNo, ISNULL(eDtl.wTotCapitalTempSMS,0) AS wTotCapitalTempSMS,
		   -- wCapitalSMSStr, wCapitalSMS_HKDStr,wCapitalSMS_HKD_CompStr,  本金/本金港幣 /本金港幣 公司
		   --wOpenAmountSMSStr,wOpenAmountSMS_HKDStr,wOpenAmountSMS_HKD_CompStr，開工金額/開工金額港幣 /開工金額港幣公司
		   --R#32100 轉mCustomer table到RollsMary_Operate @2017-5-24
		   wCustCName = ISNULL(c.wCustCName,e.wCustCName),  --R#32100 轉mCustomer table到RollsMary_Operate @2017-5-24  --2017-07-24 R#34841 這裡如果在mCustomer裡面沒找到，就用eOperateTran裡面的wCustCName
		   eDtl.wCommType,
		   CONVERT(NUMERIC(18,4), ISNULL(lu.wTitle,0)) AS wComm
	FROM 
		eOperateTranDtl eDtl 
	LEFT OUTER JOIN	
	    @sOpSMSRtnAmountResult as osrn  ON eDtl.RowID = osrn.wOperateTranDtlRID
	INNER JOIN 
		eOperateTran e ON eDtl.wOperateTranRID =  e.RowId   
	LEFT JOIN 
		dbo.eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = eDtl.RowID AND otsd.wSectionNo = @pSectionNo AND otsd.wOperateCompRID NOT IN('99999')
	LEFT JOIN
		@sOperateSmsAmount t ON t.wOperateTranRID = eDtl.wOperateTranRID
	LEFT JOIN 
		eOperateTranSettle os ON os.wOperateTranRID = eDtl.wOperateTranRID AND os.wType = 'CUST'
	LEFT JOIN
		dbo.eOperateTranDtlSection otds ON otds.wOperateTranDtlRID = eDtl.RowID AND otds.wSectionNo = @pSectionNo
	LEFT JOIN
		dbo.eOperateTranDtlCapital otdc ON otdc.wOperateTranDtlRID = eDtl.RowID AND otdc.wSectionNo = @pSectionNo AND otdc.wType = 'OPEN'
	LEFT JOIN
		[dbo].[mCustomer] c ON e.wCustomerRID = c.RowID --R#32100 轉mCustomer table到RollsMary_Operate @2017-5-24  --2017-07-24 R#34841 這裡如果在mCustomer裡面沒找到，就用eOperateTran裡面的wCustCName
	LEFT JOIN
		dbo.mLookUp lu ON lu.wCode = eDtl.wCommType AND lu.wType = 'COMM'
	-- #26556 移到Mary 的db
	--LEFT JOIN
	--	mLookUp lu on lu.wCode = eDtl.wGameSite and lu.wType = 'OPERATESITE'
  	WHERE
		eDtl.RowID = @pOperateTranDtlRID ;

	SELECT wOperateCompany,
		    wOperateStatus,
		    wStatusOperate,
		    wSeqNo,
		    wAgentCodeIn,
		    wIntroducerCodeIn,
		    wCustomerRID,
		    wGameSite,
		    wTableName,
			wSeatID,
		    wRefNo,
		    wCapitalCurrCode,
		    wCapitalFxRate,
		    wCapitalFxRateDiv,
		    wCustCurrCode,
		    wCustFxRate,
		    wCustFxRateDiv,
		    wCapitalToCompFxRate,
		    wCapitalToCompFxRateDiv,
		    wCustToCompFxRate,
		    wCustToCompFxRateDiv,
		    wOnTableCapitalAmt,
		    wRecipientType,
		    wIsNeedSend,
		    wIsNeedSendAdmin,
		    wCapitalSMSStr,
		    wCapitalSMS_HKDStr,
		    wCapitalSMS_HKD_CompStr,
		    wRolling,
		    wRollingHKD,
		    wRollingHKD_Comp,
		    wTotalRolling,
		    wTotalRollingHKD,
		    wTotalRollingHKD_Comp,
		    wWinLoss,
		    wWinLossHKD,
		    wWinLossHKD_Comp,
		    wTotalWinLoss,
		    wTotalWinLossHKD,
		    wTotalWinLossHKD_Comp,
		    wOpenAmountSMSStr,
		    wOpenAmountSMS_HKDStr,
		    wOpenAmountSMS_HKD_CompStr,
		    wHaveExchangeDiff,
		    wCapitalHKD_Comp,
		    wCapital,
		    wCapitalHKD,
		    wOnTableCapitalAmtHKD,
		    wAmount,
		    wCompPortion,
		    wMutiplyPercentage,
		    wCommRate,
		    wPlayType,
		    wOpenBalance,
		    wOpenBalanceRemark,
		    wCapitalTempSMS,
		    wGunterLogin,
		    wGunterPassword,
		    wExternalAgentCodeName,
		    wFollowStaff,
		    wCapitalTempRemark,
		    wCompCommRate,
		    wBFRollingTotal,
		    wBFWinLossTotal,
		    wBFWinLossTotalHKD,
		    wBFWinLossTotalHKD_Comp,
		    wRealWinLossHKD_CustSettle,
		    wRemark,
		    wCapitalTempSMSStr,
		    wSettleCurrCode,
		    wUpdByRowID,
		    wGameSiteName,
		    wSectionNo,
		    wTotSectionNo,
		    wTotCapitalTempSMS,
		    wCustCName,
			wCommRate,
			wComm
		FROM #tmpResult tr

	/*
	佔成有新修改@ 2017-2-28
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------
	--因為修改佔成的時候發的SMS,離場是上一局的,加彩、修成、續場都是新局，所以如果是上一局，需要注意wRolling和wLastSectionRolling和wLastRoling之間的關係,還有wRemark
    insert into @sOperateSmsAmount
	     select eDtl.wOperateTranRID, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wRolling ELSE (CASE WHEN eDtl.wSeqNo = isnull(@pSeqNo,0) THEN (CASE WHEN eDtl.wLastSectionNo = @pSectionNo THEN eDtl.wRolling - eDtl.wLastSectionRolling ELSE eDtl.wRolling - eDtl.wLastRolling END) END) END)) as wBFRollingTotal, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss ELSE (CASE WHEN eDtl.wSeqNo = isnull(@pSeqNo,0) THEN (CASE WHEN eDtl.wLastSectionNo = @pSectionNo THEN eDtl.wWinLoss - eDtl.wLastSectionWinLoss ELSE eDtl.wWinLoss - eDtl.wLastWinLoss END) END) END)) as wBFWinLossTotal, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss ELSE (CASE WHEN eDtl.wSeqNo = isnull(@pSeqNo,0) THEN (CASE WHEN eDtl.wLastSectionNo = @pSectionNo THEN eDtl.wWinLoss - eDtl.wLastSectionWinLoss ELSE eDtl.wWinLoss - eDtl.wLastWinLoss END) END) END) * 
						dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) 
					) as wBFWinLossTotalHKD,
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss ELSE (CASE WHEN eDtl.wSeqNo = isnull(@pSeqNo,0) THEN (CASE WHEN eDtl.wLastSectionNo = @pSectionNo THEN eDtl.wWinLoss - eDtl.wLastSectionWinLoss ELSE eDtl.wWinLoss - eDtl.wLastWinLoss END) END) END) * 
						dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv)
					) as wBFWinLossTotalHKD_Comp,
				sum(eDtl.wRolling * 
						dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv)
					) as wTotRollingHKD_Comp,
				sum(eDtl.wWinLoss * 
						dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv)
					) as wTotWinLossHKD_Comp
    	   from 
		        eOperateTranDtl eDtl 
		  WHERE
		        eDtl.wOperateTranRID = isnull(@pOperateTranRID,0) and eDtl.wSeqNo <= isnull(@pSeqNo,0) 
	   GROUP BY
	            eDtl.wOperateTranRID
	---------------------------------------------
	*/
	
	--@pOperateStatus 1 已確認, 5 已離場計數
	/* 	未修改前的版本 @2017-2-28
	SELECT N'營運' AS wOperateCompany,
			( (CASE WHEN  @pOperateStatus = '1' AND @pSeqNo = 1 THEN  N'開場'  ELSE
		   (CASE WHEN  @pOperateStatus = '5' AND @pSeqNo = 1 THEN  N'離場'  ELSE
		   (CASE WHEN  @pOperateStatus = '1' AND @pSeqNo <> 1 THEN N'開場(續場)' ELSE N'離場(續場)' END ) END) END )) AS wOperateStatus,
		   eDtl.wStatusOperate, eDtl.wSeqNo,
		   e.wAgentCodeIn, 
		   e.wIntroducer AS wIntroducerCodeIn,
		   ISNULL(e.wCustomerRID,'') AS wCustomerRID,
		   eDtl.wGameSite,  eDtl.wTableName, ISNULL(e.wRefNo,'') AS wRefNo, 
		   ----
		   eDtl.wCapitalCurrCode AS wCapitalCurrCode, 
		   ISNULL(eDtl.wCapitalFxRate,0) AS wCapitalFxRate, ISNULL(eDtl.wCapitalFxRateDiv,0) AS wCapitalFxRateDiv,
		   eDtl.wCustCurrCode AS wCustCurrCode, 
		   ISNULL(eDtl.wCustFxRate,0) AS wCustFxRate, ISNULL(eDtl.wCustFxRateDiv,0) AS wCustFxRateDiv,
		   ----		   
		   ISNULL(eDtl.wCapitalToCompFxRate, 0) AS wCapitalToCompFxRate, ISNULL(eDtl.wCapitalToCompFxRateDiv, 0) AS wCapitalToCompFxRateDiv,
		   ISNULL(eDtl.wCustToCompFxRate, 0) AS wCustToCompFxRate, ISNULL(eDtl.wCustToCompFxRateDiv, 0) AS wCustToCompFxRateDiv,
		   ----
		   (CASE WHEN otsd.RowID IS NULL THEN ISNULL(eDtl.wCapital,0) ELSE ISNULL(otsd.wCapital,0) END) AS wCapital, wOnTableCapitalAmt = ISNULL(eDtl.wOnTableCapitalAmt, 0), ISNULL(otsd.wRolling,0) AS wRolling, ISNULL(otsd.wWinLoss,0) AS wWinLoss, 
		   ROUND(ISNULL(otsd.wRolling,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) AS wRollingHKD,
		   ROUND(ISNULL((CASE WHEN otsd.RowID IS NULL THEN ISNULL(eDtl.wCapital,0) ELSE ISNULL(otsd.wCapital,0) END),0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) AS wCapitalHKD,
		   ROUND(ISNULL(eDtl.wOnTableCapitalAmt,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) AS wOnTableCapitalAmtHKD,
		   ROUND(ISNULL(otsd.wWinLoss,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) AS wWinLossHKD,	  
		   ----
		   (CASE WHEN (wCapitalFxRate <> wCapitalToCompFxRate) OR (wCustFxRate <> wCustToCompFxRate) OR
					  (wCapitalFxRateDiv <> wCapitalToCompFxRateDiv) OR (wCustFxRateDiv <> wCustToCompFxRateDiv) THEN 'Y' ELSE 'N' END) AS wHaveExchangeDiff,
		   ROUND(ISNULL(otsd.wRolling,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv), 0) AS wRollingHKD_Comp,
		   ROUND(ISNULL((CASE WHEN otsd.RowID IS NULL THEN ISNULL(eDtl.wCapital,0) ELSE ISNULL(otsd.wCapital,0) END),0) * 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv), 0) AS wCapitalHKD_Comp,
		   ROUND(ISNULL(otsd.wWinLoss,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv), 0) AS wWinLossHKD_Comp,	 
		   ----
		   ISNULL(eDtl.wAmount,0) AS wAmount, @pCompPortionStr AS wCompPortion, 
		   ISNULL(eDtl.wMutiplyPercentage,0) AS wMutiplyPercentage, ISNULL(eDtl.wCommRate,0) AS wCommRate, eDtl.wPlayType, 
		   ISNULL(eDtl.wOpenBalance,0) AS wOpenBalance, ISNULL(eDtl.wOpenBalanceRemark,'') AS wOpenBalanceRemark, ISNULL(eDtl.wCapitalTempSMS,0) AS wCapitalTempSMS,
		   ISNULL(wGunterLogin, '') AS wGunterLogin, ISNULL(wGunterPassword, '') AS wGunterPassword, 
		   ISNULL(wExternalAgentCodeName,'') AS wExternalAgentCodeName,
		    --ISNULL(wFollowStaff, '') AS wFollowStaff, 
			CONVERT(NVARCHAR(100),(SELECT TOP 1 flw.wFollowBy
			FROM dbo.eOperateTranStaff flw 
			WHERE (flw.wStatus = 'O' OR flw.wStatus = 'C' OR flw.wStatus = 'S') AND flw.wOperateTranDtlRID = eDtl.RowID
			ORDER BY flw.wStartDt DESC))AS wFollowStaff,
		   ISNULL(wCapitalTempRemark, '') AS wCapitalTempRemark,
		   ISNULL(e.wRollingHKD,0) AS wTotRollingHKD, ISNULL(e.wWinLossHKD,0) AS wTotWinLossHKD, 
		   ISNULL(t.wTotRollingHKD_Comp,0) AS wTotRollingHKD_Comp, ISNULL(t.wTotWinLossHKD_Comp,0) AS wTotWinLossHKD_Comp, 
		   ----
		   ISNULL(e.wCompCommRate,0) AS wCompCommRate,		  
		   CONVERT(NUMERIC(18,4), ISNULL(t.wBFRollingTotal,0)) AS wBFRollingTotal, 
		   CONVERT(NUMERIC(18,4), ISNULL(t.wBFWinLossTotal,0)) AS wBFWinLossTotal, 
		   ----
		   ISNULL(t.wBFWinLossTotalHKD,0) AS wBFWinLossTotalHKD,
		   ISNULL(t.wBFWinLossTotalHKD_Comp,0) AS wBFWinLossTotalHKD_Comp,
		   ----
		   ISNULL(os.wRealWinLossHKD,0) AS wRealWinLossHKD_CustSettle,
		   CASE WHEN eDtl.wLastSectionNo = @pSectionNo THEN eDtl.wRemark ELSE otsd.wRemark END AS wRemark, eDtl.wCapitalTempSMSStr,eDtl.wSettleCurrCode,
		   eDtl.wUpdBy AS wUpdByRowID, '' AS wGameSiteName, @pSectionNo AS wSectionNo, @pTotSectionNo  AS wTotSectionNo, ISNULL(eDtl.wTotCapitalTempSMS,0) AS wTotCapitalTempSMS
		   -- wCapitalSMSStr, wCapitalSMS_HKDStr,wCapitalSMS_HKD_CompStr,  本金/本金港幣 /本金港幣 公司
		   --wOpenAmountSMSStr,wOpenAmountSMS_HKDStr,wOpenAmountSMS_HKD_CompStr，開工金額/開工金額港幣 /開工金額港幣公司
	FROM 
		eOperateTranDtl eDtl 
	INNER JOIN 
		eOperateTran e ON eDtl.wOperateTranRID =  e.RowId   
	LEFT JOIN 
		dbo.eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = eDtl.RowID AND otsd.wSectionNo = @pSectionNo AND otsd.wOperateCompRID NOT IN('99999')
	LEFT JOIN
		@sOperateSmsAmount t ON t.wOperateTranRID = eDtl.wOperateTranRID
	LEFT JOIN 
		eOperateTranSettle os ON os.wOperateTranRID = eDtl.wOperateTranRID AND os.wType = 'CUST'
	-- #26556 移到Mary 的db
	--LEFT JOIN
	--	mLookUp lu on lu.wCode = eDtl.wGameSite and lu.wType = 'OPERATESITE'
  	WHERE
		eDtl.RowID = @pOperateTranDtlRID 

	*/
	
END








GO
