SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Batch submitted through debugger: SQLQuery20.sql|7|0|C:\Users\rickson\AppData\Local\Temp\~vsCD4F.sql

CREATE PROCEDURE [dbo].[spaChipMovementCentre] (
    @pRtnCode 				INT = 0 OUTPUT,
	@pErrMessage			NVARCHAR(MAX) = '' OUTPUT,
    @pSessionInfo			NVARCHAR(255) = '',
    @pIsReturnUpdatedData	VARCHAR(1) = 'Y',
	@pMainCompNo			INT,
    @pCompNo				INT,
    @pCageCodeIn			varchar(14),			
    @pUserLineGrp			NVARCHAR(10),
	@pXMLChipTran			XML,
    @pXMLIOUTran			XML,
    @pXMLCapitalTran		XML,
    @pXMLSpecialIOUTran		XML,
    @pXMLPenaltyTran		XML = '',
	@pXMLMonthlyInterest	XML = ''
    
)
------------------------------------------------------------------------------
-- Created By:	Jay
-- Date: 		2013-08-16
-- Remark: 		All chip withdraw action, All data is new record
------------------------------------------------------------------------------
AS
BEGIN
	SET XACT_ABORT ON; 
	SET NOCOUNT ON;
    SELECT @pRtnCode = -1, @pErrMessage = 'INIT';
