SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetForeignSiteCommDrink]
(	
	/*
		exec spqGetForeignSiteCommDrink 205, 750000, 0, 0, 0, 'CHECKIN','FTA000007'
		exec spqGetForeignSiteCommDrink 205, 0, 750000, 0, 0,'ROLLING'
		exec spqGetForeignSiteCommDrink 205, 250000, 0, 499999.0000, 0, 'CHECKIN_WL'
	*/
	@pGameSiteCode varchar(30),
	@pCapitalAmt numeric(18, 4),
	@pRolling numeric(18, 4),	
	@pWinLoss numeric(18, 4),
	@pCreditDay int,			-- -1 or greater than 1
	@pType VARCHAR(15),			-- For Testing(if empty, auto find the type)
	@pForeignTranRefNo VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON	
    ----------------------------------------------------------------------------------------------------------------------
	Declare @sType NVARCHAR(15)
	Declare @sValue numeric(18, 4), @sWinLoss numeric(18, 4)
	Declare @sRolling numeric(22, 4), @sCustWinLoss numeric(18, 4)   -- Get from eRollTran Table

	if @pType = '' 
	begin
		SET @sType = isnull((Select Top 1 sd.wType from dbo.mForeignGameSiteDtl sd inner join dbo.mForeignGameSite s on s.RowID = sd.wForeignGameSiteRID
						 Where sd.wStatus='O' And s.wGameSiteCode = @pGameSiteCode),'')
	end
	else
	begin
		SET @sType = @pType
	end
	---

	Create table #sResultLst
    (
		RowID						BIGINT,
		wForeignGameSiteRID			BIGINT,
		wType						VARCHAR(15), 
		wValueFrom					NUMERIC(18,4) default 0,
		wValueTo					NUMERIC(18,4) default 0,
		wCommRate_Cash				NUMERIC(18,4) default 0,
		wDrinkRate_Cash				NUMERIC(18,4) default 0,
		wCommRate_IOU				NUMERIC(18,4) default 0,
		wDrinkRate_IOU				NUMERIC(18,4) default 0,
		wExtraCommRate				NUMERIC(18,4) default 0,
		wExtraCond_RollTimesCheckIn	NUMERIC(18,4) default 0,
		wTotalLossFrom				NUMERIC(18,4) default 0,		
		wTotalLossTo				NUMERIC(18,4) default 0, 
		wDiscountRebateRate			NUMERIC(18,4) default 0, 
		wExtraDiscountRebateRate	NUMERIC(18,4) default 0, 
		wExtraCond_CreditDay		INT, 
		wExtraCond_TotalLossFrom	NUMERIC(18,4) default 0, 
		wExtraCond_TotalLossTo		NUMERIC(18,4) default 0,
		wRemark						NVARCHAR(500), 
		wCreateDateTime				DATETIME2(7),
		wTerminatedDateTime			DATETIME2(7),
		wUpdBy						BIGINT, 
		wUpdDt						DATETIME2(7), 
		wStatus						VARCHAR(1),
		wCurRolling					NUMERIC(22,4) default 0,
		wCustWinLoss				NUMERIC(18,4) default 0
    );
	/*
	-- For edmx
		Select 	cast(0 as bigint)			as RowID, 
				cast(0 as bigint)			as wForeignGameSiteRID, 
				cast('' as nvarchar(15))	as wType, 
				cast(0 as numeric(18,4))	as wValueFrom, 
				cast(0 as numeric(18,4))	as wValueTo, 
				cast(0 as numeric(18,4))	as wCommRate_Cash, 
				cast(0 as numeric(18,4))	as wDrinkRate_Cash, 
				cast(0 as numeric(18,4))	as wCommRate_IOU, 
				cast(0 as numeric(18,4))	as wDrinkRate_IOU, 
				cast(0 as numeric(18,4))	as wExtraCommRate, 
				cast(0 as numeric(18,4))	as wExtraCond_RollTimesCheckIn, 
				cast(0 as numeric(18,4))	as wTotalLossFrom, 
				cast(0 as numeric(18,4))	as wTotalLossTo, 
				cast(0 as numeric(18,4))	as wDiscountRebateRate, 
				cast(0 as numeric(18,4))	as wExtraDiscountRebateRate, 
				cast(0 as numeric(18,4))	as wExtraCond_CreditDay, 
				cast(0 as numeric(18,4))	as wExtraCond_TotalLossFrom, 
				cast(0 as numeric(18,4))	as wExtraCond_TotalLossTo, 
				cast('' as nvarchar(500))	as wRemark, 
				cast(null as datetime2(7))	as wCreateDateTime, 
				cast(null as datetime2(7))	as wTerminatedDateTime, 
				cast(0 as bigint)			as wUpdBy, 
				cast(null as datetime2(7))  as wUpdDt, 
				cast('' as nvarchar(1))		as wStatus, 
				cast(0 as numeric(22,4))	as wCurRolling, 
				cast(0 as numeric(18,4))	as wCustWinLoss
		return 
	--
	*/
	IF (@sType = 'CHECKIN') BEGIN
		SET @sValue = @pCapitalAmt;
		SET @sWinLoss = -1;
	END
	ELSE IF (@sType = 'ROLLING') BEGIN
		SET @sValue = @pRolling;
		SET @sWinLoss = -1;
	END
	ELSE IF (@sType = 'CHECKIN_WL') BEGIN
		SET @sValue = @pCapitalAmt;
		SET @sWinLoss = @pWinLoss;
	END
	set @sRolling=0
	set @sCustWinLoss=0
	if isnull(@pForeignTranRefNo,'')<>''
	begin
		;With cteAllRollTran AS
		(
			Select wTranNo, wRolling, wCustWinLoss from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select wTranNo, wRolling, wCustWinLoss from dbo.eRollTran WITH (nolock)
		),
		cteAllRollTranDtlForeign AS (
			  SELECT wTranNo, wForeignTranRefNo FROM dbo.eRollTranDtlForeign AS ertdf
			  UNION ALL
			  SELECT wTranNo, wForeignTranRefNo FROM arch.vwRollTranDtlForeign AS vrtdf
		 )
		Select	@sRolling=isnull(sum(isnull(cteAllRollTran.wRolling,0)),0), 
				@sCustWinLoss=isnull(sum(isnull(cteAllRollTran.wCustWinLoss,0)),0) from cteAllRollTran 
		where cteAllRollTran.wTranNo in 
				(Select rtdf.wTranNo 
					from cteAllRollTranDtlForeign AS rtdf
					where rtdf.wForeignTranRefNo=@pForeignTranRefNo)

	end
	---
	insert into #sResultLst (RowID, wForeignGameSiteRID, wType, wValueFrom, wValueTo, wCommRate_Cash, wDrinkRate_Cash, wCommRate_IOU, wDrinkRate_IOU, 
			wExtraCommRate, wExtraCond_RollTimesCheckIn, wTotalLossFrom, wTotalLossTo, wDiscountRebateRate, wExtraDiscountRebateRate, wExtraCond_CreditDay, 
			wExtraCond_TotalLossFrom, wExtraCond_TotalLossTo, wRemark, wCreateDateTime, wTerminatedDateTime, wUpdBy, wUpdDt, wStatus, 
			wCurRolling, wCustWinLoss)
		Select sd.RowID, sd.wForeignGameSiteRID, sd.wType, sd.wValueFrom, sd.wValueTo, sd.wCommRate_Cash, sd.wDrinkRate_Cash, sd.wCommRate_IOU, sd.wDrinkRate_IOU, 
				sd.wExtraCommRate, sd.wExtraCond_RollTimesCheckIn, sd.wTotalLossFrom, sd.wTotalLossTo, sd.wDiscountRebateRate, sd.wExtraDiscountRebateRate, sd.wExtraCond_CreditDay, 
				sd.wExtraCond_TotalLossFrom, sd.wExtraCond_TotalLossTo, sd.wRemark, sd.wCreateDateTime, sd.wTerminatedDateTime, sd.wUpdBy, sd.wUpdDt, sd.wStatus, 
				@sRolling as wCurRolling, @sCustWinLoss as wCustWinLoss
		from dbo.mForeignGameSiteDtl sd 
			inner join dbo.mForeignGameSite s on s.RowID = sd.wForeignGameSiteRID
		Where sd.wStatus='O' And s.wGameSiteCode = @pGameSiteCode --And sd.wType=@sType
				  And @sValue between sd.wValueFrom And sd.wValueTo
				  And (@sWinLoss = -1 Or @sWinLoss between sd.wTotalLossFrom And sd.wTotalLossTo)
	
	if (Select count(*) from #sResultLst)=0
	begin
		insert into #sResultLst (wCurRolling, wCustWinLoss)
						Select @sRolling, @sCustWinLoss
	end
	Select * from #sResultLst 

	IF OBJECT_ID('tempdb..#sResultLst') IS NOT NULL
		DROP TABLE #sResultLst
END






GO
