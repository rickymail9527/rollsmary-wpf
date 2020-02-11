SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentCredit]
	-- Add the parameters for the stored procedure here
	@pDate DATE,
	@pReGen VARCHAR(1) = 'Y'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    DECLARE 
	@sDate DATE,
	@sLiveDate DATE,
	@sYearMth VARCHAR(6)

	IF @pDate IS NULL
	BEGIN
		SET @sDate = CONVERT(DATE, DATEADD(day,-1,dbo.fnUTC8Now()));
		SET @sLiveDate = CONVERT(DATE, dbo.fnUTC8Now());
    END 
	ELSE 
	BEGIN
		SET @sDate = CONVERT(DATE, DATEADD(day,-1,@pDate));
		SET @sLiveDate = @pDate;
    END 
	
	SET @sYearMth = CONVERT(VARCHAR(4), DATEPART(YEAR,CONVERT(DATE, @sDate))) + CONVERT(VARCHAR(2), DATEPART(MONTH,CONVERT(DATE, @sDate)));   

   /*
   DECLARE @AgentSummaryDataLst TABLE
	(
		RowID long
		,wRecordDate date
		,wAgentCodeIn VARCHAR(14)		
		,wAgentLevel INT		
		,wUpLvlAgentCodeIn VARCHAR(14)		

		,wCreditAmt NUMERIC(18,4)					
		,wCapitalAmt NUMERIC(18,4)					
		,wMthInterestAmt NUMERIC(18,4)				
		,wCreditCapitalAmt NUMERIC(18,4)			
		,wCashLoanAmt NUMERIC(18,4)					
		,wMasterCasinoCreditAmt NUMERIC(18,4)		
		,wEXPCreditAmt NUMERIC(18,4)				
		,wTTLEXPCreditAmt NUMERIC(18,4)				
		,wCreditAmtYellow NUMERIC(18,4)				
		,wCreditAmtForeign NUMERIC(18,4)			
		,wPokerCreditAmt NUMERIC(18,4)	

		,wFreezeAmt NUMERIC(18,4)					
		,wTTLFreezeAmt NUMERIC(18,4)				

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)				
		,wIOUFreezeAmt_OD NUMERIC(18,4)				
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)				
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)				
		,wOutstanding_MTH NUMERIC(18,4)				
		,wOutstanding_MASTER NUMERIC(18,4)			
		,wOutstanding_CREDIT NUMERIC(18,4)			
		,wOutstanding_IOU NUMERIC(18,4)				
		,wOutstanding_CIO NUMERIC(18,4)				
		,wOutstanding_CH NUMERIC(18,4)				
		,wOutstanding_Y NUMERIC(18,4)				
		,wOutstanding_Y_loan NUMERIC(18,4)			
		,wOutstanding_Y_Store NUMERIC(18,4)			
		,wOutstanding_Y_NSettle NUMERIC(18,4)		
		,wOutstanding_F NUMERIC(18,4)				
		,wOutstanding_F_loan NUMERIC(18,4)			
		,wOutstanding_F_Store NUMERIC(18,4)			
		,wOutstanding_F_NSettle NUMERIC(18,4)	
		,wOutstanding_POKER NUMERIC(18,4)		

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)			
		,wOutstanding_MTH_N NUMERIC(18,4)			
		,wOutstanding_MASTER_N NUMERIC(18,4)		
		,wOutstanding_CREDIT_N NUMERIC(18,4)		
		,wOutstanding_IOU_N NUMERIC(18,4)			
		,wOutstanding_CIO_N NUMERIC(18,4)			
		,wOutstanding_CH_N NUMERIC(18,4)			
		,wOutstanding_Y_N NUMERIC(18,4)				
		,wOutstanding_Y_N_loan NUMERIC(18,4)		
		,wOutstanding_F_N NUMERIC(18,4)				
		,wOutstanding_F_N_loan NUMERIC(18,4)	
		,wOutstanding_POKER_N NUMERIC(18,4)		

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)			
		,wOutstanding_MTH_OD NUMERIC(18,4)			
		,wOutstanding_MASTER_OD NUMERIC(18,4)		
		,wOutstanding_CREDIT_OD NUMERIC(18,4)		
		,wOutstanding_IOU_OD NUMERIC(18,4)			
		,wOutstanding_CIO_OD NUMERIC(18,4)			
		,wOutstanding_CH_OD NUMERIC(18,4)			
		,wOutstanding_Y_OD NUMERIC(18,4)			
		,wOutstanding_Y_OD_loan NUMERIC(18,4)		
		,wOutstanding_F_OD NUMERIC(18,4)			
		,wOutstanding_F_OD_loan NUMERIC(18,4)		
		,wOutstanding_POKER_OD NUMERIC(18,4)	

	--------------------------------------------	

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)			
		,wTTLOutstanding_MTH NUMERIC(18,4)			
		,wTTLOutstanding_MASTER NUMERIC(18,4)		
		,wTTLOutstanding_CREDIT NUMERIC(18,4)		
		,wTTLOutstanding_IOU NUMERIC(18,4)			
		,wTTLOutstanding_CIO NUMERIC(18,4)			
		,wTTLOutstanding_CH NUMERIC(18,4)			
		,wTTLOutstanding_Y NUMERIC(18,4)			
		,wTTLOutstanding_Y_loan NUMERIC(18,4)		
		,wTTLOutstanding_Y_Store NUMERIC(18,4)		
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	
		,wTTLOutstanding_F NUMERIC(18,4)			
		,wTTLOutstanding_F_loan NUMERIC(18,4)		
		,wTTLOutstanding_F_Store NUMERIC(18,4)		
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)	
		,wTTLOutstanding_POKER NUMERIC(18,4)			
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)		
		,wTTLOutstanding_MTH_N NUMERIC(18,4)		
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)		
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		
		,wTTLOutstanding_IOU_N NUMERIC(18,4)		
		,wTTLOutstanding_CIO_N NUMERIC(18,4)		
		,wTTLOutstanding_CH_N NUMERIC(18,4)			
		,wTTLOutstanding_Y_N NUMERIC(18,4)			
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		
		,wTTLOutstanding_F_N NUMERIC(18,4)			
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)		
		,wTTLOutstanding_POKER_N NUMERIC(18,4)			

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)		
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)		
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)		
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)		
		,wTTLOutstanding_CH_OD NUMERIC(18,4)		
		,wTTLOutstanding_Y_OD NUMERIC(18,4)			
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	
		,wTTLOutstanding_F_OD NUMERIC(18,4)			
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)			

	------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)			
		,wRealOutstanding_MTH NUMERIC(18,4)			
		,wRealOutstanding_MASTER NUMERIC(18,4)		
		,wRealOutstanding_CREDIT NUMERIC(18,4)		
		,wRealOutstanding_IOU NUMERIC(18,4)			
		,wRealOutstanding_CIO NUMERIC(18,4)			
		,wRealOutstanding_CH NUMERIC(18,4)			
		,wRealOutstanding_Y NUMERIC(18,4)			
		,wRealOutstanding_F NUMERIC(18,4)	
		,wRealOutstanding_POKER NUMERIC(18,4)					
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)		
		,wRealOutstanding_MTH_N NUMERIC(18,4)		
		,wRealOutstanding_MASTER_N NUMERIC(18,4)	
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)	
		,wRealOutstanding_IOU_N NUMERIC(18,4)		
		,wRealOutstanding_CIO_N NUMERIC(18,4)		
		,wRealOutstanding_CH_N NUMERIC(18,4)		
		,wRealOutstanding_Y_N NUMERIC(18,4)			
		,wRealOutstanding_F_N NUMERIC(18,4)	
		,wRealOutstanding_POKER_N NUMERIC(18,4)					

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)		
		,wRealOutstanding_MTH_OD NUMERIC(18,4)		
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)	
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	
		,wRealOutstanding_IOU_OD NUMERIC(18,4)		
		,wRealOutstanding_CIO_OD NUMERIC(18,4)		
		,wRealOutstanding_CH_OD NUMERIC(18,4)		
		,wRealOutstanding_Y_OD NUMERIC(18,4)		
		,wRealOutstanding_F_OD NUMERIC(18,4)
		,wRealOutstanding_POKER_OD NUMERIC(18,4)			
	)
   */

   CREATE TABLE #AgentSummaryDataLst
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wAgentCName NVARCHAR(60)
		,wAgentLevel INT
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wCreditAmt NUMERIC(18,4)					
		,wCapitalAmt NUMERIC(18,4)					
		,wMthInterestAmt NUMERIC(18,4)				
		,wCreditCapitalAmt NUMERIC(18,4)			
		,wCashLoanAmt NUMERIC(18,4)					
		,wMasterCasinoCreditAmt NUMERIC(18,4)		
		,wEXPCreditAmt NUMERIC(18,4)				
		,wTTLEXPCreditAmt NUMERIC(18,4)				
		,wCreditAmtYellow NUMERIC(18,4)				
		,wCreditAmtForeign NUMERIC(18,4)		
		,wPokerCreditAmt NUMERIC(18,4)	

		,wFreezeAmt NUMERIC(18,4)					
		,wTTLFreezeAmt NUMERIC(18,4)				

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)				
		,wIOUFreezeAmt_OD NUMERIC(18,4)				
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)				
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)				
		,wOutstanding_MTH NUMERIC(18,4)				
		,wOutstanding_MASTER NUMERIC(18,4)			
		,wOutstanding_CREDIT NUMERIC(18,4)			
		,wOutstanding_IOU NUMERIC(18,4)				
		,wOutstanding_CIO NUMERIC(18,4)				
		,wOutstanding_CH NUMERIC(18,4)				
		,wOutstanding_Y NUMERIC(18,4)				
		,wOutstanding_Y_loan NUMERIC(18,4)			
		,wOutstanding_Y_Store NUMERIC(18,4)			
		,wOutstanding_Y_NSettle NUMERIC(18,4)		
		,wOutstanding_F NUMERIC(18,4)				
		,wOutstanding_F_loan NUMERIC(18,4)			
		,wOutstanding_F_Store NUMERIC(18,4)			
		,wOutstanding_F_NSettle NUMERIC(18,4)	
		,wOutstanding_POKER NUMERIC(18,4)	

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)			
		,wOutstanding_MTH_N NUMERIC(18,4)			
		,wOutstanding_MASTER_N NUMERIC(18,4)		
		,wOutstanding_CREDIT_N NUMERIC(18,4)		
		,wOutstanding_IOU_N NUMERIC(18,4)			
		,wOutstanding_CIO_N NUMERIC(18,4)			
		,wOutstanding_CH_N NUMERIC(18,4)			
		,wOutstanding_Y_N NUMERIC(18,4)				
		,wOutstanding_Y_N_loan NUMERIC(18,4)		
		,wOutstanding_F_N NUMERIC(18,4)				
		,wOutstanding_F_N_loan NUMERIC(18,4)	
		,wOutstanding_POKER_N NUMERIC(18,4)		

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)			
		,wOutstanding_MTH_OD NUMERIC(18,4)			
		,wOutstanding_MASTER_OD NUMERIC(18,4)		
		,wOutstanding_CREDIT_OD NUMERIC(18,4)		
		,wOutstanding_IOU_OD NUMERIC(18,4)			
		,wOutstanding_CIO_OD NUMERIC(18,4)			
		,wOutstanding_CH_OD NUMERIC(18,4)			
		,wOutstanding_Y_OD NUMERIC(18,4)			
		,wOutstanding_Y_OD_loan NUMERIC(18,4)		
		,wOutstanding_F_OD NUMERIC(18,4)			
		,wOutstanding_F_OD_loan NUMERIC(18,4)	
		,wOutstanding_POKER_OD NUMERIC(18,4)		

	--------------------------------------------	

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)			
		,wTTLOutstanding_MTH NUMERIC(18,4)			
		,wTTLOutstanding_MASTER NUMERIC(18,4)		
		,wTTLOutstanding_CREDIT NUMERIC(18,4)		
		,wTTLOutstanding_IOU NUMERIC(18,4)			
		,wTTLOutstanding_CIO NUMERIC(18,4)			
		,wTTLOutstanding_CH NUMERIC(18,4)			
		,wTTLOutstanding_Y NUMERIC(18,4)			
		,wTTLOutstanding_Y_loan NUMERIC(18,4)		
		,wTTLOutstanding_Y_Store NUMERIC(18,4)		
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	
		,wTTLOutstanding_F NUMERIC(18,4)			
		,wTTLOutstanding_F_loan NUMERIC(18,4)		
		,wTTLOutstanding_F_Store NUMERIC(18,4)		
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)	
		,wTTLOutstanding_POKER NUMERIC(18,4)			
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)		
		,wTTLOutstanding_MTH_N NUMERIC(18,4)		
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)		
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		
		,wTTLOutstanding_IOU_N NUMERIC(18,4)		
		,wTTLOutstanding_CIO_N NUMERIC(18,4)		
		,wTTLOutstanding_CH_N NUMERIC(18,4)			
		,wTTLOutstanding_Y_N NUMERIC(18,4)			
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		
		,wTTLOutstanding_F_N NUMERIC(18,4)			
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)		
		,wTTLOutstanding_POKER_N NUMERIC(18,4)			

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)		
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)		
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)		
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)		
		,wTTLOutstanding_CH_OD NUMERIC(18,4)		
		,wTTLOutstanding_Y_OD NUMERIC(18,4)			
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	
		,wTTLOutstanding_F_OD NUMERIC(18,4)			
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)			

	------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)			
		,wRealOutstanding_MTH NUMERIC(18,4)			
		,wRealOutstanding_MASTER NUMERIC(18,4)		
		,wRealOutstanding_CREDIT NUMERIC(18,4)		
		,wRealOutstanding_IOU NUMERIC(18,4)			
		,wRealOutstanding_CIO NUMERIC(18,4)			
		,wRealOutstanding_CH NUMERIC(18,4)			
		,wRealOutstanding_Y NUMERIC(18,4)			
		,wRealOutstanding_F NUMERIC(18,4)	
		,wRealOutstanding_POKER NUMERIC(18,4)			
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)		
		,wRealOutstanding_MTH_N NUMERIC(18,4)		
		,wRealOutstanding_MASTER_N NUMERIC(18,4)	
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)	
		,wRealOutstanding_IOU_N NUMERIC(18,4)		
		,wRealOutstanding_CIO_N NUMERIC(18,4)		
		,wRealOutstanding_CH_N NUMERIC(18,4)		
		,wRealOutstanding_Y_N NUMERIC(18,4)			
		,wRealOutstanding_F_N NUMERIC(18,4)			
		,wRealOutstanding_POKER_N NUMERIC(18,4)			

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)		
		,wRealOutstanding_MTH_OD NUMERIC(18,4)		
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)	
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	
		,wRealOutstanding_IOU_OD NUMERIC(18,4)		
		,wRealOutstanding_CIO_OD NUMERIC(18,4)		
		,wRealOutstanding_CH_OD NUMERIC(18,4)		
		,wRealOutstanding_Y_OD NUMERIC(18,4)		
		,wRealOutstanding_F_OD NUMERIC(18,4)
		,wRealOutstanding_POKER_OD NUMERIC(18,4)			

		,UNIQUE (wAgentCodeIn ASC,wAgentLevel ASC)
	)

	CREATE TABLE #sLineGrpAgentLst (
		RowNum INT,
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		mAgentLevel int
	)

	Insert into #sLineGrpAgentLst
	SELECT 
		ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS RowNum,
		vs.wAgentCodeIn, 
		vs.wLvlAgentCodeIn, 
		vs.wShareLevel, 
		0 as mAgentLevel
	From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','','',1,'N') vs 
	where
		vs.wAgentCodeIn = vs.wLvlAgentCodeIn

	DECLARE @sLoopCount INT = 0,
			@sLoopEnd INT,
			@sUpAgentCodeIn VARCHAR(14) 

		SELECT @sLoopEnd = COUNT(wAgentCodeIn) FROM #sLineGrpAgentLst

	WHILE (@sLoopCount < @sLoopEnd)
		BEGIN
		
		SELECT @sUpAgentCodeIn = wAgentCodeIn FROM #sLineGrpAgentLst WHERE RowNum = @sLoopCount +1
		INSERT INTO #AgentSummaryDataLst
	    
		EXEC [spq].[GetAgentSummaryCredit_Dtl_V3] @sUpAgentCodeIn, 'N', 'A', 'N','HKD'

		SET @sLoopCount = @sLoopCount + 1
	END	

	--SELECT * FROM @AgentSummaryDataLst

	IF (SELECT COUNT(1) FROM dbo.mAgentCredit mac WHERE mac.wDate = @sDate AND mac.wType = 'DATE') = 0
	BEGIN
		--DELETE dbo.mAgentCredit WHERE wDate = @sDate AND wType = 'DATE'

		INSERT INTO dbo.mAgentCredit
			(wAgentCodeIn, wDate, wType, wAgentCode, wAgentCode_Display, wAgentCName, wAgentLevel, wUpLvlAgentCodeIn, wUpLvlAgentCode_Display, wUpLvlCName, wCreditAmt, wCapitalAmt, wMthInterestAmt,
			 wCreditCapitalAmt, wCashLoanAmt, wMasterCasinoCreditAmt, wEXPCreditAmt, wTTLEXPCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wPokerCreditAmt, wFreezeAmt,	wTTLFreezeAmt, wIOUFreezeAmt, wIOUFreezeAmt_OD,
			 wTTLIOUFreezeAmt, wTTLIOUFreezeAmt_OD, wOutstanding_CAP, wOutstanding_MTH, wOutstanding_MASTER, wOutstanding_CREDIT, wOutstanding_IOU, wOutstanding_CIO, wOutstanding_CH, wOutstanding_Y,
			 wOutstanding_Y_loan, wOutstanding_Y_Store, wOutstanding_Y_NSettle, wOutstanding_F, wOutstanding_F_loan, wOutstanding_F_Store, wOutstanding_F_NSettle, wOutstanding_POKER, wOutstanding_CAP_N, wOutstanding_MTH_N,
			 wOutstanding_MASTER_N, wOutstanding_CREDIT_N, wOutstanding_IOU_N, wOutstanding_CIO_N, wOutstanding_CH_N, wOutstanding_Y_N, wOutstanding_Y_N_loan, wOutstanding_F_N, wOutstanding_F_N_loan, wOutstanding_POKER_N,
			 wOutstanding_CAP_OD, wOutstanding_MTH_OD, wOutstanding_MASTER_OD, wOutstanding_CREDIT_OD, wOutstanding_IOU_OD, wOutstanding_CIO_OD, wOutstanding_CH_OD, wOutstanding_Y_OD, wOutstanding_Y_OD_loan, 
			 wOutstanding_F_OD, wOutstanding_F_OD_loan, wOutstanding_POKER_OD, wTTLOutstanding_CAP, wTTLOutstanding_MTH, wTTLOutstanding_MASTER, wTTLOutstanding_CREDIT, wTTLOutstanding_IOU, wTTLOutstanding_CIO, wTTLOutstanding_CH,
			 wTTLOutstanding_Y, wTTLOutstanding_Y_loan, wTTLOutstanding_Y_Store, wTTLOutstanding_Y_NSettle, wTTLOutstanding_F, wTTLOutstanding_F_loan, wTTLOutstanding_F_Store, wTTLOutstanding_F_NSettle, wTTLOutstanding_POKER,
			 wTTLOutstanding_CAP_N, wTTLOutstanding_MTH_N, wTTLOutstanding_MASTER_N, wTTLOutstanding_CREDIT_N, wTTLOutstanding_IOU_N, wTTLOutstanding_CIO_N, wTTLOutstanding_CH_N, wTTLOutstanding_Y_N,
			 wTTLOutstanding_Y_N_loan, wTTLOutstanding_F_N, wTTLOutstanding_F_N_loan, wTTLOutstanding_POKER_N, wTTLOutstanding_CAP_OD, wTTLOutstanding_MTH_OD, wTTLOutstanding_MASTER_OD, wTTLOutstanding_CREDIT_OD, wTTLOutstanding_IOU_OD,
			 wTTLOutstanding_CIO_OD, wTTLOutstanding_CH_OD, wTTLOutstanding_Y_OD, wTTLOutstanding_Y_OD_loan, wTTLOutstanding_F_OD, wTTLOutstanding_F_OD_loan, wTTLOutstanding_POKER_OD, wRealOutstanding_CAP, wRealOutstanding_MTH,
			 wRealOutstanding_MASTER, wRealOutstanding_CREDIT, wRealOutstanding_IOU, wRealOutstanding_CIO, wRealOutstanding_CH, wRealOutstanding_Y, wRealOutstanding_F, wRealOutstanding_POKER, wRealOutstanding_CAP_N, wRealOutstanding_MTH_N,
			 wRealOutstanding_MASTER_N, wRealOutstanding_CREDIT_N, wRealOutstanding_IOU_N, wRealOutstanding_CIO_N, wRealOutstanding_CH_N, wRealOutstanding_Y_N, wRealOutstanding_F_N, wRealOutstanding_POKER_N, wRealOutstanding_CAP_OD,
			 wRealOutstanding_MTH_OD, wRealOutstanding_MASTER_OD, wRealOutstanding_CREDIT_OD, wRealOutstanding_IOU_OD, wRealOutstanding_CIO_OD, wRealOutstanding_CH_OD, wRealOutstanding_Y_OD, wRealOutstanding_F_OD, wRealOutstanding_POKER_OD,
			 wUpdBy, wUpdDt)	
		SELECT  
			wAgentCodeIn, @sDate, 'DATE', wAgentCode, wAgentCode_Display, ISNULL(wAgentCName,''), wAgentLevel, ISNULL(wUpLvlAgentCodeIn,''), ISNULL(wUpLvlAgentCode_Display, ''), ISNULL(wUpLvlCName, ''), wCreditAmt, wCapitalAmt, wMthInterestAmt,
			wCreditCapitalAmt, wCashLoanAmt, wMasterCasinoCreditAmt, wEXPCreditAmt, wTTLEXPCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wPokerCreditAmt, wFreezeAmt, wTTLFreezeAmt, wIOUFreezeAmt, wIOUFreezeAmt_OD,
			wTTLIOUFreezeAmt, wTTLIOUFreezeAmt_OD, wOutstanding_CAP, wOutstanding_MTH, wOutstanding_MASTER, wOutstanding_CREDIT, wOutstanding_IOU, wOutstanding_CIO, wOutstanding_CH, wOutstanding_Y,
			wOutstanding_Y_loan, wOutstanding_Y_Store, wOutstanding_Y_NSettle, wOutstanding_F, wOutstanding_F_loan, wOutstanding_F_Store, wOutstanding_F_NSettle, wOutstanding_POKER, wOutstanding_CAP_N, wOutstanding_MTH_N,
			wOutstanding_MASTER_N, wOutstanding_CREDIT_N, wOutstanding_IOU_N, wOutstanding_CIO_N, wOutstanding_CH_N, wOutstanding_Y_N, wOutstanding_Y_N_loan, wOutstanding_F_N, wOutstanding_F_N_loan, wOutstanding_POKER_N,
			wOutstanding_CAP_OD, wOutstanding_MTH_OD, wOutstanding_MASTER_OD, wOutstanding_CREDIT_OD, wOutstanding_IOU_OD, wOutstanding_CIO_OD, wOutstanding_CH_OD, wOutstanding_Y_OD, wOutstanding_Y_OD_loan,
			wOutstanding_F_OD, wOutstanding_F_OD_loan, wOutstanding_POKER_OD, wTTLOutstanding_CAP, wTTLOutstanding_MTH, wTTLOutstanding_MASTER, wTTLOutstanding_CREDIT, wTTLOutstanding_IOU, wTTLOutstanding_CIO, wTTLOutstanding_CH,
			wTTLOutstanding_Y, wTTLOutstanding_Y_loan, wTTLOutstanding_Y_Store, wTTLOutstanding_Y_NSettle, wTTLOutstanding_F, wTTLOutstanding_F_loan, wTTLOutstanding_F_Store, wTTLOutstanding_F_NSettle, wTTLOutstanding_POKER,
			wTTLOutstanding_CAP_N, wTTLOutstanding_MTH_N, wTTLOutstanding_MASTER_N, wTTLOutstanding_CREDIT_N, wTTLOutstanding_IOU_N, wTTLOutstanding_CIO_N, wTTLOutstanding_CH_N, wTTLOutstanding_Y_N,
			wTTLOutstanding_Y_N_loan, wTTLOutstanding_F_N, wTTLOutstanding_F_N_loan, wTTLOutstanding_POKER_N, wTTLOutstanding_CAP_OD, wTTLOutstanding_MTH_OD, wTTLOutstanding_MASTER_OD, wTTLOutstanding_CREDIT_OD, wTTLOutstanding_IOU_OD,
			wTTLOutstanding_CIO_OD, wTTLOutstanding_CH_OD, wTTLOutstanding_Y_OD, wTTLOutstanding_Y_OD_loan, wTTLOutstanding_F_OD, wTTLOutstanding_F_OD_loan, wTTLOutstanding_POKER_OD, wRealOutstanding_CAP, wRealOutstanding_MTH,
			wRealOutstanding_MASTER, wRealOutstanding_CREDIT, wRealOutstanding_IOU, wRealOutstanding_CIO, wRealOutstanding_CH, wRealOutstanding_Y, wRealOutstanding_F, wRealOutstanding_POKER, wRealOutstanding_CAP_N, wRealOutstanding_MTH_N,
			wRealOutstanding_MASTER_N, wRealOutstanding_CREDIT_N, wRealOutstanding_IOU_N, wRealOutstanding_CIO_N, wRealOutstanding_CH_N, wRealOutstanding_Y_N, wRealOutstanding_F_N, wRealOutstanding_POKER_N, wRealOutstanding_CAP_OD,
			wRealOutstanding_MTH_OD, wRealOutstanding_MASTER_OD, wRealOutstanding_CREDIT_OD, wRealOutstanding_IOU_OD, wRealOutstanding_CIO_OD, wRealOutstanding_CH_OD, wRealOutstanding_Y_OD, wRealOutstanding_F_OD, wRealOutstanding_POKER_OD,
			0, dbo.fnUTC8Now() 
		FROM #AgentSummaryDataLst
    END
    
	

	IF @pReGen = 'Y'
	BEGIN
		IF (SELECT COUNT(1) FROM dbo.mAgentCredit mac WHERE mac.wType = 'LIVE') > 0
		BEGIN
			DELETE dbo.mAgentCredit WHERE wType = 'LIVE'
		END
    
		INSERT INTO dbo.mAgentCredit
			(wAgentCodeIn, wDate, wType, wAgentCode, wAgentCode_Display, wAgentCName, wAgentLevel, wUpLvlAgentCodeIn, wUpLvlAgentCode_Display, wUpLvlCName, wCreditAmt, wCapitalAmt, wMthInterestAmt,
			 wCreditCapitalAmt, wCashLoanAmt, wMasterCasinoCreditAmt, wEXPCreditAmt, wTTLEXPCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wPokerCreditAmt, wFreezeAmt,	wTTLFreezeAmt, wIOUFreezeAmt, wIOUFreezeAmt_OD,
			 wTTLIOUFreezeAmt, wTTLIOUFreezeAmt_OD, wOutstanding_CAP, wOutstanding_MTH, wOutstanding_MASTER, wOutstanding_CREDIT, wOutstanding_IOU, wOutstanding_CIO, wOutstanding_CH, wOutstanding_Y,
			 wOutstanding_Y_loan, wOutstanding_Y_Store, wOutstanding_Y_NSettle, wOutstanding_F, wOutstanding_F_loan, wOutstanding_F_Store, wOutstanding_F_NSettle, wOutstanding_POKER, wOutstanding_CAP_N, wOutstanding_MTH_N,
			 wOutstanding_MASTER_N, wOutstanding_CREDIT_N, wOutstanding_IOU_N, wOutstanding_CIO_N, wOutstanding_CH_N, wOutstanding_Y_N, wOutstanding_Y_N_loan, wOutstanding_F_N, wOutstanding_F_N_loan, wOutstanding_POKER_N,
			 wOutstanding_CAP_OD, wOutstanding_MTH_OD, wOutstanding_MASTER_OD, wOutstanding_CREDIT_OD, wOutstanding_IOU_OD, wOutstanding_CIO_OD, wOutstanding_CH_OD, wOutstanding_Y_OD, wOutstanding_Y_OD_loan, 
			 wOutstanding_F_OD, wOutstanding_F_OD_loan, wOutstanding_POKER_OD, wTTLOutstanding_CAP, wTTLOutstanding_MTH, wTTLOutstanding_MASTER, wTTLOutstanding_CREDIT, wTTLOutstanding_IOU, wTTLOutstanding_CIO, wTTLOutstanding_CH,
			 wTTLOutstanding_Y, wTTLOutstanding_Y_loan, wTTLOutstanding_Y_Store, wTTLOutstanding_Y_NSettle, wTTLOutstanding_F, wTTLOutstanding_F_loan, wTTLOutstanding_F_Store, wTTLOutstanding_F_NSettle, wTTLOutstanding_POKER,
			 wTTLOutstanding_CAP_N, wTTLOutstanding_MTH_N, wTTLOutstanding_MASTER_N, wTTLOutstanding_CREDIT_N, wTTLOutstanding_IOU_N, wTTLOutstanding_CIO_N, wTTLOutstanding_CH_N, wTTLOutstanding_Y_N,
			 wTTLOutstanding_Y_N_loan, wTTLOutstanding_F_N, wTTLOutstanding_F_N_loan, wTTLOutstanding_POKER_N, wTTLOutstanding_CAP_OD, wTTLOutstanding_MTH_OD, wTTLOutstanding_MASTER_OD, wTTLOutstanding_CREDIT_OD, wTTLOutstanding_IOU_OD,
			 wTTLOutstanding_CIO_OD, wTTLOutstanding_CH_OD, wTTLOutstanding_Y_OD, wTTLOutstanding_Y_OD_loan, wTTLOutstanding_F_OD, wTTLOutstanding_F_OD_loan, wTTLOutstanding_POKER_OD, wRealOutstanding_CAP, wRealOutstanding_MTH,
			 wRealOutstanding_MASTER, wRealOutstanding_CREDIT, wRealOutstanding_IOU, wRealOutstanding_CIO, wRealOutstanding_CH, wRealOutstanding_Y, wRealOutstanding_F, wRealOutstanding_POKER, wRealOutstanding_CAP_N, wRealOutstanding_MTH_N,
			 wRealOutstanding_MASTER_N, wRealOutstanding_CREDIT_N, wRealOutstanding_IOU_N, wRealOutstanding_CIO_N, wRealOutstanding_CH_N, wRealOutstanding_Y_N, wRealOutstanding_F_N, wRealOutstanding_POKER_N, wRealOutstanding_CAP_OD,
			 wRealOutstanding_MTH_OD, wRealOutstanding_MASTER_OD, wRealOutstanding_CREDIT_OD, wRealOutstanding_IOU_OD, wRealOutstanding_CIO_OD, wRealOutstanding_CH_OD, wRealOutstanding_Y_OD, wRealOutstanding_F_OD, wRealOutstanding_POKER_OD,
			 wUpdBy, wUpdDt)	
		SELECT  
			wAgentCodeIn, @sLiveDate, 'LIVE', wAgentCode, wAgentCode_Display, ISNULL(wAgentCName,''), wAgentLevel, ISNULL(wUpLvlAgentCodeIn,''), ISNULL(wUpLvlAgentCode_Display, ''), ISNULL(wUpLvlCName, ''), wCreditAmt, wCapitalAmt, wMthInterestAmt,
			wCreditCapitalAmt, wCashLoanAmt, wMasterCasinoCreditAmt, wEXPCreditAmt, wTTLEXPCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wPokerCreditAmt, wFreezeAmt, wTTLFreezeAmt, wIOUFreezeAmt, wIOUFreezeAmt_OD,
			wTTLIOUFreezeAmt, wTTLIOUFreezeAmt_OD, wOutstanding_CAP, wOutstanding_MTH, wOutstanding_MASTER, wOutstanding_CREDIT, wOutstanding_IOU, wOutstanding_CIO, wOutstanding_CH, wOutstanding_Y,
			wOutstanding_Y_loan, wOutstanding_Y_Store, wOutstanding_Y_NSettle, wOutstanding_F, wOutstanding_F_loan, wOutstanding_F_Store, wOutstanding_F_NSettle, wOutstanding_POKER, wOutstanding_CAP_N, wOutstanding_MTH_N,
			wOutstanding_MASTER_N, wOutstanding_CREDIT_N, wOutstanding_IOU_N, wOutstanding_CIO_N, wOutstanding_CH_N, wOutstanding_Y_N, wOutstanding_Y_N_loan, wOutstanding_F_N, wOutstanding_F_N_loan, wOutstanding_POKER_N,
			wOutstanding_CAP_OD, wOutstanding_MTH_OD, wOutstanding_MASTER_OD, wOutstanding_CREDIT_OD, wOutstanding_IOU_OD, wOutstanding_CIO_OD, wOutstanding_CH_OD, wOutstanding_Y_OD, wOutstanding_Y_OD_loan,
			wOutstanding_F_OD, wOutstanding_F_OD_loan, wOutstanding_POKER_OD, wTTLOutstanding_CAP, wTTLOutstanding_MTH, wTTLOutstanding_MASTER, wTTLOutstanding_CREDIT, wTTLOutstanding_IOU, wTTLOutstanding_CIO, wTTLOutstanding_CH,
			wTTLOutstanding_Y, wTTLOutstanding_Y_loan, wTTLOutstanding_Y_Store, wTTLOutstanding_Y_NSettle, wTTLOutstanding_F, wTTLOutstanding_F_loan, wTTLOutstanding_F_Store, wTTLOutstanding_F_NSettle, wTTLOutstanding_POKER,
			wTTLOutstanding_CAP_N, wTTLOutstanding_MTH_N, wTTLOutstanding_MASTER_N, wTTLOutstanding_CREDIT_N, wTTLOutstanding_IOU_N, wTTLOutstanding_CIO_N, wTTLOutstanding_CH_N, wTTLOutstanding_Y_N,
			wTTLOutstanding_Y_N_loan, wTTLOutstanding_F_N, wTTLOutstanding_F_N_loan, wTTLOutstanding_POKER_N, wTTLOutstanding_CAP_OD, wTTLOutstanding_MTH_OD, wTTLOutstanding_MASTER_OD, wTTLOutstanding_CREDIT_OD, wTTLOutstanding_IOU_OD,
			wTTLOutstanding_CIO_OD, wTTLOutstanding_CH_OD, wTTLOutstanding_Y_OD, wTTLOutstanding_Y_OD_loan, wTTLOutstanding_F_OD, wTTLOutstanding_F_OD_loan,  wTTLOutstanding_POKER_OD ,wRealOutstanding_CAP, wRealOutstanding_MTH,
			wRealOutstanding_MASTER, wRealOutstanding_CREDIT, wRealOutstanding_IOU, wRealOutstanding_CIO, wRealOutstanding_CH, wRealOutstanding_Y, wRealOutstanding_F, wRealOutstanding_POKER, wRealOutstanding_CAP_N, wRealOutstanding_MTH_N,
			wRealOutstanding_MASTER_N, wRealOutstanding_CREDIT_N, wRealOutstanding_IOU_N, wRealOutstanding_CIO_N, wRealOutstanding_CH_N, wRealOutstanding_Y_N, wRealOutstanding_F_N, wRealOutstanding_POKER_N, wRealOutstanding_CAP_OD,
			wRealOutstanding_MTH_OD, wRealOutstanding_MASTER_OD, wRealOutstanding_CREDIT_OD, wRealOutstanding_IOU_OD, wRealOutstanding_CIO_OD, wRealOutstanding_CH_OD, wRealOutstanding_Y_OD, wRealOutstanding_F_OD, wRealOutstanding_POKER_OD,
			0, dbo.fnUTC8Now() 
		FROM #AgentSummaryDataLst

	END

	SELECT * FROM mAgentCredit WHERE wDate = @sLiveDate AND wType = 'LIVE'


	IF object_id('tempdb..#AgentSummaryDataLst') IS NOT NULL
		DROP TABLE #AgentSummaryDataLst

	IF object_id('tempdb..#sLineGrpAgentLst') IS NOT NULL
		DROP TABLE #sLineGrpAgentLst
		
END


GO
