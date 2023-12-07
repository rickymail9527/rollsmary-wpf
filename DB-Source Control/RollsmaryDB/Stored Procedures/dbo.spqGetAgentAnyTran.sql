SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentAnyTran]
(
	/*
		exec spqGetAgentAnyTran '1000010180', 'Y'
		exec spqGetAgentAnyTran '1000010180', 'N'
	*/
	@pAgentCodeIn AS		VARCHAR(14),
	@pIsBalanceMode as		varchar(1)='Y'	  -- 'Y' - have tran but balance is zero then Pass, 'N' - have tran and not pass
)
AS
BEGIN
	SET NOCOUNT ON
	Declare @sYearMth varchar(6)
	--Declare @sAgentLineGrp nvarchar(10), @sLineGrp nvarchar(10)
	Declare @sDownAgentCnt int 
	Declare @sChipTranCnt int, @sChipTran_IBal numeric(18,4), @sChipTran_BBal numeric(18,4), @sMthInterestAmt numeric(18,4), @sFreezeAmt numeric(18,4)
	Declare @sIOUTranCnt int, @sIOUBal numeric(18,4), @sSpecialIOU_YBal numeric(18,4), @sSpecialIOU_FBal numeric(18,4), @sSpecialIOU_CBal numeric(18,4)
	Declare @sRollTranCnt int, @sExpTranCnt int, @sOtherCnt int
	----------------------------------------------------------------------------------------
	--Select @sAgentLineGrp = wLineGrp From mAgent Where wAgentCodeIn = @pAgentCodeIn
	--Set @sLineGrp = '';
	--IF (Select count(*) from mCompanyLineGrp Where wLineGrp !='' And wLineGrp = @sAgentLineGrp And wExpireYearMth ='') > 0 BEGIN
	--	Set @sLineGrp = @sAgentLineGrp;
	--END
	Select @sYearMth = max(wYear+wMonth) From eRollTranDtl Where wAgentCodeIn = @pAgentCodeIn
	----------------------------------------------------------------------------------------
	--- Has Agent DownLine
	Select @sDownAgentCnt = COUNT(*) From mAgent Where wUpLvlAgentCodeIn = @pAgentCodeIn And wStatus ='A' and wType = 'AGENT'	
	
	--------------------------------------------------------------------------
	--- ChipTran Total (存單, 存碼, 月息, 凍M)
	SET @sChipTranCnt = 0;
	IF (@pIsBalanceMode = 'Y') BEGIN
		Select @sChipTran_IBal= Sum(wCashChip- isnull(wTotSetAmt_Cash,0)) 
			From eChipTran Where wAgentCodeIn = @pAgentCodeIn And wType='I' and wStatus='O' And wTranType = 'CS'
		--
		Select @sChipTran_BBal = sum(isnull(wStoreCashChip,0)), 
				@sMthInterestAmt = sum(isnull(wMthInterestAmt,0)), 
				@sFreezeAmt = sum(isnull(wFreezeAmt,0)) 
			From mAgentBal Where wAgentCodeIn = @pAgentCodeIn Group by wAgentCodeIn;
			
		IF (isnull(@sChipTran_IBal,0) <> 0 Or isnull(@sChipTran_BBal,0) <> 0 Or isnull(@sMthInterestAmt,0) <> 0 Or isnull(@sFreezeAmt,0) <> 0) BEGIN
			SET @sChipTranCnt = 1;
		END
	END
	ELSE BEGIN
		SET @sChipTranCnt= isnull((Select Count(*) From eChipTran Where wAgentCodeIn = @pAgentCodeIn),0)
		SET @sChipTranCnt = @sChipTranCnt + isnull((Select count(*) From eCapitalTran Where wAgentCodeIn = @pAgentCodeIn), 0)
	END
	--------------------------------------------------------------------------
	--- IOU Tran, Special IOU Tran (營,海,現)
	SET @sIOUTranCnt = 0;
	IF (@pIsBalanceMode = 'Y') BEGIN
		Select @sIOUBal = Sum(wAmount- isnull(wTotSetAmt,0)) 
			From eIOUTran Where wAgentCodeIn = @pAgentCodeIn and wStatus='O' And wTranType like '%O%'
		--
		Select @sSpecialIOU_YBal = SUM((CASE WHEN wType='Y' THEN wAmount- isnull(wTotSetAmt,0) ELSE 0 END)),
				@sSpecialIOU_FBal = SUM((CASE WHEN wType='F' THEN wAmount- isnull(wTotSetAmt,0) ELSE 0 END)),
				@sSpecialIOU_CBal = SUM((CASE WHEN wType='C' THEN wAmount- isnull(wTotSetAmt,0) ELSE 0 END))
			From eSpecialIOUTran Where wAgentCodeIn = @pAgentCodeIn and wStatus='O' And wTranType like '%O%'

		IF (isnull(@sIOUBal,0) <> 0 Or isnull(@sSpecialIOU_YBal,0) <> 0 Or isnull(@sSpecialIOU_FBal,0) <> 0 Or isnull(@sSpecialIOU_CBal,0) <> 0) BEGIN
			SET @sIOUTranCnt = 1;
		END
	END
	ELSE BEGIN
		SET @sIOUTranCnt = isnull((Select count(*) From eSpecialIOUTran Where wAgentCodeIn = @pAgentCodeIn), 0)
	END
	--------------------------------------------------------------------------
	--- Rolling
	SET @sRollTranCnt = 0;
	IF (@pIsBalanceMode = 'Y') BEGIN
		;With TmpRoll as (
			Select rt.wCardCode, sum(isnull(rd.wRolling,0)) as wRolling from eRollTranDtl rd
			inner join eRollTran rt on rt.wTranNo = rd.wTranNo
			Where rt.wAgentCodeIn = @pAgentCodeIn 
			And rd.wYear+rd.wMonth =@sYearMth 
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
			Group by rt.wCardCode
		)
		Select @sRollTranCnt = count(*) From TmpRoll Where wRolling >0
	END
	ELSE BEGIN
		SET @sRollTranCnt = isnull((Select count(*) From eRollTran Where wAgentCodeIn = @pAgentCodeIn AND ISNULL(wShowType,'') in ('','BX', 'E')), 0)
	END
	--------------------------------------------------------------------------
	--- Expense
	SET @sExpTranCnt = 0;
	IF (@pIsBalanceMode = 'Y') BEGIN
		;With TmpExp as (
			Select 	SUM(CASE WHEN m.wDrinkGrp = 0 And wExpGroup!='UO'
							THEN isnull(wAmount,0) ELSE 0 END) as wMonthlyExp_Share,				
					SUM(CASE WHEN wDrinkGrp = 1 And wExpGroup!='UO'
							THEN isnull(wAmount,0) ELSE 0 END) as wMonthlyExp_NonShare,
					SUM(CASE WHEN wExpGroup='UO' And wDeductType!='X' And wExpType='I'
							THEN isnull(wAmount,0) ELSE 0 END) as wMonthlyCardExp_Internal,
					SUM(CASE WHEN wExpGroup='UO' And wDeductType!='X' And wExpType='E'
							THEN isnull(wAmount,0) ELSE 0 END) as wMonthlyCardExp_External
				From eExpTran e
				Left Join mCompany m on m.wCompNo = e.wCompNo
				Left Join mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn
				Where e.wAgentCodeIn = @pAgentCodeIn And s.wYear+s.wMonth = @sYearMth
		)
		Select @sExpTranCnt = count(*) from TmpExp 
				Where wMonthlyExp_Share <> 0 or wMonthlyExp_NonShare <>0 or 
						wMonthlyCardExp_Internal <>0 Or wMonthlyCardExp_External <>0
	END
	ELSE BEGIN
		SET @sExpTranCnt = isnull((Select count(*) From eExpTran Where wAgentCodeIn = @pAgentCodeIn), 0)
	END
	--------------------------------------------------------------------------
	--- Other
	-- Operate Tran 
	Set @sOtherCnt = 0;
	;With TmpOperate as (
		Select count(*) as wCount from eOperateTranDtl Where wAgentCodeIn = @pAgentCodeIn Or wIntroducer = @pAgentCodeIn
	)
	Select @sOtherCnt = @sOtherCnt + isnull(wCount,0) From TmpOperate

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
END




GO
