SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
------------------------------------------------------------------------------------------------------------------------
-- Procedure Name: [spa].[eRollTranRecordUpdate]
-- Date : August 21, 2012
------------------------------------------------------------------------------------------------------------------------
--REGION Data Manipulation
CREATE PROCEDURE [spa].[eRollTranRecordUpdate]
	@pSessionInfo nvarchar(255),
    @pRtnCode int =-1 output,
	@pErrMessage nvarchar(2000) output,
	@pRowCompNo int,
	@eRollTranUpdateTT dbo.eRollTranUpdate_TT READONLY
	
	/*
		Remark: #1 - 2017-07-20 - 現時Agent做任何轉碼時都會Gen佣金設定 (新SP: [spa].[SetSettleItemSetGenerate])
				#2 - 2018-06-04 - spa.SetSettleItemSetGenerate 搬入去eQueProcs
		2020-04-10 OP#29498, 佣金設定改用貨幣作設定不用按每個CHIPSET 設一次
	*/
AS 
SET XACT_ABORT, NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL Repeatable Read 
	
BEGIN TRY
	declare @vProc nvarchar(50) = 'spa.eRollTranRecordUpdate'
    declare @vKey bigint, @vCheck int, @vNow datetime = getdate()
    declare @vAllowCreate int, @vAllowRead int, @vAllowUpdate int, @vAllowDelete int, @wRecordState int
	declare @vToken varchar(50), @vServerId varchar(50), @vSessionUserId int, @vSessionTime datetime, @vSessionCulture varchar(10)	
    declare @key int, @vCount int
    declare @keyList table (wKeyCol bigint)
    declare @RowID bigint,
			@wCompNo int,
			@wCageCodeIn varchar(14),
			@wTranNo varchar(14),
			@wSeqNo int,
			@wDate datetime,
			@wShift varchar(1),
			@wRollDateTime datetime2,
			@wRolling NUMERIC(22, 4),
			@wDailyBal NUMERIC(22, 4),
			@wMthBal NUMERIC(22, 4),
			@wRemark nvarchar(100),
			@wSetType varchar(5),
			@wUpdBy bigint,
			@wUpdDt datetime2,
			@wRollInputCash NUMERIC(22, 4),
			@wRollInputCapital NUMERIC(22, 4) ,
			@wRollInputIOU NUMERIC(22, 4) ,
			@wRollInputCIOU NUMERIC(22, 4),
			@wIOURefNo varchar(15),
			@wAuthBy bigint,
			@wIsMthInterestRoll char(1),
			@wIsLocalCapital char(1),
			@wCustType char(1),
			@wCurrCode varchar(3),
			@wChipCode varchar(10),
			@wFxRate NUMERIC(18,4),
			@wFxRateChip NUMERIC(12, 6),
			@wPeriodCodeIn varchar(14),
			@wPlayType varchar(5),
			@wStatus varchar(2),
			@wStatus_Place varchar(2), 
			@wShowType varchar(3)

    declare @sRollTranRowNo bigint, @sRollTranRolling NUMERIC(22, 4), @sRollTranDtlRowNo bigint, @sLastRollTranDtlRowNo bigint, @sRollTranDtlRatioRowNo bigint
	declare @sTotalCash NUMERIC(22, 4), @sTotalCapital NUMERIC(22, 4), @sTotalIOU NUMERIC(22, 4), @sTotalCIOU NUMERIC(22, 4), @sTotalAll NUMERIC(22, 4)
	declare @sRollRatioCash NUMERIC(22, 4), @sRollRatioCapital NUMERIC(22, 4), @sRollRatioIOU NUMERIC(22, 4), @sRollRatioCIOU NUMERIC(22, 4), @sRowRollTotal NUMERIC(22, 4)
	declare @sLastCashRatio NUMERIC(22, 4), @sLastCapitalRatio NUMERIC(22, 4), @sLastIOURatio NUMERIC(22, 4), @sLastCIOURatio NUMERIC(22, 4)

	declare @wRollTranRolling NUMERIC(22, 4), @wAgentCodeIn varchar(14), @wCardCode nvarchar(5)

	declare @sOldRolling NUMERIC(22, 4), @sPeriodCodeIn varchar(14), @sRollingKeyChange NUMERIC(22, 4), @sRollingSeq int

	declare @wCashAmt NUMERIC(22, 4), @wCapitalAmt NUMERIC(22, 4), @wIOUAmt NUMERIC(22, 4), @wCIOUAmt NUMERIC(22, 4),
			@wCashRatioAmt NUMERIC(22, 4), @wCapitalRatioAmt NUMERIC(22, 4), @wIOURatioAmt NUMERIC(22, 4),	@wCIOURatioAmt NUMERIC(22, 4),
			@wCashRatio NUMERIC(22, 4), @wCapitalRatio NUMERIC(22, 4), @wIOURatio NUMERIC(22, 4), @wCIOURatio NUMERIC(22, 4)

   	declare vRecCursor CURSOR LOCAL FAST_FORWARD for 
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, 
			isnull(wRolling,0), wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, 
			isnull(wRollInputCash,0), isnull(wRollInputCapital,0), isnull(wRollInputIOU,0), isnull(wRollInputCIOU,0), wIOURefNo, wAuthBy,
			wRecordState, wIsMthInterestRoll, wIsLocalCapital, wCustType, wCurrCode, wChipCode, wFxRate, wFxRateChip, wPeriodCodeIn, wPlayType, wStatus, wStatus_Place
		from @eRollTranUpdateTT Order by wRecordNum;
    
    open vRecCursor
    fetch next from vRecCursor into @RowID,@wCompNo,@wCageCodeIn,@wTranNo,@wSeqNo,@wDate,@wShift,@wRollDateTime,
		@wRolling,@wDailyBal,@wMthBal,@wRemark,@wSetType,@wUpdBy,@wUpdDt,
		@wRollInputCash, @wRollInputCapital, @wRollInputIOU, @wRollInputCIOU, @wIOURefNo, @wAuthBy,
		@wRecordState, @wIsMthInterestRoll, @wIsLocalCapital, @wCustType, @wCurrCode, @wChipCode, @wFxRate, @wFxRateChip, @wPeriodCodeIn, @wPlayType, @wStatus, @wStatus_Place
	close vRecCursor
	deallocate vRecCursor

	Declare @sYearMth varchar(6)
	SELECT @sYearMth = dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N');
	SET @wFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@wCurrCode, 'HKD', @sYearMth, '', '')), 0)
    SELECT @wFxRateChip = wFxRate FROM mChipCurrencyPeriod WHERE wChipCode = @wChipCode AND wToCurrCode = @wCurrCode

    begin transaction
    
		set @sRollTranDtlRowNo = @RowID
		set @sPeriodCodeIn = null 

		select @sPeriodCodeIn = wPeriodCodeIn, @wRollDateTime = wRollDateTime, @wTranNo=wTranNo, @wDate=wDate, @wSetType=wSetType, 
				@sOldRolling = wRolling, @sRollingSeq = wSeqNo
			from eRollTranDtl where RowID = @sRollTranDtlRowNo 
			
		if @sPeriodCodeIn is null or @wTranNo is null begin
			set @pErrMessage = 'eRollTranDtl not found'
			raiserror (@pErrMessage, 11, 1)
		end

		select @wAgentCodeIn = wAgentCodeIn, @wCardCode = wCardCode, @wCompNo = wCompNo, @wShowType = isnull(wShowType,'')
			from eRollTran where wTranNo = @wTranNo 
					
		--- manila compno Rolling checking
		IF (Select count(*) from dbo.fnGetCompRollMode() Where wCompNo = @wCompNo AND wAllSelectMode='1') > 0 BEGIN
			IF (Select count(*) from vwManilaRollCombo vmrc LEFT JOIN dbo.mCompany mc ON vmrc.wLocationGrp = mc.wLocationGrp WHERE mc.wCompNo = @wCompNo
					AND vmrc.wPlayType=isnull(@wPlayType,'') And vmrc.wChipCode=@wChipCode And vmrc.wCurrCode=@wCurrCode And vmrc.wShowType=isnull(@wShowType,'')) =0 BEGIN
				set @pErrMessage = N'轉碼組合不存在 (' + @wAgentCodeIn +','+ isnull(@wPlayType,'') +','+ @wChipCode +','+ @wCurrCode +','+ isnull(@wShowType,'') +')'				
				raiserror (@pErrMessage, 11, 1)
			END
		END

		--set @sOldRolling = (select wRolling from eRollTranDtl where RowID = @sRollTranDtlRowNo )
		set @sRollingKeyChange = 0

		if @wSetType = 'KEY' begin
			update eRollTranDtlRatio set wRollInput = @wRollInputCash where wReferRID = @sRollTranDtlRowNo and wRollTypeCode='C'
			update eRollTranDtlRatio set wRollInput = @wRollInputCapital where wReferRID = @sRollTranDtlRowNo and wRollTypeCode='S'
			update eRollTranDtlRatio set wRollInput = @wRollInputIOU where wReferRID = @sRollTranDtlRowNo and wRollTypeCode='I'
			update eRollTranDtlRatio set wRollInput = @wRollInputCIOU where wReferRID = @sRollTranDtlRowNo and wRollTypeCode='CI'

			set @wRolling = @wRollInputCash + @wRollInputCapital + @wRollInputIOU + @wRollInputCIOU 
			set @sRollingKeyChange = @wRolling - @sOldRolling 
		end -- end of 加彩
		
		update eRollTran 
			set wRolling += @wRolling - @sOldRolling, 
				wRollingKey += @sRollingKeyChange,
				wUpdBy = @wUpdBy,
				wUpdDt = @wUpdDt,
				wCustType = @wCustType,
				wCurrCode = @wCurrCode,
				wChipCode = @wChipCode,
				wFxRate = @wFxRate,
				wPlayType = @wPlayType,
				wStatus = @wStatus,
				wOutDateTime = case when @wStatus = 'O' then null else (case when wOutDateTime is not null then wOutDateTime else GetDate() end) end,
				wStatus_Place = case when @wStatus_Place = 'O' then null else @wStatus_Place end
			where wTranNo = @wTranNo 

		update eRollTranDtl 
			set wDailyBal += @wRolling - @sOldRolling,
				wMthBal += @wRolling - @sOldRolling,
				wCageDailyBal += @wRolling - @sOldRolling,
				wCageMthBal += @wRolling - @sOldRolling,
				wRollTranBal += @wRolling - @sOldRolling,
				wRolling = @wRolling,
				wRemark = @wRemark,
				wIOURefNo = @wIOURefNo,
				wUpdBy = @wUpdBy,
				wUpdDt = @wUpdDt,
				wAuthBy = @wAuthBy,
				wIsMthInterestRoll = @wIsMthInterestRoll,
				wIsLocalCapital = @wIsLocalCapital				
			where RowID = @sRollTranDtlRowNo 

