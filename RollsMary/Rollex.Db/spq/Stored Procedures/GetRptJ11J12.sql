/*
	J11及J12博彩佣金報表
*/

CREATE PROCEDURE [spq].[GetRptJ11J12]
(

/*
	版面: 報表->J11及J12博彩佣金報表
	備註:  exec  [spq].[GetRptJ11J12] '201404',10,'q'
*/
	@pDatePeroid AS		VARCHAR(6),
	@pCompNo	AS		INT,
	@pLineGrp	AS		NVARCHAR(20)  --20170504  R#30577 加上wLineGrp處理
	
)
AS
BEGIN
	SET NOCOUNT ON
   
IF @pCompNo!=0 BEGIN    
 SELECT 
	wDnAgentCodeIn, 
	esd.wAgentCodeIn,
	ma.wAgentCode,
	ma.wCName,
	ISNULL(CASE WHEN 
				wSettleLevel=0 
			THEN 
				-1 
			ELSE 
				wSettleLevel 
			END,0) AS wSettleLevel ,
	-- 澳門區人仔, 港幣當 1:1
	SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
    	wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg ELSE 
        wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll
    END) AS wTotalRoll,
	SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
    	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
        wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
    END) AS wTotalComm,
	SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
    END) AS wTotalDrink
    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
	-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
	-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
	
	FROM 
		eSettleTranDtl AS esd 
	LEFT JOIN 
		mAgent AS ma ON esd.wAgentCodeIn=ma.wAgentCodeIn
    LEFT JOIN
    	mCompany c ON esd.wSettleCompNo = c.wCompNo
	WHERE  
			wYearMth=@pDatePeroid
		AND 
			wSettleCompNo=@pCompNo 
		AND 
			wTranType='D' 
		AND 
			(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			 wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink != 0)
		AND (ISNULL(@pLineGrp,'') = '' OR esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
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
 SELECT 
	wDnAgentCodeIn, 
	esd.wAgentCodeIn,
	ma.wAgentCode,
	ma.wCName,
	ISNULL(CASE WHEN 
				wSettleLevel=0 
			THEN 
				-1 
			ELSE 
				wSettleLevel 
			END,0) AS wSettleLevel ,
	-- 澳門區人仔, 港幣當 1:1
	SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
    	wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg ELSE 
        wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll
    END) AS wTotalRoll,
	SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
    	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
        wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
    END) AS wTotalComm,
	SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
    END) AS wTotalDrink
    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
	-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
	-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
	
	FROM 
		eSettleTranDtl AS esd 
    INNER JOIN
    	mCompany c ON esd.wSettleCompNo = c.wCompNo
	LEFT JOIN 
		mAgent AS ma ON esd.wAgentCodeIn=ma.wAgentCodeIn
	WHERE  
		wYearMth=@pDatePeroid
	AND 
		wTranType='D' 
    AND
    	-- 報表只用於澳門
    	c.wLocation = 'macau'
	AND (ISNULL(@pLineGrp,'') = '' OR  esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
	GROUP BY
		wDnAgentCodeIn, 
		esd.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName,
		wSettleLevel 
	HAVING  
	SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
		wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0
	ORDER BY 
		wDnAgentCodeIn, 
		wSettleLevel
END



END


GO


