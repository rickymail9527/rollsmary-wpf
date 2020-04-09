SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAnyTran]
(
	/*
		exec [spq].[GetAgentAnyTran] '1000010180', 'Y'
		exec [spq].[GetAgentAnyTran] '1000010180', 'N'
	*/
	@pAgentCodeIn AS		varchar(14),
	@pIsBalanceMode as		varchar(1)='Y'	  -- 'Y' - have tran but balance is zero then Pass, 'N' - have tran and not pass
)
AS
BEGIN
	SET NOCOUNT ON
	--Declare @rtn table(
	--		wAgentCodeIn varchar(14),  
	--		wDownAgentCnt int,
	--		wChipTranCnt int,
	--		wIOUTranCnt int,
	--		wRollTranCnt int,
	--		wExpTranCnt int,
	--		wOtherCnt int
	--)

	--select * from @rtn
	--return

	Declare @sYearMth varchar(6)
	--Declare @sAgentLineGrp nvarchar(10), @sLineGrp nvarchar(10)
	Declare @sDownAgentCnt int 
	Declare @sChipTranCnt int, @sChipTran_IBal numeric(18,4), @sChipTran_BBal numeric(18,4), @sMthInterestAmt numeric(18,4), @sFreezeAmt numeric(18,4)
	Declare @sIOUTranCnt int, @sIOUBal numeric(18,4), @sSpecialIOU_YBal numeric(18,4), @sSpecialIOU_FBal numeric(18,4), @sSpecialIOU_CBal numeric(18,4)
	Declare @sRollTranCnt int, @sExpTranCnt int, @sOtherCnt int

	SELECT rt.RowID, rt.wAgentCodeIn, rt.wTranNo, rt.wCardCode INTO #sAllRollTran
	FROM dbo.eRollTran rt (nolock)
	Where rt.wAgentCodeIn = @pAgentCodeIn
	UNION ALL
	SELECT art.RowID, art.wAgentCodeIn, art.wTranNo, art.wCardCode FROM arch.vwRollTran art WITH (nolock)
	Where art.wAgentCodeIn = @pAgentCodeIn

	SELECT rtd.RowID,rtd.wAgentCodeIn, rtd.wRolling, rtd.wTranNo, rtd.wYear, rtd.wMonth INTO #sAllRollTranDtl
	FROM dbo.eRollTranDtl rtd WITH (nolock)
	Where rtd.wAgentCodeIn = @pAgentCodeIn
	UNION ALL
	SELECT artd.RowID,artd.wAgentCodeIn, artd.wRolling, artd.wTranNo, artd.wYear, artd.wMonth FROM arch.vwRollTranDtl artd WITH (nolock)
	Where artd.wAgentCodeIn = @pAgentCodeIn

	SELECT ect.RowID, ect.wAgentCodeIn INTO #sAllCapitalTran
	FROM dbo.eCapitalTran ect WITH (nolock)
	Where ect.wAgentCodeIn = @pAgentCodeIn
	UNION ALL
	SELECT vct.RowID, vct.wAgentCodeIn 
	FROM arch.vwCapitalTran vct WITH (nolock)
	Where vct.wAgentCodeIn = @pAgentCodeIn

	SELECT ect.RowID, ect.wAgentCodeIn, ect.wCashChip, ect.wTotSetAmt_Cash, ect.wType, ect.wStatus, ect.wTranType INTO #sAllChipTran
	FROM dbo.eChipTran ect WITH (nolock)
	Where ect.wAgentCodeIn = @pAgentCodeIn
	UNION ALL
	SELECT vct.RowID, vct.wAgentCodeIn, vct.wCashChip, vct.wTotSetAmt_Cash, vct.wType, vct.wStatus, vct.wTranType
	FROM arch.vwChipTran vct WITH (nolock)
	Where vct.wAgentCodeIn = @pAgentCodeIn
	----------------------------------------------------------------------------------------
	--Select @sAgentLineGrp = wLineGrp From mAgent Where wAgentCodeIn = @pAgentCodeIn
	--Set @sLineGrp = '';
	--IF (Select count(*) from mCompanyLineGrp Where wLineGrp !='' And wLineGrp = @sAgentLineGrp And wExpireYearMth ='') > 0 BEGIN
	--	Set @sLineGrp = @sAgentLineGrp;
	--END
	Select @sYearMth = max(rtd.wYear+rtd.wMonth) From #sAllRollTranDtl rtd Where rtd.wAgentCodeIn = @pAgentCodeIn

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchExpTran VARCHAR(1);							

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@sYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)
	----------------------------------------------------------------------------------------
	--- Has Agent DownLine
	Select @sDownAgentCnt = COUNT(*) From dbo.mAgent Where wUpLvlAgentCodeIn = @pAgentCodeIn And wStatus ='A' and wType = 'AGENT'
	
	--------------------------------------------------------------------------
	--- ChipTran Total (存單, 存碼, 月息, 凍M)
	SET @sChipTranCnt = 0;
	IF (@pIsBalanceMode = 'Y') BEGIN
		Select @sChipTran_IBal= Sum(wCashChip- isnull(wTotSetAmt_Cash,0)) 
			From #sAllChipTran Where wAgentCodeIn = @pAgentCodeIn And wType='I' and wStatus='O' And wTranType = 'CS'
		--
		Select @sChipTran_BBal = sum(isnull(wStoreCashChip,0)), 
				@sMthInterestAmt = sum(isnull(wMthInterestAmt,0)), 
				@sFreezeAmt = sum(isnull(wFreezeAmt,0)) 
			From dbo.mAgentBal Where wAgentCodeIn = @pAgentCodeIn Group by wAgentCodeIn;
			
		IF (isnull(@sChipTran_IBal,0) <> 0 Or isnull(@sChipTran_BBal,0) <> 0 Or isnull(@sMthInterestAmt,0) <> 0 Or isnull(@sFreezeAmt,0) <> 0) BEGIN
			SET @sChipTranCnt = 1;
		END
	END
	ELSE BEGIN
		SET @sChipTranCnt= isnull((Select Count(*) From #sAllChipTran Where wAgentCodeIn = @pAgentCodeIn),0)
		SET @sChipTranCnt = @sChipTranCnt + isnull((Select count(*) From #sAllCapitalTran Where wAgentCodeIn = @pAgentCodeIn), 0)
	END
	--------------------------------------------------------------------------
	--- IOU Tran, Special IOU Tran (營,海,現)
	SET @sIOUTranCnt = 0;
	IF (@pIsBalanceMode = 'Y') BEGIN
		WITH cteAllIOUTran AS (
		  SELECT RowID, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType FROM arch.vwIOUTran AS vit WITH (nolock)
		)
		Select @sIOUBal = Sum(cteAllIOUTran.wAmount- isnull(cteAllIOUTran.wTotSetAmt,0)) 
			From cteAllIOUTran Where cteAllIOUTran.wAgentCodeIn = @pAgentCodeIn and cteAllIOUTran.wStatus='O' And cteAllIOUTran.wTranType like '%O%'
		--
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wType, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wType, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		Select @sSpecialIOU_YBal = SUM((CASE WHEN wType='Y' THEN wAmount- isnull(wTotSetAmt,0) ELSE 0 END)),
				@sSpecialIOU_FBal = SUM((CASE WHEN wType='F' THEN wAmount- isnull(wTotSetAmt,0) ELSE 0 END)),
				@sSpecialIOU_CBal = SUM((CASE WHEN wType='C' THEN wAmount- isnull(wTotSetAmt,0) ELSE 0 END))
			From cteAllSpecialIOUTran Where wAgentCodeIn = @pAgentCodeIn and wStatus='O' And wTranType like '%O%'

		IF (isnull(@sIOUBal,0) <> 0 Or isnull(@sSpecialIOU_YBal,0) <> 0 Or isnull(@sSpecialIOU_FBal,0) <> 0 Or isnull(@sSpecialIOU_CBal,0) <> 0) BEGIN
			SET @sIOUTranCnt = 1;
		END
	END
	ELSE BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		SELECT @sIOUTranCnt = isnull((Select count(*) From cteAllSpecialIOUTran Where wAgentCodeIn = @pAgentCodeIn), 0)
	END
	--------------------------------------------------------------------------
	--- Rolling
	SET @sRollTranCnt = 0;
	IF (@pIsBalanceMode = 'Y') BEGIN
		;With TmpRoll as (
			Select rt.wCardCode, sum(isnull(rd.wRolling,0)) as wRolling from #sAllRollTranDtl rd WITH (nolock)
			inner join #sAllRollTran rt WITH (nolock) on rt.wTranNo = rd.wTranNo
			Where rt.wAgentCodeIn = @pAgentCodeIn And rd.wYear+rd.wMonth =@sYearMth Group by rt.wCardCode
		)
		Select @sRollTranCnt = count(*) From TmpRoll Where TmpRoll.wRolling >0
	END
	ELSE BEGIN
		SET @sRollTranCnt = isnull((Select count(*) From #sAllRollTran rt Where rt.wAgentCodeIn = @pAgentCodeIn), 0)
	END
	--------------------------------------------------------------------------
	--- Expense
	SET @sExpTranCnt = 0;
	IF (@pIsBalanceMode = 'Y') BEGIN
		;With cteAllExpTran AS (
		  SELECT eet.wAgentCodeIn, eet.wExpGroup, eet.wAmount, eet.wDeductType, eet.wExpType, eet.wCompNo, eet.wCageCodeIn, eet.wPeriodCodeIn FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wAgentCodeIn, vet.wExpGroup, vet.wAmount, vet.wDeductType, vet.wExpType, vet.wCompNo, vet.wCageCodeIn, vet.wPeriodCodeIn FROM arch.vwExpTran AS vet WHERE @sUseArchExpTran = 'Y'
		),
		TmpExp as (
			Select 	SUM(CASE WHEN m.wDrinkGrp = 0 And e.wExpGroup!='UO'
							THEN isnull(e.wAmount,0) ELSE 0 END) as wMonthlyExp_Share,				
					SUM(CASE WHEN m.wDrinkGrp = 1 And e.wExpGroup!='UO'
							THEN isnull(e.wAmount,0) ELSE 0 END) as wMonthlyExp_NonShare,
					SUM(CASE WHEN e.wExpGroup='UO' And e.wDeductType!='X' And e.wExpType='I'
							THEN isnull(e.wAmount,0) ELSE 0 END) as wMonthlyCardExp_Internal,
					SUM(CASE WHEN e.wExpGroup='UO' And e.wDeductType!='X' And e.wExpType='E'
							THEN isnull(e.wAmount,0) ELSE 0 END) as wMonthlyCardExp_External
				From cteAllExpTran e
				Left Join dbo.mCompany m on m.wCompNo = e.wCompNo
				Left Join dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
				Left Join dbo.mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn
				Where e.wAgentCodeIn = @pAgentCodeIn And s.wYear+s.wMonth = @sYearMth
		)
		Select @sExpTranCnt = count(*) from TmpExp 
				Where TmpExp.wMonthlyExp_Share <> 0 or TmpExp.wMonthlyExp_NonShare <>0 or 
						TmpExp.wMonthlyCardExp_Internal <>0 Or TmpExp.wMonthlyCardExp_External <>0
	END
	ELSE BEGIN
		--SET @sExpTranCnt = isnull((Select count(*) From eExpTran Where wAgentCodeIn = @pAgentCodeIn), 0)
		WITH cteAllExpTran AS (
		  SELECT eet.wAgentCodeIn FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wAgentCodeIn FROM arch.vwExpTran AS vet
		)
		Select @sExpTranCnt = COUNT(*) From cteAllExpTran Where cteAllExpTran.wAgentCodeIn = @pAgentCodeIn;
	END
	--------------------------------------------------------------------------
	--- Other
	-- Operate Tran 
	Set @sOtherCnt = 0;
	;With cteAllOperateTranDtl AS (
			 SELECT wAgentCodeIn, wIntroducer FROM dbo.eOperateTranDtl AS eotd
			--  UNION ALL
			--  SELECT wAgentCodeIn, wIntroducer FROM arch.vwOperateTranDtl AS votd
	),
	TmpOperate as (
		Select count(*) as wCount from cteAllOperateTranDtl Where wAgentCodeIn = @pAgentCodeIn Or wIntroducer = @pAgentCodeIn
	)
	Select @sOtherCnt = @sOtherCnt + isnull(TmpOperate.wCount,0) From TmpOperate

	----------------------------------------------------------------------------------------
	Select @pAgentCodeIn as wAgentCodeIn,  
		   @sDownAgentCnt as wDownAgentCnt,
		   @sChipTranCnt as wChipTranCnt,
		   @sIOUTranCnt as wIOUTranCnt,
		   @sRollTranCnt as wRollTranCnt,
		   @sExpTranCnt as wExpTranCnt,
		   @sOtherCnt as wOtherCnt
	----------------------------------------------------------------------------------------
	/*
		SELECT
			a.wAgentCodeIn, 
			ISNULL(aDown.wCnt, 0) AS wDownAgentCnt,
			ISNULL(ct.wCnt,0) AS wChipTranCnt,
			ISNULL(iou.wCnt,0) AS wIOUTranCnt,
			ISNULL(rt.wCnt,0) AS wRollTranCnt,
			ISNULL(exp.wCnt,0) AS wExpTranCnt
		FROM
			mAgent a
		LEFT JOIN
    		(SELECT wUpLvlAgentCodeIn, COUNT(*) AS wCnt FROM mAgent GROUP BY wUpLvlAgentCodeIn) AS aDown ON a.wUpLvlAgentCodeIn = aDown.wUpLvlAgentCodeIn
		LEFT JOIN
			(SELECT wAgentCodeIn, COUNT(*) AS wCnt FROM eChipTran GROUP BY wAgentCodeIn) AS ct ON a.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN
			(SELECT wAgentCodeIn, COUNT(*) AS wCnt FROM eIOUTran GROUP BY wAgentCodeIn) AS iou ON a.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN
			(SELECT wAgentCodeIn, COUNT(*) AS wCnt FROM eRollTran GROUP BY wAgentCodeIn) AS rt ON a.wAgentCodeIn=rt.wAgentCodeIn
		LEFT JOIN
			(SELECT wAgentCodeIn, COUNT(*) AS wCnt FROM eExpTran GROUP BY wAgentCodeIn) AS exp ON a.wAgentCodeIn=exp.wAgentCodeIn
		WHERE
			a.wAgentCodeIn = @pAgentCodeIn
	*/
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran;
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl;
	IF OBJECT_ID('tempdb..#sAllCapitalTran') IS NOT NULL
		DROP TABLE #sAllCapitalTran;
	IF OBJECT_ID('tempdb..#sAllChipTran') IS NOT NULL
		DROP TABLE #sAllChipTran;
END






GO
