SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSMSBPlayCustStatus]
(
	/*
		exec [dbo].[spqGetSMSBPLayCustStatus] 12
		exec [dbo].[spqGetSMSBPLayCustStatus] 242
		exec [dbo].[spqGetSMSBPLayCustStatus] 10335
		exec [dbo].[spqGetSMSBPLayCustStatus] 15584
	*/
	@pRowID AS			BIGINT		--- eOperateTranDtl RowID
)
AS
BEGIN
	SET NOCOUNT ON;
	--Create Table #OperateSmsAmount(
	declare @sBPLaySmsAmount table (
	    wBPLayTranRID bigint,
		wBFRollingTotal numeric(18,4) default 0,
		wBFWinLossTotal numeric(18,4) default 0,
		wBFWinLossTotalHKD numeric(18,4) default 0,
		wBFWinLossTotalHKD_Comp numeric(18,4) default 0,
		wTotRollingHKD_Comp numeric(18,4) default 0,
		wTotWinLossHKD_Comp numeric(18,4) default 0
	)
	
	declare @pBPLayTranRID bigint
	declare @pBPLayStatus nvarchar(5)
	declare @pSeqNo int

	select @pBPLayStatus = wStatusBPLay,@pSeqNo = wSeqNo from eBPLayTranDtl where RowId = @pRowID
	select @pBPLayTranRID = wBPLayTranRID from eBPLayTranDtl where RowId = @pRowID

	--print @pOperateTranRID 
	--print @pSeqNo		
	-------------------------------------------------------------------------------------------------------------
	--Get Diff Digit & Diff Base
	--DECLARE @sDiffDigit int = 0 , @sDiffBase int = 0
	--SELECT @sDiffDigit = wDiffDigit, @sDiffBase = wDiffBase FROM  fnGetBPlayDiffDigit ((SELECT top 1 wCompNo FROM eBPlayTranSettle WHERE wBPlayTranRID = @pBPLayTranRID GROUP BY wCompNo))


	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (include all agentCode)
	declare @cuAgentCodeIn varchar(14)
	declare @cuAgentName nvarchar(100)
	declare @cuRatio numeric(18,4), @cuParticipantName nvarchar(40), @cuParticipantType varchar(15), @cuAgentCode_Display nvarchar(30)
	declare @sAgentPortionStr nvarchar(300), @sPrevRatio numeric(18,4), @sCompCount int, @sRecCount int
	declare @sPrevAgentCodeIn varchar(14) --, @cuAgentKey nvarchar(18)
	---
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		Select tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, (wRatio + wShareRatio) AS  wRatio
		From eBPlayTranAgent tc 
			left join mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wBPLayTranRID = @pBPLayTranRID
		group by tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, wRatio , wShareRatio
		UNION ALL 
		Select '9999999999', '', '', '', '', 999999
		Order by wRatio, wCName	
			
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sAgentPortionStr = (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
			SET @sPrevRatio = @cuRatio
			SET @sCompCount = 1;
		END
		ELSE BEGIN	-- Process
			IF (@sPrevRatio !=@cuRatio) BEGIN
				SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN '- ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%' END) +
										(CASE WHEN @cuAgentCodeIn = '9999999999' THEN '' ELSE ', ' + 
												(CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END) END)
				SET @sPrevRatio = @cuRatio;
				SET @sCompCount = 1;
			END
			ELSE BEGIN
				SET @sAgentPortionStr = @sAgentPortionStr + ', ' + (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
				SET @sCompCount += 1;
			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------
    insert into @sBPLaySmsAmount
	     select eDtl.wBPLayTranRID, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wRolling END)) as wBFRollingTotal, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss END)) as wBFWinLossTotal, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss * 
						dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) END)
					) as wBFWinLossTotalHKD,
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss * 
						dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv) END)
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
		        eBPLayTranDtl eDtl 
		  WHERE
		        eDtl.wBPLayTranRID = isnull(@pBPLayTranRID,0) and eDtl.wSeqNo <= isnull(@pSeqNo,0) 
	   GROUP BY
	            eDtl.wBPLayTranRID
	--select * from @sBPLaySmsAmount
	---------------------------------------------
	
	--@pBPLayStatus 1 已確認, 5 已離場計數
	SELECT '' as wOperateCompany,
			( (CASE WHEN  @pBPLayStatus = '1' and @pSeqNo = 1 THEN  N'開場'  ELSE
		   (CASE WHEN  @pBPLayStatus = '5' and @pSeqNo = 1 THEN  N'離場'  ELSE
		   (CASE WHEN  @pBPLayStatus = '1' and @pSeqNo <> 1 THEN N'開場(續場)' ELSE N'離場(續場)' end ) end) end )) as wBPLayStatus,
		   eDtl.wStatusBPLay, eDtl.wSeqNo,
		   mg.wAgentCode_Display, mg.wCName as wAgentCName, e.wAgentCodeIn, 
		   --mg2.wAgentCode_Display as wIntroAgentCode_Display, mg2.wCName as wIntroAgentCName, e.wIntroducer as wIntroducerCodeIn,
		   isnull(e.wCustomerRID, 0) as wCustomerRID,
		   eDtl.wGameSite, mlup.wCName as wGameSiteName, eDtl.wTableName, isnull(e.wRefNo,'') as wRefNo, 
		   (CASE WHEN isnull(e.wCustomerRID,0) = 0 THEN e.wCustExtName ELSE cust.wCustCName END) as wCustCName,
		   ----
		   eDtl.wCapitalCurrCode as wCapitalCurrCode, m.wCName as wCapitalCurrCodeCName,
		   isnull(eDtl.wCapitalFxRate,0) as wCapitalFxRate, isnull(eDtl.wCapitalFxRateDiv,0) as wCapitalFxRateDiv,
		   eDtl.wCustCurrCode as wCustCurrCode, m2.wCName as wCustCurrCodeCName, 
		   isnull(eDtl.wCustFxRate,0) as wCustFxRate, isnull(eDtl.wCustFxRateDiv,0) as wCustFxRateDiv,
		   ----		   
		   isnull(eDtl.wCapitalToCompFxRate, 0) as wCapitalToCompFxRate, isnull(eDtl.wCapitalToCompFxRateDiv, 0) as wCapitalToCompFxRateDiv,
		   isnull(eDtl.wCustToCompFxRate, 0) as wCustToCompFxRate, isnull(eDtl.wCustToCompFxRateDiv, 0) as wCustToCompFxRateDiv,
		   ----
		   (CASE WHEN eDtl.wCapitalType = 'I' THEN 'IOU' WHEN eDtl.wCapitalType = 'S' THEN N'股本' WHEN eDtl.wCapitalType = 'CI' THEN N'公司U' ELSE N'現金' END) as wCapitalType,
		   isnull(eDtl.wCapital,0) as wCapital, isnull(eDtl.wRolling,0) as wRolling, isnull(eDtl.wWinLoss,0) + isnull(os.wCapitalTips,0) as wWinLoss, 
		   round(isnull(eDtl.wRolling,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wRollingHKD,
		   round(isnull(eDtl.wCapital,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wCapitalHKD,
		   round(isnull(eDtl.wWinLoss,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wWinLossHKD,	  
		   ----
		   (CASE WHEN (wCapitalFxRate <> wCapitalToCompFxRate) Or (wCustFxRate <> wCustToCompFxRate) Or
					  (wCapitalFxRateDiv <> wCapitalToCompFxRateDiv) Or (wCustFxRateDiv <> wCustToCompFxRateDiv) THEN 'Y' ELSE 'N' END) as wHaveExchangeDiff,
		   round(isnull(eDtl.wRolling,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv), 0) as wRollingHKD_Comp,
		   round(isnull(eDtl.wCapital,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv), 0) as wCapitalHKD_Comp,
		   round(isnull(eDtl.wWinLoss,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv), 0) as wWinLossHKD_Comp,	 
		   ----
		   isnull(eDtl.wAmount,0) as wAmount, @sAgentPortionStr as wAgentPortion, 
		   --isnull(eDtl.wMutiplyPercentage,0) as wMutiplyPercentage,
		   isnull(eDtl.wCommRate,0) as wCommRate, eDtl.wPlayType, 
		   isnull(eDtl.wOpenBalance,0) as wOpenBalance, isnull(eDtl.wOpenBalanceRemark,'') as wOpenBalanceRemark, isnull(eDtl.wCapitalTempSMS,0) as wCapitalTempSMS,
		   isnull(wGunterLogin, '') as wGunterLogin, isnull(wGunterPassword, '') as wGunterPassword, 
		   isnull(wExternalAgentCodeName,'') as wExternalAgentCodeName, isnull(wFollowStaff, '') as wFollowStaff, 
		   isnull(wCapitalTempRemark, '') as wCapitalTempRemark,
		   --isnull(e.wRollingHKD,0) as wTotRollingHKD, isnull(e.wWinLossHKD,0) as wTotWinLossHKD, 
		   isnull(e.wRolling,0) as wTotRollingHKD, isnull(e.wWinLoss,0) as wTotWinLossHKD, 
		   isnull(t.wTotRollingHKD_Comp,0) as wTotRollingHKD_Comp, isnull(t.wTotWinLossHKD_Comp,0) as wTotWinLossHKD_Comp, 
		   ----
		   --isnull(e.wCompCommRate,0) as wCompCommRate,
		   mlup2.wTitle as wType, u.wCName as wUpdBy, u.wUsrId as wUsrId,
		   convert(numeric(18,4), isnull(t.wBFRollingTotal,0)) as wBFRollingTotal, 
		   convert(numeric(18,4), isnull(t.wBFWinLossTotal,0)) as wBFWinLossTotal, 
		   ----
		   isnull(t.wBFWinLossTotalHKD,0) as wBFWinLossTotalHKD,
		   isnull(t.wBFWinLossTotalHKD_Comp,0) as wBFWinLossTotalHKD_Comp,
		   ----
		   isnull(os.wSettleRealWinLoss,0) as wRealWinLoss_CustSettle,
		   isnull(os_Comp.wSettleRealWinLoss,0) as wRealWinLoss_CompSettle,

		  -- CASE WHEN isnull(os_Agent.wSettleRealWinLoss,0) > 0 THEN 
				--ROUND(isnull(os_Agent.wSettleRealWinLoss,0),@sDiffDigit,1) 
			 -- WHEN (ROUND(isnull(os_Agent.wSettleRealWinLoss,0),@sDiffDigit,1) - isnull(os_Agent.wSettleRealWinLoss,0))  > 0 THEN 
				--isnull(os_Agent.wSettleRealWinLoss,0) - ABS(@sDiffBase - (ROUND(isnull(os_Agent.wSettleRealWinLoss,0),@sDiffDigit,1) - isnull(os_Agent.wSettleRealWinLoss,0)))
			 -- ELSE isnull(os_Agent.wSettleRealWinLoss,0) END AS wRealWinLoss_AgentSettle,

		  -- CASE WHEN isnull(os_Share.wSettleRealWinLoss,0) > 0 THEN 
				--ROUND(isnull(os_Share.wSettleRealWinLoss,0),@sDiffDigit,1) 
			 -- WHEN (ROUND(isnull(os_Share.wSettleRealWinLoss,0),@sDiffDigit,1) - isnull(os_Share.wSettleRealWinLoss,0))  > 0 THEN 
				--isnull(os_Share.wSettleRealWinLoss,0) - ABS(@sDiffBase - (ROUND(isnull(os_Share.wSettleRealWinLoss,0),@sDiffDigit,1) - isnull(os_Share.wSettleRealWinLoss,0)))
			 -- ELSE isnull(os_Share.wSettleRealWinLoss,0) END AS wRealWinLoss_ShareSettle,

		   (SELECT wAmount FROM fnGetDiffDigitAmt (os_Agent.wCapitalCurrCode,os_Agent.wSettleRealWinLoss)) AS wRealWinLoss_AgentSettle,
		   (SELECT wAmount FROM fnGetDiffDigitAmt (os_Share.wCapitalCurrCode,os_Share.wSettleRealWinLoss)) AS wRealWinLoss_ShareSettle,
		   eDtl.wRemark
	FROM 
		eBPLayTranDtl eDtl 
	INNER JOIN 
		eBPLayTran e on eDtl.wBPLayTranRID =  e.RowId    
	LEFT  JOIN
		mCurrency m on eDtl.wCapitalCurrCode = m.wCurrCode
	RIGHT  JOIN
		mCurrency m2 on eDtl.wCustCurrCode = m2.wCurrCode
	LEFT  JOIN
		mCustomer cust on e.wCustomerRID = cust.RowID
	LEFT JOIN
		mUsr u on eDtl.wUpdBy = u.RowID
	LEFT JOIN
		@sBPLaySmsAmount t on t.wBPLayTranRID = eDtl.wBPLayTranRID
	LEFT JOIN
		vwBPlaySite mlup on  CAST(mlup.wGameSite AS int) = eDtl.wGameSite
	LEFT JOIN
		mLookup mlup2 on mlup2.wType = 'PLAYTYPE' and mlup2.wCode = eDtl.wPlayType
	LEFT JOIN
		mAgent mg on eDtl.wAgentCodeIn = mg.wAgentCodeIn
	--LEFT JOIN
	--	mAgent mg2 on mg2.wAgentCodeIn = eDtl.wIntroducer
	Left Join 
		eBPLayTranSettle os on os.wBPLayTranRID = eDtl.wBPLayTranRID And os.wType = 'CUST'
	Left Join 
		eBPLayTranSettle os_Agent on os_Agent.wBPLayTranRID = eDtl.wBPLayTranRID And os_Agent.wType = 'COMP' AND os_Agent.wBPlayAgentCodeIn = e.wAgentCodeIn
	Left Join 
		eBPLayTranSettle os_Share on os_Share.wBPLayTranRID = eDtl.wBPLayTranRID And os_Share.wType = 'COMP' AND os_Share.wBPlayAgentCodeIn != e.wAgentCodeIn AND os_Share.wParticipantName != N'公司'
	Left Join 
		eBPLayTranSettle os_Comp on os_Comp.wBPLayTranRID = eDtl.wBPLayTranRID And os_Comp.wType = 'COMP' AND os_Comp.wBPlayAgentCodeIn != e.wAgentCodeIn AND os_Comp.wParticipantName = N'公司'
  	WHERE
		eDtl.RowID = @pRowID
	
END








GO
