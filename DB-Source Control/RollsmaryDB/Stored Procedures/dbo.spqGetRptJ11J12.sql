SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetRptJ11J12]
(
	@pDatePeroid AS VARCHAR(6),
	@pCompNo AS			INT
	
)
AS
BEGIN
	SET NOCOUNT ON
   
If @pCompNo!=0 Begin    
 Select 
	wDnAgentCodeIn, 
	esd.wAgentCodeIn,
	ma.wAgentCode,
	ma.wCName,
	isnull(case when 
				wSettleLevel=0 
			then 
				-1 
			else 
				wSettleLevel 
			End,0) as wSettleLevel ,
	--SUM(wC_Roll+wCI_Roll+wI_Roll+wS_Roll) as wTotalRoll ,
	SUM(wC_RollOrg+wCI_RollOrg+wI_RollOrg+wS_RollOrg) as wTotalRoll ,
	SUM((wC_Comm+wCI_Comm+wI_Comm+wS_Comm)/esd.wFxRateCurrToLocal * esd.wFxRateDivideCurrToLocal) as wTotalComm,
	SUM((wC_Drink+wCI_Drink+wI_Drink+wS_Drink)/esd.wFxRateCurrToLocal * esd.wFxRateDivideCurrToLocal) as wTotalDrink 
	
	from 
		eSettleTranDtl as esd 
	left join 
		mAgent as ma 
	on 
		esd.wAgentCodeIn=ma.wAgentCodeIn
	where  
			wYearMth=@pDatePeroid
		and 
			wSettleCompNo=@pCompNo 
		and 
			wTranType='D' 
		and 
		( wC_Comm+wCI_Comm+wI_Comm+wS_Comm+ wC_Drink+wCI_Drink+wI_Drink+wS_Drink!=0)
	GROUP BY
		wDnAgentCodeIn, 
		esd.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName,
		wSettleLevel 
	ORDER BY 
		wDnAgentCodeIn, 
		wSettleLevel
END
ELSE BEGIN
 Select 
	wDnAgentCodeIn, 
	esd.wAgentCodeIn,
	ma.wAgentCode,
	ma.wCName,
	isnull(case when 
				wSettleLevel=0 
			then 
				-1 
			else 
				wSettleLevel 
			End,0) as wSettleLevel ,
	--SUM(wC_Roll+wCI_Roll+wI_Roll+wS_Roll) as wTotalRoll ,
	SUM(wC_RollOrg+wCI_RollOrg+wI_RollOrg+wS_RollOrg) as wTotalRoll ,
	SUM((wC_Comm+wCI_Comm+wI_Comm+wS_Comm)/esd.wFxRateCurrToLocal * esd.wFxRateDivideCurrToLocal) as wTotalComm,
	SUM((wC_Drink+wCI_Drink+wI_Drink+wS_Drink)/esd.wFxRateCurrToLocal * esd.wFxRateDivideCurrToLocal) as wTotalDrink 
	
	from 
		eSettleTranDtl as esd 
	left join 
		mAgent as ma 
	on 
		esd.wAgentCodeIn=ma.wAgentCodeIn
	where  
			wYearMth=@pDatePeroid
		and 
			wTranType='D' 
	GROUP BY
	wDnAgentCodeIn, 
	esd.wAgentCodeIn,
	ma.wAgentCode,
	ma.wCName,
	wSettleLevel 
	Having  
	SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm+wC_Drink+wCI_Drink+wI_Drink+wS_Drink)!=0	
	ORDER BY 
		wDnAgentCodeIn, 
		wSettleLevel
END



END





GO
