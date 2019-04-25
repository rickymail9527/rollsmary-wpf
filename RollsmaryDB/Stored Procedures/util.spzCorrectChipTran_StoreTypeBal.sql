SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[spzCorrectChipTran_StoreTypeBal]
(
	/*
		** No Use now 20160811 (marco), having problem before, add 左一條負, 無左條正 ??
		-- Preview
		exec [util].[spzCorrectChipTran_StoreTypeBal] 'Y'
		-- Update
		exec [util].[spzCorrectChipTran_StoreTypeBal] 'N'
	*/
	@pPreview varchar(1) ='Y'
)
AS
BEGIN
	SET NOCOUNT ON
	Declare @sRecCount int, @sRID bigint, @sStartRID bigint
	Declare @sDate date, @sShift char(1)
	Declare @sNow DateTime2=getdate()
	Declare @sYearMth varchar(6)
	Select top 1 @sDate=wDate, @sShift=wShift From eCompShift Where wCompNo=10 And wComplete=0
	Set @sYearMth = (Select top 1 wYear+wMonth from mSettlePeriod Where wCompNo=10 And @sDate between wStartDate And wEndDate)
	------------------------------------------------------------------------			
	SELECT 
		b.wAgentCodeIn, b.wCompNo, b.wCageCodeIn, b.wCurrCode, b.wChip_Store, b.wChip_Win, 
		(CASE When b.wChip_Store+b.wChip_Win=0 THEN b.wChip_Store * -1  
				When b.wChip_Store<0 And abs(b.wChip_Store)-abs(b.wChip_Win)<=0 THEN b.wChip_Store *-1
				When b.wChip_Store>0 And abs(b.wChip_Store)-abs(b.wChip_Win)>=0 THEN b.wChip_Win 
				--When abs(wChip_Win)>abs(wChip_Store) THEN wChip_Store
			ELSE 0 END) as wChip_StoreAdj,
		(CASE When b.wChip_Store+b.wChip_Win=0 THEN wChip_Win * -1 
				When b.wChip_Store<0 And abs(b.wChip_Store)-abs(b.wChip_Win)<=0 THEN wChip_Store
				When b.wChip_Store>0 And abs(b.wChip_Store)-abs(b.wChip_Win)>=0 THEN wChip_Win * -1 
			ELSE 0 END) as wChip_WinAdj
		INTO #sTmpAdj 
		FROM mAgentBal b
			inner join mAgent a on a.wAgentCodeIn=b.wAgentCodeIn
		WHERE ((b.wChip_Store <0 And b.wChip_Win>=0) or (b.wChip_Store>=0 And b.wChip_Win < 0))
				and b.wstorecashchip>=0 And abs(b.wChip_Store+b.wChip_Win)>=0
				and a.wType!='STOREC'

	Select a.wAgentCodeIn, j.wCompNo, j.wCageCodeIn, a.wAgentCode_Display, a.wType, c.wCName, cg.wCName AS wCageName, j.wCurrCode, wChip_Store, wChip_Win, wChip_StoreAdj, wChip_WinAdj, a.wStoreNegative, a.wStoreNegativeAmt,
			@sDate as wDate, @sShift as wShift, @sNow as wNow, @sYearMth as wYearMth
	From #sTmpAdj j
		inner join mAgent a on a.wAgentCodeIn=j.wAgentCodeIn
		inner join mCompany c on c.wCompNo=j.wCompNo
		inner join mCage cg on cg.wCompNo=j.wCompNo AND cg.wCageCodeIn=j.wCageCodeIn
	Order by a.wSort1, a.wSort2, a.wSort3, a.wCompNo, a.wCageCodeIn, j.wCurrCode

	IF (@pPreview ='N' And (Select count(*) from #sTmpAdj)>0) BEGIN
		--select top 1000 wCustomerRid, wChipCode, wCurrCode, * from eChipTran where wType='B' and wTrantype='CS' order by wCurDateTime desc
				
		-------------------------------------------------------------------------------------
		BEGIN TRY
			BEGIN TRAN

			-- Adjust Win Store
			SELECT @sRecCount =  COUNT(*) FROM #sTmpAdj
			exec [spa].[GetRowID_Mut] 95, 'eChipTran', @sRecCount, @sRID output
			SET @sStartRID = @sRID - (@sRecCount)					
			-----
			INSERT INTO eChipTran (
				RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
				wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip, wStoreType, wType,
				wSysRemark, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN,
				wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
				wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType,
				wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken,
				wIsTransfer, wLocGrpTotAmt_Cash,  wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store,
				wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win
			)
			SELECT @sStartRID + (ROW_NUMBER() over (order by wAgentCodeIn)) as RowID, 
					a.wCompNo, cg.wCageCodeIn, @sDate, @sNow, @sShift, @sNow, '1', 'CS', a.wAgentCodeIn, '' as Depositor, '' as wRefNo,
					a.wCurrCode as wChipCode, a.wChip_WinAdj, 0,'WIN' as wStoreType,'B', N'存卡類 (更正)', N'存卡類 (更正)', 'O',null,0, 0, 
					ISNULL(msp.wPeriodCodeIn, CAST(a.wCompNo as varchar(2))+'_'+@sYearMth+'_00'), null, null, null, null, 1000000000, @sNow, 0,
					'N','N', null, 0, null, null, 0, null, a.wCurrCode, cu.wFxRate, null, null,  
					'N', 0,0,0,0,0,0,0
				FROM #sTmpAdj a
					LEFT JOIN mCage cg on cg.wCompNo=a.wCompNo AND cg.wCageCodeIn=a.wCageCodeIn
					LEFT JOIN mCurrencyPeriod cu on cu.wCurrCode=a.wCurrCode And cu.wToCurrCode='HKD'
							And cu.wType='DATE' and cu.wDate=@sDate
					LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = cg.wCompNo AND msp.wCageCodeIn = cg.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
				Order by a.wAgentCodeIn

			-------------------------------------------------------------------------------------
			-- Adjust Chip Store
			SELECT @sRecCount =  COUNT(*) FROM #sTmpAdj
			exec [spa].[GetRowID_Mut] 95, 'eChipTran', @sRecCount, @sRID output
			SET @sStartRID = @sRID - (@sRecCount)
			-------
			INSERT INTO eChipTran (
				RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
				wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip, wStoreType, wType,
				wSysRemark, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN,
				wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
				wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType,
				wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken,
				wIsTransfer, wLocGrpTotAmt_Cash,  wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store,
				wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win
			)
			SELECT @sStartRID + (ROW_NUMBER() over (order by wAgentCodeIn)) as RowID, 
					a.wCompNo, cg.wCageCodeIn, @sDate, dateadd(MILLISECOND,1,@sNow), @sShift, dateadd(MILLISECOND,1,@sNow), '1', 'CS', a.wAgentCodeIn, '' as Depositor, '' as wRefNo,
					a.wCurrCode as wChipCode, a.wChip_StoreAdj, 0,'STORE_C' as wStoreType,'B', N'存卡類 (更正)', N'存卡類 (更正)', 'O',null,0, 0, 
					ISNULL(msp.wPeriodCodeIn, CAST(a.wCompNo as varchar(2))+'_'+@sYearMth+'_00'), null, null, null, null, 1000000000, @sNow, 0,
					'N','N', null, 0, null, null, 0, null, a.wCurrCode, cu.wFxRate, null, null,  
					'N', 0,0,0,0,0,0,0			
				FROM #sTmpAdj a
					LEFT JOIN mCage cg on cg.wCompNo=a.wCompNo AND cg.wCageCodeIn=a.wCageCodeIn
					LEFT JOIN mCurrencyPeriod cu on cu.wCurrCode=a.wCurrCode And cu.wToCurrCode='HKD'
							And cu.wType='DATE' and cu.wDate=@sDate
					LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = cg.wCompNo AND msp.wCageCodeIn = cg.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
				Order by a.wAgentCodeIn			

			--Select *, (wchip_Store+wChip_StoreAdj),(wchip_Win+wChip_WinAdj) from #sTmpAdj
			----where (wchip_Store+wChip_StoreAdj) + (wchip_Win+wChip_WinAdj) <> (wChip_Store+wChip_Win)
			--Order by wAgentCodeIn

			--
			COMMIT
	
		END TRY
		----------------
		BEGIN CATCH
			DECLARE @error int, @message nvarchar(4000), @xstate int;
			SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
			
			IF @xstate = -1 BEGIN			
				ROLLBACK;
			END
		END CATCH

	END
	
	------------------------------------
	--- check
	Select a.wAgentCode_Display, a.wType, c.* from eChipTran c
		inner join mAgent a on a.wAgentCodeIn=c.wAgentCodeIn
		Where c.wDate=@sDate And c.wShift=@sShift --And wCurDateTime=@sNow
			And c.wSysRemark Like N'%(更正)%' Order by c.wCurDateTime desc

	------------------------------------
	IF OBJECT_ID('tempdb..#sTmpAdj') IS NOT NULL
		DROP TABLE #sTmpAdj



	------------------------------------
	/*
		SELECT * FROM magentbal 
		WHERE (wChip_Store < 0 OR wChip_Win < 0)
		AND wstorecashchip = 0

		---有結存
		SELECT * FROM magentbal 
		WHERE (wChip_Store < 0 OR wChip_Win < 0)
		AND wstorecashchip > 0

		exec [util].[RecalAgentBal] 'Y'
	*/

END
GO