/*  
  -- VS EDMX  
    SELECT
	    RowID		= CAST(0 AS	BIGINT),
    	wTable		= CAST('' AS VARCHAR(50)),
        wInputRowID	= CAST(0 AS	BIGINT),
        wCageTotal	= CAST(0 AS	NUMERIC(18, 4)),
        wGrpTotal	= CAST(0 AS	NUMERIC(18, 4)),
        wGrpAllTotal= CAST(0 AS	NUMERIC(18, 4))
    
*/
    DECLARE 
    	@sDocHandleChipTran			INT,
        @sDocHandleCapitalTran		INT,
        @sDocHandleIOUTran			INT,
        @sDocHandleSIOUTran			INT,
		@sDocHandleMonthlyInterest	INT,
		@sDocHandleIOUPenalty		INT,
		@sBeginTranCount			INT
        
    DECLARE
    	@sPenaltyRID				BIGINT = 0
        
    CREATE TABLE #rtn (
	    RowID			BIGINT,
    	wTable			VARCHAR(50),
        wInputRowID		BIGINT,
        wCageTotal		NUMERIC(18, 4),
        wGrpTotal		NUMERIC(18, 4),
        wGrpAllTotal	NUMERIC(18, 4)        
    )
	    
    BEGIN TRY

	-- Keep the Last Trancount
	set @sBeginTranCount=@@trancount

    EXEC sp_xml_preparedocument @sDocHandleChipTran OUTPUT, @pXMLChipTran
	EXEC sp_xml_preparedocument @sDocHandleCapitalTran OUTPUT, @pXMLCapitalTran
    EXEC sp_xml_preparedocument @sDocHandleIOUTran OUTPUT, @pXMLIOUTran
    EXEC sp_xml_preparedocument @sDocHandleSIOUTran OUTPUT, @pXMLSpecialIOUTran    
	EXEC sp_xml_preparedocument @sDocHandleMonthlyInterest OUTPUT, @pXMLMonthlyInterest    
	EXEC sp_xml_preparedocument @sDocHandleIOUPenalty OUTPUT, @pXMLPenaltyTran    

    SELECT
    	*
    INTO
    	#sChipTran
    FROM OPENXML (@sDocHandleChipTran, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wDate DATE, 
        wCurDateTime DATETIME2(7), wShift CHAR(1), wOrgDate DATETIME2(7), 
        wCounter VARCHAR(2), wTranType VARCHAR(2), wAgentCodeIn varchar(14), 
		wCurrCode varchar(3),wFxRate NUMERIC(12,6),
        wDepositor NVARCHAR(50), wRefNo VARCHAR(15), wChipCode varchar(10), 
        wCashChip NUMERIC(18, 4), wNNChip NUMERIC(18, 4), wCashChip_ToNew NUMERIC(18, 4), 
        wNNChip_ToNew NUMERIC(18, 4), wStoreType VARCHAR(10), wType CHAR(1), 
        wRemark NVARCHAR(500), wStatus CHAR(1), wLastSettleDate DATETIME, 
        wTotSetAmt_Cash NUMERIC(18, 4), wTotSetAmt_NN NUMERIC(18, 4), wPeriodCodeIn VARCHAR(14), 
        wPrtPage INT, wPrtRow INT, wLinkRefNo VARCHAR(15),wMonthlyRowID BIGINT, wGuid VARCHAR(30), 
        wUpdBy BIGINT, wUpdDt DATETIME2(7), wGrpTotAmt_Cash NUMERIC(18, 4), 
        wIsInternal CHAR(1),wIsTransfer CHAR(1), wIsInterest CHAR(1), 
        wInterestYearMth VARCHAR(6), wAuthBy BIGINT, wIOURefNo VARCHAR(15), 
        wGuidType VARCHAR(15), wCustomerRid BIGINT, 
        wSettleInstantTranNo NVARCHAR(20)
    )
    
    SELECT
    	*
    INTO
    	#sCapitalTran
    FROM OPENXML (@sDocHandleCapitalTran, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wDate DATE, 
        wCurDateTime DATETIME2(7), wShift CHAR(1), wOrgDate DATETIME2(7), 
        wTranType VARCHAR(2), wAgentCodeIn varchar(14), 
		wCurrCode varchar(3),wFxRate NUMERIC(12,6),
        wDepositor NVARCHAR(50), wRefNo VARCHAR(15), wChipCode varchar(10), 
        wAmount NUMERIC(18, 6), wAmount_ToNew NUMERIC(18, 6), wDayIssueInterest SMALLINT, 
        wType CHAR(1), wRemark NVARCHAR(500), wStatus CHAR(1), 
        wLastSettleDate DATE, wTotSetAmt NUMERIC(18, 6), wGrpTotAmt NUMERIC(18, 6), 
        wPeriodCodeIn VARCHAR(14), wPrtPage INT, wPrtRow INT, 
        wLinkRefNo VARCHAR(15), wGuid VARCHAR(30), wUpdBy BIGINT, 
        wUpdDt DATETIME2(7), wIsInternal CHAR(1), wIsInterest CHAR(1), 
        wInterestYearMth VARCHAR(6), wAuthBy BIGINT, wCustomerRid BIGINT, 
        wRate NUMERIC(7, 4), wIsIncludeCredit CHAR(1)
    )
    
    SELECT
    	*
    INTO
    	#sIOUTran
    FROM OPENXML (@sDocHandleIOUTran, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wDate DATE, 
        wCurDateTime DATETIME2(7), wCheckOutDateTime DATETIME2(7), wShift CHAR(1), wCounter CHAR(1), 
        wTranType VARCHAR(5), wIOUType VARCHAR(10), wAgentCodeIn varchar(14), 
		wAgentCodeInRoll varchar(14), wAgentStaff NVARCHAR(100), 
        wBorrower NVARCHAR(100), wOrgDate DATETIME2(7), wRefNo VARCHAR(15), 
        wCurrCode varchar(3),wFxRate NUMERIC(12,6), wAmount NUMERIC(18, 4), 
		wAmountHKD NUMERIC(18, 4),wAmount_ToNew NUMERIC(18, 4) ,wAmount_ToNewHKD NUMERIC(18, 4), 
        wCreditDay INT, wPenaltyRate NUMERIC(18, 4), wRemark NVARCHAR(500), 
        wGuarantorCodeIn varchar(14), wChqCodeIn VARCHAR(14), 
        wStatus CHAR(1), wLastSettleDate DATE, wTotSetAmt NUMERIC(18, 4), wTotSetAmtHKD NUMERIC(18, 4), 
        wReferRID VARCHAR(15), wLinkRefNo VARCHAR(15), 
        wPeriodCodeIn VARCHAR(14), wUpdBy BIGINT, wUpdDt DATETIME2(7), 
        wReturnType VARCHAR(10), wAuthBy BIGINT, wConditionType VARCHAR(10), 
        wIsMthInterestIOU VARCHAR(1), wAgentCodeInFroze varchar(14), 
        wFrozeDt DATETIME2(7), wPenaltyRtnAmount NUMERIC(18, 4),wPenaltyRtnAmountHKD NUMERIC(18, 4), wPenaltyRtnRid BIGINT, 
        wCustomerRid BIGINT, wVoidRid BIGINT, wIsVoid CHAR(1), 
        wCageTotal NUMERIC(18, 4), wGroupTotal NUMERIC(18, 4), wGroupAllTotal NUMERIC(18, 4), 
        wEliteCodeIn VARCHAR(14), wSettleCompNo INT
    )
    
    SELECT
    	*
    INTO
    	#sSIOUTran
    FROM OPENXML (@sDocHandleSIOUTran, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wDate DATE, wLoanDateTime DATETIME2(7), wCurDateTime DATETIME2(7), wCheckOutDateTime DATETIME2(7),
        wInputDateTime DATETIME2(7), wShift CHAR(1), wCounter VARCHAR(50), wType VARCHAR(50), wTranType VARCHAR(50), 
        wIOUType VARCHAR(50), wSite NVARCHAR(15), wBetLocation NVARCHAR(50), wAgentCodeIn varchar(14),
		wAgentCodeInRoll varchar(14), 
        wAgentCodeInFroze varchar(14), wAgentStaff NVARCHAR(100), wGuarantorCodeIn varchar(14), wCustomerRid BIGINT, wOrgDate DATETIME, 
        wRefNo VARCHAR(15), wCurrCode varchar(3), wFxRate NUMERIC(12,6), wAmount NUMERIC(18, 4), wAmountForeign NUMERIC(18, 4), wAmountHKD NUMERIC(18, 4), wCreditDay INT, 
        wPenaltyRate NUMERIC(18, 4), wRemark NVARCHAR(500), wChqCodeIn VARCHAR(14), wStatus CHAR(1), wLastSettleDate DATE, 
        wTotSetAmt NUMERIC(18, 4), wTotSetAmtHKD NUMERIC(18, 4), wReferRID VARCHAR(50), wLinkRefNo VARCHAR(15), wPeriodCodeIn VARCHAR(14), wReturnType VARCHAR(10), 
        wConditionType VARCHAR(10), wIsMthInterestIOU CHAR(1), wPenaltyRtnAmount NUMERIC(18, 4),wPenaltyRtnAmountHKD NUMERIC(18, 4), wPenaltyRtnRid BIGINT, wUpdBy BIGINT, 
        wUpdDt DATETIME2(7), wFrozeDt DATETIME2(7), wAuthBy BIGINT, wGroupTotal NUMERIC(18, 4), wGroupAllTotal NUMERIC(18, 4), wIsVoid CHAR(1), wVoidRid BIGINT, 
        wSettleCompNo INT, wSettleCurrCode varchar(3), wFxRateHKD NUMERIC(12,6)
    )

	
    SELECT
    	*
    INTO
    	#sMonthlyInterest
    FROM OPENXML (@sDocHandleMonthlyInterest, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wShift CHAR(1), wAgentCodeIn VARCHAR(14),
		wCurrCode varchar(3),wFxRate NUMERIC(12,6), wCapitalTranRid BIGINT, 
		wCustomerRid BIGINT, wRefNo VARCHAR(15), wDepositDateTime DATETIME2(7),
		wYearMth VARCHAR(6),wTtlCapitalAmount NUMERIC(18,4),wTtlRolling NUMERIC(22,4),wIsPartialPoint char(1),wOrgPoint NUMERIC(18,4),wPoint NUMERIC(18,4),wOrgInterestAmount NUMERIC(18,4),
		wConfrimPoint NUMERIC(18,4),wInterestDate DATE, wCapitalAmount NUMERIC(18, 4), 
		wRate NUMERIC(7, 4), wInterestAmount NUMERIC(18, 4), wTtlPenalty NUMERIC(18, 4), wOrgChargePenalty NUMERIC(18, 4), wChargePenalty NUMERIC(18, 4), wRealPenalty NUMERIC(18, 4), 
		wRealInterestAmount NUMERIC(18, 4), wConfrimInterestAmount NUMERIC(18, 4), wConfrimPenalty NUMERIC(18, 4), wPeriodCodeIn VARCHAR(14), 
		wCurDateTime DATETIME2(7), wPenaltyID BIGINT, wRemark NVARCHAR(1000), wStatus CHAR(1), wCrtBy BIGINT, wUpdBy BIGINT, wUpdDt DATETIME2(7),wGuid VARCHAR(30)
    )

	CREATE TABLE #rtnPenalty (
			RowID BIGINT, 
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wDate DATETIME, 
			wShift CHAR(1), 
			wCurDateTime DATETIME,
			wPeriodCodeIn VARCHAR(14), 
			wTranNo VARCHAR(15), 
			wAgentCodeIn varchar(14), 
			wCurrCode VARCHAR(3),
			wFxRate NUMERIC(12,6),
			wInAmt NUMERIC(18,4),
			wInAmtHKD NUMERIC(18,4),
			wOutAmt NUMERIC(18,4), 
			wOutAmtHKD NUMERIC(18,4), 
			wSettleTranNo VARCHAR(15),
			wTotSettleAmt NUMERIC(18,4), 
			wTotSettleAmtHKD NUMERIC(18,4), 
			wItemType NVARCHAR(15), 
			wRemark NVARCHAR(150), 
			wUpdBy BIGINT, 
			wUpdDt DATETIME, 
			wRefNo VARCHAR(15), 
			wIOURid BIGINT, 
			wCreateDate DATETIME, 
			wAmount NUMERIC(18,4), 
			wAmountHKD NUMERIC(18,4), 
			wCreditDays INT, 
			wPenaltyStartDate DATETIME, 
			wBFRemain NUMERIC(18,4), 
			wBFRemainHKD NUMERIC(18,4), 
			wRtnAmt NUMERIC(18,4), 
			wRtnAmtHKD NUMERIC(18,4), 
			wRtnDate DATETIME, 
			wPenaltyDays INT, 
			wPenaltyRate NUMERIC(18,4), 
			wCurPenalty NUMERIC(18,4), 
			wCurPenaltyHKD NUMERIC(18,4), 
			wRemainAmt NUMERIC(18,4), 
			wRemainAmtHKD NUMERIC(18,4), 
			wDisable_Permanent SMALLINT, 
			wDisable_Current SMALLINT, 
			wStatus VARCHAR(10), 
			wActionType VARCHAR(10), 
			wLastSettleDate DATETIME, 
			wPenaltyRID BIGINT, 
			wSystem VARCHAR(1), 
			wYearMth VARCHAR(6), 
			wLastGenDate DATETIME,
			wPenaltyRemark NVARCHAR(MAX)
			)



   --For Update Field wDate DateTime Format to Date Format Example: 2014-12-19 10:23:52.500 To 2014-12-19 00:00:00.000(跟eCompShit For 保險用)
   UPDATE chip SET wDate = ecs.wDate
   FROM #sChipTran chip
   INNER JOIN eCompShift ecs  ON chip.wCompNo = ecs.wCompNo 
   WHERE 
		chip.wDate != DATEADD(dd, 0, DATEDIFF(dd, 0, chip.wDate))
	AND 
		chip.wDate BETWEEN ecs.wStartDateTime AND CASE WHEN ecs.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE ecs.wEndDateTime END

   UPDATE captial SET wDate = ecs.wDate
   FROM #sCapitalTran captial
   INNER JOIN eCompShift ecs  ON captial.wCompNo = ecs.wCompNo 
   WHERE 
		captial.wDate != DATEADD(dd, 0, DATEDIFF(dd, 0, captial.wDate))
	AND 
		captial.wDate BETWEEN ecs.wStartDateTime AND CASE WHEN ecs.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE ecs.wEndDateTime END

   UPDATE iou SET wDate = ecs.wDate
   FROM #sIOUTran iou
   INNER JOIN eCompShift ecs  ON iou.wCompNo = ecs.wCompNo 
   WHERE 
		iou.wDate != DATEADD(dd, 0, DATEDIFF(dd, 0, iou.wDate))
	AND 
		iou.wDate BETWEEN ecs.wStartDateTime AND CASE WHEN ecs.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE ecs.wEndDateTime END


	UPDATE iou SET wDate = ecs.wDate
	FROM #sSIOUTran iou
	INNER JOIN eCompShift ecs  ON iou.wCompNo = ecs.wCompNo 
	WHERE 
		iou.wDate != DATEADD(dd, 0, DATEDIFF(dd, 0, iou.wDate))
	AND 
		iou.wDate BETWEEN ecs.wStartDateTime AND CASE WHEN ecs.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE ecs.wEndDateTime END



   ------------------------------------------------------------------
    --Valid transaction Input, [ChipTran: {CS, CR}], [IOUTran, SIOUTran: {SR, IR, CIR, TSR}], [CapitalTran: {CS}]
    DECLARE @sCntWrongTranTypeCnt		INT = 0
    SELECT 
    	@sCntWrongTranTypeCnt = @sCntWrongTranTypeCnt + COUNT(*)
    FROM
    	#sCapitalTran
    WHERE
    	wTranType != 'CS'
        
    SELECT 
    	@sCntWrongTranTypeCnt = @sCntWrongTranTypeCnt + COUNT(*)
    FROM
    	#sIOUTran
    WHERE
    	RIGHT(wTranType, 1) != 'R'
        
    SELECT 
    	@sCntWrongTranTypeCnt = @sCntWrongTranTypeCnt + COUNT(*)
    FROM
    	#sSIOUTran
    WHERE
    	RIGHT(wTranType, 1) != 'R'
        
    IF @sCntWrongTranTypeCnt > 0 BEGIN
    	SET @pRtnCode = 1;
        SET @pErrMessage = 'IMPROPER_TRANTYPE';
        RAISERROR (@pErrMessage, 11, 1);
    END  
    
    --If it is transfer, summation of amount have to be ZERO
    DECLARE	@sChipTranTotalAmount		NUMERIC(18,4)
    SELECT @sChipTranTotalAmount = SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wCashChip) FROM #sChipTran 
    IF (SELECT COUNT(*) FROM #sIOUTran) + (SELECT COUNT(*) FROM #sSIOUTran) > 0 BEGIN
    	DECLARE 
        	@sIOUAmount		NUMERIC(18,4) = 0
        
        SELECT 
        	@sIOUAmount = @sIOUAmount + SUM(wAmount + wPenaltyRtnAmount)
        FROM
        	#sIOUTran
            
        SELECT 
        	@sIOUAmount = @sIOUAmount + SUM(wAmount + wPenaltyRtnAmount)
        FROM
        	#sSIOUTran
            
    	IF @sChipTranTotalAmount != -1 * @sIOUAmount BEGIN
        	SET @pRtnCode = 2;
        	SET @pErrMessage = 'IOU_RETURN_AMOUNT_NOT_MATCH';
        	RAISERROR (@pErrMessage, 11, 1);
        END
    END
    
    IF (SELECT COUNT(*) FROM #sCapitalTran) > 0 BEGIN
    	DECLARE 
        	@sCapitalAmount		NUMERIC(18,4) = 0
        
        SELECT 
        	@sCapitalAmount = @sCapitalAmount + SUM(wCashAmount)
        FROM
        	#sCapitalTran
            
    	IF @sChipTranTotalAmount != -1 * @sCapitalAmount BEGIN
        	SET @pRtnCode = 3;
        	SET @pErrMessage = 'CAPITAL_AMOUNT_NOT_MATCH';
        	RAISERROR (@pErrMessage, 11, 1);
        END
    END 
   
    --Check Chip Balance
    DECLARE @sCntOverWithDraw			INT = 0
	DECLARE @sOverWithDrawAgent	nvarchar(30), @sOverWithDrawCompNo int
	DECLARE @sCashChip			numeric(18,4) =0
	DECLARE @sStoreCashChip		numeric(18,4) =0
	DECLARE @sLocationGrp varchar(15)
		SELECT TOP 1 @sLocationGrp = wLocationGrp FROM #sChipTran c INNER JOIN mCompany mc ON c.wCompNo  = mc.wCompNo

	-- SELECT * FROM #sChipTran
    ;WITH cteThisTranWithdraw AS (
	    SELECT
    		ct.wCompNo, ct.wAgentCodeIn, a.wAgentCode_Display,ct.wCurrCode, SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END * wCashChip) AS wCashChip
	    FROM
    		#sChipTran ct
	    INNER JOIN
    		mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn AND a.wType IN ('AGENT','STORE') AND a.wStoreNegative != 'Y'
		INNER JOIN
        	(SELECT wAgentCodeIn FROM #sChipTran WHERE wTranType = 'CR' GROUP BY wAgentCodeIn) AS aFil ON aFil.wAgentCodeIn = a.wAgentCodeIn
	    GROUP BY 
    		ct.wCompNo, ct.wAgentCodeIn, a.wAgentCode_Display, ct.wCurrCode
    )
    
    SELECT top 1
    	@sCntOverWithDraw = 1,
		@sOverWithDrawCompNo = cte.wCompNo,
		@sOverWithDrawAgent = cte.wAgentCode_Display ,
		@sCashChip = ISNULL(cte.wCashChip, 0),
		@sStoreCashChip = ISNULL(ab.wStoreCashChip, 0)
    FROM
    	cteThisTranWithdraw cte
    LEFT JOIN
    	mAgentBal ab ON cte.wAgentCodeIn = ab.wAgentCodeIn AND cte.wCompNo = ab.wCompNo and cte.wCurrCode = ab.wCurrCode
    WHERE
    	ISNULL(cte.wCashChip, 0) + ISNULL(ab.wStoreCashChip, 0) < 0

	IF isnull(@sCntOverWithDraw,0) > 0 BEGIN
    	SET @pRtnCode = 4;
        SET @pErrMessage = 'OVER_WITHDRAW ' +convert(nvarchar(10), @sCntOverWithDraw) + ',CompNo:' +convert(nvarchar(5), @sOverWithDrawCompNo)+ ','+ isnull(@sOverWithDrawAgent,'')
							+ N',提:'+convert(nvarchar(20), isnull(@sCashChip,0))+ N',存卡:'+convert(nvarchar(20), isnull(@sStoreCashChip,0));
        RAISERROR (@pErrMessage, 11, 1);
    END


	--Check Out of Hold Store Cash Chip And Out of StoreNegativeAmt
	DECLARE @sCntHoldStoreChecking INT=0
        ;WITH cteChipTranBalance AS(
    		SELECT 
				 ct.wAgentCodeIn as wAgentCodeIn,ct.wCurrCode, SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END * ct.wCashChip) as wCashChip
			FROM
				#sChipTran ct
			INNER JOIN
    			mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn AND a.wType IN ('AGENT','STORE') 
			WHERE
				ct.wType = 'B'
			GROUP BY
				ct.wAgentCodeIn,ct.wCurrCode
		)

		SELECT 
			@sCntHoldStoreChecking=COUNT(*)
		FROM
			cteChipTranBalance as ctb 
		GROUP BY 
			ctb.wAgentCodeIn,ctb.wCurrCode
		HAVING
        	SUM(ISNULL(wCashChip, 0))  < 0

	IF (@sCntHoldStoreChecking > 0 ) BEGIN
		DECLARE @sCntHoldStoreCashChip INT=0
		
        ;WITH cteChipTranBalance AS(
    		SELECT 
				 ct.wAgentCodeIn, ct.wCurrCode, wCashChip = SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END * ct.wCashChip)
			FROM
				#sChipTran ct
			INNER JOIN
    			mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn AND a.wType IN ('AGENT','STORE') AND a.wStoreNegative != 'Y'
			WHERE
				ct.wType = 'B'
			GROUP BY
				ct.wAgentCodeIn, ct.wCurrCode
			HAVING SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END * ct.wCashChip) < 0
		),
        cteAgentBal AS (
        	SELECT
            	ab.wAgentCodeIn, ab.wCurrCode, wStoreCashChip = SUM(wStoreCashChip), wHoldChipAmt = SUM(ISNULL(wHoldChipAmt, 0))
            FROM
            	mAgentBal ab WITH (NOLOCK)
			INNER JOIN	
				mCompany mc ON ab.wCompNo = mc.wCompNo 
            INNER JOIN
            	cteChipTranBalance ctb ON ab.wAgentCodeIn = ctb.wAgentCodeIn and ab.wCurrCode = ctb.wCurrCode
            GROUP BY
            	ab.wAgentCodeIn, ab.wCurrCode
			HAVING 
    	    	SUM(ISNULL(wHoldChipAmt, 0))!= 0 
        )
                
		SELECT 
			@sCntHoldStoreCashChip=COUNT(*)
		FROM
			cteChipTranBalance as ctb 
		INNER JOIN 
			cteAgentBal ab WITH (NOLOCK) on ctb.wAgentCodeIn=ab.wAgentCodeIn and ctb.wCurrCode = ab.wCurrCode
		GROUP BY 
			ab.wAgentCodeIn, ab.wCurrCode
		HAVING
        	SUM(ISNULL(wHoldChipAmt, 0)) > SUM(ISNULL(ab.wStoreCashChip, 0)) + SUM(ISNULL(ctb.wCashChip, 0))

		
		IF  @sCntHoldStoreCashChip > 0 BEGIN
    		SET @pRtnCode = 4;
			SET @pErrMessage = N'提款或轉帳數結餘不可少於Hold存卡數';
			RAISERROR (@pErrMessage, 11, 1);
		END

		DECLARE @sCntStoreNegative INT=0
        ;WITH cteChipTranBalance AS(
    		SELECT 
				 ct.wAgentCodeIn as wAgentCodeIn, ct.wCurrCode as wCurrCode, SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END * ct.wCashChip) as wCashChip,Max(a.wStoreNegativeAmt) as wStoreNegativeAmt
			FROM
				#sChipTran ct
			INNER JOIN
    			mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn AND a.wType IN ('AGENT','STORE') AND a.wStoreNegative = 'Y'
			WHERE
				ct.wType = 'B'
			GROUP BY
				ct.wAgentCodeIn,ct.wCurrCode
		),
        cteAgentBal AS (
        	SELECT
            	ab.wAgentCodeIn,ab.wCurrCode, wStoreCashChip = SUM(wStoreCashChip)
            FROM
            	mAgentBal ab WITH (NOLOCK)
			INNER JOIN 
				mCompany mc ON ab.wCompNo = mc.wCompNo 
            INNER JOIN
            	cteChipTranBalance ctb ON ab.wAgentCodeIn = ctb.wAgentCodeIn and ab.wCurrCode =ctb.wCurrCode
            GROUP BY
            	ab.wAgentCodeIn, ab.wCurrCode
			HAVING 
    	    	SUM(ISNULL(wHoldChipAmt, 0))!= 0 
        )
                
		SELECT 
			@sCntStoreNegative=COUNT(*)
		FROM
			cteChipTranBalance as ctb 
		INNER JOIN 
			cteAgentBal ab WITH (NOLOCK) on ctb.wAgentCodeIn=ab.wAgentCodeIn and ctb.wCurrCode = ab.wCurrCode
		GROUP BY 
			ab.wAgentCodeIn, ab.wCurrCode
		HAVING
        	MAX(ISNULL(wStoreNegativeAmt, -1000000000)) > SUM(ISNULL(ab.wStoreCashChip, 0)) + SUM(ISNULL(ctb.wCashChip, 0))

		
		DECLARE @sChkCurrCode varchar(3) 
		SELECT Top 1 @sChkCurrCode = wCurrCode FROM #sChipTran

		IF  @sCntStoreNegative > 0 AND @sChkCurrCode = 'HKD' AND @sLocationGrp = 'mac01' BEGIN
    		SET @pRtnCode = 4;
			SET @pErrMessage = N'提款或轉帳數結餘不可少於負數限額';
			RAISERROR (@pErrMessage, 11, 1);
		END

    END

    -- IOU, check IOU outstanding
    DECLARE 
    	@sCntIOUOverSettle			INT = 0,
        @sCntSIOUOverSettle			INT = 0
    
    ;WITH cteIOUSettle AS (
	    SELECT
    		wAgentCodeIn, wRefNo, (CASE WHEN RIGHT(wTranType,1) = 'O' THEN 1 ELSE -1 END * wAmount) AS wAmount
	    FROM
    		#sIOUTran
    )

	SELECT
    	@sCntIOUOverSettle = COUNT(*)
    FROM
    	cteIOUSettle tmpIOU
    INNER JOIN
    	eIOUTran iou ON tmpIOU.wAgentCodeIn = iou.wAgentCodeIn AND tmpIOU.wRefNo = iou.wRefNo AND RIGHT(iou.wTranType, 1) = 'O'
    WHERE
    	tmpIOU.wAmount > (iou.wAmount - iou.wTotSetAmt)
    
    IF @sCntIOUOverSettle > 0 BEGIN
    	SET @pRtnCode = 5;
        SET @pErrMessage = 'OVER_IOU_SETTLEMENT';
        RAISERROR (@pErrMessage, 11, 1);
    END
    
    ;WITH cteSIOUSettle AS (
	    SELECT
    		wAgentCodeIn, wRefNo, (CASE WHEN RIGHT(wTranType,1) = 'O' THEN 1 ELSE -1 END * wAmountHKD) AS wAmount
	    FROM
    		#sSIOUTran
    )

	SELECT
    	@sCntSIOUOverSettle = COUNT(*)
    FROM
    	cteSIOUSettle tmpIOU
    INNER JOIN
    	eSpecialIOUTran iou ON tmpIOU.wAgentCodeIn = iou.wAgentCodeIn AND tmpIOU.wRefNo = iou.wRefNo AND RIGHT(iou.wTranType, 1) = 'O'
    WHERE
		wType In ('Y', 'F')
    	And tmpIOU.wAmount > (iou.wAmountHKD - iou.wTotSetAmt)
    
    IF @sCntSIOUOverSettle > 0 BEGIN
    	SET @pRtnCode = 6;
        SET @pErrMessage = 'OVER_SIOU_SETTLEMENT';
        RAISERROR (@pErrMessage, 11, 1);
    END
    
    --Penalty, check over settle IOU Penalty
    

	--Perform transaction Insert
	IF @sBeginTranCount = 0
    	BEGIN transaction chipMovement;
    ELSE
    	SAVE transaction chipMovement;
   		
    DECLARE 
       		@sRowID		BIGINT,
            @sNewRowID	BIGINT
        

		Declare @sYearMth varchar(6)
		SET @sYearMth = convert(nvarchar(6), getdate(), 112);
			----GET wFxRate 
			Select wCurr as wCurrCode,wFxRate 
			INTO #CurrPeriodSet
			from 
				dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '')
	

			-----------------------------
        -- ChipTran
        PRINT 'BEGIN eChipTran';
		IF (SELECT COUNT(*) FROM #sChipTran) > 0 BEGIN
        	UPDATE
            	ct
            SET
            	wCustomerRID = c.RowID
            FROM
            	#sChipTran ct
            LEFT JOIN
            	mCustomer c WITH (NOLOCK) ON ct.wAgentCodeIn = c.wAgentCodeIn AND ct.wDepositor = c.wCustCname AND c.wStatus='A'
            WHERE
            	ct.wCustomerRid IS NULL
            AND
            	c.RowID IS NOT NULL
                
			----UPDATE wFxRate And Amount
			
			UPDATE tChipTran SET wFxRate = cps.wFxRate
			FROM 
			#sChipTran tChipTran
				inner join 
			#CurrPeriodSet cps on tChipTran.wCurrCode=cps.wCurrCode

			-----------------------------

			DECLARE curTran CURSOR FOR 
				SELECT RowID FROM #sChipTran ORDER BY RowID
			OPEN curTran 
			FETCH NEXT FROM curTran INTO @sRowID
			WHILE @@FETCH_STATUS = 0 BEGIN
	        	EXEC dbo.spaGetRowID @pMainCompNo, 'eChipTran', '1', @sNewRowID OUTPUT
				UPDATE #sChipTran SET RowID = @sNewRowID WHERE RowID = @sRowID
                INSERT INTO #rtn (RowID, wInputRowID, wTable) SELECT @sNewRowID, @sRowID, 'eChipTran'
    			FETCH NEXT FROM curTran INTO @sRowID
			END 
			CLOSE curTran
			DEALLOCATE curTran
    
			INSERT INTO
    	    	eChipTran (
                	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, 
                    wCounter, wTranType, wAgentCodeIn,wCurrCode,wFxRate, wDepositor, wRefNo, wChipCode, 
                    wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, 
                    wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
                    wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo,wMonthlyRowID, wGuid, wUpdBy, wUpdDt, 
                    wGrpTotAmt_Cash, wIsInternal,wIsTransfer, wIsInterest, wInterestYearMth, wAuthBy, 
                    wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo
                )
        	SELECT 
                	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, 
                    wCounter, wTranType, wAgentCodeIn, wCurrCode,wFxRate,wDepositor, wRefNo, wChipCode, 
                    wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, 
                    wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
                    wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo,
					CASE WHEN wMonthlyRowID = 0 THEN NULL ELSE wMonthlyRowID END , 
					wGuid, wUpdBy, wUpdDt, 
                    wGrpTotAmt_Cash, wIsInternal, ISNULL(wIsTransfer, 'N'), wIsInterest, wInterestYearMth, wAuthBy, 
                    wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo
            FROM 
				#sChipTran
               			 PRINT 'BEGIN eChipTranA'; 
            UPDATE
            	r
            SET
            	r.wCageTotal = ct.wTotSetAmt_Cash,
                r.wGrpTotal = ct.wGrpTotAmt_Cash,
                r.wGrpAllTotal = 0
            FROM
            	#rtn r
            INNER JOIN
            	eChipTran ct ON r.RowID = ct.RowID
            WHERE
            	wTable = 'eChipTran'            
	    END
        
        -- CapitalTran: Suppose only 1 record for each call
        PRINT 'BEGIN eCapitalTran';
		IF (SELECT COUNT(*) FROM #sCapitalTran) > 0 BEGIN
			
			----UPDATE wFxRate And Amount
			
			UPDATE tCapitalTran SET wCurrCode = cps.wFxRate
			FROM 
			#sCapitalTran tCapitalTran
				inner join 
			#CurrPeriodSet cps on tCapitalTran.wCurrCode=cps.wCurrCode

			-----------------------------

			DECLARE curTran CURSOR FOR 
				SELECT RowID FROM #sCapitalTran ORDER BY RowID
			OPEN curTran 
			FETCH NEXT FROM curTran INTO @sRowID
			WHILE @@FETCH_STATUS = 0 BEGIN
	        	EXEC dbo.spaGetRowID @pMainCompNo, 'eCapitalTran', '1', @sNewRowID OUTPUT
				UPDATE #sCapitalTran SET RowID = @sNewRowID WHERE RowID = @sRowID
                INSERT INTO #rtn (RowID, wInputRowID, wTable) SELECT @sNewRowID, @sRowID, 'eCapitalTran'
    			FETCH NEXT FROM curTran INTO @sRowID
			END 
			CLOSE curTran
			DEALLOCATE curTran
    
			INSERT INTO
    	    	eCapitalTran (
    				RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, 
                    wTranType, wAgentCodeIn,wCurrCode,wFxRate, wDepositor, wRefNo, wChipCode, wAmount, 
                    wAmount_ToNew, wDayIssueInterest, wType, wRemark, wStatus, wLastSettleDate, 
                    wTotSetAmt, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, 
                    wUpdBy, wUpdDt, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, 
                    wCustomerRid, wRate, wIsIncludeCredit
	            )
        	SELECT * FROM 
				#sCapitalTran
	    END
        
        -- IOUTran
        PRINT 'BEGIN eIOUTran';
		IF (SELECT COUNT(*) FROM #sIOUTran WHERE ISNULL(wRefNo,'') != '') > 0 BEGIN
        	-- update some data which should inherent from the CS record
        	UPDATE
        		tmp
            SET
            	tmp.wTranType = SUBSTRING(iou.wTranType, 1, LEN(iou.wTranType) - 1) + 'R',
                tmp.wCheckOutDateTime = tmp.wCurDatetime,
                tmp.wOrgDate = iou.wOrgDate,
                tmp.wCompNo = iou.wCompNo,
                tmp.wCageCodeIn = iou.wCageCodeIn,
                tmp.wAgentCodeInRoll = iou.wAgentCodeInRoll,
                tmp.wCurrCode = iou.wCurrCode,
                tmp.wFxRate = iou.wFxRate,
                tmp.wAmountHKD = iou.wFxRate * tmp.wAmount,
                tmp.wPenaltyRtnAmountHKD = iou.wFxRate * tmp.wPenaltyRtnAmount
            FROM
            	#sIOUTran tmp
            INNER JOIN
            	eIOUTran iou ON tmp.wRefNo = iou.wRefNo AND RIGHT(iou.wTranType, 1) = 'O' AND tmp.wAgentCodeIn = iou.wAgentCodeIn
			    
			DECLARE curTran CURSOR FOR 
				SELECT RowID FROM #sIOUTran ORDER BY RowID
			OPEN curTran 
			FETCH NEXT FROM curTran INTO @sRowID
			WHILE @@FETCH_STATUS = 0 BEGIN
	        	EXEC dbo.spaGetRowID @pMainCompNo, 'eIOUTran', '1', @sNewRowID OUTPUT
				UPDATE #sIOUTran SET RowID = @sNewRowID WHERE RowID = @sRowID
                INSERT INTO #rtn (RowID, wInputRowID, wTable) SELECT @sNewRowID, @sRowID, 'eIOUTran'
    			FETCH NEXT FROM curTran INTO @sRowID
			END 
			CLOSE curTran
			DEALLOCATE curTran
    
			INSERT INTO
    	    	eIOUTran (
                	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wCheckOutDateTime, wShift, wCounter, 
                    wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, 
                    wBorrower, wOrgDate, wRefNo, wCurrCode,wFxRate, wAmount, wAmountHKD, wAmount_ToNew, wAmount_ToNewHKD,
                    wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, 
                    wLastSettleDate, wTotSetAmt,wTotSetAmtHKD, wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, 
                    wUpdDt, wReturnType, wAuthBy, wConditionType, wIsMthInterestIOU, 
                    wAgentCodeInFroze, wFrozeDt, wPenaltyRtnAmount,wPenaltyRtnAmountHKD, wPenaltyRtnRid, wCustomerRid, 
                    wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wEliteCodeIn, wSettleCompNo
            	)
        	SELECT
                	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wCheckOutDateTime, wShift, wCounter, 
                    wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, 
                    wBorrower, wOrgDate, wRefNo, wCurrCode,wFxRate, wAmount,wAmountHKD, wAmount_ToNew,wAmount_ToNewHKD, 
                    wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, 
                    wLastSettleDate, wTotSetAmt,wTotSetAmtHKD, wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, 
                    wUpdDt, wReturnType, wAuthBy, wConditionType, wIsMthInterestIOU, 
                    wAgentCodeInFroze, wFrozeDt, wPenaltyRtnAmount,wPenaltyRtnAmountHKD, wPenaltyRtnRid, wCustomerRid, 
                    wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wEliteCodeIn, wSettleCompNo
            FROM 
				#sIOUTran
            
            -- Update CS wTotSetAmount
            UPDATE
            	iou
            SET
            	wTotSetAmt = (SELECT SUM(wAmount) FROM eIOUTran WHERE wRefNo = iou.wRefNo AND wAgentCodeIn = iou.wAgentCodeIn AND RIGHT(wTranType, 1) = 'R'),
				wTotSetAmtHKD = (SELECT SUM(wAmountHKD) FROM eIOUTran WHERE wRefNo = iou.wRefNo AND wAgentCodeIn = iou.wAgentCodeIn AND RIGHT(wTranType, 1) = 'R'),
                wStatus = CASE WHEN 
                			(SELECT SUM(wAmount) FROM eIOUTran WHERE wRefNo = iou.wRefNo AND wAgentCodeIn = iou.wAgentCodeIn AND RIGHT(wTranType, 1) = 'R') >= iou.wAmount
							THEN 'C' ELSE 'O' END,
                wLastSettleDate = (SELECT CONVERT(DATE, wCurDatetime) FROM #sIOUTran WHERE wRefNo=iou.wRefNo),
                wUpdDt = DATEADD(HOUR, 8, GETUTCDATE())
            FROM
            	eIOUTran iou
            WHERE
            	RIGHT(wTranType, 1) = 'O'
            AND
            	wRefNo IN (SELECT wRefNo FROM #sIOUTran WHERE wAmount != 0)            	
                
            UPDATE
            	r
            SET
            	r.wCageTotal = iou.wCageTotal,
                r.wGrpTotal = iou.wGroupTotal,
                r.wGrpAllTotal = iou.wGroupAllTotal
            FROM
            	#rtn r
            INNER JOIN
            	eIOUTran iou ON r.RowID = iou.RowID
            WHERE
            	wTable = 'eIOUTran'
	    END
 
        --SIOUTran (All Tran Settled In HKD)
        PRINT 'BEGIN eSpecialIOUTran';
		IF (SELECT COUNT(*) FROM #sSIOUTran WHERE ISNULL(wRefNo,'') != '') > 0 BEGIN
        	-- update some data which should inherent from the CS record
        	UPDATE
        		tmp
            SET
            	tmp.wTranType = SUBSTRING(siou.wTranType, 1, LEN(siou.wTranType) - 1) + 'R',
                tmp.wOrgDate = siou.wOrgDate,
				--Remark On 2015-10-29 Change wCheckOutDateTime use wCurrDatetime tmp.wCheckOutDateTime = siou.wDate,
				tmp.wCheckOutDateTime = tmp.wCurDatetime,
                tmp.wCompNo = siou.wCompNo,
                tmp.wCageCodeIn = siou.wCageCodeIn,
                tmp.wType = siou.wType,
                tmp.wCustomerRid = siou.wCustomerRid,                
                tmp.wSite = siou.wSite,
                tmp.wBetLocation = siou.wBetLocation,                
                tmp.wLoanDateTime = CAST(GETDATE() AS DATE),
                tmp.wAgentCodeInRoll = siou.wAgentCodeInRoll,
                tmp.wGuarantorCodeIn = siou.wGuarantorCodeIn,
                tmp.wCurrCode = siou.wSettleCurrCode,
				tmp.wFxRate = 1,
				tmp.wSettleCurrCode = siou.wSettleCurrCode,
				tmp.wFxRateHKD = siou.wFxRateHKD,
				tmp.wAmountForeign =  tmp.wAmount,
                -- tmp.wPenaltyRtnAmountHKD = siou.wPenaltyRtnAmount --Should hv this column, add later
                tmp.wAmountHKD = tmp.wAmount *  siou.wFxRateHKD
				
				--CASE 
    --            					WHEN tmp.wAmountHKD = (siou.wAmountHKD - siou.wTotSetAmtHKD) THEN (siou.wAmount - siou.wTotSetAmt)
	   --                             ELSE tmp.wAmountHKD / siou.wFxRateHKD
    --            				END                				
            FROM
            	#sSIOUTran tmp
            INNER JOIN
            	eSpecialIOUTran siou ON tmp.wRefNo = siou.wRefNo AND RIGHT(siou.wTranType, 1) = 'O' AND tmp.wAgentCodeIn = siou.wAgentCodeIn
                
			DECLARE curTran CURSOR FOR 
				SELECT RowID FROM #sSIOUTran ORDER BY RowID
			OPEN curTran 
			FETCH NEXT FROM curTran INTO @sRowID
			WHILE @@FETCH_STATUS = 0 BEGIN
	        	EXEC dbo.spaGetRowID @pMainCompNo, 'eSpecialIOUTran', '1', @sNewRowID OUTPUT
				UPDATE #sSIOUTran SET RowID = @sNewRowID WHERE RowID = @sRowID
                INSERT INTO #rtn (RowID, wInputRowID, wTable) SELECT @sNewRowID, @sRowID, 'eSpecialIOUTran'
    			FETCH NEXT FROM curTran INTO @sRowID
			END 
			CLOSE curTran
			DEALLOCATE curTran
    
			INSERT INTO
    	    	eSpecialIOUTran (
                	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wInputDateTime, wLoanDateTime, wCheckOutDateTime, wShift, wCounter, 
                    wType, wTranType, wIOUType, wSite, wBetLocation, wAgentCodeIn, wAgentCodeInRoll, 
                    wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, 
                    wCurrCode, wFxRate, wAmountForeign, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, 
                    wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wTotSetAmtHKD, wReferRID, wLinkRefNo, wPeriodCodeIn, 
                    wReturnType, wConditionType, wIsMthInterestIOU, wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, 
                    wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wSettleCurrCode, wFxRateHKD					
                )
        	SELECT
                	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wInputDateTime, wLoanDateTime, wCheckOutDateTime, wShift, wCounter, 
                    wType, wTranType, wIOUType, wSite, wBetLocation, wAgentCodeIn, wAgentCodeInRoll, 
                    wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, 
                    wCurrCode, wFxRate, wAmountForeign, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, 
                    wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wTotSetAmtHKD, wReferRID, wLinkRefNo, wPeriodCodeIn, 
                    wReturnType, wConditionType, wIsMthInterestIOU, wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, 
                    wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wSettleCurrCode, wFxRateHKD					
            FROM 
				#sSIOUTran

            -- Update CS wTotSetAmount
            UPDATE
            	iou
            SET
            	wTotSetAmt = (SELECT SUM(wAmount) FROM eSpecialIOUTran WHERE wRefNo = iou.wRefNo AND wAgentCodeIn = iou.wAgentCodeIn AND wType = iou.wType AND RIGHT(wTranType, 1) = 'R'),
                wStatus = CASE WHEN 
                			(SELECT SUM(wAmount) FROM eSpecialIOUTran WHERE wRefNo = iou.wRefNo AND wAgentCodeIn = iou.wAgentCodeIn AND RIGHT(wTranType, 1) = 'R') = iou.wAmount
							THEN 'C' ELSE 'O' END,
				wTotSetAmtHKD = (SELECT SUM(wAmountHKD) FROM eSpecialIOUTran WHERE wRefNo = iou.wRefNo AND wAgentCodeIn = iou.wAgentCodeIn AND wType = iou.wType AND RIGHT(wTranType, 1) = 'R'),
                wLastSettleDate = (SELECT wDate FROM #sSIOUTran WHERE wRefNo=iou.wRefNo),
                wUpdDt = DATEADD(HOUR, 8, GETUTCDATE())
            FROM
            	eSpecialIOUTran iou
            WHERE
            	RIGHT(wTranType, 1) = 'O'
            AND
            	wRefNo IN (SELECT wRefNo FROM #sSIOUTran)    

            UPDATE
            	r
            SET
            	r.wCageTotal = 0,
                r.wGrpTotal = iou.wGroupTotal,
                r.wGrpAllTotal = iou.wGroupAllTotal
            FROM
            	#rtn r
            INNER JOIN
            	eSpecialIOUTran iou ON r.RowID = iou.RowID
            WHERE
            	wTable = 'eSpecialIOUTran'
	    END

        -- IOU Penality
        PRINT 'BEGIN ePenalty';
        DECLARE @sCntPenaltyTran INT = 0;
        SELECT @sCntPenaltyTran = COUNT(*) FROM #sIOUTran WHERE wPenaltyRtnAmount > 0
        SELECT @sCntPenaltyTran = @sCntPenaltyTran + COUNT(*) FROM #sSIOUTran WHERE wPenaltyRtnAmount > 0
        IF @sCntPenaltyTran > 0 BEGIN
	        DECLARE
    	    	@sPenaltyRtn				INT,
        	    @sPenaltyMsg				VARCHAR(50),
                
            	@sXMLIOUPenalty				NVARCHAR(2000),
                @sAgentCodeInPenalty		varchar(14),
                @sIOUCurrCode				VARCHAR(3),
				@sIOUFxRate					NUMERIC(12,6),
                @sIOURowID					BIGINT,
                @sIOUCompNo					INT,
                @sIOUCageCodeIn				varchar(14),
                @sIOUDate					DATE,
                @sIOUShift					CHAR(1),
                @sIOUCurDateTime			DATETIME2(7),
                @sIOUAgentCodeIn			varchar(14),
                @sIOUAgentCodeInRoll		varchar(14),
                @sIOUPenaltyRtnAmount		NUMERIC(18, 4),
				@sIOUPenaltyRtnAmountHKD	NUMERIC(18, 4),
                @sIOUPeriodCodeIn			VARCHAR(14),
                @sIOUUpdBy					BIGINT,
                @sIOUUpdDt					DATETIME2(7),
                @sIOURefNo					VARCHAR(15),
                @sIOUMType					VARCHAR(5)
                
			DECLARE curIOUTran CURSOR FOR 
				SELECT 
                	wMType = 'IOU',
                	RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, 
                    wAgentCodeIn,wCurrCode,wFxRate, wAgentCodeInRoll, wPenaltyRtnAmount,wPenaltyRtnAmountHKD, wPeriodCodeIn, wUpdBy, 
                    wUpdDt, wRefNo
                FROM #sIOUTran WHERE wPenaltyRtnAmount > 0
                UNION
				SELECT 
                	wMType = wType,
                	RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, 
                    wAgentCodeIn,wCurrCode,wFxRateHKD, wAgentCodeInRoll, wPenaltyRtnAmount,wPenaltyRtnAmountHKD, wPeriodCodeIn, wUpdBy, 
                    wUpdDt, wRefNo
                FROM #sSIOUTran WHERE wPenaltyRtnAmount > 0
			OPEN curIOUTran 
			FETCH NEXT FROM curIOUTran INTO
            	@sIOUMType,
        		@sIOURowID, @sIOUCompNo, @sIOUCageCodeIn, @sIOUDate, @sIOUShift, @sIOUCurDateTime, 
                @sIOUAgentCodeIn,@sIOUCurrCode,@sIOUFxRate, @sIOUAgentCodeInRoll, @sIOUPenaltyRtnAmount,@sIOUPenaltyRtnAmountHKD, @sIOUPeriodCodeIn, @sIOUUpdBy, 
                @sIOUUpdDt, @sIOURefNo
			WHILE @@FETCH_STATUS = 0 BEGIN
            	PRINT 'LOOPING ePenalty';
                SELECT @sAgentCodeInPenalty = CASE WHEN ISNULL(@sIOUAgentCodeInRoll,'') = '' THEN @sIOUAgentCodeIn ELSE @sIOUAgentCodeInRoll END

		        SET @sXMLIOUPenalty = '<DataSet><Record 
                        	RowID="0" wTranNo="0" 
                            wCompNo="' + CAST(@pCompNo AS VARCHAR(5)) + '" 
                            wCageCodeIn="' + @pCageCodeIn + '" 
                            wDate="' + CONVERT(VARCHAR, @sIOUDate, 121) + '" 
                            wShift="' + @sIOUShift + '" 
                            wCurDateTime="' + CONVERT(VARCHAR, @sIOUCurDateTime, 21) + '" 
                            wAgentCodeIn="' + @sAgentCodeInPenalty + '" 
							wCurrCode="' + @sIOUCurrCode + '" 
							wFxRate="' + CAST(@sIOUFxRate AS VARCHAR(22)) + '" 
                            wOutAmt="' + CAST(@sIOUPenaltyRtnAmount AS VARCHAR(50)) + '"
                            wOutAmtHKD="' + CAST((@sIOUPenaltyRtnAmount * @sIOUFxRate) AS VARCHAR(50)) + '"
                            wPeriodCodeIn="' + @sIOUPeriodCodeIn + '" 
                            wUpdBy="' + CAST(@sIOUUpdBy AS VARCHAR(50)) + '"
                            wUpdDt="' + CONVERT(VARCHAR, @sIOUUpdDt, 121) + '" 
                            wStatus="O" wActionType="ADJ" wSystem="" wInAmt="0" wSettleTranNo="" wTotSettleAmt="0"
                            wBFRemain="0" wDisable_Permanent="0" wDisable_Current="0"
                            wItemType="" wMType="' + @sIOUMType + '"  
                            wRefNo="' + @sIOURefNo + '"
							wSettleType="IOU"
                         />
                    </DataSet>';
				PRINT CONCAT('XML: ', 'x');
       			SELECT @pMainCompNo, @sXMLIOUPenalty, 'A', 'Y', @pSessionInfo;
		   	    EXEC spa.eIOUPenaltyProcess @pMainCompNo, @sXMLIOUPenalty, 'A', 'Y', @pSessionInfo,'Y',NULL, @sPenaltyRtn OUTPUT, @sPenaltyMsg OUTPUT, @sPenaltyRID OUTPUT
        		IF @sPenaltyRtn != 0 BEGIN
		    		SET @pRtnCode = 7;
	    		    SET @pErrMessage = @sPenaltyMsg + @sXMLIOUPenalty;
    	    	    RAISERROR (@pErrMessage, 11, 1);
	    	    END

				-- sperate ioutran and spioutran 
				IF @sIOUMType = 'IOU' 
				BEGIN
					UPDATE eIOUTran SET wPenaltyRtnRid = @sPenaltyRID WHERE RowID = @sIOURowID
				END
				ELSE
				BEGIN
					UPDATE eSpecialIOUTran SET wPenaltyRtnRid = @sPenaltyRID WHERE RowID = @sIOURowID
				END
                
				FETCH NEXT FROM curIOUTran INTO
	                @sIOUMType,
    	    		@sIOURowID, @sIOUCompNo, @sIOUCageCodeIn, @sIOUDate, @sIOUShift, @sIOUCurDateTime, 
        	        @sIOUAgentCodeIn,@sIOUCurrCode,@sIOUFxRate, @sIOUAgentCodeInRoll, @sIOUPenaltyRtnAmount,@sIOUPenaltyRtnAmountHKD, @sIOUPeriodCodeIn, @sIOUUpdBy, 
            	    @sIOUUpdDt, @sIOURefNo
				END 
			CLOSE curIOUTran
			DEALLOCATE curIOUTran
			
            -- SKIP SIOU Penality as it is not yet implemented
        END
		PRINT 'END ePenalty'
		    --Update Monthly Interest Status
		
            IF (SELECT COUNT(*) FROM #sMonthlyInterest WHERE wStatus='S' or wStatus='T') > 0 BEGIN
				PRINT 'BEGIN Monthly Interest Status'
				UPDATE eMonthlyInterest SET wStatus=(SELECT wStatus FROM #sMonthlyInterest) WHERE RowID = (SELECT RowID FROM #sMonthlyInterest)
				PRINT 'END Monthly Interest Status'
			END

			
		--Monthly Interest Return Penalty
		DECLARE
   	    	@sXMLMonthlyPenalty			NVARCHAR(MAX)
			SET @sXMLMonthlyPenalty = CONVERT(NVARCHAR(MAX),@pXMLPenaltyTran)
        
		
		IF (SELECT COUNT(*) FROM #sMonthlyInterest) > 0  and (SELECT ISNULL(wConfrimPenalty,0) FROM #sMonthlyInterest ) > 0 BEGIN
			PRINT 'BEGIN Monthly Penalty'
			PRINT cAST (@pXMLMonthlyInterest as nvarchar(MAX))
			--PRINT @sXMLMonthlyPenalty
			DECLARE
    	    	@sMonthlyPenaltyRtn			INT = 0,
        	    @sMonthlyPenaltyMsg			NVARCHAR(50),
				@sMonthlyPenaltyID			BIGINT = 0,
				@sMonthlyPenaltyRemark		NVARCHAR(MAX)
				(SELECT @sMonthlyPenaltyRtn =   COUNT(*) FROM #sMonthlyInterest WHERE wStatus='S')
				PRINT @sMonthlyPenaltyRtn
				SET @sMonthlyPenaltyRtn = 0
            IF (SELECT COUNT(*) FROM #sMonthlyInterest WHERE wStatus='S') > 0 BEGIN
			--PRINT @sXMLMonthlyPenalty
				PRINT @pMainCompNo
					PRINT @sXMLMonthlyPenalty
					PRINT @pSessionInfo;

					--INSERT INTO #rtnPenalty
					EXEC spa.eIOUPenaltyProcess @pMainCompNo, @sXMLMonthlyPenalty, 'A', 'Y', @pSessionInfo,'N',NULL, @sMonthlyPenaltyRtn OUTPUT, @sMonthlyPenaltyMsg OUTPUT , @sMonthlyPenaltyID OUTPUT
					--	PRINT @sXMLMonthlyPenalty
						IF @sMonthlyPenaltyRtn != 0 BEGIN
	    						SET @pRtnCode = 7;
    							SET @pErrMessage = @sMonthlyPenaltyMsg;
   	    						RAISERROR (@pErrMessage, 11, 1)
    					END
				SELECT @sMonthlyPenaltyRemark = @sMonthlyPenaltyMsg
				UPDATE eMonthlyInterest SET wPenaltyID = @sMonthlyPenaltyID WHERE RowID = (SELECT RowID FROM #sMonthlyInterest)
				UPDATE dbo.eChipTran SET wRemark = REPLACE(wRemark,'<wPenalty>',@sMonthlyPenaltyRemark) WHERE wMonthlyRowID = (SELECT RowID FROM #sMonthlyInterest)	
			
			END
			ELSE IF (SELECT COUNT(*) FROM #sMonthlyInterest WHERE wStatus='T') > 0  BEGIN
					--INSERT INTO #rtnPenalty
					PRINT @pMainCompNo
					PRINT @sXMLMonthlyPenalty
					PRINT @pSessionInfo;

					EXEC spa.eIOUPenaltyProcess @pMainCompNo, @sXMLMonthlyPenalty, 'A', 'Y', @pSessionInfo,'N',NULL, @sMonthlyPenaltyRtn OUTPUT, @sMonthlyPenaltyMsg OUTPUT , @sMonthlyPenaltyID OUTPUT
						IF @sMonthlyPenaltyRtn != 0 BEGIN
	    					SET @pRtnCode = 7;
    						SET @pErrMessage = @sMonthlyPenaltyMsg;
   	    					RAISERROR (@pErrMessage, 11, 1)
    					END

				SELECT @sMonthlyPenaltyRemark = @sMonthlyPenaltyMsg
				
				UPDATE dbo.eChipTran SET wRemark = REPLACE(wRemark,'<wPenalty>',@sMonthlyPenaltyRemark) WHERE wMonthlyRowID = (SELECT RowID FROM #sMonthlyInterest)
			END;		
				
		END 
			PRINT cAST (@pXMLMonthlyInterest as nvarchar(MAX))
			PRINT @pMainCompNo
					PRINT @sXMLMonthlyPenalty
					PRINT @pSessionInfo;

		IF (SELECT COUNT(*) FROM #sMonthlyInterest WHERE wStatus='S' or wStatus='T') > 0 BEGIN
				UPDATE dbo.eChipTran SET wRemark = REPLACE(wRemark,'<wPenalty>',N'扣減罸息0萬') WHERE wMonthlyRowID = (SELECT RowID FROM #sMonthlyInterest)
		END 
		-------------------------------------------
        SELECT @pRtnCode = 0, @pErrMessage = '';
        IF @pIsReturnUpdatedData = 'Y' BEGIN
        	SELECT * FROM #rtn;
        END

	IF (@sBeginTranCount = 0)
		COMMIT
		--ROLLBACK

    EXEC sp_xml_removedocument @sDocHandleChipTran
    EXEC sp_xml_removedocument @sDocHandleCapitalTran
    EXEC sp_xml_removedocument @sDocHandleIOUTran
    EXEC sp_xml_removedocument @sDocHandleSIOUTran
    
    END TRY
    BEGIN CATCH
ERRORFIND:
		DECLARE @error int, @message nvarchar(4000), @xstate int;
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();

		IF @sBeginTranCount = 0 BEGIN
        	IF @xstate = 1 OR @xstate = -1 BEGIN
            	-- CREATED Tran but cannot commit
            	ROLLBACK;
            END
            ELSE BEGIN
            	-- NO tran at all
            	RAISERROR (@message, 11, 1);
            END
        END
        ELSE BEGIN
        	-- Using outer layer tran
        	IF @@TRANCOUNT > @sBeginTranCount BEGIN
        		ROLLBACK TRANSACTION chipMovement;
            END
           	RAISERROR (@message, 11, 1);
        END

		DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
        DECLARE @sRtnCodeLog INT;
        DECLARE @sErrMessageLog NVARCHAR(MAX)
		SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
    	SELECT @sProc = OBJECT_NAME(@@PROCID)
		SET @pRtnCode = -1
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
        
	    EXEC sp_xml_removedocument @sDocHandleChipTran
    	EXEC sp_xml_removedocument @sDocHandleCapitalTran
	    EXEC sp_xml_removedocument @sDocHandleIOUTran
    	EXEC sp_xml_removedocument @sDocHandleSIOUTran
    END CATCH

	IF OBJECT_ID('tempdb..#rtn') IS NOT NULL
		DROP TABLE #rtn

END
GO
