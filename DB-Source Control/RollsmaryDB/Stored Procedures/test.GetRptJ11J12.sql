SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	J11及J12博彩佣金報表
*/

CREATE PROCEDURE [test].[GetRptJ11J12]
(

/*
	版面: 報表->J11及J12博彩佣金報表
	備註:  exec  [spq].[GetRptJ11J12] '201710',0,'','N'

EXEC test.GetRptJ11J12 @pDatePeroid = '201907',            -- varchar(6)
                      @pCompNo = 61,                 -- int
                      @pLineGrp = N'',              -- nvarchar(20)
                      @pIncludeInactiveAccount = 'Y' -- varchar(1)
*/
	@pDatePeroid AS		VARCHAR(6),
	@pCompNo	AS		INT,
	@pLineGrp	AS		NVARCHAR(20),  --20170504  R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS			VARCHAR(1)
	
)
AS
BEGIN
	SET NOCOUNT ON;
	 --for dbml
   /* Declare @sResult table(
        wDnAgentCodeIn VarChar(14),
        wAgentCodeIn VarChar(14),
		wAgentCode NVarChar(20),
		wCName NVarChar(50),
		wSettleLevel Int Not Null,
		wTotalRoll Decimal(38,4),
		wTotalComm Decimal(38,4),
		wTotalDrink Decimal(38,4)
	);
	  Select * from @sResult --*/
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pDatePeroid, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pDatePeroid, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)


--V線戶口 OP#11253, J11J12報表加顯示V線戶口
--Q線戶口 OP#17950,  J11J12報表加入OJ線戶口 2018-04-11 
BEGIN

    CREATE TABLE #sComm (
	   [wDnAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	VARCHAR(14),
	   [wAgentCode]	NVARCHAR(20),
	   [wCName]		NVARCHAR(50),
	   [wSettleLevel]	INT,
	   [wTotalRoll]	DECIMAL(18, 4),
	   [wTotalComm]	DECIMAL(18, 4),
	   [wTotalDrink]	DECIMAL(18, 4)
    );

    SELECT
	   esis.wCompNo,
	   esis.wChipCode,
	   CAST(esis.wCommRate10 / 10000 AS DECIMAL(18, 4)) AS wCommRate,
	   CAST(esis.wDrinkRate10 / 10000 AS DECIMAL(18, 4)) AS wDrinkRate,
	   esis.wCurrCode,
	   ISNULL(esis.wPlayType, '') AS wPlayType,
	   esis.wCageCodeIn
    INTO #sCommDrinkRate
    FROM dbo.eSettleItemSet esis
    WHERE esis.wType = 'D'
		AND esis.wExpireYearMth = ''
		AND esis.wLineGrp = ''
		AND esis.wRollTypeCode = 'C';

    INSERT INTO #sComm (	  wDnAgentCodeIn,
					  wAgentCodeIn,
					  wAgentCode,
					  wCName,
					  wSettleLevel,
					  wTotalRoll,
					  wTotalComm,
					  wTotalDrink
				   )
    SELECT
	   tmp.wDnAgentCodeIn,
	   tmp.wAgentCodeIn,
	   tmp.wAgentCode,
	   tmp.wCName,
	   tmp.wSettleLevel,
	   SUM(tmp.wTotalRoll),
	   IIF((SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100), (1.25 / 100) * SUM(tmp.wTotalRoll) - SUM(tmp.wTotalDrink), SUM(tmp.wTotalComm)),  --if > 1.25, set comm + drink / roll = 1.25
	   SUM(tmp.wTotalDrink)
    FROM
    (   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = ertd.wCurrCode
									AND ccdr.wChipCode = ert.wChipCode
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wLineGrp = 'V'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL
	   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = 'HKD'
									AND ccdr.wChipCode = 'HKD'
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wLineGrp = 'V'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL --2018-04-11 加QJ線(股東組是OJ)
	    SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = ertd.wCurrCode
									AND ccdr.wChipCode = ert.wChipCode
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wShareGrp = 'OJ'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL
	   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = 'HKD'
									AND ccdr.wChipCode = 'HKD'
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wShareGrp = 'OJ'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0

	   --End2018-04-11 加QJ線
    ) AS tmp
    GROUP BY tmp.wDnAgentCodeIn,
		   tmp.wAgentCodeIn,
		   tmp.wAgentCode,
		   tmp.wCName,
		   tmp.wSettleLevel;    

END;

;WITH cteAllSettleTranDtl AS (
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	)  
	SELECT esd.*
FROM 
			cteAllSettleTranDtl AS esd 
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
				((wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
				 wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
			AND (ISNULL(@pLineGrp,'') = '' OR esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
			AND 
				esd.wChipCode <> ''
		    AND 
			    ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
			AND esd.wDnAgentCodeIn = '9500029131'

;WITH cteAllSettleTranDtl AS (
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	)  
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
		--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
	 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
	 --   END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
				(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
				(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
				/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
				THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
				ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
			ELSE
				(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
				(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
				/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
				THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
				ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
		END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
	        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
	    END) AS wTotalDrink
	    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
		-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
		-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
		
		FROM 
			cteAllSettleTranDtl AS esd 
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
				((wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
				 wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
			AND (ISNULL(@pLineGrp,'') = '' OR esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
			AND 
				esd.wChipCode <> ''
		    AND 
			    ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
			AND esd.wDnAgentCodeIn = '9500029131'
		GROUP BY
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			wSettleLevel
		HAVING  
		--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
		--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
		((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0) OR wDnAgentCodeIn = esd.wAgentCodeIn)
   
IF @pCompNo!=0 BEGIN  
	;WITH cteAllSettleTranDtl AS (
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	)  
	SELECT * FROM (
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
		--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
	 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
	 --   END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
				(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
				(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
				/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
				THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
				ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
			ELSE
				(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
				(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
				/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
				THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
				ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
		END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
	        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
	    END) AS wTotalDrink
	    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
		-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
		-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
		
		FROM 
			cteAllSettleTranDtl AS esd 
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
				((wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
				 wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
			AND (ISNULL(@pLineGrp,'') = '' OR esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
			AND 
				esd.wChipCode <> ''
		    AND 
			    ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
		GROUP BY
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			wSettleLevel
		HAVING  
		--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
		--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
		((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0) OR wDnAgentCodeIn = esd.wAgentCodeIn)
		UNION
	    SELECT * FROM #sComm AS sc
	    ) AS rtn
		ORDER BY 
			wDnAgentCodeIn, 
			wSettleLevel
END
ELSE BEGIN
	;WITH cteAllSettleTranDtl AS (
		SELECT RowID, wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wCurrCode, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT RowID, wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wCurrCode, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	), cteTotalSettleTranDtl AS (
		SELECT * 
		FROM cteAllSettleTranDtl
	)
	SELECT * FROM (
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
		--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
	 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
	 --   END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
			(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
				(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
				/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
				THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
				ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
		ELSE
			(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
				(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
				/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
				THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
				ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
		END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
	        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
	    END) AS wTotalDrink
	    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
		-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
		-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
		
		FROM 
			cteAllSettleTranDtl AS esd 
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
		AND
			esd.wChipCode <> ''
	    AND 
			ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
		GROUP BY
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			wSettleLevel 
		HAVING  
		--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
		--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
		((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0) OR wDnAgentCodeIn = esd.wAgentCodeIn)
		UNION
	    SELECT * FROM #sComm AS sc
	    ) AS rtn
		ORDER BY 
			wDnAgentCodeIn, 
			wSettleLevel
END



END

DROP TABLE #sComm;
DROP TABLE #sCommDrinkRate;


GO
