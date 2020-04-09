SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSMSOperateCustStatus]
(
	/*
		exec [dbo].[spqGetSMSOperateCustStatus] 68
		exec [dbo].[spqGetSMSOperateCustStatus] 185
		exec [dbo].[spqGetSMSOperateCustStatus] 173
	*/
	@pRowID AS			BIGINT		--- eOperateTranDtl RowID
)
AS
BEGIN
	SET NOCOUNT ON;
	--Create Table #OperateSmsAmount(
	declare @sOperateSmsAmount table (
	    wOperateTranRID bigint,
		wBFRollingTotal numeric(18,4) default 0,
		wBFWinLossTotal numeric(18,4) default 0,
		wBFWinLossTotalHKD numeric(18,4) default 0,
		wBFWinLossTotalHKD_Comp numeric(18,4) default 0,
		wTotRollingHKD_Comp numeric(18,4) default 0,
		wTotWinLossHKD_Comp numeric(18,4) default 0
	)
	
	declare @pOperateTranRID bigint
	declare @pOperateStatus varchar(5)
	declare @pSeqNo int

	select @pOperateStatus = wStatusOperate,@pSeqNo = wSeqNo from eOperateTranDtl where RowId = @pRowID
	select @pOperateTranRID = wOperateTranRID from eOperateTranDtl where RowId = @pRowID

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
		Select tc.wOperateCompRID, c.wCName, wRatio from eOperateTranComp tc 
			Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
		Where tc.wOperateTranRID = @pOperateTranRID And c.wStatus='O'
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
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------
    insert into @sOperateSmsAmount
	     select eDtl.wOperateTranRID, 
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
		        eOperateTranDtl eDtl 
		  WHERE
		        eDtl.wOperateTranRID = isnull(@pOperateTranRID,0) and eDtl.wSeqNo <= isnull(@pSeqNo,0) 
	   GROUP BY
	            eDtl.wOperateTranRID
	--select * from #OperateSmsAmount
	---------------------------------------------
	
	--@pOperateStatus 1 已確認, 5 已離場計數
	SELECT N'營運' as wOperateCompany,
			( (CASE WHEN  @pOperateStatus = '1' and @pSeqNo = 1 THEN  N'開場'  ELSE
		   (CASE WHEN  @pOperateStatus = '5' and @pSeqNo = 1 THEN  N'離場'  ELSE
		   (CASE WHEN  @pOperateStatus = '1' and @pSeqNo <> 1 THEN N'開場(續場)' ELSE N'離場(續場)' end ) end) end )) as wOperateStatus,
		   eDtl.wStatusOperate, eDtl.wSeqNo,
		   mg.wAgentCode_Display, mg.wCName as wAgentCName, e.wAgentCodeIn, 
		   mg2.wAgentCode_Display as wIntroAgentCode_Display, mg2.wCName as wIntroAgentCName, e.wIntroducer as wIntroducerCodeIn,
		   isnull(e.wCustomerRID,'') as wCustomerRID,
		   eDtl.wGameSite, mlup.wTitle as wGameSiteName, eDtl.wTableName, isnull(e.wRefNo,'') as wRefNo, cust.wCustCName,
		   ----
		   eDtl.wCapitalCurrCode as wCapitalCurrCode, m.wCName as wCapitalCurrCodeCName,
		   isnull(eDtl.wCapitalFxRate,0) as wCapitalFxRate, isnull(eDtl.wCapitalFxRateDiv,0) as wCapitalFxRateDiv,
		   eDtl.wCustCurrCode as wCustCurrCode, m2.wCName as wCustCurrCodeCName, 
		   isnull(eDtl.wCustFxRate,0) as wCustFxRate, isnull(eDtl.wCustFxRateDiv,0) as wCustFxRateDiv,
		   ----		   
		   isnull(eDtl.wCapitalToCompFxRate, 0) as wCapitalToCompFxRate, isnull(eDtl.wCapitalToCompFxRateDiv, 0) as wCapitalToCompFxRateDiv,
		   isnull(eDtl.wCustToCompFxRate, 0) as wCustToCompFxRate, isnull(eDtl.wCustToCompFxRateDiv, 0) as wCustToCompFxRateDiv,
		   ----
		   isnull(eDtl.wCapital,0) as wCapital, wOnTableCapitalAmt = ISNULL(eDtl.wOnTableCapitalAmt, 0), isnull(eDtl.wRolling,0) as wRolling, isnull(eDtl.wWinLoss,0) as wWinLoss, 
		   round(isnull(eDtl.wRolling,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wRollingHKD,
		   round(isnull(eDtl.wCapital,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wCapitalHKD,
		   round(isnull(eDtl.wOnTableCapitalAmt,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wOnTableCapitalAmtHKD,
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
		   isnull(eDtl.wAmount,0) as wAmount, @pCompPortionStr as wCompPortion, 
		   isnull(eDtl.wMutiplyPercentage,0) as wMutiplyPercentage, isnull(eDtl.wCommRate,0) as wCommRate, eDtl.wPlayType, 
		   isnull(eDtl.wOpenBalance,0) as wOpenBalance, isnull(eDtl.wOpenBalanceRemark,'') as wOpenBalanceRemark, isnull(eDtl.wCapitalTempSMS,0) as wCapitalTempSMS,
		   isnull(wGunterLogin, '') as wGunterLogin, isnull(wGunterPassword, '') as wGunterPassword, 
		   isnull(wExternalAgentCodeName,'') as wExternalAgentCodeName, isnull(wFollowStaff, '') as wFollowStaff, 
		   isnull(wCapitalTempRemark, '') as wCapitalTempRemark,
		   isnull(e.wRollingHKD,0) as wTotRollingHKD, isnull(e.wWinLossHKD,0) as wTotWinLossHKD, 
		   isnull(t.wTotRollingHKD_Comp,0) as wTotRollingHKD_Comp, isnull(t.wTotWinLossHKD_Comp,0) as wTotWinLossHKD_Comp, 
		   ----
		   isnull(e.wCompCommRate,0) as wCompCommRate,
		   mlup2.wTitle as wType, u.wCName as wUpdBy, u.wUsrId as wUsrId,
		   convert(numeric(18,4), isnull(t.wBFRollingTotal,0)) as wBFRollingTotal, 
		   convert(numeric(18,4), isnull(t.wBFWinLossTotal,0)) as wBFWinLossTotal, 
		   ----
		   isnull(t.wBFWinLossTotalHKD,0) as wBFWinLossTotalHKD,
		   isnull(t.wBFWinLossTotalHKD_Comp,0) as wBFWinLossTotalHKD_Comp,
		   ----
		   isnull(os.wRealWinLossHKD,0) as wRealWinLossHKD_CustSettle,
		   eDtl.wRemark, eDtl.wCapitalTempSMSStr,eDtl.wSettleCurrCode
	FROM 
		eOperateTranDtl eDtl 
	INNER JOIN 
		eOperateTran e on eDtl.wOperateTranRID =  e.RowId    
	LEFT  JOIN
		mCurrency m on eDtl.wCapitalCurrCode = m.wCurrCode
	RIGHT  JOIN
		mCurrency m2 on eDtl.wCustCurrCode = m2.wCurrCode
	LEFT  JOIN
		mCustomer cust on e.wCustomerRID = cust.RowID
	LEFT JOIN
		mUsr u on eDtl.wUpdBy = u.RowID
	LEFT JOIN
		@sOperateSmsAmount t on t.wOperateTranRID = eDtl.wOperateTranRID
	LEFT JOIN
		mLookup mlup on mlup.wType = 'OPERATESITE' and mlup.wCode = eDtl.wGameSite
	LEFT JOIN
		mLookup mlup2 on mlup2.wType = 'PLAYTYPE' and mlup2.wCode = eDtl.wPlayType
	LEFT JOIN
		mAgent mg on eDtl.wAgentCodeIn = mg.wAgentCodeIn
	LEFT JOIN
		mAgent mg2 on mg2.wAgentCodeIn = eDtl.wIntroducer
	Left Join 
		eOperateTranSettle os on os.wOperateTranRID = eDtl.wOperateTranRID And os.wType = 'CUST'
  	WHERE
		eDtl.RowID = @pRowID
	
END




GO
