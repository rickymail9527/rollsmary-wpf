SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[UO_GetAgentPointDtlByMth]
(	
	/*
	Uo Apps 2015, 
	1.7   Get Agent Current Month Detail Summary (本月積分明細)
	*/

	-- exec  [apiGet].[UO_GetAgentPointDtlByMth] '2100031732', '201601',  'HKD', 0	
	@pAgentCodeIn		VARCHAR(14),
	@pYearMth			VARCHAR(6),
	@pCurrCode			VARCHAR(3),
	@pDrinkGrp			INT =0 -- [0: Common, 1: Wynn]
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
	--	wAgentCName				nvarchar(30),	
	--	wCurrCode_TT			varchar(50),						--	wCurrCode translate type		
	--	wCurrCode				VARCHAR(3),							-- 貨幣
	--	wDrinkAmt				numeric(18,4),
	--	wRollAmt				numeric(18,4),
	--	wExpAmt					numeric(18,4),
	--	wDrinkGrp				INT	
 --   );
	--select * from @sRtnLst
	--return
	
	  ;WITH cteSettleLst AS (
	     SELECT e.wSettleCompNo AS wCompNo, 
				MAX(c.wCName) AS wCompCName,
				e.wDnAgentCodeIn AS wAgentCodeIn,  
				MAX(m.wAgentCode) AS wAgentCode,
				MAX(m.wCName)  	AS wAgentCName,
				e.wCurrCode, 
			    SUM(wC_DrinkOrg+wS_DrinkOrg+wI_DrinkOrg+wCI_DrinkOrg+wMI_DrinkOrg) AS wDrinkAmt, 
			    SUM(wC_RollOrg +wS_RollOrg +wI_RollOrg +wCI_RollOrg+wMI_RollOrg) AS wRollAmt,
			    0 AS wExpAmt,
				@pDrinkGrp AS wDrinkGrp
		 FROM 
			  eSettleTranDtl_TryRun e WITH (NOLOCK)
			  INNER JOIN mCompany c  WITH (NOLOCK) ON c.wCompNo =e.wSettleCompNo 
			  INNER JOIN mAgent   m  WITH (NOLOCK) ON m.wAgentCodeIn =e.wDnAgentCodeIn 
		 WHERE 
			  e.wTranType='D'
			  AND e.wAgentCodeIn = @pAgentCodeIn
			  AND wYearMth = @pYearMth	
			  AND (e.wCurrCode =@pCurrCode OR @pCurrCode='')
			  AND c.wDrinkGrp =@pDrinkGrp
		 GROUP BY 
			e.wDnAgentCodeIn , e.wSettleCompNo, e.wCurrCode 
		 HAVING 
			SUM(wC_DrinkOrg+wS_DrinkOrg+wI_DrinkOrg+wCI_DrinkOrg+wMI_DrinkOrg)<>0	
	    UNION ALL			-- 要Show Expense 才用
		SELECT e.wSettleCompNo AS wCompNo, 
				MAX(c.wCName) AS wCompCName,
				e.wAgentCodeIn,  
				MAX(m.wAgentCode) AS wAgentCode,
				MAX(m.wCName) AS wAgentCName,
			    e.wCurrCode, 
			    0 AS wDrinkAmt, 
			    0 AS wRollAmt,
				SUM(wCurTotExp_Org+wCurTotExp_CardOrg) AS wExpAmt,	
				@pDrinkGrp AS wDrinkGrp
		 FROM 
			  eSettleTranDtl_TryRun e WITH (NOLOCK)
			  INNER JOIN mCompany c WITH (NOLOCK) ON c.wCompNo =e.wSettleCompNo
			  INNER JOIN mAgent m WITH (NOLOCK) ON m.wAgentCodeIn =e.wAgentCodeIn 
		 WHERE 
			  e.wTranType='H'
			  AND e.wAgentCodeIn = @pAgentCodeIn
			  AND wYearMth = @pYearMth	
			  AND (e.wCurrCode =@pCurrCode OR @pCurrCode='')
			  AND c.wDrinkGrp =@pDrinkGrp
			  AND @pCurrCode=''
		 GROUP BY 
			e.wAgentCodeIn , e.wSettleCompNo, e.wCurrCode 
		 HAVING 
			SUM(wCurTotExp_Org+wCurTotExp_CardOrg)<>0			
	   )
	   SELECT	
			'TT_COMPANY' AS wCompNo_TT,
			wCompNo,
			wCompCName,
			wAgentCodeIn,
			wAgentCode,			
			wAgentCName,	
			'TT_CURRENCT' AS wCurrCode_TT,		
			wCurrCode,			
			SUM(wDrinkAmt) AS wDrinkAmt,			
			SUM(wRollAmt) AS wRollAmt,			
			SUM(wExpAmt) AS wExpAmt,				
			wDrinkGrp					
	   FROM 
			cteSettleLst
	   GROUP BY
			wCompNo,
			wCompCName,
			wAgentCodeIn,
			wAgentCode,			
			wAgentCName,			
			wCurrCode,						
			wDrinkGrp
END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentPointDtlByMth] TO [ITUserSU]
GO
