SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spaDailyExpenseRollingSMS2]
	/*
		exec test.spaDailyExpenseRollingSMS2 'mac01'
	*/
	@pLocationGrp nvarchar(15) =''
AS 
BEGIN
	SET NOCOUNT ON 

	SET XACT_ABORT ON  

	DECLARE @sDate	AS DATETIME = GETDATE()	
	DECLARE @sYear	AS NVARCHAR(4)  
	DECLARE @sMonth	AS NVARCHAR(2)  
	DECLARE @sCutYear nvarchar(4) 
	DECLARE @sCutMonth nvarchar(2)
	Declare @sDefaultMainCompNo int
	Declare @sBase int = 10000
	
	SET @sDefaultMainCompNo= dbo.fnGetMainCompNo(null, @pLocationGrp)
	--- Get Current Date Shift
	Set @sDate = (Select max(wDate) from eCompShift cs
						inner join mCompany c on c.wCompNo=cs.wCompNo And c.wStatus='A'
						inner join 
							(Select wCompNo From mCompany Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp)) lc on lc.wCompNo=c.wCompNo
					Where wComplete=0)			
	--SET @sDate = '2014-05-02'
	--- 
	SELECT @sYear = wYear , @sMonth = wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo and wStartDateTime <= @sDate and wEndDateTime >= @sDate
	IF (@sMonth=1) BEGIN
		SET @sCutYear=@sYear-1
		SET @sCutMonth='12'
	END
	ELSE BEGIN
		SET @sCutMonth=@sMonth-1
		SET @sCutYear=@sYear
	END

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


	DECLARE @sYearMth NVARCHAR(6) =  @sYear + @sMonth
	DECLARE @sSPRtnCode INT, @pSPErrMessage NVARCHAR(MAX)
	--exec test.spqGetMthEndInfo_change @sDefaultMainCompNo, @sYearMth, '', '', '', 'N', 'Y', 1, @pLocationGrp, 1000000000, @sSPRtnCode output, @pSPErrMessage output	
	--if (@sSPRtnCode != 0) begin
	--	SET @pSPErrMessage = 'Cannot create MonthEnd TryRun Data: ' + @pSPErrMessage;
	--	RAISERROR (@pSPErrMessage, 11, 1)
	--	Return;
	--end
	--select @sDate
	--SELECT 
	--			wAgentCodeIn = ml.wLvlAgentCodeIn,
	--			wDailyRollAmt = SUM( CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate)  THEN rtd.wRolling  ELSE 0 END),
	--			wMonthlyRollAmt = SUM(rtd.wRolling)
	--		FROM 
	--			(SELECT * FROM mAgentLevel WHERE wExpireYearMth='') ml
	--		INNER JOIN 
	--			eRollTranDtl rtd on ml.wLvlAgentCodeIn = rtd.wAgentCodeIn
	--		INNER JOIN
	--			mCompany mc on rtd.wCompNo = mc.wCompNo 
	--		WHERE 
	--			rtd.wYear = @sYear and rtd.wMonth = @sMonth
	--		And 
	--			(@pLocationGrp = '' or wLocationGrp = @pLocationGrp)
	--		And rtd.wAgentCodeIn='1800028160'
	--		GROUP BY
	--			ml.wLvlAgentCodeIn
	--		HAVING SUM( CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate)  THEN rtd.wRolling  ELSE 0 END) ! = 0

	--		;return;
		;WITH cteRoll AS (
		--Gen 當月有 Rolling 數的Agent
			SELECT 
				wAgentCodeIn = ml.wLvlAgentCodeIn,
				wDailyRollAmt = SUM( CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate)  THEN rtd.wRolling  ELSE 0 END),
				wMonthlyRollAmt = SUM(rtd.wRolling)
			FROM 
				(SELECT * FROM mAgentLevel WHERE wExpireYearMth='') ml
			INNER JOIN 
				eRollTranDtl rtd on ml.wLvlAgentCodeIn = rtd.wAgentCodeIn
			INNER JOIN
				mCompany mc on rtd.wCompNo = mc.wCompNo 
			WHERE 
				rtd.wYear = @sYear and rtd.wMonth = @sMonth
			And 
				(@pLocationGrp = '' or wLocationGrp = @pLocationGrp)
			And rtd.wAgentCodeIn='1000010180'
			GROUP BY
				ml.wLvlAgentCodeIn
			HAVING SUM( CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate)  THEN rtd.wRolling  ELSE 0 END) ! = 0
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
		 cteExpense AS( 
		 --Gen 當月有積分消費的Agent
			SELECT e.wAgentCodeIn,
					wTotSetAmtShare = sum(CASE WHEN e.wYearMth = @sYear + @sMonth  THEN isnull(wAmount,0) ELSE 0 END * m.wShareValue),
					wDailyTotSetAmtShare = SUM(CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate) THEN wAmount *  m.wShareValue ELSE 0 END),
					wTotSetAmtNonShare = sum(CASE WHEN e.wYearMth = @sYear + @sMonth  THEN isnull(wAmount,0) ELSE 0 END * m.wNonShareValue),
					wDailyTotSetAmtNonShare = SUM(CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate) THEN wAmount *  m.wShareValue ELSE 0 END)
				FROM vwExpTran e 
				inner Join cteCompany m on m.wCompNo = e.wCompNo
				WHERE
					wExpGroup != 'UO'
					And e.wAgentCodeIn='1000010180'
				Group by e.wAgentCodeIn	
				HAVING
					(SUM(CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate) THEN wAmount *  m.wShareValue ELSE 0 END) ! = 0 or 
					SUM(CASE WHEN CONVERT(DATE,wDate) = CONVERT(DATE,@sDate) THEN wAmount *  m.wShareValue ELSE 0 END) != 0)
		),
		cteCardExpense AS (
		--Gen Card 消費
			SELECT 
				ve.wAgentCodeIn,wDailyOutstandAmt = SUM(CASE WHEN CONVERT(DATE,wDate) = @sDate THEN wOutstandAmt ELSE 0 END) ,
				wMonthlyOUtstandAmt = SUM(wAmount)
			FROM 
				vwExpTran ve
			INNER JOIN
				mCompany mc on ve.wCompNo = mc.wCompNo and mc.wLocationGrp='mac01'
			--LEFT JOIN 
			--	cteDrinkFood cdf on cdf.wAgentCodeIn = ve.wAgentCodeIn 
			--LEFT JOIN
			--	cteRoll cr on cr.wAgentCodeIn = ve.wAgentCodeIn
			WHERE 
				wYearMth = @sYear + @sMonth
			And
				wExpGroup ='UO'
			--And
			--	(cdf.wAgentCodeIn is not Null or cr.wAgentCodeIn is not Null)
			
			GROUP BY ve.wAgentCodeIn
		),
		cteCash AS (
		--Gen 到期折現金額
			SELECT 
				es.wAgentCodeIn,
				wDrinkToCash = SUM(wDrinkToCash)
			FROM 
				eSettleTran es
			INNER JOIN
				mCompany mc on es.wCompNo = mc.wCompNo 
			--LEFT JOIN 
			--	cteDrinkFood cdf on cdf.wAgentCodeIn = es.wAgentCodeIn 
			--LEFT JOIN
			--	cteRoll cr on cr.wAgentCodeIn = es.wAgentCodeIn
			WHERE 
				 es.wStatus In ('C','O')				
			And 
				(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
			And	
				(es.wYearMth < @sYear + @sMonth )
			And 
				(wDrinkToCash<> 0)
			--And
			--	(cdf.wAgentCodeIn is not Null or cr.wAgentCodeIn is not Null)

			GROUP BY es.wAgentCodeIn
		), 
		cteBFExpense AS (
		--Gen 下前總欠前消費
		Select  wAgentCodeIn = ml.wLvlAgentCodeIn,
				wBFExpense = SUM((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)))
		FROM 
			eBFTran e 
		INNER JOIN 
			mSettlePeriod p on e.wPeriodCodeIn = p.wPeriodCodeIn 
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
		cteDrinkFood AS( 
		 --Gen 已月結積分結餘
			SELECT e.wAgentCodeIn,
					wBalShare = sum((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) * wShareValue), 
					wBalNonShare = sum((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) * wNonShareValue) 
				FROM eBFTran e 
				inner Join cteCompany m on m.wCompNo = e.wCompNo
				--inner join mSettlePeriod p on e.wPeriodCodeIn = p.wPeriodCodeIn
				inner join mSettlePeriod p1 on e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
				--inner join mSettlePeriod pg on pg.wCompNo=e.wCompNo And pg.wYear=@sYear And pg.wMonth=@sMonth
				left Join
					(SELECT bs.wBFRID,wTotSetAmt = SUM(bs.wAmount) ,wDailyTotSetAmt = SUM(CASE WHEN CONVERT(DATE,bs.wUpdDt) = CONVERT(DATE,@sDate) THEN bs.wAmount ELSE 0 END)
						FROM eBFTranSettle bs 
							inner join eBFTran m on bs.wSettleRID = m.RowID 
							inner join mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 
							
						GROUP BY  bs.wBFRID 
					) as s on s.wBFRID = e.RowID 
				WHERE e.wActionType ='' And wItemGrp = 'DRINK'
					--And (p1.wYear = @sYear And p1.wMonth =@sMonth)
					And (e.wStatus = 'O' )
					And (e.wExpirePeriod ='' or e.wExpirePeriod >= @sYear+@sMonth)
					And (isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
				Group by e.wAgentCodeIn	
				HAVING
					(sum(isnull(s.wDailyTotSetAmt,0) * m.wShareValue) ! = 0 or sum(isnull(s.wDailyTotSetAmt,0) * m.wNonShareValue) ! = 0)
		),
		CteCurDrink AS(
			SELECT 
				e.wAgentCodeIn,
				wBalShare = sum((e.wC_Drink + wS_Drink + wI_Drink) * wShareValue), 
				wBalNonShare = sum((e.wC_Drink + wS_Drink + wI_Drink) * wNonShareValue),
				wDrinkToCash = sum(e.wDrinkToCash)
			FROM 
				eSettleTran_TryRun e
			INNER JOIN
				cteCompany m on m.wCompNo = e.wCompNo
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
			wDailyCardExpenseAmt = ISNULL(cce.wDailyOutstandAmt,0),
			wMonthlyCardExpenseAmt = ISNULL(cce.wMonthlyOUtstandAmt,0),
			wShrBalAmt = ISNULL(cdf.wBalShare,0) + ISNULL(ccd.wBalShare,0),
			wDrinkToCash = ISNULL(ccd.wDrinkToCash,0),
			wNonShrTtlDailyExpenseAmt = ISNULL(ce.wDailyTotSetAmtNonShare,0),
			wNonShrTtlMonthlyExpenseAmt = ISNULL(ce.wTotSetAmtNonShare,0),
			wNonShrBalAmt = ISNULL(cdf.wBalNonShare,0) + ISNULL(ccd.wBalNonShare,0),
			wBFExpenseAmt = ISNULL(cbe.wBFExpense,0),
			wTelSMS = ma.wTelSMS,
			wSMS ='',
			wSMSType=''
					
		FROM 
			cteRoll cr
		FULL OUTER JOIN 
			cteExpense ce on cr.wAgentCodeIn = ce.wAgentCodeIn
		LEFT JOIN 
			cteCardExpense cce on cce.wAgentCodeIn = cr.wAgentCodeIn or cce.wAgentCodeIn = ce.wAgentCodeIn
		LEFT JOIN 
			cteCash cch on cch.wAgentCodeIn = cr.wAgentCodeIn or cch.wAgentCodeIn = ce.wAgentCodeIn
		INNER JOIN 
			mAgent ma on ma.wAgentCodeIn = cr.wAgentCodeIn or ma.wAgentCodeIn = ce.wAgentCodeIn
		LEFT JOIN 
			cteBFExpense cbe on cr.wAgentCodeIn = cbe.wAgentCodeIn or cbe.wAgentCodeIn  = ce.wAgentCodeIn
		LEFT JOIN
			cteDrinkFood cdf on cdf.wAgentCodeIn = cr.wAgentCodeIn or ce.wAgentCodeIn = cdf.wAgentCodeIn
		LEFT JOIN 
			CteCurDrink ccd on ccd.wAgentCodeIn = cr.wAgentCodeIn or ccd.wAgentCodeIn = ce.wAgentCodeIn
		WHERE 
			cr.wMonthlyRollAmt ! = 0 or ce.wTotSetAmtShare != 0 or ce.wTotSetAmtNonShare != 0
select @sDate
SELECT * FROM #sSMS;return;

		--Gen 共用積分Detail(前月)
		
		SELECT e.wAgentCodeIn,
			   ms.wEndDate,
			   mc.wDrinkGrp,
				wBalShare = sum((isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) ) 
		INTO #ShrBalDtl
		FROM 
			eBFTran e 
		LEFT JOIN
			(SELECT 
				bs.wBFRID,wTotSetAmt = SUM(bs.wAmount) 
			FROM eBFTranSettle bs 
			INNER JOIN
				eBFTran m on bs.wSettleRID = m.RowID 
			 INNER JOIN
				mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 
			INNER JOIN 
				mCompany mc on bs.wCompNo = mc.wCompNo 
			WHERE
				(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
			 GROUP BY  bs.wBFRID 
		 ) as s on s.wBFRID = e.RowID
		 INNER JOIN
			mSettlePeriod ms on e.wPeriodCodeIn = ms.wPeriodCodeIn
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
			e.wExpirePeriod > @sYear + @sMonth
		And 
			(isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
		GROUP BY e.wAgentCodeIn,ms.wEndDate,mc.wDrinkGrp	

		

		--Gen 共用積分Detail(本月)
		INSERT INTO #ShrBalDtl
		SELECT e.wAgentCodeIn,
			   ms.wEndDate,
			   mc.wDrinkGrp,
				wBalShare = sum((e.wC_Drink + wS_Drink + wI_Drink))
		FROM 
				eSettleTran_TryRun e
		 INNER JOIN
			mSettlePeriod ms on CONVERT(NVARCHAR,e.wCompNo) +'_' + e.wYearMth  + '_00' = ms.wPeriodCodeIn
		 INNER JOIN 
			#sSMS es on es.wAgentCodeIn = e.wAgentCodeIn 
		INNER JOIN 
				mCompany mc on e.wCompNo = mc.wCompNo 
		WHERE 
			
			(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		And 
			(e.wStatus = 'O' )
	
		GROUP BY e.wAgentCodeIn,ms.wEndDate,mc.wDrinkGrp
		HAVING
			(sum((e.wC_Drink + wS_Drink + wI_Drink))<>0)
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
				N'全日總卡消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wDailyCardExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
				N'全月總卡消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wMonthlyCardExpenseAmt,'#,##0.####')) + '元' + CHAR(13) + CHAR(10) + 
				N'共通館積分結餘: ' + CONVERT(NVARCHAR,FORMAT(sms.wShrBalAmt,'#,##0.####')) + '分' + CHAR(13) + CHAR(10) + 
				+ '<ShareDrinkFoodDetail>' +
				N'到期折現金額: ' + CONVERT(NVARCHAR,FORMAT(sms.wDrinkToCash,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
				N'全日永利館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrTtlDailyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
				N'全月永利館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrTtlMonthlyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
				N'永利館積分還有: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrBalAmt,'#,##0.####')) + N'分' + CHAR(13) + CHAR(10) 
				+ '<NonShareDrinkFoodDetail>' +	
				 N'下線總欠前消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wBFExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
				 CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +	
				N'(如有錯漏,以會籍部數據為準)' + CHAR(13) + CHAR(10) + 
				N'如有任何查詢，請致電會籍部熱線：+853 2878 2781。',
				sms.wSMSType = 'SMS_EXPDAILY'				
			FROM 
				#sSMS sms			
			INNER JOIN
				mAgentLevel mal on mal.wLvlAgentCodeIn  = sms.wAgentCodeIn and mal.wLvlAgentCodeIn = mal.wAgentCodeIn and ISNULL(mal.wGroupHasCapital,0) = 0 and mal.wExpireYearMth=''
			WHERE 
				ISNULL(wSMS,'')=''
						
			
			--GEN 每日集團轉碼報表 
			UPDATE 
				sms 
			SET 
				wSMS = 
				N'太陽城集團消費數據:' + CHAR(13) + CHAR(10) +
				N'截至' + CONVERT(NVARCHAR,MONTH(@sDate)) + N'月' + CONVERT(NVARCHAR,DAY(@sDate)) + N'日， 閣下戶口 ' + sms.wAgentCode + CHAR(13) + CHAR(10) + 
				N'全月累積轉碼數 : ' + CONVERT(NVARCHAR,FORMAT(ISNULL(sms.wMonthlyRollAmt,0)/(@sBase * 10000),'#,##0.####'))  + N'億' + CHAR(13) + CHAR(10) +	
				N'股本數: ' + CONVERT(NVARCHAR,FORMAT(ISNULL(mab1.wCapitalAmt,0)/(@sBase * 1000),'#,##0.'))  + N'股' + CHAR(13) + CHAR(10) + 
				N'當月之轉碼偣數' + (CASE WHEN ISNULL(mab1.wCapitalAmt,0) = 0 THEN '0' 
										ELSE CONVERT(NVARCHAR,FORMAT(ROUND((ISNULL(sms.wMonthlyRollAmt,0) /FORMAT(ISNULL(mab1.wCapitalAmt,0)/(@sBase * 1000),'#,##0.')) * 100,1,1),'#,##0.')) 
										END) + '倍' + CHAR(13) + CHAR(10) + 
				N'全月共通館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wShrTtlMonthlyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
				N'全月總卡消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wMonthlyCardExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10)	+ 
				N'共通館積分結餘: ' + CONVERT(NVARCHAR,FORMAT(sms.wShrBalAmt,'#,##0.####')) + N'分' + CHAR(13) + CHAR(10) + 
				+ '<ShareDrinkFoodDetail>' +
				N'到期折現金額: ' + CONVERT(NVARCHAR,FORMAT(sms.wDrinkToCash,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) +
				 CHAR(13) + CHAR(10) + 
				 N'全月永利館總消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrTtlMonthlyExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
				 N'永利館積分還有: ' + CONVERT(NVARCHAR,FORMAT(sms.wNonShrBalAmt,'#,##0.####')) + N'分' + CHAR(13) + CHAR(10) +	
				 + '<NonShareDrinkFoodDetail>' +
				 N'下線總欠前消費: ' + CONVERT(NVARCHAR,FORMAT(sms.wBFExpenseAmt,'#,##0.####')) + N'元' + CHAR(13) + CHAR(10) + 
				 CHAR(13) + CHAR(10)	 +
				 N'(如有錯漏,以會籍部數據為準)' + 
				 CHAR(13) + CHAR(10) + 
				 N'如有任何查詢，請致電會籍部熱線：+853 2878 2781。',
				wSMSType = 'SMS_EXPDAILY_SH'
			FROM 
				#sSMS sms
			INNER JOIN
				mAgentLevel mal on mal.wLvlAgentCodeIn  = sms.wAgentCodeIn and mal.wLvlAgentCodeIn = mal.wAgentCodeIn and ISNULL(mal.wGroupHasCapital,0) = 1 and mal.wExpireYearMth=''
			LEFT JOIN
				--Get 股本
				(SELECT wAgentCodeIn,wCapitalAmt = SUM(wCapitalAmt) FROM eCreditTran ec INNER JOIN mCompany mc on ec.wCompNo = mc.wCompNo and wLocation = 'MACAU' WHERE ec.wStatus='O' GROUP BY wAgentCodeIn
				) mab1 on mab1.wAgentCodeIn = sms.wAgentCodeIn
			WHERE 
				ISNULL(wSMS,'')=''

		--Update 共通積分Detail
		UPDATE sms SET wSMS = REPLACE(wSMS,'<ShareDrinkFoodDetail>',
				REPLACE((SELECT N'共通館積分到期:' + CONVERT(NVARCHAR,FORMAT(wBalShare,'#,##0.####')) + N'分於 ' + CONVERT(NVARCHAR,(YEAR(wEndDate))) + N'年' + CONVERT(NVARCHAR,(MONTH(wEndDate))) + N'月' + CONVERT(NVARCHAR,(DAY(wEndDate))) + '日 \n' 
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
		UPDATE sms SET wSMS = REPLACE(wSMS,'<NonShareDrinkFoodDetail>',
				REPLACE((SELECT N'永利積分到期:' + CONVERT(NVARCHAR,FORMAT(wBalShare,'#,##0.####')) + N'分於 ' + CONVERT(NVARCHAR,(YEAR(wEndDate))) + N'年' + CONVERT(NVARCHAR,(MONTH(wEndDate))) + N'月' + CONVERT(NVARCHAR,(DAY(wEndDate))) + '日 \n' 
				FROM #ShrBalDtl Bl2
				WHERE sms.wAgentCodeIn = Bl2.wAgentCodeIn
				AND Bl2.wDrinkGrp = 1
				Group by wEndDate,wBalShare
				ORDER BY wEndDate ,wBalShare
				FOR XML PATH('')) ,'\n',CHAR(13) + CHAR(10)) )
		FROM 
			#sSMS sms
		INNER JOIN 
			#ShrBalDtl sbd on sms.wAgentCodeIn = sbd.wAgentCodeIn and sbd.wDrinkGrp = 1
			

		UPDATE sms SET wSMS = REPLACE(wSMS,'<NonShareDrinkFoodDetail>','')
		FROM #sSMS sms
		UPDATE sms SET wSMS = REPLACE(wSMS,'<ShareDrinkFoodDetail>','')
		FROM #sSMS sms
		----SEND SMS
		DECLARE @sUpdateCount AS INT,@sCTRowNo AS INT
		DECLARE @sSendDate AS DATETIME = GETDATE();
		DECLARE @sBatchNo AS NVARCHAR(20) =  FORMAT(@sSendDate,'yyyyMMddHHmmssfff')
		SELECT @sUpdateCount = COUNT(*)  FROM #sSMS WHERE ISNULL(wSMS,'') !=''
		EXEC dbo.spaGetRowID 10, 'eSMS', @sUpdateCount, @sCTRowNo OUTPUT
		SET @sCTRowNo = @sCTRowNo - @sUpdateCount

		;WITH UpdList AS (
			SELECT ROW_NUMBER() OVER (ORDER BY  wAgentCodeIn) as wRecNum, *
			FROM #sSMS
			WHERE  ISNULL(wSMS,'') !=''
		)

		--Insert eSMS
		INSERT INTO eSMS(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime,wShift,wSendGrp,wMessage,wSendDateTime,wType,wStatus,wUpdBy,wUpdDt,wIsSentUpLvl,wBatchNo)
			SELECT u.wRecNum + @sCTRowNo, 10, '1000000001', @sSendDate,@sSendDate,4,u.wAgentCodeIn + ';', u.wSMS,@sSendDate,u.wSMSType,'Q', '1000000001',@sSendDate,'N',@sBatchNo
			FROM UpdList u 

		--INSERT eSMSDtl
		EXEC dbo.spaGetRowID 10, 'eSMSDtl', @sUpdateCount, @sCTRowNo OUTPUT
		SET @sCTRowNo = @sCTRowNo - @sUpdateCount

		;WITH UpdList AS (
			SELECT ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS wRecNum, wAgentCodeIn,wSMSType,wTelSMS
			FROM #sSMS
			WHERE  ISNULL(wSMS,'') !=''
		)
		INSERT INTO eSMSDtl(RowID, wRefRowID,wAgentCodeIn,wTel,wSendDateTime,wStatus,wSendSMS)
			SELECT u.wRecNum + @sCTRowNo, e.RowID,u.wAgentCodeIn,u.wTelSMS,@sSendDate,'O','Y'
			FROM UpdList u 		
			INNER JOIN
			eSMS e on u.wAgentCodeIn + ';'  = e.wSendGrp and e.wType = u.wSMSType and e.wBatchNo = @sBatchNo


		DECLARE @sUsrID NVARCHAR(300)
		SELECT @sUsrID = wValue FROM mSysTable WHERE wItemCode='SMS_ID'
		DECLARE @sUsrPw NVARCHAR(300)
		SELECT @sUsrPw = wValue FROM mSysTable WHERE wItemCode='SMS_PW'
		DECLARE @sSMSURL NVARCHAR(300)
		SELECT @sSMSURL = wValue FROM mSysTable WHERE wItemCode='SMS_PROVIDER_URL'


		EXEC dbo.spaGetRowID 10, 'eAPILog', @sUpdateCount, @sCTRowNo OUTPUT
		SET @sCTRowNo = @sCTRowNo - @sUpdateCount

		/* remark for test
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

END



GO
