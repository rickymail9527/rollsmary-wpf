SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetCRMMarker]
(
	/*		
		exec spqGetCRMMarker '2100029757'
		exec spqGetCRMMarker '1000010180'
		exec spqGetCRMMarker '1000029859'
		exec spqGetCRMMarker '1600010270'
		;
	*/
	@pAgentCodeIn AS NVARCHAR(20)

)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE 
		@sOutstanding					AS NUMERIC(18,4),
		@sExpireOutstanding				AS NUMERIC(18,4),
		@sLstOverDueDay					AS INT,
		@sLstOverDueDayAmt				AS NUMERIC(18,4),
		@sCHOutstanding					AS NUMERIC(18,4),
		@sExpireCHOutstanding			AS NUMERIC(18,4),
		@sLstCHOverDueDay				AS INT,
		@sLstCHOverDueDayAmt			AS NUMERIC(18,4),
		@sYOutstanding					AS NUMERIC(18,4),
		@sExpireYOutstanding			AS NUMERIC(18,4),
		@sLstYOverDueDay				AS INT,
		@sLstYOverDueDayAmt				AS NUMERIC(18,4),
		@sFOutstanding					AS NUMERIC(18,4),
		@sExpireFOutstanding			AS NUMERIC(18,4),
		@sLstFOverDueDay				AS INT,
		@sLstFOverDueDayAmt				AS NUMERIC(18,4),
		@sPaymentMethod					AS NVARCHAR(500) ='',
		@sOutTtlStandingCount			AS NUMERIC(18,4) = 0,
		@sExpireOutStandingCount		AS NUMERIC(18,4) = 0,
		@sRtnTtlCount					As NUMERIC(18,4) = 0,
		@sRtnExpireCount				AS NUMERIC(18,4) = 0,
		@sRtnTtlAmt						AS NUMERIC(18,4) = 0,
		@sRtnExpireAmt					AS NUMERIC(18,4) = 0,

		@sTtlAmt						AS NUMERIC(18,4) = 0,	--歷來已簽金額 with Marker Status = C
		@sMaxLstOverDueDay				AS INT,					--歷來最長過期還款天數 with Marker Status = C count with wLastSettleDate
		@sTtlRtnAmt						AS NUMERIC(18,4) = 0,	--歷來還款金額 
		@sTtlOnTimeRtnAmt				AS NUMERIC(18,4) = 0,	--歷來"如期"還款金額 
		@sTtlExpireRtnAmt				AS NUMERIC(18,4) = 0,	--歷來"過期"還款金額

		@wGetUTCDate					AS Date = DATEADD(HOUR,8,GETUTCDATE())
		
	;WITH cteIOU AS(
		SELECT 
			wOutStanding			=  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) ,
			wExpireOutStanding		=  CASE WHEN  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay) > 0  THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			--用來Count 已過期的單
			wCount					=  CASE WHEN  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay) > 0  THEN 1 ELSE 0 END

		FROM 
			eIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			wIOUType = 'IOU'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			iou.wStatus = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
	)

	SELECT 
		@sOutTtlStandingCount		= @sOutTtlStandingCount + COUNT(*),
		@sExpireOutStandingCount	= @sExpireOutStandingCount + SUM(wCount),
		@sOutstanding				=  SUM(wOutStanding),
		@sExpireOutstanding			=  SUM(wExpireOutStanding)
		
	FROM cteIOU

	SELECT 
		TOP 1
			@sLstOverDueDayAmt  	=  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) ,
			@sLstOverDueDay		= ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay)

		FROM 
			eIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			wIOUType = 'IOU'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			iou.wStatus = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
		ORDER BY wCurDateTime,  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) DESC

	;WITH cteIOU AS(
		SELECT 
			wOutStanding			=  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) ,
			wExpireOutStanding		=  CASE WHEN  ((DATEDIFF(DAY, CONVERT(DATE,ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay) > 0  THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			--用來Count 已過期的單
			wCount					=  CASE WHEN  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay) > 0  THEN 1 ELSE 0 END

		FROM 
			eIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			wIOUType = 'CH'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			iou.wStatus = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
	)

	SELECT 
		@sOutTtlStandingCount		= @sOutTtlStandingCount + COUNT(*),
		@sExpireOutStandingCount	= @sExpireOutStandingCount + SUM(wCount),
		@sCHOutstanding				=  SUM(wOutStanding),
		@sExpireCHOutstanding		=  SUM(wExpireOutStanding)
	FROM cteIOU

	SELECT 
		TOP 1
			@sLstCHOverDueDayAmt  	=  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) ,
			@sLstCHOverDueDay		=  ((DATEDIFF(DAY, CONVERT(DATE,ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay)

		FROM 
			eIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			wIOUType = 'CH'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			iou.wStatus = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
		ORDER BY wCurDateTime,  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) DESC

	;WITH cteIOU AS(
		SELECT 
			wOutStanding			=  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) ,
			wExpireOutStanding		=  CASE WHEN  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@wGetUTCDate)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay) > 0  THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			--用來Count 已過期的單
			wCount					=  CASE WHEN  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@wGetUTCDate)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay) > 0  THEN 1 ELSE 0 END

		FROM 
			eSpecialIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			wType = 'F'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			(iou.wTranType Not In ('CWO','CIO'))
		And
			iou.wStatus = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
	)

	SELECT 
		@sOutTtlStandingCount		= @sOutTtlStandingCount + COUNT(*),
		@sExpireOutStandingCount	= @sExpireOutStandingCount + SUM(wCount),
		@sFOutstanding				=  SUM(wOutStanding),
		@sExpireFOutstanding		=  SUM(wExpireOutStanding)
	FROM cteIOU

	SELECT 
		TOP 1
			@sLstFOverDueDayAmt  	=  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) ,
			@sLstFOverDueDay		=  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@wGetUTCDate)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay)

		FROM 
			eSpecialIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			wType = 'F'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			(iou.wTranType Not In ('CWO','CIO'))
		And
			iou.wStatus = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
		ORDER BY wCurDateTime,  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) DESC

	;WITH cteIOU AS(
		SELECT 
			wOutStanding			=  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) ,
			wExpireOutStanding		=  CASE WHEN  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@wGetUTCDate)),CONVERT(DATE,@wGetUTCDate)) + 1)- iou.wCreditDay)  > 0  THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE 0 END,
			--用來Count 已過期的單
			wCount					=  CASE WHEN  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@wGetUTCDate)),CONVERT(DATE,@wGetUTCDate)) + 1)- iou.wCreditDay) > 0  THEN 1 ELSE 0 END

		FROM 
			eSpecialIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			wType = 'Y'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			(iou.wTranType Not In ('CWO','CIO'))
		And
			iou.wStatus = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
	)

	SELECT 
		@sOutTtlStandingCount		= @sOutTtlStandingCount + COUNT(*),
		@sExpireOutStandingCount	= @sExpireOutStandingCount + SUM(wCount),
		@sYOutstanding				=  SUM(wOutStanding),
		@sExpireYOutstanding		=  SUM(wExpireOutStanding)
	FROM cteIOU


	SELECT 
		TOP 1
			@sLstYOverDueDayAmt  	=  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) ,
			@sLstYOverDueDay		=  ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@wGetUTCDate)),CONVERT(DATE,@wGetUTCDate)) + 1) - iou.wCreditDay)

		FROM 
			eSpecialIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			wType = 'Y'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			(iou.wTranType Not In ('CWO','CIO'))
		And
			iou.wStatus = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
		ORDER BY wCurDateTime,  iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) DESC

	SELECT TOP 1 @sPaymentMethod = ISNULL(wPaymentMethod,'') FROM eCreditControl WHERE wAgentCodeIn = @pAgentCodeIn ORDER BY wUpdDt DESC 


	
	--該單曾過期還款的單
	;WITH cteIOURtn AS (
		SELECT 
				wRefNo =	ec.wRefNo
			FROM 
				eIOUTran e
			INNER JOIN 
				eIOUTran ec on ec.wRefNo = e.wRefNo
			WHERE 
		
				e.wTranType IN ('CIR','IR','SR')
			And
				ISNULL(e.wIsVoid,'')!='Y'
			And
				RIGHT(ec.wTranType, 1) = 'O'
		
			And
				ISNULL(ec.wIsVoid,'')!='Y'
			And
				e.wAgentCodeIn = @pAgentCodeIn
			And
				ec.wAgentCodeIn = @pAgentCodeIn
			And
				 ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(ec.wCheckOutDateTime,ec.wCurDateTime)),CONVERT(DATE,ISNULL(e.wCheckOutDateTime,e.wCurDateTime))) + 1) - ec.wCreditDay)  > 0 
			GROUP BY ec.wRefNo
		UNION
		SELECT 
				wRefNo =	ec.wRefNo
			FROM 
				eSpecialIOUTran e
			INNER JOIN 
				eSpecialIOUTran ec on ec.wRefNo = e.wRefNo
			WHERE 
		
				e.wTranType IN ('CIR','IR','SR')
			And
				ISNULL(e.wIsVoid,'')!='Y'
			And
				RIGHT(ec.wTranType, 1) = 'O'
		
			And
				ISNULL(ec.wIsVoid,'')!='Y'
			And
				e.wAgentCodeIn = @pAgentCodeIn
			And
				ec.wAgentCodeIn = @pAgentCodeIn
			And
				 ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(ec.wCheckOutDateTime,@wGetUTCDate)),CONVERT(DATE,e.wCurDateTime)) + 1) - ec.wCreditDay)  > 0 
			GROUP BY ec.wRefNo
	),
	--該單曾過期還款的金額
	cteIOURtnDetail AS (
		SELECT 
				wRefNo =	e.wRefNo,
				wRtnExpireAmt  = SUM(e.wAmountHKD)
			FROM 
				eIOUTran e
			LEFT JOIN 
				cteIOURtn ecr on e.wRefNo = ecr.wRefNo
			WHERE 
		
				e.wTranType IN ('CIR','IR','SR')
			And
				ISNULL(e.wIsVoid,'')!='Y'
			And
				e.wAgentCodeIn = @pAgentCodeIn
			And
				ecr.wRefNo IS NOT NULL
			GROUP BY e.wRefNo
		UNION
		SELECT 
				wRefNo =	e.wRefNo,
				wRtnExpireAmt  = SUM(e.wAmountHKD)
			FROM 
				eSpecialIOUTran e
			LEFT JOIN 
				cteIOURtn ecr on e.wRefNo = ecr.wRefNo
			WHERE 
		
				e.wTranType IN ('CIR','IR','SR')
			And
				ISNULL(e.wIsVoid,'')!='Y'
			And
				e.wAgentCodeIn = @pAgentCodeIn
			And
				ecr.wRefNo IS NOT NULL
			GROUP BY e.wRefNo
	),
	--該單過期未還款的金額
	cteIOURtnNeverDetail AS (
		SELECT 
				wRefNo =	ec.wRefNo,
				wRtnExpireAmt	= SUM(ec.wAmountHKD)
				
			FROM 
				eIOUTran ec 
			LEFT JOIN 
				cteIOURtn ecr on ec.wRefNo = ecr.wRefNo
			WHERE 
		
				RIGHT(ec.wTranType, 1) = 'O'
			And 
				ec.wStatus= 'O'
			And
				ISNULL(ec.wIsVoid,'')!='Y'
			And
				ec.wAgentCodeIn = @pAgentCodeIn
			And
				  ((DATEDIFF(DAY, CONVERT(DATE,ISNULL(ec.wCheckOutDateTime,ec.wCurDateTime)),CONVERT(DATE,@wGetUTCDate)) + 1) - ec.wCreditDay)  > 0 
			And 
				ecr.wRefNo IS NULL
			GROUP BY ec.wRefNo
		UNION
		SELECT 
				wRefNo =	ec.wRefNo,
				wRtnExpireAmt	= SUM(ec.wAmountHKD)
			FROM 
				eSpecialIOUTran ec 
			LEFT JOIN 
				cteIOURtn ecr on ec.wRefNo = ecr.wRefNo
			WHERE 
			
				RIGHT(ec.wTranType, 1) = 'O'
			And
				ISNULL(ec.wIsVoid,'')!='Y'
			And 
				ec.wStatus= 'O'
			And
				ec.wAgentCodeIn = @pAgentCodeIn
			And
				((DATEDIFF(DAY, CONVERT(DATE, ISNULL(ec.wCheckOutDateTime,@wGetUTCDate)),CONVERT(DATE,@wGetUTCDate)) + 1)- ec.wCreditDay)  > 0 
			And 
				ecr.wRefNo IS NULL
			GROUP BY ec.wRefNo
	),
	cteIOURtnExpire AS (
		SELECT 
			wRefNo,
			wRtnExpireAmt,
			wIsExpire = 'Y'
		FROM 
			cteIOURtnDetail 
	UNION
		SELECT 
			wRefNo,
			wRtnExpireAmt,
			wIsExpire = 'Y'
		FROM 
			cteIOURtnNeverDetail 

	)
	--沒有延期還款的單及金額
	,cteIOURtnNonExpire AS (
		SELECT 
				wRefNo =	ec.wRefNo,
				wRtnExpireAmt	= ec.wAmountHKD,
				wIsExpire = 'N'
				
			FROM 
				eIOUTran ec 
			LEFT JOIN 
				cteIOURtnExpire ecr on ec.wRefNo = ecr.wRefNo
			WHERE 
		
				RIGHT(ec.wTranType, 1) = 'O'
		
			And
				ISNULL(ec.wIsVoid,'')!='Y'
			And
				ec.wAgentCodeIn = @pAgentCodeIn
			And 
				ecr.wRefNo IS NULL
		
		UNION
		SELECT 
				wRefNo =	ec.wRefNo,
				wRtnExpireAmt	= ec.wAmountHKD,
				wIsExpire = 'N'
			FROM 
				eSpecialIOUTran ec 
			LEFT JOIN 
				cteIOURtnExpire ecr on ec.wRefNo = ecr.wRefNo
			WHERE 
		
				RIGHT(ec.wTranType, 1) = 'O'
			And
				ISNULL(ec.wIsVoid,'')!='Y'
			And
				ec.wAgentCodeIn = @pAgentCodeIn
			And 
				ecr.wRefNo IS NULL
			
	),cteIOURtnAll AS (
		SELECT 
			wRefNo,
			wRtnExpireAmt,
			wIsExpire
		FROM 
			cteIOURtnExpire 
	UNION
		SELECT 
			wRefNo,
			wRtnExpireAmt,
			wIsExpire
		FROM 
			cteIOURtnNonExpire 

	)

	
	SELECT 
		@sRtnTtlCount			=  COUNT(*),
		@sRtnExpireCount		=  SUM(CASE WHEN wIsExpire ='Y' THEN 1 ELSE 0 END ),
		@sRtnTtlAmt				=  SUM(wRtnExpireAmt),
		@sRtnExpireAmt			=  SUM(CASE WHEN wIsExpire ='Y' THEN wRtnExpireAmt ELSE 0 END )
	FROM cteIOURtnAll

	--歷來已簽金額 with Marker Status = C
	--歷來最長過期還款天數 with Marker Status = C count with wLastSettleDate
	;WITH cteIOUTTL AS(
		SELECT 
			wAmountHKD				=  SUM(iou.wAmountHKD),
			wTotSetAmtHKD			=  SUM(iou.wTotSetAmtHKD)
			--wMaxLstOverDueDay		=  MAX(CASE WHEN iou.wLastSettleDate IS NULL THEN 0 ELSE DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)), iou.wLastSettleDate + 1) - iou.wCreditDay END)
		FROM 
			eIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		--And
		--	wIOUType = 'IOU'
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
		UNION
		SELECT 
			wAmountHKD				=  SUM(iou.wAmountHKD),
			wTotSetAmtHKD			=  SUM(iou.wTotSetAmtHKD)
			--wMaxLstOverDueDay		=  MAX(CASE WHEN iou.wLastSettleDate IS NULL THEN 0 ELSE DATEDIFF(DAY, CONVERT(DATE, iou.wCurDateTime), iou.wLastSettleDate + 1) - iou.wCreditDay END)
		FROM 
			eSpecialIOUTran IOU
		WHERE 
			wAgentCodeIn = @pAgentCodeIn
		And
			RIGHT(iou.wTranType, 1) = 'O'
		And
			ISNULL(wIsVoid,'')!='Y'
		--And
		--	iou.wCheckOutDateTime IS NOT NULL
	)
	SELECT 
		@sTtlAmt					=  SUM(wAmountHKD),
		--@sMaxLstOverDueDay			=  MAX(wMaxLstOverDueDay),
		@sTtlRtnAmt					=  SUM(wTotSetAmtHKD)
	FROM cteIOUTTL 

	--歷來"如期"還款金額 
	--歷來"過期"還款金額
	--歷來最長過期還款天數 include Marker Status = C -- Count last return marker, because when void marker will update wrong date to wLastSettleDate
	Select 
		@sTtlOnTimeRtnAmt = @sTtlOnTimeRtnAmt + SUM(case when DATEDIFF(DAY,iou1.wExpireDateTime ,isnull(iou2.wCheckOutDateTime,iou2.wCurDateTime)) <= 0 then wAmountHKD else 0 end),
		@sTtlExpireRtnAmt = @sTtlExpireRtnAmt + SUM(case when DATEDIFF(DAY,iou1.wExpireDateTime ,isnull(iou2.wCheckOutDateTime,iou2.wCurDateTime)) > 0 then wAmountHKD else 0 end),
		@sMaxLstOverDueDay = MAX(DATEDIFF(DAY,iou1.wExpireDateTime,isnull(iou2.wCheckOutDateTime,iou2.wCurDateTime)))
	From
		(Select 
			wAgentCodeIn,
			wRefNo,
			isnull(wCheckOutDateTime,wCurDateTime) as wCheckOutDateTime,
			wCreditDay,
			Dateadd(day,wCreditDay,isnull(wCheckOutDateTime,wCurDateTime)) wExpireDateTime
		From 
			eIOUTran 
		where 
			wAgentCodeIn = @pAgentCodeIn 
		And 
			RIGHT(wTranType, 1) = 'O') as iou1
		left join
			eIOUTran as iou2 on iou1.wAgentCodeIn = iou2.wAgentCodeIn and iou1.wRefNo = iou2.wRefNo
		Where RIGHT(wTranType, 1) = 'R'
		And ISNULL(wIsVoid,'')!='Y'

	Select 
		@sTtlOnTimeRtnAmt = @sTtlOnTimeRtnAmt + SUM(case when DATEDIFF(DAY,iou1.wExpireDateTime ,isnull(iou2.wCheckOutDateTime,iou2.wCurDateTime)) <= 0 then wAmountHKD else 0 end),
		@sTtlExpireRtnAmt = @sTtlExpireRtnAmt + SUM(case when DATEDIFF(DAY,iou1.wExpireDateTime ,isnull(iou2.wCheckOutDateTime,iou2.wCurDateTime)) > 0 then wAmountHKD else 0 end),
		@sMaxLstOverDueDay = Case when @sMaxLstOverDueDay > MAX(DATEDIFF(DAY,iou1.wExpireDateTime,isnull(iou2.wCheckOutDateTime,iou2.wCurDateTime))) then @sMaxLstOverDueDay else MAX(DATEDIFF(DAY,iou1.wExpireDateTime,isnull(iou2.wCheckOutDateTime,iou2.wCurDateTime))) end
	From
		(Select 
			wAgentCodeIn,
			wRefNo,
			isnull(wCheckOutDateTime,wCurDateTime) as wCheckOutDateTime,
			wCreditDay,
			Dateadd(day,wCreditDay,isnull(wCheckOutDateTime,wCurDateTime)) wExpireDateTime
		From 
			eSpecialIOUTran 
		where 
			wAgentCodeIn = @pAgentCodeIn
		And 
			RIGHT(wTranType, 1) = 'O') as iou1
		left join
			eSpecialIOUTran as iou2 on iou1.wAgentCodeIn = iou2.wAgentCodeIn and iou1.wRefNo = iou2.wRefNo
		Where RIGHT(wTranType, 1) = 'R'
		And ISNULL(wIsVoid,'')!='Y'


	SELECT 
		wOutStanding			=	ISNULL(@sOutstanding,0),
		wExpireOutStanding		=	ISNULL(@sExpireOutstanding,0),
		wLstOverDueDay			=	ISNULL(@sLstOverDueDay,0),
		wLstOverDueDayAmt		=	ISNULL(@sLstOverDueDayAmt,0),
		wCHOutstanding			=	ISNULL(@sCHOutstanding,0),
		wCHExpireOutstanding	=	ISNULL(@sExpireCHOutstanding,0),
		wCHLstOverDueDay		=	ISNULL(@sLstCHOverDueDay,0),
		wCHLstOverDueDayAmt		=	ISNULL(@sLstCHOverDueDayAmt,0),
		wYOutstanding			=	ISNULL(@sYOutstanding,0),
		wYExpireOutstanding		=	ISNULL(@sExpireYOutstanding,0),
		wYLstOverDueDay			=	ISNULL(@sLstYOverDueDay,0),
		wYLstOverDueDayAmt		=	ISNULL(@sLstYOverDueDayAmt,0),
		wFOutstanding			=	ISNULL(@sFOutstanding,0),
		wFExpireOutstanding		=	ISNULL(@sExpireFOutstanding,0),
		wFLstOverDueDay			=	ISNULL(@sLstFOverDueDay,0),
		wFLstOverDueDayAmt		=	ISNULL(@sLstFOverDueDayAmt,0),
		wPaymentMethod			=	@sPaymentMethod,
		wOutTtlStandingCount	=	ISNULL(@sOutTtlStandingCount,0),
		wExpireOutStandingCount	=	ISNULL(@sExpireOutStandingCount,0),
		wTtlOutStandingAmt		=	ISNULL(@sOutstanding,0) + ISNULL(@sCHOutstanding,0) + ISNULL(@sYOutstanding,0) + ISNULL(@sFOutstanding,0),
		wTtlExpireOutStandingAmt=	ISNULL(@sExpireOutstanding,0) + ISNULL(@sExpireCHOutstanding,0) + ISNULL(@sExpireYOutstanding,0) + ISNULL(@sExpireFOutstanding,0),
		wRtnTtlCount			=	ISNULL(@sRtnTtlCount,0),
		wRtnExpireCount			=	ISNULL(@sRtnExpireCount,0),
		wRtnTtlAmt				=	ISNULL(@sRtnTtlAmt,0),
		wRtnExpireAmt			=	ISNULL(@sRtnExpireAmt,0),
		wTtlAmt					=	ISNULL(@sTtlAmt,0),						--歷來已簽金額 with Marker Status = C
		wTtlRtnAmt				=	ISNULL(@sTtlRtnAmt,0),					--歷來還款金額
		wTtlOnTimeRtnAmt		=	ISNULL(@sTtlOnTimeRtnAmt,0),			--歷來"如期"還款金額
		wTtlExpireRtnAmt		=	ISNULL(@sTtlExpireRtnAmt,0),			--歷來"過期"還款金額
		wMaxLstOverDueDay		=	case when ISNULL(@sMaxLstOverDueDay,0) < 0 then 0 else ISNULL(@sMaxLstOverDueDay,0) end		--歷來最長過期還款天數 include Marker Status = C -- Count last return marker, because when void marker will update wrong date to wLastSettleDate
END

GO
