SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_CREDITOVER] 
	/*
		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_CREDITOVER'

			--CREDITOVER

		條件--
			

		Trigger table--
			eCreditTran
			mAgentIOU 

		exec [util].[SetAgentLabel_CREDITOVER] '', 'N', 0 ,''


	*/

	@pAgentCodeIn	VARCHAR(14) = '',
	@pIsUpdate		CHAR(1) = 'N',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) = '' OUTPUT
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE
		@sAgentCodeIn		VARCHAR(14),
		@sBeginTranCount	INT = 0,		
		@sNow				datetime2(7) = dbo.fnUTC8Now()

	SET @sAgentCodeIn = @pAgentCodeIn 

	CREATE TABLE #LabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30),
		LabelCount		INT,
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #CurrLabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30)
	)

	CREATE TABLE #ShowLabel (
		LabelCode		VARCHAR(30),
		RecType			VARCHAR(20)
	)

	CREATE TABLE #AgentSummaryCreditData_Dtl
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

		,wDnLvlAgentCodeIn VARCHAR(14)

		,UNIQUE (wAgentCodeIn ASC,wAgentLevel ASC)
	)

	CREATE TABLE #AgentSummaryCreditData
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)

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

	----------------------------------------------------------------------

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
	----------------------------------------------------------------------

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

		----------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)
		,wIOUPenalty_Y NUMERIC(18,4)
		,wIOUPenalty_F NUMERIC(18,4)

		,wTTLIOUPenalty NUMERIC(18,4)
		,wTTLIOUPenalty_Y NUMERIC(18,4)
		,wTTLIOUPenalty_F NUMERIC(18,4)

	　　,wIOUPenalty_CH NUMERIC(18,4)
	　　,wTTLIOUPenalty_CH NUMERIC(18,4)
	　　,wIOUPenalty_CH_ExpiryDate DATE

		,wDnLvlAgentCodeIn VARCHAR(14)
		
		,PRIMARY KEY (wAgentCodeIn, wAgentLevel)
	)
		
	------------------------------------------------------------------------------------------------------------------------------------
	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	where SPName = 'SetAgentLabel_CREDITOVER'


	BEGIN
		------------------------------------------------------------------------------------------------------		
		--CREDITOVER

		--如果無AGENT 就LOOP 一次唱M
		IF (@sAgentCodeIn = '')
		BEGIN
			
			DECLARE @sYearMth VARCHAR(6)
			SET @sYearMth = CONVERT(VARCHAR(4), DATEPART(YEAR,CONVERT(DATE, dbo.fnUTC8Now()))) + CONVERT(VARCHAR(2), DATEPART(MONTH,CONVERT(DATE, dbo.fnUTC8Now())));   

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
			From RollsMary.dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','','',1,'N') vs 
			where
				vs.wAgentCodeIn = vs.wLvlAgentCodeIn

			DECLARE @sLoopCount INT = 0,
					@sLoopEnd INT,
					@sUpAgentCodeIn VARCHAR(14) 

				SELECT @sLoopEnd = COUNT(wAgentCodeIn) FROM #sLineGrpAgentLst

			WHILE (@sLoopCount < @sLoopEnd)
				BEGIN
		
				SELECT @sUpAgentCodeIn = wAgentCodeIn FROM #sLineGrpAgentLst WHERE RowNum = @sLoopCount +1
				INSERT INTO #AgentSummaryCreditData_Dtl
	    
				EXEC RollsMary.[spq].[GetAgentSummaryCredit_Dtl_V3] @sUpAgentCodeIn, 'N', 'A', 'N','HKD'

				SET @sLoopCount = @sLoopCount + 1
			END	


			;WITH cteCreditOver2 AS (
				SELECT wAgentCodeIn,
					CASE WHEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) < 0 THEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) ELSE 0 END AS POKERShareIOU, --POKER拎左幾多普通額
					CASE WHEN (0.9 * wCreditAmtForeign - wRealOutstanding_F) < 0 THEN(0.9 * wCreditAmtForeign - wRealOutstanding_F) ELSE 0 END AS FShareIOU,
					CASE WHEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) < 0 THEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) ELSE 0 END AS YShareIOU
				FROM #AgentSummaryCreditData_Dtl dtl
			)

			INSERT INTO #CurrLabelList ( AgentCodeIn ,
										 LabelCode )
			SELECT  ascd.wAgentCodeIn, 'CREDITOVER'
			FROM #AgentSummaryCreditData_Dtl ascd
			INNER JOIN cteCreditOver2 cco2 ON cco2.wAgentCodeIn = ascd.wAgentCodeIn
			WHERE 0.9 * (ascd.wCapitalAmt + ascd.wMthInterestAmt + ascd.wCreditAmt +ascd.wCreditCapitalAmt + ascd.wMasterCasinoCreditAmt + cco2.POKERShareIOU + cco2.FShareIOU + cco2.YShareIOU) - (ascd.wRealOutstanding_CAP + ascd.wRealOutstanding_IOU + ascd.wRealOutstanding_CIO + ascd.wOutstanding_CH) < 0

		END
		ELSE
		BEGIN
			INSERT INTO #AgentSummaryCreditData	        
			EXEC RollsMary.[spq].[GetAgentSummaryCredit_UpLvl_V3] @sAgentCodeIn, 'N','A','HKD'

			
			;WITH cteCreditOver2 AS (
				SELECT wAgentCodeIn,
				CASE WHEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) < 0 THEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) ELSE 0 END AS POKERShareIOU, --POKER拎左幾多普通額
				CASE WHEN (0.9 * wCreditAmtForeign - wRealOutstanding_F) < 0 THEN(0.9 * wCreditAmtForeign - wRealOutstanding_F) ELSE 0 END AS FShareIOU,
				CASE WHEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) < 0 THEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) ELSE 0 END AS YShareIOU
				 FROM #AgentSummaryCreditData
			)

			INSERT INTO #CurrLabelList ( AgentCodeIn ,
										 LabelCode )
			SELECT  @sAgentCodeIn, 'CREDITOVER'
			FROM #AgentSummaryCreditData ascd
			INNER JOIN cteCreditOver2 cco2 ON cco2.wAgentCodeIn = ascd.wAgentCodeIn
			WHERE 0.9 * (ascd.wCapitalAmt + ascd.wMthInterestAmt + ascd.wCreditAmt +ascd.wCreditCapitalAmt + ascd.wMasterCasinoCreditAmt + cco2.POKERShareIOU + cco2.FShareIOU + cco2.YShareIOU) - (ascd.wRealOutstanding_CAP + ascd.wRealOutstanding_IOU + ascd.wRealOutstanding_CIO + ascd.wOutstanding_CH) < 0

		END
		

		------------------------------------------------------------------------------------------------------	
	
	
		-- 新增Label
		INSERT INTO #LabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount,
		    RecordState
		)
		SELECT DISTINCT
			cll.AgentCodeIn,
            cll.LabelCode,
			-1,
			'I' 
		FROM #ShowLabel sl
		INNER JOIN #CurrLabelList cll
			ON cll.LabelCode = sl.LabelCode
		LEFT JOIN dbo.AgentLabelSnapshot als
			ON als.LabelCode = cll.LabelCode
			AND als.AgentCodeIn = cll.AgentCodeIn
		WHERE 
			als.AgentCodeIn IS NULL

		-- Del舊Label
		INSERT INTO #LabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount,
			RecordState
		)
		SELECT 
			als.AgentCodeIn,
            als.LabelCode,
			als.LabelCount,
			'D' 
		FROM #ShowLabel sl
		INNER JOIN dbo.AgentLabelSnapshot als
			ON als.LabelCode = sl.LabelCode
		LEFT JOIN #CurrLabelList cll
			ON cll.LabelCode = als.LabelCode 
			AND cll.AgentCodeIn = als.AgentCodeIn
		WHERE 
			(als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
			AND cll.AgentCodeIn IS NULL
	END
	

	IF @pIsUpdate = 'N'
	BEGIN
		SELECT * FROM #LabelList 
	END
	ELSE IF (SELECT COUNT(ll.AgentCodeIn) FROM #LabelList ll) > 0
	BEGIN
		BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			DECLARE @sJson				NVARCHAR(MAX),
					@sBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}'

			SELECT @sJson = (SELECT * FROM #LabelList FOR JSON AUTO)

			EXEC spa.SetAgentLabelSnapshot 
				@pJson = @sJson,      
                @pBaseJson = @sBaseJson,                 -- nvarchar(max)
                @pMainCompNo = 10,             -- int
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN            
                COMMIT;
			END

		END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  10, 10, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
		END CATCH;
	END

	IF object_id('tempdb..#LabelList') IS NOT NULL
		DROP TABLE #LabelList

	IF object_id('tempdb..#CurrLabelList') IS NOT NULL
		DROP TABLE #CurrLabelList

	IF object_id('tempdb..#ShowLabel') IS NOT NULL
		DROP TABLE #ShowLabel

	IF object_id('tempdb..#sLineGrpAgentLst') IS NOT NULL
		DROP TABLE #sLineGrpAgentLst

	IF object_id('tempdb..#AgentSummaryCreditData') IS NOT NULL
		DROP TABLE #AgentSummaryCreditData

	IF object_id('tempdb..#AgentSummaryCreditData_Dtl') IS NOT NULL
		DROP TABLE #AgentSummaryCreditData_Dtl
		
END






GO