/*
		-- SetRollTran ----------------------------------------------------------------------------
		SELECT * INTO #sUpdRollTran FROM eRollTran WHERE wTranNo = @wTranNo
		UPDATE #sUpdRollTran
			SET wRolling += @wRolling - @sOldRolling, 
				wRollingKey += @sRollingKeyChange,
				wUpdBy = @wUpdBy,
				wUpdDt = @wUpdDt,
				wCustType = @wCustType,
				wCurrCode = @wCurrCode,
				wChipCode = @wChipCode,
				wFxRate = @wFxRate,
				wPlayType = @wPlayType,
				wStatus = @wStatus,
				wOutDateTime = case when @wStatus = 'O' then null else (case when wOutDateTime is not null then wOutDateTime else GetDate() end) end,
				wStatus_Place = case when @wStatus_Place = 'O' then null else @wStatus_Place END
		
		DECLARE
			@sXMLRollTran XML
			
		SET @sXMLRollTran = (SELECT * FROM #sUpdRollTran FOR XML RAW('Record'), ROOT('DataSet')) 
		EXEC spa.SetRollTran 
			@pXML = @sXMLRollTran, -- xml
		    @pActionType = 'U', -- char(1)
		    @pMainCompNo = @pRowCompNo, -- int
		    @pNonceToken = '', -- varchar(64)
		    @pRtnTable = 'N', -- char(1)
		    @pRtnRowID = 0, -- bigint
		    @pErrCode = 0, -- int
		    @pErrMsg = N'' -- nvarchar(200)
		-- END SetRollTran ----------------------------------------------------------------------------
		-- SetRollTranDtl ----------------------------------------------------------------------------
  		SELECT * INTO #sUpdRollTranDtl FROM eRollTranDtl WHERE RowID = @sRollTranDtlRowNo 
		update #sUpdRollTranDtl 
			set wDailyBal += @wRolling - @sOldRolling,
				wMthBal += @wRolling - @sOldRolling,
				wCageDailyBal += @wRolling - @sOldRolling,
				wCageMthBal += @wRolling - @sOldRolling,
				wRollTranBal += @wRolling - @sOldRolling,
				wRolling = @wRolling,
				wRemark = @wRemark,
				wIOURefNo = @wIOURefNo,
				wUpdBy = @wUpdBy,
				wUpdDt = @wUpdDt,
				wAuthBy = @wAuthBy,
				wIsMthInterestRoll = @wIsMthInterestRoll,
				wIsLocalCapital = @wIsLocalCapital
		DECLARE
			@sXMLRollTranDtl XML
			
		SET @sXMLRollTranDtl = (SELECT * FROM #sUpdRollTranDtl FOR XML RAW('Record'), ROOT('DataSet')) 
		EXEC spa.SetRollTranDtl 
			@pXML = @sXMLRollTranDtl, -- xml
		    @pActionType = 'U', -- char(1)
		    @pMainCompNo = @pRowCompNo, -- int
		    @pNonceToken = '', -- varchar(64)
		    @pRtnTable = 'N', -- char(1)
		    @pRtnRowID = 0, -- bigint
		    @pErrCode = 0, -- int
		    @pErrMsg = N'' -- nvarchar(200)
		-- END SetRollTranDtl ----------------------------------------------------------------------------
*/
		-- if is 加彩 (KEY) type, update @wIsMthInterestRoll, @wIsLocalCapital before next 加彩
		Declare @sNextSeqNo_withKey int
		IF @wSetType = 'KEY' BEGIN
			SET @sNextSeqNo_withKey = isnull((Select min(wSeqNo) from eRollTranDtl where wTranNo=@wTranNo And wSeqNo >@sRollingSeq And wSetType='KEY'), 999)
			Update r Set wIsMthInterestRoll = @wIsMthInterestRoll, wIsLocalCapital = @wIsLocalCapital
				  From eRollTranDtl r Where wTranNo=@wTranNo And wSeqNo >= @sRollingSeq And wSeqNo < @sNextSeqNo_withKey			
		END

		-- For update CurrCode, Rate in eCustWinLossTran
		update eCustWinLossTran
			set wCurrCode = @wCurrCode,
				wFxRate = @wFxRate,
				wPlayType = @wPlayType
			where wRollTranNo = @wTranNo

		-- For update CurrCode, Rate and reCal RollingHKD
		update eRollTranDtl 
			set wUpdBy = @wUpdBy,
				wUpdDt = @wUpdDt,
				wAuthBy = @wAuthBy,				
				wCurrCode = @wCurrCode,
				wFxRate = @wFxRate,
				wFxRateChip = @wFxRateChip,
				wRollingHKD = wRolling * @wFxRateChip * @wFxRate
			where wTranNo = @wTranNo 
					
		-- update all affect RollTranDtl records for wRollDateTime > @wRollDateTime 

		update eRollTranDtl 
			set wRollTranBal += @wRolling - @sOldRolling
			where wTranNo = @wTranNo and wRollDateTime > @wRollDateTime 

		update eRollTranDtl 
			set wDailyBal += @wRolling - @sOldRolling
			from eRollTranDtl rd inner join eRollTran rt on rd.wTranNo = rt.wTranNo 
			where 
				rt.wAgentCodeIn=@wAgentCodeIn
			and rt.wCardCode = @wCardCode and rd.wDate = @wDate and rd.wRollDateTime > @wRollDateTime 

		update eRollTranDtl 
			set wMthBal += @wRolling - @sOldRolling,
				wUpdBy = @wUpdBy,
				wUpdDt = @wUpdDt 
			from eRollTranDtl rd inner join eRollTran rt on rd.wTranNo = rt.wTranNo 
			where 
				rt.wAgentCodeIn=@wAgentCodeIn
			and rt.wCardCode = @wCardCode 
			--AND dbo.fnGetPeriodCodeInYearMth(rd.wPeriodCodeIn, 'N' ,'N') = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn,'N','N') 
			AND rd.wYear + rd.wMonth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn,'N','N') 
			AND rd.wRollDateTime > @wRollDateTime
			
		update eRollTranDtl 
			set wCageDailyBal += @wRolling - @sOldRolling
			from eRollTranDtl rd inner join eRollTran rt on rd.wTranNo = rt.wTranNo 
			where 
				rt.wAgentCodeIn=@wAgentCodeIn and rd.wCompNo = @wCompNo 
			and rt.wCardCode = @wCardCode and rd.wDate = @wDate and rd.wRollDateTime > @wRollDateTime 

		update eRollTranDtl 
			set wCageMthBal += @wRolling - @sOldRolling,
				wUpdBy = @wUpdBy,
				wUpdDt = @wUpdDt 
			from eRollTranDtl rd inner join eRollTran rt on rd.wTranNo = rt.wTranNo 
			where 
				rt.wAgentCodeIn=@wAgentCodeIn and rd.wCompNo = @wCompNo 
			and rt.wCardCode = @wCardCode 
			--AND dbo.fnGetPeriodCodeInYearMth(rd.wPeriodCodeIn, 'N', 'N') = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn,'N','N') 
			AND rd.wYear + rd.wMonth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn,'N','N') 
			AND rd.wRollDateTime > @wRollDateTime  
				
		-- loop to recalc all records eRollTranDtlRatio where wRollDateTime >= @wRollDateTime 

		declare @cRowId bigint, @cSetType varchar(5), @cRolling float, @cRollDateTime datetime
		declare cuRollTranDtl cursor for
			select RowId, wSetType, wRolling, wRollDateTime from eRollTranDtl 
				where wTranNo = @wTranNo and wRollDateTime >= @wRollDateTime 
				order by wRollDateTime 

		open cuRollTranDtl
		fetch next from cuRollTranDtl INTO @cRowId, @cSetType, @cRolling, @cRollDateTime
		while @@FETCH_STATUS = 0 begin 

			select @wCashAmt=wRollInput, @wCashRatioAmt=wRollRatio, @wCashRatio=wRatio
				from eRollTranDtlRatio where wReferRID = @cRowId and wRollTypeCode = 'C'

			select @wCapitalAmt=wRollInput, @wCapitalRatioAmt=wRollRatio, @wCapitalRatio=wRatio
				from eRollTranDtlRatio where wReferRID = @cRowId and wRollTypeCode = 'S'

			select @wIOUAmt=wRollInput, @wIOURatioAmt=wRollRatio, @wIOURatio=wRatio
				from eRollTranDtlRatio where wReferRID = @cRowId and wRollTypeCode = 'I'

			select @wCIOUAmt=wRollInput, @wCIOURatioAmt=wRollRatio, @wCIOURatio=wRatio
				from eRollTranDtlRatio where wReferRID = @cRowId and wRollTypeCode = 'CI'

			-- Handle case of 加彩

			if @cSetType = 'KEY' begin

				-- New ratio rule, remove this case
				-- New $$ but only marker, assure the client lose everything and so pure 100% marker rate
				--if @wCashAmt = 0 and @wCapitalAmt = 0 and (@wIOUAmt + @wCIOUAmt) > 0 begin
				--	set @wCashRatio = 0
				--	set @wCapitalRatio = 0
				--	set @wIOURatio = round((@wIOUAmt / (@wIOUAmt + @wCIOUAmt)),2)
				--	set @wCIOURatio = 1 - @wIOURatio
				--end
				--else begin

					set @sTotalCash = 0; set @sTotalCapital = 0; set @sTotalIOU=0; set @sTotalCIOU=0;

					select @sTotalCash = isnull(sum(case when rr.wRollTypeCode='C' then rr.wRollInput else 0 end),0) ,
							@sTotalCapital = isnull(sum(case when rr.wRollTypeCode='S' then rr.wRollInput else 0 end),0) ,
							@sTotalIOU = isnull(sum(case when rr.wRollTypeCode='I' then rr.wRollInput else 0 end),0) ,
							@sTotalCIOU  = isnull(sum(case when rr.wRollTypeCode='CI' then rr.wRollInput else 0 end),0)
					from eRollTranDtl rd inner join eRollTranDtlRatio rr on rd.RowID=rr.wReferRID 
						where rd.wTranNo =@wTranNo and rd.wSetType='KEY' and rd.wRollDateTime <= @cRollDateTime 

					--select @sTotalCash as sTotalCash, @sTotalCapital, @sTotalIOU, @sTotalCIOU, @wTranNo as wTranNo

					--set @sTotalCash = isnull(@sTotalCash,0) + @wCashAmt 
					--set @sTotalCapital = ISNULL(@sTotalCapital,0) + @wCapitalAmt 
					--set @sTotalIOU = isnull(@sTotalIOU,0) + @wIOUAmt 
					--set @sTotalCIOU = isnull(@sTotalCIOU,0) + @wCIOUAmt 
					set @sTotalAll = @sTotalCash + @sTotalCapital + @sTotalIOU + @sTotalCIOU 
				
					if round(@sTotalAll,6) = 0 begin
						set @sRowRollTotal = abs(@wCashAmt) + abs(@wCapitalAmt) + abs(@wIOUAmt) + abs(@wCIOUAmt)
						if round(@sRowRollTotal,6) = 0 begin
							set @wCashRatio = 0
							set @wCapitalRatio = 0
							set @wIOURatio = 0
							set @wCIOURatio = 0
						end
						else begin
							set @wCashRatio = abs(@wCashAmt) / @sRowRollTotal 
							set @wCapitalRatio = abs(@wCapitalAmt) / @sRowRollTotal 
							set @wIOURatio = abs(@wIOUAmt) / @sRowRollTotal 
							set @wCIOURatio = abs(@wCIOUAmt) / @sRowRollTotal 					
						end
					end
					else BEGIN
						set @wCashRatio = round((@sTotalCash / @sTotalAll), 2)
						set @wCapitalRatio = round((@sTotalCapital / @sTotalAll), 2)
						set @wIOURatio = round((@sTotalIOU / @sTotalAll), 2)
						set @wCIOURatio = round((@sTotalCIOU / @sTotalAll), 2)
					end
					-- double check the sum of ratio is 100%
					-- if not balance, allocate more to IOU to pay less commission to agent
					if round(@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio, 2) > 1 begin
						if @wCashRatio > 0.1 begin
							set @wCashRatio = 1 - ( @wCapitalRatio + @wIOURatio + @wCIOURatio)
						end
						else if @wCapitalRatio > 0.1 begin
							set @wCapitalRatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio)
						end
						else if @wIOURatio > 0.1 begin
							set @wIOURatio = 1 - (@wCashRatio + @wCapitalRatio +  @wCIOURatio)
						end
						else if @wCIOURatio > 0.1 begin
							set @wCIOURatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio )
						end
					end
					else if round(@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio, 2) < 1 begin
						if @wIOURatio > 0.1 begin
							set @wIOURatio = 1 - (@wCashRatio + @wCapitalRatio +  @wCIOURatio)
						end
						else if @wCIOURatio > 0.1 begin
							set @wCIOURatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio )
						end
						else if @wCashRatio > 0.1 begin
							set @wCashRatio = 1 - ( @wCapitalRatio + @wIOURatio + @wCIOURatio)
						end
						else if @wCapitalRatio > 0.1 begin
							set @wCapitalRatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio)
						end
					end

				--end
				--set @sRowRollTotal = @wCashAmt + @wCapitalAmt + @wIOUAmt + @wCIOUAmt 

				set @sRollRatioCash = round(@cRolling * @wCashRatio , -4)
				set @sRollRatioCapital = round(@cRolling * @wCapitalRatio , -4)
				set @sRollRatioIOU = round(@cRolling * @wIOURatio , -4)
				set @sRollRatioCIOU = round(@cRolling * @wCIOURatio , -4)
			end -- end of setType = 'Key'

			-- setType <> 'Key'
			-- Normal type : don't have to calc new ratio, just follow the previous one
			else begin 
				set @sLastRollTranDtlRowNo = (
					select Max(RowId) from eRollTranDtl 
						where wTranNo = @wTranNo and wSetType = 'KEY' and wRollDateTime<@cRollDateTime )

				-- use the last Tran Ratio
				set @wCashRatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='C')
				set @wCapitalRatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='S')
				set @wIOURatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='I')
				set @wCIOURatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='CI')

				set @sRollRatioCash = round(@cRolling * @wCashRatio , -4)
				set @sRollRatioCapital = round(@cRolling * @wCapitalRatio, -4)
				set @sRollRatioIOU = round(@cRolling * @wIOURatio, -4)
				set @sRollRatioCIOU = round(@cRolling * @wCIOURatio, -4)
			end
			--select @sRollRatioCash, @sRollRatioCapital, @sRollRatioIOU, @sRollRatioCIOU, @cRolling 
			--select @wCashRatio, @wCapitalRatio, @wIOURatio, @wCIOURatio 
			--select * from @eRollTranRecordTT 

			-- double check ratio amount
			-- if not balance, allocate more to IOU to pay less commission to agent
			if round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU - @cRolling, 0) > 0 begin
				if @wCashRatio > 0.1 begin
					set @sRollRatioCash = @cRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
				end
				else if @wCapitalRatio > 0.1 begin
					set @sRollRatioCapital = @cRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU)
				end
				else if @wIOURatio > 0.1 begin
					set @sRollRatioIOU = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU)
				end
				else if @wCIOURatio > 0.1 begin
					set @sRollRatioCIOU = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU)
				end
			end
			else if round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU - @cRolling, 0) < 0 begin
				if @wIOURatio > 0.1 begin
					set @sRollRatioIOU = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU)
				end
				else if @wCIOURatio > 0.1 begin
					set @sRollRatioCIOU = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU)
				end
				else if @wCashRatio > 0.1 begin
					set @sRollRatioCash = @cRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
				end
				else if @wCapitalRatio > 0.1 begin
					set @sRollRatioCapital = @cRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU)
				end
			end
            
			update eRollTranDtlRatio 
				set wRollRatio = case when @cSetType = 'KEY' then @wCashAmt else @sRollRatioCash end, wRatio = @wCashRatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
				where wReferRID = @cRowId and wRollTypeCode='C'

			update eRollTranDtlRatio 
				set wRollRatio = case when @cSetType = 'KEY' then @wCapitalAmt else @sRollRatioCapital end, wRatio = @wCapitalRatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
				where wReferRID = @cRowId and wRollTypeCode='S'

			update eRollTranDtlRatio 
				set wRollRatio = case when @cSetType = 'KEY' then @wIOUAmt else @sRollRatioIOU end, wRatio = @wIOURatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
				where wReferRID = @cRowId and wRollTypeCode='I'

			update eRollTranDtlRatio 
				set wRollRatio = case when @cSetType = 'KEY' then @wCIOUAmt else @sRollRatioCIOU end, wRatio = @wCIOURatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
				where wReferRID = @cRowId and wRollTypeCode='CI'
			/*
			update eRollTranDtlRatio 
				set wRollRatio = case when @cSetType = 'KEY' then (case when wReferRID = @cRowId then @wRollInputCash else wRollRatio end) else @sRollRatioCash end, wRatio = @wCashRatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
				where wReferRID = @cRowId and wRollTypeCode='C'

			update eRollTranDtlRatio 
				set wRollRatio = case when @cSetType = 'KEY' then (case when wReferRID = @cRowId then @wRollInputCapital else wRollRatio end) else @sRollRatioCapital end, wRatio = @wCapitalRatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
				where wReferRID = @cRowId and wRollTypeCode='S'

			update eRollTranDtlRatio 
				set wRollRatio = case when @cSetType = 'KEY' then (case when wReferRID = @cRowId then @wRollInputIOU else wRollRatio end) else @sRollRatioIOU end, wRatio = @wIOURatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
				where wReferRID = @cRowId and wRollTypeCode='I'

			update eRollTranDtlRatio 
				set wRollRatio = case when @cSetType = 'KEY' then (case when wReferRID = @cRowId then @wRollInputCIOU else wRollRatio end) else @sRollRatioCIOU end, wRatio = @wCIOURatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
				where wReferRID = @cRowId and wRollTypeCode='CI'
			*/
			fetch next from cuRollTranDtl INTO @cRowId, @cSetType, @cRolling, @cRollDateTime
		end
		close cuRollTranDtl
		deallocate cuRollTranDtl

		----------------------------------------------------------------------------------------------------------------------

		--2018-08-29 OP#21412,月結特批Marker佣金顯示，更新 RollTranDtlIOURatio記錄
		DECLARE @sRollTranDtlIOURatioXML XML

		DECLARE @sTempRollTranNo TABLE(
			wTranNo VARCHAR(14)
		)

		--需要有IOU單的轉碼才需要計算
		INSERT INTO @sTempRollTranNo (wTranNo)
		SELECT ertdi.wTranNo
		FROM dbo.eRollTranDtlIOU ertdi WITH(NOLOCK)
		WHERE ertdi.wTranNo = @wTranNo
		GROUP BY ertdi.wTranNo

		IF EXISTS(SELECT 1 FROM @sTempRollTranNo)
		BEGIN
			--插入新的記錄
			SELECT @sRollTranDtlIOURatioXML = (SELECT wTranNo
												FROM @sTempRollTranNo
												FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetProcessRollTranDtlIOURatio @pTranNoXML = @sRollTranDtlIOURatioXML, -- xml
				@pRollTranDtlRIDXML = NULL,
				@pMainCompNo = @wCompNo, -- int
				@pErrCode = @pRtnCode OUTPUT, -- int
				@pErrMsg = @pErrMessage OUTPUT -- nvarchar(200)

			IF @pRtnCode <> 0
			BEGIN
				RAISERROR (@pErrMessage, 11, 1)
			END
		END

		----------------------------------------------------------------------------------------------------------------------
		
		--IF Manila Company is 晨麗1,晨麗2,COD1,COD2  CompNo 33,34,36,37 會Check 一次佣金設定表有無該 Chip Code,CurrCode,PlayType 的設定,如果沒有會加番落去佣金設定
		-- ShowType ='BX' and 'B' 都要, 不過會係佣金設定表 hidden, 因為月結要用來join 番果 wLvlAgentCodeIn (20150605 marco)
		--IF  EXISTS( Select * FROM  dbo.fnGetCompRollMode() WHERE wCompNo =  @wCompNo  AND wCreateSettleSetWhenRoll='1') AND ISNULL(@wPlayType,'') != '' BEGIN
		--	IF NOT EXISTS (SELECT 1 FROM dbo.eSettleItemSet esis WHERE 
		--															esis.wAgentCodeIn = @wAgentCodeIn 
		--															AND ISNULL(esis.wPlayType,'') = ISNULL(@wPlayType,'') 
		--															AND esis.wChipCode = @wChipCode 																		
		--															AND esis.wCurrCode = @wCurrCode 
		--															AND esis.wCompNo = @wCompNo 
		--															AND esis.wCageCodeIn = @wCageCodeIn
		--															AND esis.wType = 'I' 
		--															AND esis.wEffectYearMth <= @sYearMth 
		--															AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
		--	) BEGIN
		--		--PRINT @wCompNo + ',' + @wAgentCodeIn + ',' + @wPeriodCodeIn + ',' + @wCurrCode + ',' + @wFxRate + ',' + @wChipCode + ',' + @wPlayType + ',' + @sYearMth + ',' + @wUpdBy + ',' + @wUpdDt
		--		EXEC dbo.spaManilaSettleItemSet @wCompNo,@wAgentCodeIn,@wPeriodCodeIn,@wCurrCode,@wFxRate,@wChipCode,@wPlayType,@sYearMth,@wUpdBy,@wUpdDt
		--	END
		--END

		-- New Generate佣金設定方法(2017-07-20 nick) #1
		DECLARE @sRollTypeCount INT = 0, @sCurrSettleItemSetCount INT = 0, @sCurrLineGrpSettleItemSetCount INT = 0, @sCurrShareGrpSettleItemSetCount INT = 0, @sIsExternalLineGrp CHAR(1), @sIsExternalShareGrp CHAR(1), @sLineGrp NVARCHAR(10), @sShareGrp NVARCHAR(10);

		SELECT @sLineGrp = wLineGrp, @sShareGrp = wShareGrp FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @wAgentCodeIn
		SET @sIsExternalLineGrp = CASE WHEN EXISTS(SELECT 1
                                FROM  dbo.mCompanyLineGrp mclg
                                WHERE mclg.wLineGrp = @sLineGrp
								AND mclg.wEffectYearMth <= @sYearMth 
								AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth) 
								AND mclg.wIsExternalLineGrp = 'Y')
							THEN 'Y' ELSE 'N'
							END
			SET @sIsExternalShareGrp = CASE WHEN EXISTS(SELECT 1
											FROM  dbo.mCompanyLineGrp mclg
											WHERE mclg.wLineGrp = @sShareGrp
											AND mclg.wEffectYearMth <= @sYearMth 
											AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth) 
											AND mclg.wIsExternalLineGrp = 'Y')
										THEN 'Y' ELSE 'N'
									   END
		SELECT @sRollTypeCount = COUNT(DISTINCT mrt.wRollTypeCode) FROM dbo.mRollType mrt WHERE mrt.wCompNo = @wCompNo AND mrt.wStatus = 'A'

		--2020-04-10 OP#29498, 佣金設定改用貨幣作設定不用按每個CHIPSET 設一次
		--DECLARE @CheckChipCode VARCHAR(10), @sLocationGrp varchar(15);
		--SELECT @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @wCompNo
		--IF (@wShowType = 'BX') BEGIN
		--	SELECT @CheckChipCode = wChipCode FROM dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @wPlayType AND mrc.wCurrCode = @wCurrCode AND mrc.wShowType = ''
		--END

		IF (ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N')
		BEGIN
			SELECT @sCurrSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSetV2 esis 
			WHERE 
				esis.wAgentCodeIn = @wAgentCodeIn 
				--AND ISNULL(esis.wPlayType,'') = ISNULL(@wPlayType,'') 
				--AND esis.wChipCode = @CheckChipCode
				AND esis.wCurrCode = @wCurrCode
				AND esis.wCompNo = @wCompNo
				AND esis.wCageCodeIn = @wCageCodeIn
				AND esis.wType = 'I' 
				AND esis.wEffectYearMth <= @sYearMth 
				AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
		END
		ELSE
		BEGIN
			SELECT @sCurrLineGrpSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSetV2 esis 
			WHERE 
				--ISNULL(esis.wPlayType,'') = ISNULL(@wPlayType,'') 
				--AND esis.wChipCode = @CheckChipCode AND 
				esis.wCurrCode = @wCurrCode
				AND esis.wCompNo = @wCompNo
				AND esis.wCageCodeIn = @wCageCodeIn
				AND esis.wType = 'OD' 
				AND esis.wEffectYearMth <= @sYearMth 
				AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
				AND esis.wLineGrp = @sLineGrp

			SELECT @sCurrShareGrpSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSetV2 esis 
			WHERE 
				--ISNULL(esis.wPlayType,'') = ISNULL(@wPlayType,'') 
				--AND esis.wChipCode = @CheckChipCode AND 
				esis.wCurrCode = @wCurrCode
				AND esis.wCompNo = @wCompNo
				AND esis.wCageCodeIn = @wCageCodeIn
				AND esis.wType = 'OD' 
				AND esis.wEffectYearMth <= @sYearMth 
				AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
				AND esis.wLineGrp = @sShareGrp
		END

		IF ((ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N' AND @sRollTypeCount != @sCurrSettleItemSetCount) OR
			(@sRollTypeCount != @sCurrLineGrpSettleItemSetCount OR @sRollTypeCount != @sCurrShareGrpSettleItemSetCount))
		BEGIN
			--EXEC spa.SetSettleItemSetGenerate 
			--	@pCompNo = @wCompNo,
			--	@pCageCodeIn = @wCageCodeIn,
			--	@pAgentCodeIn = @wAgentCodeIn,
			--	@pYearMth = @sYearMth,
			--	@pCurrCode = @wCurrCode,
			--	@pFxRate = @wFxRate,
			--	@pChipCode = @wChipCode,
			--	@pPlayType = @wPlayType,
			--	@pShowType = @wShowType,
			--	@pUpdBy	= @wUpdBy,
			--	@pUpdDt = @wUpdDt

			-- #2 Nick 2018-06-04, spa.SetSettleItemSetGenerate 搬入去eQueProcs
			DECLARE @vXML XML;
			SELECT @vXML=
				(SELECT 
						@wCompNo as pCompNo,
						@wCageCodeIn AS pCageCodeIn,
						@wAgentCodeIn AS pAgentCodeIn,
						@sYearMth AS pYearMth,
						@wCurrCode AS pCurrCode,
						@wFxRate AS pFxRate,
						--@wChipCode AS pChipCode,
						--@wPlayType AS pPlayType,
						@wShowType AS pShowType,
						@wUpdBy AS pUpdBy,
						@wUpdDt AS pUpdDt
				FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC [spa].[SetQueProcs] 'SETSETTLEITEMSET', @vXML,@pRtnCode OUTPUT, @pErrMessage OUTPUT
			IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);
		END

    commit

    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    
    RETURN 0
        
end try
begin catch
    If @@trancount <> 0 rollback tran
    declare @vLogInfo nvarchar(max)
    set @vLogInfo = 
        '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
        + '<RowID:' + fns.ToString(@RowID) + '>'
		+ '<wCompNo:' + fns.ToString(@wCompNo) + '>'
		+ '<wCageCodeIn:' + fns.ToString(@wCageCodeIn) + '>'
		+ '<wTranNo:' + fns.ToString(@wTranNo) + '>'
		+ '<wSeqNo:' + fns.ToString(@wSeqNo) + '>'
		+ '<wDate:' + fns.ToString(@wDate) + '>'
		+ '<wShift:' + fns.ToString(@wShift) + '>'
		+ '<wRollDateTime:' + fns.ToString(@wRollDateTime) + '>'
		+ '<wRolling:' + fns.ToString(@wRolling) + '>'
		+ '<wDailyBal:' + fns.ToString(@wDailyBal) + '>'
		+ '<wMthBal:' + fns.ToString(@wMthBal) + '>'
		+ '<wRemark:' + fns.ToString(@wRemark) + '>'
		+ '<wSetType:' + fns.ToString(@wSetType) + '>'
		+ '<wUpdBy:' + fns.ToString(@wUpdBy) + '>'
		+ '<wUpdDt:' + fns.ToString(@wUpdDt) + '>'
		+ '<wRollInputCash:' + fns.ToString(@wRollInputCash) + '>'
		+ '<wRollInputCapital:' + fns.ToString(@wRollInputCapital) + '>'
		+ '<wRollInputIOU:' + fns.ToString(@wRollInputIOU) + '>'
		+ '<wRollInputCIOU:' + fns.ToString(@wRollInputCIOU) + '>'
		+ '<wAuthBy:' + fns.ToString(@wAuthBy) + '>'
 
	RAISERROR (@pErrMessage, 11, 1);
    set @pRtnCode = -1	
	exec spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output

    RETURN -1

END CATCH
DROP TABLE #sUpdRollTran
DROP TABLE #sUpdRollTranDtl
--ENDREGION

GO
