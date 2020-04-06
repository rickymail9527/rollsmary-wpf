SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[DailyExpenseRollingSMS_Thomas]
	/*
		exec test.DailyExpenseRollingSMS_Thomas 'mac01'
	*/
	@pLocationGrp nvarchar(15) =''
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  

	DECLARE @sDate	AS DATETIME = GETDATE()
--	DECLARE @sDate	AS DATETIME = '2014-02-5'
	DECLARE @sYear	AS NVARCHAR(4)  
	DECLARE @sMonth	AS NVARCHAR(2)  
	DECLARE @sCutYear nvarchar(4) 
	DECLARE @sCutMonth nvarchar(2)
	Declare @sDefaultMainCompNo int
	Declare @sBase int = 10000
	
	SET @sDefaultMainCompNo= dbo.fnGetMainCompNo(null, @pLocationGrp)

	------------------------------------------------------------------------------------------------------------------------
	--- Get Current Date Shift
	Set @sDate = (Select max(wDate) from eCompShift cs
						inner join mCompany c on c.wCompNo=cs.wCompNo And c.wStatus='A'
						inner join 
							(Select wCompNo From mCompany Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp)) lc on lc.wCompNo=c.wCompNo
					Where wComplete=0)			
	--- 
	SELECT @sYear = wYear, @sMonth = wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo and wStartDateTime <= @sDate and wEndDateTime >= @sDate
	IF (@sMonth=1) BEGIN
		SET @sCutYear=@sYear-1
		SET @sCutMonth='12'
	END
	ELSE BEGIN
		SET @sCutMonth=@sMonth-1
		SET @sCutYear=@sYear
	END

	------------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sSMS(
		wAgentCodeIn					varchar(18) ,
		wAgentCode						NVARCHAR(20) ,
		wDailyRollAmt					DECIMAL(22,4),
		wMonthlyRollAmt					DECIMAL(22,4),
		wShrTtlDailyExpenseAmt			DECIMAL(18,4),
		wShrTtlMonthlyExpenseAmt		DECIMAL(18,4),
		wDailyCardExpenseAmt			DECIMAL(18,4),
		wMonthlyCardExpenseAmt			DECIMAL(18,4),
		wShrBalAmt						DECIMAL(18,4),
		wDrinkToCash					DECIMAL(18,4),
		wNonShrTtlDailyExpenseAmt		DECIMAL(18,4),
		wNonShrTtlMonthlyExpenseAmt		DECIMAL(18,4),
		wNonShrBalAmt					DECIMAL(18,4),
		wBFExpenseAmt					DECIMAL(18,4),
		wBFExpenseAmtAgent				DECIMAL(18,4),
		wTelSMS							NVARCHAR(200) ,
		wSMS							NVARCHAR(4000),
		wSMSType						NVARCHAR(20)
	)

	CREATE TABLE #DrinkFood
    (
    	RowID				INT,
        wExpAmount			NUMERIC(18,4) DEFAULT 0, -- 消費
		wCardExpAmountInt	NUMERIC(18,4) DEFAULT 0, -- 卡消費內
		wCardExpAmountExt	NUMERIC(18,4) DEFAULT 0, -- 卡消費外
		wBFExpAmount		NUMERIC(18,4) DEFAULT 0, -- 欠前
		wBFDrinkAmount		NUMERIC(18,4) DEFAULT 0, -- 食津累數
		wDrinkShareAmount	NUMERIC(18,4) DEFAULT 0, -- 津貼 共用
		wDrinkNonShareAmount NUMERIC(18,4) DEFAULT 0, -- 津貼 不共用
		wCommAmount			NUMERIC(18,4) DEFAULT 0 -- 佣金
	);

	CREATE TABLE #sCompPeriodDateDiff
	(
		wCompNo int primary key,
		wDateDiff int
	)

	------------------------------------------------------------------------------------------------------------------------
	-- find Company datediff between period (use current period to find out)
	Insert into #sCompPeriodDateDiff
		Select s.wCompNo,
			   DateDiff(d, DateAdd(d, -1 , DateAdd(m, 1, Convert(datetime, s.wYear+s.wMonth+'01'))), s.wEndDate) as wDateDiff
		From mSettlePeriod s
		Where wYear+wMonth = @sYear+@sMonth

	------------------------------------------------------------------------------------------------------------------------
	DECLARE @sYearMth NVARCHAR(6) =  @sYear + @sMonth
	DECLARE @sSPRtnCode INT, @pSPErrMessage NVARCHAR(MAX)
	--exec dbo.spqGetMthEndInfo @sDefaultMainCompNo, @sYearMth, '', '', '', 'N', 'Y', 1, @pLocationGrp, 1,1, null, 1000000000, @sSPRtnCode output, @pSPErrMessage output	
	--if (@sSPRtnCode != 0) begin
	--	SET @pSPErrMessage = 'Cannot create MonthEnd TryRun Data: ' + @pSPErrMessage;
	--	RAISERROR (@pSPErrMessage, 11, 1)
	--	Return;
	--end

	------------------------------------------------------------------------------------------------------------------------
	;WITH cteAgent AS (
		SELECT 
			wAgentCodeIn
		FROM 
			eRollTranDtl rtd
		INNER JOIN
			mCompany mc on rtd.wCompNo = mc.wCompNo 
		WHERE
				CONVERT(DATE,wDate) = CONVERT(DATE,@sDate)
		And 
			(@pLocationGrp = '' or wLocationGrp = @pLocationGrp)
	UNION 
		SELECT 
			wAgentCodeIn
		FROM
			eExpTran e 
		INNER JOIN
			mCompany mc on e.wCompNo = mc.wCompNo 
		WHERE 
				CONVERT(DATE,wDate) = CONVERT(DATE,@sDate)
		And 
			(@pLocationGrp = '' or wLocationGrp = @pLocationGrp)
	UNION 			
		SELECT wAgentCodeIn
			FROM eCreditTran AS ec 
				 INNER JOIN mCompany AS mc ON ec.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp 
			WHERE ec.wStatus='O' 
			GROUP BY wAgentCodeIn
			HAVING SUM(wCapitalAmt) != 0
	),
	cteCompany AS (
		SELECT wCompNo, wCName, 
			wShareValue = (Case when wDrinkGrp = 0 then 1 else 0 end),
			wNonShareValue = (Case when wDrinkGrp = 1 then 1 else 0 end),
			wDrinkGrp
		FROM 
			mCompany
		WHERE 
				(@pLocationGrp = '' or wLocationGrp = @pLocationGrp)

	),
	cteRoll AS (
	--Gen 當月有 Rolling 數的Agent
		SELECT 
			wAgentCodeIn = ml.wLvlAgentCodeIn,
			wDailyRollAmt = SUM( CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate)  THEN rtd.wRolling  ELSE 0 END),
			wMonthlyRollAmt = SUM(rtd.wRolling)
		FROM 
			(SELECT * FROM mAgentLevel WHERE wExpireYearMth='') ml
		INNER JOIN 
			eRollTranDtl rtd on ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN
			mCompany mc on rtd.wCompNo = mc.wCompNo 
		INNER JOIN	
			cteAgent ca on ml.wLvlAgentCodeIn = ca.wAgentCodeIn
		WHERE 
			rtd.wYear = @sYear and rtd.wMonth = @sMonth
		And 
			(@pLocationGrp = '' or wLocationGrp = @pLocationGrp)
		GROUP BY
			ml.wLvlAgentCodeIn
		
	),
	cteExpense AS( 
		--Gen 當月有積分消費或咭的Agent
		SELECT e.wAgentCodeIn,
				wTotSetAmtShare = SUM(CASE WHEN wExpGroup != 'UO'  THEN isnull(wAmount,0) ELSE 0 END * m.wShareValue),
				wDailyTotSetAmtShare = SUM(CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate) And wExpGroup != 'UO' THEN wAmount *  m.wShareValue ELSE 0 END),
				wTotSetAmtNonShare = SUM(CASE WHEN wExpGroup != 'UO'  THEN isnull(wAmount,0) ELSE 0 END * m.wNonShareValue),
				wDailyTotSetAmtNonShare = SUM(CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate) And wExpGroup != 'UO' THEN wAmount *  m.wNonShareValue ELSE 0 END),
				wDailyOutstandAmt = SUM(CASE WHEN CONVERT(DATE,wDate) = @sDate And  wExpGroup = 'UO' THEN (CASE WHEN e.wAmount >= 0 THEN e.wAmount ELSE 0 END) ELSE 0 END) ,
				wMonthlyOUtstandAmt = SUM(CASE WHEN wExpGroup = 'UO' THEN (CASE WHEN e.wAmount >= 0 THEN e.wAmount ELSE 0 END) ELSE 0 END)
			FROM eExpTran e 
			INNER JOIN 
				mSettlePeriod s on e.wPeriodCodeIn = s.wPeriodCodeIn
			INNER JOIN 
				cteCompany m on m.wCompNo = e.wCompNo
			INNER JOIN	
				cteAgent ca on e.wAgentCodeIn = ca.wAgentCodeIn
			WHERE
				(s.wYear + s.wMonth = @sYearMth)
			Group by e.wAgentCodeIn	
			
	),
	--cteCardExpense AS (
	----Gen Card 消費
	--	SELECT 
	--		e.wAgentCodeIn,wDailyOutstandAmt = SUM(CASE WHEN CONVERT(DATE,wDate) = @sDate THEN (CASE WHEN e.wAmount >= 0 THEN e.wAmount ELSE 0 END) ELSE 0 END) ,
	--		wMonthlyOUtstandAmt = SUM(wAmount)
	--	FROM 
	--		eExpTran e
	--	INNER JOIN
	--		mSettlePeriod s on e.wPeriodCodeIn = s.wPeriodCodeIn
	--	INNER JOIN
	--		mCompany mc on e.wCompNo = mc.wCompNo and mc.wLocationGrp = @pLocationGrp
	--	INNER JOIN	
	--			cteAgent ca on e.wAgentCodeIn = ca.wAgentCodeIn
	--	--LEFT JOIN 
	--	--	cteDrinkFood cdf on cdf.wAgentCodeIn = ve.wAgentCodeIn 
	--	--LEFT JOIN
	--	--	cteRoll cr on cr.wAgentCodeIn = ve.wAgentCodeIn
	--	WHERE 
	--		(s.wYear + s.wMonth = @sYearMth)
	--	And
	--		wExpGroup ='UO'
	--	--And
	--	--	(cdf.wAgentCodeIn is not Null or cr.wAgentCodeIn is not Null)
			
	--	GROUP BY e.wAgentCodeIn
	--),
	cteCashDtl AS (
	--Gen 到期折現金額
		SELECT e.wAgentCodeIn ,wDrinkToCash = wDrinkToCashRate * ed.wExpireDrink
		FROM 
			eSettleTran_TryRun e
		INNER JOIN 
			(SELECT e.wAgentCodeIn,
				wExpireDrink =  sum((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)))
			FROM eBFTran e 
			left Join
				(SELECT bs.wBFRID,wTotSetAmt = SUM(bs.wAmount) ,wDailyTotSetAmt = SUM(CASE WHEN CONVERT(DATE,bs.wUpdDt) = CONVERT(DATE,@sDate) THEN bs.wAmount ELSE 0 END)
					FROM eBFTranSettle bs 
						inner join eBFTran m on bs.wSettleRID = m.RowID 
					GROUP BY  bs.wBFRID 
				) as s on s.wBFRID = e.RowID 
		INNER JOIN	
				cteAgent ca on e.wAgentCodeIn = ca.wAgentCodeIn
			WHERE e.wActionType ='' And wItemGrp = 'DRINK'
				--And (p1.wYear = @sYear And p1.wMonth =@sMonth)
				And (e.wStatus = 'O' )
				And (e.wExpirePeriod ='' or  e.wExpirePeriod <= @sYear+@sMonth)
				And (isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
			Group by e.wAgentCodeIn	) as ed on e.wAgentCodeIn = ed.wAgentCodeIn
		WHERE 
			wYearMth = @sYear + @sMonth 
		AND
			ISNULL(wDrinkToCashRate ,0) != 0				
	), 
	cteCash AS (
		SELECT wAgentCodeIn ,wDrinkToCash = SUM(wDrinkToCash)
		FROM cteCashDtl			
		GROUP BY wAgentCodeIn
	),
	cteBFExpense AS (
		--Gen 下前總欠前消費
		Select  wAgentCodeIn = ml.wLvlAgentCodeIn,
				wBFExpense = SUM((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)))
		FROM 
			eBFTran e 
		INNER JOIN 
			mSettlePeriod p1 on e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
		INNER JOIN 
			mSettlePeriod pg on pg.wCompNo=e.wCompNo 
		LEFT JOIN 
			mAgentLevel as ml on e.wAgentCodeIn=ml.wAgentCodeIn and ml.wLvlAgentCodeIn != ml.wAgentCodeIn and ml.wExpireYearMth=''
		LEFT JOIN
			(SELECT 
				bs.wBFRID, 
				wTotSetAmt = SUM(bs.wAmount)
			FROM 
				eBFTranSettle bs 
			INNER JOIN 
				eBFTran m on bs.wSettleRID = m.RowID 
			INNER JOIN 
				mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
			INNER JOIN	
				mCompany mc on bs.wCompNo = mc.wCompNo 
			WHERE
				(wYear < @sCutYear Or (wYear = @sCutYear And wMonth <=@sCutMonth))		
			And 
				(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
			
			GROUP BY bs.wBFRID 
			) as s on s.wBFRID = e.RowID 
		INNER JOIN
			mCompany mc on e.wCompNo = mc.wCompNo
		INNER JOIN	
			cteAgent ca on e.wAgentCodeIn = ca.wAgentCodeIn
		--LEFT JOIN 
		--	cteDrinkFood cdf on cdf.wAgentCodeIn = ml.wLvlAgentCodeIn 
		--LEFT JOIN
		--	cteRoll cr on cr.wAgentCodeIn = ml.wAgentCodeIn
		WHERE 
			e.wActionType='' 
		And 
			(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
			
		And 
			wItemGrp = 'BFEXP'
		And 
			(p1.wYear < @sCutYear Or (p1.wYear = @sCutYear And p1.wMonth <=@sCutMonth))
		And 
			(e.wStatus = 'O' or e.wLastSettleDate is null or e.wLastSettleDate > pg.wEndDate )
		And 
			(isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
		--And
		--	(cdf.wAgentCodeIn is not Null or cr.wAgentCodeIn is not Null)
		GROUP BY 
			ml.wLvlAgentCodeIn
	),
	cteBFExpenseAgent AS (
		--Gen 過期消費
		Select  wAgentCodeIn = e.wAgentCodeIn,
				wBFExpenseAgent = SUM((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)))
		FROM 
			eBFTran e 
		INNER JOIN 
			mSettlePeriod p1 on e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
		INNER JOIN 
			mSettlePeriod pg on pg.wCompNo=e.wCompNo 
		LEFT JOIN
			(SELECT 
				bs.wBFRID, 
				wTotSetAmt = SUM(bs.wAmount)
			FROM 
				eBFTranSettle bs 
			INNER JOIN 
				eBFTran m on bs.wSettleRID = m.RowID 
			INNER JOIN 
				mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
			INNER JOIN	
				mCompany mc on bs.wCompNo = mc.wCompNo 
			WHERE
				(wYear < @sCutYear Or (wYear = @sCutYear And wMonth <=@sCutMonth))		
			And 
				(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
			
			GROUP BY bs.wBFRID 
			) as s on s.wBFRID = e.RowID 
		INNER JOIN
			mCompany mc on e.wCompNo = mc.wCompNo
		INNER JOIN	
			cteAgent ca on e.wAgentCodeIn = ca.wAgentCodeIn
		--LEFT JOIN 
		--	cteDrinkFood cdf on cdf.wAgentCodeIn = ml.wLvlAgentCodeIn 
		--LEFT JOIN
		--	cteRoll cr on cr.wAgentCodeIn = ml.wAgentCodeIn
		WHERE 
			e.wActionType='' 
		And 
			(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
			
		And 
			wItemGrp = 'BFEXP'
		And 
			(p1.wYear < @sCutYear Or (p1.wYear = @sCutYear And p1.wMonth <=@sCutMonth))
		And 
			(e.wStatus = 'O' or e.wLastSettleDate is null or e.wLastSettleDate > pg.wEndDate )
		And 
			(isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
		--And
		--	(cdf.wAgentCodeIn is not Null or cr.wAgentCodeIn is not Null)
		GROUP BY 
			e.wAgentCodeIn
	),
	cteDrinkFood AS( 
		--Gen 前月結積分結餘
		SELECT e.wAgentCodeIn,
				wBalShare = sum((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) * wShareValue), 
				wBalNonShare = sum((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) * wNonShareValue) 
			FROM eBFTran e 
			INNER JOIN	
				cteAgent ca on e.wAgentCodeIn = ca.wAgentCodeIn
			inner Join cteCompany m on m.wCompNo = e.wCompNo
			left Join
				(SELECT bs.wBFRID,wTotSetAmt = SUM(bs.wAmount)
					FROM eBFTranSettle bs 
						inner join eBFTran m on bs.wSettleRID = m.RowID 
					GROUP BY  bs.wBFRID 
				) as s on s.wBFRID = e.RowID 
			WHERE e.wActionType ='' And wItemGrp = 'DRINK'
				--And (p1.wYear = @sYear And p1.wMonth =@sMonth)
				And (e.wStatus = 'O' )
				And (e.wExpirePeriod >= @sYear+@sMonth)
				And (isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
			Group by e.wAgentCodeIn					
	),
	cteCurDrink AS(
		SELECT 
			e.wAgentCodeIn,
			wBalShare = sum((e.wC_Drink + wS_Drink + wI_Drink) * wShareValue), 
			wBalNonShare = sum((e.wC_Drink + wS_Drink + wI_Drink) * wNonShareValue),
			wDrinkToCash = sum(e.wDrinkToCash)
		FROM 
			eSettleTran_TryRun e
		INNER JOIN	
			cteAgent ca on e.wAgentCodeIn = ca.wAgentCodeIn
		INNER JOIN
			cteCompany m on m.wCompNo = e.wCompNo
		WHERE
			e.wStatus = 'O'
		And
			(e.wYearMth = @sYearMth)
		GROUP BY 
			e.wAgentCodeIn
	)
	--Insert 當日有積分或有轉碼數 的Agent 
	INSERT INTO #sSMS 
		(
			wAgentCodeIn,
			wAgentCode,
			wDailyRollAmt,
			wMonthlyRollAmt,
			wShrTtlDailyExpenseAmt,
			wShrTtlMonthlyExpenseAmt,
			wDailyCardExpenseAmt,
			wMonthlyCardExpenseAmt,
			wShrBalAmt,
			wDrinkToCash,
			wNonShrTtlDailyExpenseAmt,
			wNonShrTtlMonthlyExpenseAmt,
			wNonShrBalAmt,
			wBFExpenseAmt,
			wBFExpenseAmtAgent,
			wTelSMS,
			wSMS,
			wSMSType
		)
	SELECT 
		wAgentCodeIn  = ISNULL(cr.wAgentCodeIn,ce.wAgentCodeIn),
		wAgentCode = ma.wAgentCode,
		wDailyRollAmt = ISNULL(cr.wDailyRollAmt,0),
		wMonthlyRollAmt = ISNULL(cr.wMonthlyRollAmt,0),
		wShrTtlDailyExpenseAmt = ISNULL(ce.wDailyTotSetAmtShare,0),
		wShrTtlMonthlyExpenseAmt = ISNULL(ce.wTotSetAmtShare,0),
		wDailyCardExpenseAmt = ISNULL(ce.wDailyOutstandAmt,0),
		wMonthlyCardExpenseAmt = ISNULL(ce.wMonthlyOutstandAmt,0),
		wShrBalAmt = ISNULL(cdf.wBalShare,0) + ISNULL(ccd.wBalShare,0),
		wDrinkToCash = ISNULL(ccd.wDrinkToCash,0),
		wNonShrTtlDailyExpenseAmt = ISNULL(ce.wDailyTotSetAmtNonShare,0),
		wNonShrTtlMonthlyExpenseAmt = ISNULL(ce.wTotSetAmtNonShare,0),
		wNonShrBalAmt = ISNULL(cdf.wBalNonShare,0) + ISNULL(ccd.wBalNonShare,0),
		wBFExpenseAmt = ISNULL(cbe.wBFExpense,0),
		wBFExpenseAmtAgent = ISNULL(cbea.wBFExpenseAgent,0),
		wTelSMS = ma.wTelSMS,
		wSMS ='',
		wSMSType=''
					
	FROM 
		cteRoll cr
	FULL OUTER JOIN 
		cteExpense ce on cr.wAgentCodeIn = ce.wAgentCodeIn
	LEFT JOIN 
		cteAgent ca on cr.wAgentCodeIn = ca.wAgentCodeIn or ce.wAgentCodeIn = ca.wAgentCodeIn
	--LEFT JOIN 
	--	cteCardExpense cce on cce.wAgentCodeIn = ca.wAgentCodeIn 
	LEFT JOIN 
		cteCash cch on cch.wAgentCodeIn = ca.wAgentCodeIn 
	INNER JOIN 
		mAgent ma on ma.wAgentCodeIn = ca.wAgentCodeIn 
	LEFT JOIN 
		cteBFExpense cbe on cbe.wAgentCodeIn = ca.wAgentCodeIn 
	LEFT JOIN
		cteDrinkFood cdf on cdf.wAgentCodeIn = ca.wAgentCodeIn 
	LEFT JOIN 
		cteCurDrink ccd on ccd.wAgentCodeIn = ca.wAgentCodeIn 
	LEFT JOIN 
		cteBFExpenseAgent cbea on cbea.wAgentCodeIn = ca.wAgentCodeIn
	WHERE 
			cr.wDailyRollAmt != 0 or ce.wDailyTotSetAmtShare != 0 or ce.wDailyTotSetAmtNonShare != 0
	
	SELECT * FROM #sSMS
	return

	------------------------------------------------------------------------------------------------------------------------
	--Gen 積分Detail(前月)	
	
		SELECT e.wAgentCodeIn,
				wEndDate = 
					(CASE WHEN mc.wDrinkGrp = 0 THEN
						(CASE WHEN ms.RowID is not null THEN ms.wEndDate
							ELSE DateAdd(d, isnull(cpd.wDateDiff,0)-1, DateAdd(m, 1, Convert(datetime, e.wExpirePeriod+'01'))) END)
					 ELSE '2099/01/01' END),
				mc.wDrinkGrp,
				wBalShare = sum((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) ) 
		INTO #ShrBalDtl_L
		FROM eBFTran e 
			LEFT JOIN 
				mSettlePeriod ms on ms.wCompNo = e.wCompNo and ms.wYear+ms.wMonth=e.wExpirePeriod
			LEFT JOIN 
				#sCompPeriodDateDiff cpd on cpd.wCompNo=e.wCompNo
			LEFT JOIN
				(SELECT bs.wBFRID,wTotSetAmt = SUM(bs.wAmount)
					FROM eBFTranSettle bs 
						inner join eBFTran m on bs.wSettleRID = m.RowID 
						inner join mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 
							
					GROUP BY  bs.wBFRID 
				) as s on s.wBFRID = e.RowID 
			INNER JOIN 
				#sSMS es on es.wAgentCodeIn = e.wAgentCodeIn 
			INNER JOIN 
					mCompany mc on e.wCompNo = mc.wCompNo 
		WHERE 
			e.wActionType ='' And wItemGrp = 'DRINK'
			And 
				(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
			And 
				(e.wStatus = 'O' )
			And
				(e.wExpirePeriod >= @sYear+@sMonth)
			And 
				(isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
		GROUP BY e.wAgentCodeIn, e.wExpirePeriod, mc.wDrinkGrp, 
				(CASE WHEN ms.RowID is not null THEN ms.wEndDate
					ELSE DateAdd(d, isnull(cpd.wDateDiff,0)-1, DateAdd(m, 1, Convert(datetime, e.wExpirePeriod+'01'))) END)
	
--select * from #ShrBalDtl;return;

	------------------------------------------------------------------------------------------------------------------------
	--Gen 共用積分Detail(本月)
	
	
		INSERT INTO #ShrBalDtl_L
		SELECT e.wAgentCodeIn,
			   wEndDate = 
					(CASE WHEN mc.wDrinkGrp = 0 THEN
						(CASE WHEN ms.RowID is not null THEN ms.wEndDate
						 ELSE DateAdd(d, isnull(cpd.wDateDiff,0)-1, DateAdd(m, 1, Convert(datetime, e.wDrinkExpirePeriod+'01'))) END)
				     ELSE '2099/01/01' END),
			   mc.wDrinkGrp,
			   wBalShare = sum((e.wC_Drink + wS_Drink + wI_Drink))
		FROM 
			(Select wAgentCodeIn, wSettleCompNo, wC_Drink, wS_Drink, wI_Drink,
					(CASE WHEN wDrinkShareExpirePeriod<>'' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wDrinkExpirePeriod				
				From eSettleTranDtl_TryRun 
				Where (wDrinkShareExpirePeriod<>'' Or wDrinkNonShareExpirePeriod<>'') And wTranType='H' And wYearMth = @sYearMth
			) as e	
		LEFT JOIN 
			mSettlePeriod ms on ms.wCompNo = e.wSettleCompNo and ms.wYear+ms.wMonth=e.wDrinkExpirePeriod
		LEFT JOIN 
			#sCompPeriodDateDiff cpd on cpd.wCompNo=e.wSettleCompNo
		INNER JOIN 
			#sSMS es on es.wAgentCodeIn = e.wAgentCodeIn 
		INNER JOIN 
			mCompany mc on mc.wCompNo = e.wSettleCompNo
		WHERE 
			
			(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		GROUP BY e.wAgentCodeIn, e.wDrinkExpirePeriod, mc.wDrinkGrp,
					(CASE WHEN ms.RowID is not null THEN ms.wEndDate
					 ELSE DateAdd(d, isnull(cpd.wDateDiff,0)-1, DateAdd(m, 1, Convert(datetime, e.wDrinkExpirePeriod+'01'))) END)
		HAVING
			(sum((e.wC_Drink + wS_Drink + wI_Drink))<>0)
	------------------------------------------------------------------------------------------------------------------------
	SELECT 
		wAgentCodeIn = wAgentCodeIn,
		wEndDate	 = wEndDate,
		wDrinkGrp	 = wDrinkGrp,
		wBalShare	 = SUM(wBalShare)
	INTO #ShrBalDtl
	FROM  
	#ShrBalDtl_L
	GROUP BY wAgentCodeIn,wEndDate,wDrinkGrp


	--包下線Agent
	;WITH cteDlAgent AS(
		SELECT
				wAgentCodeIn = wLvlAgentCodeIn
		FROM 
			mAgentLevel 
		WHERE 
			wExpireYearMth = '' 
		and 
			wLvlAgentCodeIn != wAgentCodeIn 
		GROUP BY wLvlAgentCodeIn
	)
	--GEN 每日集團消費報表
	UPDATE 
		sms 
	SET 
		sms.wSMS = 
		N'太陽城集團消費數據:' + CHAR(13) + CHAR(10) + 
		N'截至' + CONVERT(NVARCHAR,MONTH(@sDate)) + N'月' + CONVERT(NVARCHAR,DAY(@sDate)) + N'日， 閣下戶口 ' + sms.wAgentCode + CHAR(13) + CHAR(10) +
		N'全日累積轉碼數 : ' + CONVERT(NVARCHAR,FORMAT(ISNULL(sms.wDailyRollAmt,0)/@sBase,'#,##0.####')) + N'萬' + CHAR(13) + CHAR(10) + 
		N'全月累積轉碼數 : ' + CONVERT(NVARCHAR,FORMAT(ISNULL(sms.wMonthlyRollAmt,0)/@sBase,'#,##0.####')) + N'萬' + CHAR(13) + CHAR(10) +
		N'全日共通館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wShrTtlDailyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
		N'全月共通館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wShrTtlMonthlyExpenseAmt,'#,##0.####')) + '元' + CHAR(13) + CHAR(10) + 
		N'全日總卡消費(主卡+附屬卡): ' + CONVERT(NVARCHAR,FORMAT(sms.wDailyCardExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
		N'全月總卡消費(主卡+附屬卡): ' + CONVERT(NVARCHAR,FORMAT(sms.wMonthlyCardExpenseAmt,'#,##0.####')) + '元' + CHAR(13) + CHAR(10) + 
		N'共通館積分結餘: ' + CONVERT(NVARCHAR,FORMAT(sms.wShrBalAmt,'#,##0.####')) + '分' + CHAR(13) + CHAR(10) + 
		+ '<ShareDrinkFoodDetail>' +
		N'到期折現金額: ' + CONVERT(NVARCHAR,FORMAT(sms.wDrinkToCash,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
		N'全日永利館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrTtlDailyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
		N'全月永利館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrTtlMonthlyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
		N'永利館積分還有: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrBalAmt,'#,##0.####')) + N'分' + CHAR(13) + CHAR(10) 
		+ '<NonShareDrinkFoodDetail>' +	
		N'過期消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wBFExpenseAmtAgent,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) +
			CASE WHEN cda.wAgentCodeIn IS Not NULL THEN  N'下線總欠前消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wBFExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10)  ELSE '' END +
			CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +	
		N'(如有錯漏,以會籍部數據為準)' + CHAR(13) + CHAR(10) + 
		N'如有任何查詢，請致電會籍部熱線：+853 8891 1818。',
		sms.wSMSType = 'SMS_EXPDAILY'				
	FROM 
		#sSMS sms			
	LEFT JOIN
		--Get 股本
		(SELECT wAgentCodeIn,wCapitalAmt = SUM(wCapitalAmt) 
			FROM eCreditTran AS ec 
				 INNER JOIN mCompany AS mc ON ec.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp 
			WHERE ec.wStatus='O' 
			GROUP BY wAgentCodeIn
		) mab1 on mab1.wAgentCodeIn = sms.wAgentCodeIn
	LEFT JOIN 
		cteDlAgent cda on sms.wAgentCode = cda.wAgentCodeIn
	WHERE 
		ISNULL(wSMS,'')=''
	And
		ISNULL(mab1.wCapitalAmt,0) =0						

	------------------------------------------------------------------------------------------------------------------------
	--包下線Agent
	;WITH cteDlAgent AS(
		SELECT
				wAgentCodeIn = wLvlAgentCodeIn
		FROM 
			mAgentLevel 
		WHERE 
			wExpireYearMth = '' 
		and 
			wLvlAgentCodeIn != wAgentCodeIn 
		GROUP BY wLvlAgentCodeIn
	)
		--SELECT * FROM #sSMS WHERE  ISNULL(wSMS,'') !=''
	--GEN 每日集團轉碼報表 
	UPDATE 
		sms 
	SET 
		wSMS = 
		N'太陽城集團消費數據:' + CHAR(13) + CHAR(10) +
		N'截至' + CONVERT(NVARCHAR,MONTH(@sDate)) + N'月' + CONVERT(NVARCHAR,DAY(@sDate)) + N'日， 閣下戶口 ' + sms.wAgentCode + CHAR(13) + CHAR(10) + 
		N'全日累積轉碼數 : ' + CONVERT(NVARCHAR,FORMAT(ISNULL(sms.wDailyRollAmt,0)/@sBase,'#,##0.####')) + N'萬' + CHAR(13) + CHAR(10) + 
		N'全月累積轉碼數 : ' + CONVERT(NVARCHAR,FORMAT(ISNULL(sms.wMonthlyRollAmt,0)/(@sBase * 10000),'#,##0.####'))  + N'億' + CHAR(13) + CHAR(10) +	
		N'股本數: ' + CONVERT(NVARCHAR,FORMAT(ISNULL(mab1.wCapitalAmt,0)/(@sBase * 1000),'#,##0.'))  + N'股' + CHAR(13) + CHAR(10) + 
		N'當月之轉碼偣數' + (CASE WHEN 
									ROUND(ISNULL(mab1.wCapitalAmt,0)/(@sBase * 1000) ,0,1) = 0 
							THEN '0' 
							ELSE 
									CONVERT(NVARCHAR,
										FORMAT(
											 (ROUND(ISNULL(sms.wMonthlyRollAmt,0)/(@sBase * 1000) ,0,1)) /
											 (ROUND(ISNULL(mab1.wCapitalAmt,0)/(@sBase * 1000) ,0,1))
											 ,'#,##0.#')) 
							END) + '倍' + CHAR(13) + CHAR(10) + 
		N'全月共通館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wShrTtlMonthlyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
		N'全日總卡消費(主卡+附屬卡): ' + CONVERT(NVARCHAR,FORMAT(sms.wDailyCardExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
		N'全月總卡消費(主卡+附屬卡): ' + CONVERT(NVARCHAR,FORMAT(sms.wMonthlyCardExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10)	+ 
		N'共通館積分結餘: ' + CONVERT(NVARCHAR,FORMAT(sms.wShrBalAmt,'#,##0.####')) + N'分' + CHAR(13) + CHAR(10) + 
		+ '<ShareDrinkFoodDetail>' +
		N'到期折現金額: ' + CONVERT(NVARCHAR,FORMAT(sms.wDrinkToCash,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) +
			CHAR(13) + CHAR(10) + 
			N'全月永利館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrTtlMonthlyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
			N'永利館積分還有: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrBalAmt,'#,##0.####')) + N'分' + CHAR(13) + CHAR(10) +	
			+ '<NonShareDrinkFoodDetail>' +
			N'過期消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wBFExpenseAmtAgent,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) +
		CASE WHEN cda.wAgentCodeIn IS Not NULL THEN  N'下線總欠前消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wBFExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10)  ELSE '' END +
			CHAR(13) + CHAR(10)	 +
			N'(如有錯漏,以會籍部數據為準)' + 
			CHAR(13) + CHAR(10) + 
			N'如有任何查詢，請致電會籍部熱線：+853 8891 1818。',
		wSMSType = 'SMS_EXPDAILY_SH'
	FROM 
		#sSMS sms
	LEFT JOIN
		--Get 股本
		(SELECT wAgentCodeIn,wCapitalAmt = SUM(wCapitalAmt) 
			FROM eCreditTran AS ec 
				 INNER JOIN mCompany AS mc ON ec.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp 
			WHERE ec.wStatus='O' 
			GROUP BY wAgentCodeIn
		) mab1 on mab1.wAgentCodeIn = sms.wAgentCodeIn
	LEFT JOIN 
		cteDlAgent cda on sms.wAgentCode = cda.wAgentCodeIn
	WHERE 
		ISNULL(wSMS,'')=''
	And
		ISNULL(mab1.wCapitalAmt,0) !=0

	------------------------------------------------------------------------------------------------------------------------
	--Update 共通積分Detail
	UPDATE sms SET wSMS = REPLACE(wSMS,'<ShareDrinkFoodDetail>',
			REPLACE((SELECT N'共通館積分到期:' + CONVERT(NVARCHAR,FORMAT(wBalShare,'#,##0.####')) + N'分 於 ' + 
					CONVERT(NVARCHAR,(YEAR(wEndDate))) + N'年' + CONVERT(NVARCHAR,(MONTH(wEndDate))) + N'月' + CONVERT(NVARCHAR,(DAY(wEndDate))) + '日 \n' 
			FROM #ShrBalDtl Bl2
			WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
			AND Bl2.wDrinkGrp = 0
			Group by wEndDate,wBalShare
			ORDER BY wEndDate ,wBalShare
			FOR XML PATH('')) ,'\n',CHAR(13) + CHAR(10)) )
	FROM 
		#sSMS sms
	INNER JOIN 
		#ShrBalDtl sbd on sms.wAgentCodeIn = sbd.wAgentCodeIn and sbd.wDrinkGrp = 0

	--Update 永利積分 Detail
	--UPDATE sms SET wSMS = REPLACE(wSMS,'<NonShareDrinkFoodDetail>', N'永利積分還有:' +  CONVERT(NVARCHAR,FORMAT((SELECT SUM(wBalShare) FROM #ShrBalDtl bl2 WHERE wDrinkGrp = 1 AND sms.wAgentCodeIn = Bl2.wAgentCodeIn),'#,##0.####')))
	--FROM 
	--	#sSMS sms
	--INNER JOIN 
	--	#ShrBalDtl sbd on sms.wAgentCodeIn = sbd.wAgentCodeIn and sbd.wDrinkGrp = 1			
	--UPDATE sms SET wSMS = REPLACE(wSMS,'<NonShareDrinkFoodDetail>',
	--		--REPLACE((SELECT N'永利積分到期: 永久' +'\n' 
	--			-- CONVERT(NVARCHAR,FORMAT(wBalShare,'#,##0.####')) + N'分 於 ' + 
	--			-- CONVERT(NVARCHAR,(YEAR(wEndDate))) + N'年' + CONVERT(NVARCHAR,(MONTH(wEndDate))) + N'月' + CONVERT(NVARCHAR,(DAY(wEndDate))) + '日 \n' 
	--			REPLACE((SELECT N'永利積分還有:' +'\n' 
	--		FROM #ShrBalDtl Bl2
	--		WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
	--		AND Bl2.wDrinkGrp = 1
	--		Group by wEndDate,wBalShare
	--		ORDER BY wEndDate ,wBalShare
	--		FOR XML PATH('')) ,'\n',CHAR(13) + CHAR(10)) )
	--FROM 
	--	#sSMS sms
	--INNER JOIN 
	--	#ShrBalDtl sbd on sms.wAgentCodeIn = sbd.wAgentCodeIn and sbd.wDrinkGrp = 1			

	UPDATE sms SET wSMS = REPLACE(wSMS,'<NonShareDrinkFoodDetail>','')
		FROM #sSMS sms
	UPDATE sms SET wSMS = REPLACE(wSMS,'<ShareDrinkFoodDetail>','')
		FROM #sSMS sms

	--SELECT * FROM #sSMS WHERE  ISNULL(wSMS,'') !=''
	
	------------------------------------------------------------------------------------------------------------------------
	----SEND SMS
	DECLARE @sUpdateCount AS INT,@sCTRowNo AS INT
	DECLARE @sSendDate AS DATETIME = GETDATE();
	DECLARE @sBatchNo AS NVARCHAR(20) =  FORMAT(@sSendDate,'yyyyMMddHHmmssfff')
	SELECT @sUpdateCount = COUNT(*)  FROM #sSMS WHERE ISNULL(wSMS,'') !=''
	EXEC dbo.spaGetRowID 10, 'eSMS', @sUpdateCount, @sCTRowNo OUTPUT
	SET @sCTRowNo = @sCTRowNo - @sUpdateCount
	
	-------------------
	;WITH UpdList AS (
		SELECT ROW_NUMBER() OVER (ORDER BY  wAgentCodeIn) as wRecNum, *
		FROM #sSMS
		WHERE  ISNULL(wSMS,'') !=''
	)
	--Insert eSMS
	INSERT INTO eSMS(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime,wShift,wSendGrp,wMessage,wSendDateTime,wType,wStatus,wUpdBy,wUpdDt,wIsSentUpLvl,wBatchNo)
		SELECT u.wRecNum + @sCTRowNo, 10, '1000000001', @sSendDate,@sSendDate,4,u.wAgentCodeIn + ';', u.wSMS,@sSendDate,u.wSMSType,'Q', '1000000001',@sSendDate,'N',@sBatchNo
		FROM UpdList u 

	-------------------
	--INSERT eSMSDtl
	EXEC dbo.spaGetRowID 10, 'eSMSDtl', @sUpdateCount, @sCTRowNo OUTPUT
	SET @sCTRowNo = @sCTRowNo - @sUpdateCount

	;WITH UpdList AS (
		SELECT ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS wRecNum, wAgentCodeIn,wSMSType,wTelSMS = dbo.fnFormatTelSMS (wTelSMS)
		FROM #sSMS
		WHERE  ISNULL(wSMS,'') !=''
	)
	INSERT INTO eSMSDtl(RowID, wRefRowID,wAgentCodeIn,wTel,wSendDateTime,wStatus,wSendSMS)
		SELECT u.wRecNum + @sCTRowNo, e.RowID,u.wAgentCodeIn,u.wTelSMS,@sSendDate,'O','Y'
		FROM UpdList u 		
		INNER JOIN
		eSMS e on u.wAgentCodeIn + ';'  = e.wSendGrp and e.wType = u.wSMSType and e.wBatchNo = @sBatchNo

	-------------------
	DECLARE @sUsrID NVARCHAR(300)
	SELECT @sUsrID = wValue FROM mSysTable WHERE wItemCode='SMS_ID'
	DECLARE @sUsrPw NVARCHAR(300)
	SELECT @sUsrPw = wValue FROM mSysTable WHERE wItemCode='SMS_PW'
	DECLARE @sSMSURL NVARCHAR(300)
	SELECT @sSMSURL = wValue FROM mSysTable WHERE wItemCode='SMS_PROVIDER_URL'

	
	/* remark for test
	EXEC dbo.spaGetRowID 10, 'eAPILog', @sUpdateCount, @sCTRowNo OUTPUT
	SET @sCTRowNo = @sCTRowNo - @sUpdateCount
	
	;WITH UpdList AS (
		SELECT ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS wRecNum, wAgentCodeIn,wSMSType,wSMS,wTelSMS
		FROM #sSMS
		WHERE  ISNULL(wSMS,'') !=''
	)
	INSERT INTO eAPILog(RowID,wCurDateTime,wApiName,wQueryStr,wPostData,wTranType,wSrc,wResponse,wReferRID,wStatus,wUpdDt)
		SELECT	u.wRecNum + @sCTRowNo,
				@sSendDate,'sms',
				@sSMSURL,
				'type=1&returnMode=1&username=' + @sUsrID + '&password=' + @sUsrPw + '&company=0&number=' + u.wTelSMS +'&content=' + u.wSMS + '&roomId=1&FromSQL=1',
				'O' ,
				'Rollex',
				'',
				ed.RowID,
				'O',
				@sSendDate 
		FROM UpdList u 		
		INNER JOIN
			eSMS e ON u.wAgentCodeIn + ';'  = e.wSendGrp and e.wType = u.wSMSType and e.wBatchNo = @sBatchNo
		INNER JOIN
			eSMSDtl ed on e.rowID = ed.wRefRowID
	--SELECT * FROM #sSMS
	*/

	IF OBJECT_ID('tempdb..#sSMS') IS NOT NULL
		DROP TABLE #sSMS
	IF OBJECT_ID('tempdb..#DrinkFood') IS NOT NULL
		DROP TABLE #DrinkFood
	IF OBJECT_ID('tempdb..#sCompPeriodDateDiff') IS NOT NULL
		DROP TABLE #sCompPeriodDateDiff

END

GO
