SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[Finance_GetAgentPointDtlByMth]
(	
	/*
		Finance App
		2.9 Get Agent Current Month Detail Summary 戶口概況-戶口(本月)積分明細
	*/

	-- exec  [apiGet].[Finance_GetAgentPointDtlByMth] '2100031732', '201601',  'HKD', 0	
	-- exec  [apiGet].[Finance_GetAgentPointDtlByMth] '1000010017', '201404',  'HKD', 1
	-- exec  [apiGet].[Finance_GetAgentPointDtlByMth] '1000010180', '202008',  'HKD', 0
	
	@pAgentCodeIn		varchar(14),
	@pYearMth			varchar(6),
	@pCurrCode			varchar(3),
	@pDrinkGrp			int -- [0: Common, 1: Wynn]
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
	--	wCompNo_TT				varchar(50),						--	wCompNo translate type
	--	wCompNo					INT,
	--	wCompCName				nvarchar(30),	
	--	wAgentCodeIn			varchar(14),
	--	wAgentCode				nvarchar(20),
	--	wAgentCode_Display	    NVARCHAR(30),
	--	wAgentCName				nvarchar(50),	
	--	wCurrCode_TT			varchar(50),						--	wCurrCode translate type		
	--	wCurrCode				VARCHAR(3),							-- 貨幣
	--	wDrinkAmt				numeric(18,4),
	--	wRollAmt				numeric(18,4),
	--	wExpAmt					numeric(18,4),
	--	wDrinkGrp				INT,	
	--	wYearMth				varchar(6)
	--);
	--select * from @sRtnLst
	--return

	--hardCode
	--SET @pYearMth = '202008'
	
	  ;with cteSettleLst as (
	     SELECT e.wSettleCompNo as wCompNo, 
				max(c.wCName) as wCompCName,
				e.wDnAgentCodeIn as wAgentCodeIn,  
				max(m.wAgentCode) as wAgentCode,
				max(m.wAgentCode_Display) as wAgentCode_Display,
				max(m.wCName)  	as wAgentCName,
				e.wCurrCode, 
			    sum(wC_DrinkOrg+wS_DrinkOrg+wI_DrinkOrg+wCI_DrinkOrg+wMI_DrinkOrg) as wDrinkAmt, 
			    sum(wC_RollOrg +wS_RollOrg +wI_RollOrg +wCI_RollOrg+wMI_RollOrg) as wRollAmt,
			    0 as wExpAmt,
				@pDrinkGrp as wDrinkGrp,
				e.wYearMth
		 FROM 
			  RollsMary.dbo.eSettleTranDtl_TryRun e with (nolock)
			  inner join RollsMary.dbo.mCompany c  with (nolock) on c.wCompNo =e.wSettleCompNo 
			  inner join RollsMary.dbo.mAgent   m  with (nolock) on m.wAgentCodeIn =e.wDnAgentCodeIn 
		 where 
			  e.wTranType='D'
			  and e.wAgentCodeIn = @pAgentCodeIn
				AND wYearMth = @pYearMth	
			  and (e.wCurrCode =@pCurrCode or @pCurrCode='')
			  and c.wDrinkGrp =@pDrinkGrp
			  AND e.wPointSettleType = ''
		 group by 
			e.wDnAgentCodeIn , e.wSettleCompNo, e.wCurrCode , e.wYearMth
		 having 
			sum(wC_DrinkOrg+wS_DrinkOrg+wI_DrinkOrg+wCI_DrinkOrg+wMI_DrinkOrg)<>0	
	    UNION ALL			-- 要Show Expense 才用
		SELECT e.wSettleCompNo as wCompNo, 
				max(c.wCName) as wCompCName,
				e.wAgentCodeIn,  
				max(m.wAgentCode) as wAgentCode,
				max(m.wAgentCode_Display) as wAgentCode_Display,
				max(m.wCName) as wAgentCName,
			    e.wCurrCode, 
			    0 as wDrinkAmt, 
			    0 as wRollAmt,
			    sum(wCurTotExp_Org+wCurTotExp_CardOrg) as wExpAmt,
				@pDrinkGrp as wDrinkGrp,
				e.wYearMth
		 FROM 
			  RollsMary.dbo.eSettleTranDtl_TryRun e with (nolock)
			  inner join RollsMary.dbo.mCompany c with (nolock) on c.wCompNo =e.wSettleCompNo
			  inner join RollsMary.dbo.mAgent m with (nolock) on m.wAgentCodeIn =e.wAgentCodeIn 
		 where 
			  e.wTranType='H'
			  and e.wAgentCodeIn = @pAgentCodeIn
			  and wYearMth = @pYearMth	
			  and (e.wCurrCode =@pCurrCode or @pCurrCode='')
			  and c.wDrinkGrp =@pDrinkGrp
			  and @pCurrCode=''
		 group by 
			e.wAgentCodeIn , e.wSettleCompNo, e.wCurrCode , e.wYearMth
		 having 
			sum(wCurTotExp_Org+wCurTotExp_CardOrg)<>0
	   )
	   Select	
			'TT_COMPANY' as wCompNo_TT,
			wCompNo,
			wCompCName,
			wAgentCodeIn,
			wAgentCode,	
			wAgentCode_Display,
			wAgentCName,	
			'TT_CURRENCT' as wCurrCode_TT,		
			wCurrCode,			
			sum(wDrinkAmt) as wDrinkAmt,			
			sum(wRollAmt) as wRollAmt,			
			sum(wExpAmt) as wExpAmt,				
			wDrinkGrp,
			wYearMth
	   from 
			cteSettleLst
	   group by
			wCompNo,
			wCompCName,
			wAgentCodeIn,
			wAgentCode,		
			wAgentCode_Display,
			wAgentCName,			
			wCurrCode,						
			wDrinkGrp,
			wYearMth
end

GO
