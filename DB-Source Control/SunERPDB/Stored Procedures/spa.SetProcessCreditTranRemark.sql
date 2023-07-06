SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessCreditTranRemark]
/*
	Description:
	************
	OP#37445
	版面 :  信貸 - 長期批額＋3個月臨時批額紀錄下方 新增一個批額備註
			
	Remarks: 
	********
	

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pJson				NVARCHAR(MAX),
	@pMainCompNo		INT,
	@pUpdBy				BIGINT,
	@pUpdDT				DATETIME2(7),
	@pIsReturnRID		CHAR(1) = 'Y',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
AS
BEGIN
	
	/*
		-- 0.1 Declare Variables
		-- 0.2 Declare Temp Tables
		-- 0.3 Insert Temp Table

		-- 1.1 param json checking
		-- 1.2 find AmountHKD, OutstandingHKD, PenaltyHKD, DayPassed (insert 先要計)
		-- 1.3 call SetCreditTranRemark

		-- 2.0  CALL SetSMSQueProcs (發送停M戶口通報) (睇 isSMS , insert 先Send)

	
	
	*/
	

	-- 0.1 Declare Variables
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount			INT = 0,
	@sTestMode					INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken				VARCHAR(64) ,
	@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
	@sActionType				CHAR(1),
	@sJson						NVARCHAR(MAX)
	
	-- for fetching from dbo.mAgentCredit
	DECLARE
	@sToday						DATE = 	CAST(@sNow AS DATE),
	@sAgentCreditType			VARCHAR(5) = 'DATE',
	-- for sms Que
	@sJsonSMSQueRequest NVARCHAR(4000),
	@sXML_SMSQue XML = NULL,
	@sRowID BIGINT,
	@sAgentCodeIn VARCHAR(14);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	-- 0.2 Declare Temp Tables
	DECLARE @vDataSet_SetCreditTranRemark TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CreditTranRID		BIGINT,
		Remark				NVARCHAR(500),
		IsSMS				CHAR(1),
		RecStatus			CHAR(1)
	);


	CREATE TABLE #sExcludeLineGrp (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )

	--- PenaltyHKD
	CREATE TABLE #sCurrRate (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6)
	);


	CREATE TABLE #sAgentIOU (
		CreditTranRID		BIGINT,
		AgentCodeIn			VARCHAR(14),
		AmountHKD			NUMERIC(18,4),		-- 借貸 (萬) (跟返 mAgentCredit)
		OutstandingHKD		NUMERIC(18,4),		-- 總過期欠款 (萬) (跟返 mAgentCredit)
		DayPassed			INT,				-- 天期
		PenaltyHKD			NUMERIC(18,4)		-- 總罰息
	)

	CREATE TABLE #sRowID (
		RowID BIGINT
	)


	-- 0.3 Insert Temp Table
	-- insert baseJson and Json into temp tables 
	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END


	INSERT INTO @vDataSet_SetCreditTranRemark
	(
	    RowID,
	    CreditTranRID,
	    Remark,
	    IsSMS,
	    RecStatus
	)
	SELECT
		RowID,
		CreditTranRID,
		Remark,
		IsSMS,
		RecStatus
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID', 
		CreditTranRID		BIGINT			'$.CreditTranRID',
		Remark				NVARCHAR(500)	'$.Remark',
		IsSMS				CHAR(1)			'$.IsSMS',
		RecStatus			CHAR(1)			'$.RecStatus'
	)


	--reference sp : GetAgentRelation_CreditControlDisplay
	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	INSERT INTO #sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM [dbo].[fnAgentCreditControlUpDownOtherLineList]()

	--CurrList
	INSERT INTO #sCurrRate
	(
		CurrCode,
		ToCurrCode,
		FxRate
	)	
	SELECT 
	wCurrCode,
    wToCurrCode,
	wFxRate
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', 'HKD', '', '')



	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- 1.1 param json checking
		IF (
			SELECT COUNT(1)
			FROM @vDataSet_SetCreditTranRemark AS vdssctr 
			INNER JOIN dbo.CreditTranRemark AS ctr
				ON vdssctr.CreditTranRID = ctr.CreditTranRID
			WHERE
			vdssctr.RowID = 0
		) > 0
		BEGIN 
			SET @pErrCode = 1;
			SET @pErrMsg = N'此批額紀錄已有批額備註, 不能再新增備註';
			RAISERROR(@pErrMsg, 11, 1);
		
		END


		-- 1.2 find AmountHKD, OutstandingHKD, PenaltyHKD, DayPassed (insert 先要計)
		
		IF 	(SELECT COUNT(1) FROM @vDataSet_SetCreditTranRemark AS vdssctr
			WHERE vdssctr.RowID = 0 ) > 0
		BEGIN

			SELECT
			@sAgentCreditType = 'LIVE'
			FROM RollsMary.dbo.eCreditTran AS ect
			INNER JOIN @vDataSet_SetCreditTranRemark AS vdssctr 
				ON ect.RowID = vdssctr.CreditTranRID
			WHERE 
			ect.RowID = vdssctr.CreditTranRID
			AND 
			vdssctr.RowID = 0
			AND 
			ect.wCreateDate = @sToday

			;WITH cteAgentCredit AS (		
				SELECT
				vdssctr.CreditTranRID,
				mac.wAgentCodeIn,
				--  wRealOutstanding_CAPITAL
				mac.wRealOutstanding_CAP + mac.wRealOutstanding_MTH + mac.wRealOutstanding_MASTER + mac.wRealOutstanding_CREDIT +
				-- wRealOutstanding_IO
				mac.wRealOutstanding_IOU + mac.wRealOutstanding_CIO +
				-- other Cols for wRealOutstanding_Sum 
				mac.wRealOutstanding_F + mac.wRealOutstanding_Y
				AS wRealOutstanding_Sum, -- 總借貸
				
				-- wRealOutstanding_CAPITAL_OD 
				mac.wRealOutstanding_CAP_OD + mac.wRealOutstanding_MTH_OD + mac.wRealOutstanding_MASTER_OD + mac.wRealOutstanding_CREDIT_OD +
				-- wRealOutstanding_IO_OD 
				wRealOutstanding_IOU_OD + wRealOutstanding_CIO_OD +
				-- other Cols for wRealOutstanding_OD_Sum 
				mac.wRealOutstanding_F_OD + mac.wRealOutstanding_Y_OD + mac.wRealOutstanding_POKER_OD
				AS wRealOutstanding_OD_Sum -- 總過期

				FROM RollsMary.dbo.eCreditTran AS ect
				INNER JOIN @vDataSet_SetCreditTranRemark AS vdssctr
					ON ect.RowID = vdssctr.CreditTranRID
				INNER JOIN RollsMary.dbo.mAgentCredit AS mac
					ON mac.wDate = ect.wCreateDate
					AND mac.wAgentCodeIn = ect.wAgentCodeIn
				WHERE 
				mac.wType = @sAgentCreditType
			),
			cteIOUList AS (
				SELECT
				vdssctr.CreditTranRID,
				miou.wAgentCodeIn,
				MAX(CASE WHEN miou.wMType IN ('Y','F')
								  THEN  
										DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
								  ELSE
										DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
								  END) AS wDayPassed
				FROM @vDataSet_SetCreditTranRemark AS vdssctr
				INNER JOIN RollsMary.dbo.eCreditTran AS ect
					ON ect.RowID = vdssctr.CreditTranRID
				INNER JOIN RollsMary.dbo.mAgent AS ma
					ON ma.wAgentCodeIn = ect.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mAgentIOU miou
					ON miou.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN #sExcludeLineGrp filLineGrp 
					ON ma.wLineGrp = filLineGrp.wLineGrp
				WHERE 
				miou.wCheckOutDateTime IS NOT NULL
				AND
					(
						(
						ma.wLineGrp = 'Q'
						AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
					OR (
						ma.wLineGrp = 'R'
						AND miou.wCompNo <> 29)
					OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R')))
				AND miou.wMType <> 'CH'
				GROUP BY
				vdssctr.CreditTranRID, miou.wAgentCodeIn
			)
			,cteIOUALL AS (
				SELECT
				cil.CreditTranRID,
				cil.wAgentCodeIn,
				ISNULL(cac.wRealOutstanding_Sum,0) AS wAmountHKD,
				ISNULL(cac.wRealOutstanding_OD_Sum,0) AS wOutstandingHKD,
				cil.wDayPassed AS wDayPassed
				FROM cteIOUList cil	
				LEFT JOIN cteAgentCredit cac 
					ON cac.CreditTranRID = cil.CreditTranRID
					AND cac.wAgentCodeIn = cil.wAgentCodeIn	
			)
			,cteIOUPenalty AS (
				SELECT 
        		ioup.wAgentCodeIn,
				SUM( (ISNULL(ioup.wInAmt,0) - ISNULL(ioup.wTotSettleAmt,0) ) * curr.FxRate ) AS wIOUPenaltyHKD
				FROM RollsMary.dbo.eIOUPenalty ioup
				INNER JOIN cteIOUALL AS cia
					ON cia.wAgentCodeIn = ioup.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.eIOUTran eit
					ON RIGHT(eit.wTranType, 1) = 'O'
					AND eit.wRefNo = ioup.wRefNo
				LEFT JOIN #sCurrRate AS curr
					ON ioup.wCurrCode = curr.CurrCode
				WHERE   
				ISNULL(ioup.wActionType,'') = '' 
				AND ioup.wDisable_Current <> 1 
				AND ioup.wDisable_Permanent <> 1 
				AND ioup.wStatus = 'O'
				AND ISNULL(eit.wIOUType, 'IOU') <> 'CH'
				GROUP BY
        			ioup.wAgentCodeIn

			)
			INSERT INTO #sAgentIOU
			(
				CreditTranRID,
				AgentCodeIn,
				AmountHKD,
				OutstandingHKD,
				DayPassed,
				PenaltyHKD
			)
			SELECT
			cia.CreditTranRID,
			cia.wAgentCodeIn AS AgentCodeIn,
			ISNULL(cia.wAmountHKD, 0) AS AmountHKD,
			ISNULL(cia.wOutstandingHKD, 0) AS OutstandingHKD,
			ISNULL(cia.wDayPassed, 0) AS DayPassed,
			ISNULL(cip.wIOUPenaltyHKD, 0) AS PenaltyHKD
			FROM cteIOUALL cia, cteIOUPenalty cip

		
			-- prepare @sJson from dataset tables
			SELECT @sActionType = 'I'
			-- CALL SPs
			SET @sJson = ''
			SELECT @sJson =
				(
					SELECT 
					vdssctr.RowID,
					vdssctr.CreditTranRID,
					@sNow AS CrtTimestamp,
					ISNULL(saiou.AmountHKD,0) AS AmountHKD,
					ISNULL(saiou.OutstandingHKD, 0) AS OutstandingHKD,
					ISNULL(saiou.PenaltyHKD,0) AS PenaltyHKD,
					ISNULL(saiou.DayPassed,0) AS DayPassed,
					vdssctr.Remark,
					vdssctr.IsSMS,
					vdssctr.RecStatus,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT
					FROM @vDataSet_SetCreditTranRemark AS vdssctr
					LEFT JOIN #sAgentIOU saiou
						ON saiou.CreditTranRID = vdssctr.CreditTranRID
					FOR JSON PATH, INCLUDE_NULL_VALUES
				)
		END
		ELSE BEGIN
		SELECT @sActionType = 'U'	
			-- CALL SPs
			SET @sJson = ''
			SELECT @sJson =
				(
					SELECT 
					ctr.RowID,
					ctr.CreditTranRID,
					@sNow AS CrtTimestamp,
					ctr.AmountHKD,
					ctr.OutstandingHKD,
					ctr.PenaltyHKD,
					ctr.DayPassed,
					vdssctr.Remark,
					vdssctr.IsSMS,
					vdssctr.RecStatus,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT
					FROM @vDataSet_SetCreditTranRemark AS vdssctr
					INNER JOIN dbo.CreditTranRemark AS ctr 
						ON ctr.RowID = vdssctr.RowID
					FOR JSON PATH, INCLUDE_NULL_VALUES
				)
		END

		-- 1.3 call SetCreditTranRemark
		INSERT INTO #sRowID
		(
		    RowID
		)
		EXEC spa.SetCreditTranRemark @pBaseJson = @pBaseJson,             -- nvarchar(max)
                             @pJson = @sJson,                 -- nvarchar(max)
                             @pActionType = @sActionType,            -- char(1)
                             @pMainCompNo = @pMainCompNo,             -- int
                             @pIsReturnRID = 'Y',           -- char(1)
                             @pErrCode = @pErrCode OUTPUT, -- int
                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;	

		-- 2.0  CALL SetSMSQueProcs (發送停M戶口通報) (睇 isSMS , insert 先Send)
		IF 
		(SELECT vdssctr.IsSMS 
		FROM @vDataSet_SetCreditTranRemark AS vdssctr WHERE vdssctr.RowID = 0 ) = 'Y'
		BEGIN
			SELECT
			@sRowID = sri.RowID
			FROM #sRowID AS sri

			SELECT 
			@sAgentCodeIn = ct.wAgentCodeIn
			FROM dbo.CreditTranRemark AS ctr
			INNER JOIN RollsMary.dbo.eCreditTran AS ct WITH (NOLOCK)
				ON ctr.CreditTranRID = ct.RowID
			WHERE 
			ctr.RowID = @sRowID
			
			SET @sJsonSMSQueRequest =
			(
				SELECT 'STOP_M_CREDIT_TRAN' AS pSMSType,
				@sAgentCodeIn AS pAgentCodeIn,
				ctr.RowID AS pRowID,
				NULL AS pUUID,
				@pMainCompNo AS pCompNo,
				ctr.Remark AS pRemark,
				@sNow AS pUpdDt,
				@pUpdBy AS pUpdBy
				FROM dbo.CreditTranRemark AS ctr
				WHERE 
				ctr.RowID = @sRowID
				FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
			);

			SET @sXML_SMSQue =
			(
				SELECT 
				0 AS RowID,
				@pMainCompNo AS CompNo,
				'STOP_M_CREDIT_TRAN' AS SMSType,
				@sRowID AS ReferRID,
				'' AS UUID,
				@sJsonSMSQueRequest AS JsonRequest,
				'' AS JsonContent,
				'O' AS RecStatus,
				@sNow AS CrtDT,
				@pUpdBy AS CrtBy,
				@sNow AS UpdDT,
				@pUpdBy AS UpdBy,
				'' AS Response,
				5 AS Priority,
				@sNow AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);

			EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
											@pActionType = 'I',
											@pMainCompNo = @pMainCompNo,
											@pTestMode = 0,
											@pIsReturnRID = 'N',
											@pNonceToken = '',
											@pErrCode = @pErrCode OUTPUT,
											@pErrMsg = @pErrMsg OUTPUT;
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END



		IF @pIsReturnRID = 'Y' 
		BEGIN
			SELECT
			sr.RowID 
			FROM #sRowID sr
		END


		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @sTestMode = 1
				ROLLBACK;
			ELSE
			COMMIT;				
		END

	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
	
		PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH


	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL
        DROP TABLE #sExcludeLineGrp;
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sAgentIOU') IS NOT NULL
        DROP TABLE #sAgentIOU;
	IF OBJECT_ID('tempdb..#sRowID') IS NOT NULL
        DROP TABLE #sRowID;
		

END
GO
