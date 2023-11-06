SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTelebetTran]
/*
	版面: 
*/
(
    @pMainCompNo			INT,
    @pActionType			VARCHAR(30), -- 'FUND_IN', 'FUND_IN_REQUEST', 'FUND_IN_SUCCESS', 'PREMIUM_FUND_IN', 'EASYBET_FUND_IN', 'FUND_OUT_REQUEST', 'FUND_OUT_SUCCESS', 'PLAY_EXIT', 'ROLLING', 'EXCHANGE', 'ROLLBACK_EXCHANGE'
    @pXML					XML,
	@pUpdBy					BIGINT,
	@pTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,
	@pTelebetTranDtlRid		BIGINT OUTPUT

	/*		
	-------------------------------------------------------------------------------------------------------------------------
	-- EasyBet Assign point FundIn
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pTelebetTranRid BIGINT,
	        @pTelebetTranDtlRid BIGINT;
	EXEC spa.SetProcessTelebetTran @pMainCompNo = 30,                                -- int
	                               @pActionType = 'FUND_IN',                               -- varchar(20)
	                               @pXML = '<DataSet>
		  <Record AdmissionID="1000000" ZoneCD="SOL11" TelbTranVer="2" AgentCodeIn="1000010180" CustomerRID="3300020184" CurrCode="CNY" Ratio="85.0000" Amount="100000" AmountC="100000" AmountS="0" AmountI="0" AmountCI="0" AmountMI="0" UUID="12345678910_TTT" RefRID="1000000001"/>
		</DataSet>',                                    -- xml
	                               @pUpdBy = 1000000000,                                     -- bigint
	                               @pTestMode = 0,                                  -- int
	                               @pNonceToken = '',                               -- varchar(64)
	                               @pErrCode = @pErrCode OUTPUT,                    -- int
	                               @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
	                               @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT -- bigint
	select @pErrCode, @pErrMsg, @pTelebetTranDtlRid
	-------------------------------------------------------------------------------------------------------------------------
	-- EasyBet & Telebet FundIn Request
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pTelebetTranRid BIGINT,
	        @pTelebetTranDtlRid BIGINT;
	EXEC spa.SetProcessTelebetTran @pMainCompNo = 30,                                -- int
	                               @pActionType = 'FUND_IN_REQUEST',                               -- varchar(20)
	                               @pXML = '<DataSet>
		  <Record AdmissionID="1000000" ZoneCD="SOL11" TelbTranVer="2" AgentCodeIn="1000010180" CustomerRID="3300020184" CurrCode="CNY" Ratio="85.0000" Amount="100000" AmountC="100000" AmountS="0" AmountI="0" AmountCI="0" AmountMI="0" UUID="12345678910_TTT" RefRID="1000000001"/>
		</DataSet>',                                    -- xml
	                               @pUpdBy = 1000000000,                                     -- bigint
	                               @pTestMode = 0,                                  -- int
	                               @pNonceToken = '',                               -- varchar(64)
	                               @pErrCode = @pErrCode OUTPUT,                    -- int
	                               @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
	                               @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT -- bigint
	select @pErrCode, @pErrMsg, @pTelebetTranDtlRid
	-------------------------------------------------------------------------------------------------------------------------
	--EASYBET_FUND_IN
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pTelebetTranRid BIGINT,
	        @pTelebetTranDtlRid BIGINT;
	EXEC spa.SetProcessTelebetTran @pMainCompNo = 30,                                -- int
	                               @pActionType = 'EASYBET_FUND_IN',                               -- varchar(20)
	                               @pXML = '<DataSet>
		  <Record AdmissionID="10010010" AdmissionIDTo="20010010" ZoneCD="SOL11" AmountC="100000" AmountS="5000" AmountI="0" AmountCI="0" AmountMI="0" WithdrawalCapital="100000" WithdrawalWin="5000" RefRID="1000000008"/>
		</DataSet>',                                    -- xml
	                               @pUpdBy = 1000000000,                                     -- bigint
	                               @pTestMode = 0,                                  -- int
	                               @pNonceToken = '',                               -- varchar(64)
	                               @pErrCode = @pErrCode OUTPUT,                    -- int
	                               @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
	                               @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT -- bigint
	select @pErrCode, @pErrMsg, @pTelebetTranDtlRid
	-------------------------------------------------------------------------------------------------------------------------
	--FUND_OUT_REQUEST
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pTelebetTranRid BIGINT,
	        @pTelebetTranDtlRid BIGINT;
	EXEC spa.SetProcessTelebetTran @pMainCompNo = 30,                                -- int
	                               @pActionType = 'FUND_OUT_REQUEST',                               -- varchar(20)
	                               @pXML = '<DataSet>
		  <Record AdmissionID="1000000" ZoneCD="SOL11" WithdrawalCapital="100000" WithdrawalWin="5000" RefRID="1000000004"/>
		</DataSet>',                                    -- xml
	                               @pUpdBy = 1000000000,                                     -- bigint
	                               @pTestMode = 0,                                  -- int
	                               @pNonceToken = '',                               -- varchar(64)
	                               @pErrCode = @pErrCode OUTPUT,                    -- int
	                               @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
	                               @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT -- bigint
	select @pErrCode, @pErrMsg, @pTelebetTranDtlRid
	-------------------------------------------------------------------------------------------------------------------------
	--PLAY_EXIT
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pTelebetTranRid BIGINT,
	        @pTelebetTranDtlRid BIGINT;
	EXEC spa.SetProcessTelebetTran @pMainCompNo = 30,                                -- int
	                               @pActionType = 'PLAY_EXIT',                               -- varchar(20)
	                               @pXML = '<DataSet>
		  <Record AdmissionID="1000000" ZoneCD="SOL11" RefRID="1000000000"/>
		</DataSet>',                                    -- xml
	                               @pUpdBy = 1000000000,                                     -- bigint
	                               @pTestMode = 0,                                  -- int
	                               @pNonceToken = '',                               -- varchar(64)
	                               @pErrCode = @pErrCode OUTPUT,                    -- int
	                               @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
	                               @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT -- bigint
	select @pErrCode, @pErrMsg, @pTelebetTranDtlRid
	-------------------------------------------------------------------------------------------------------------------------

	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount		INT = 0,
		@sCustomerRID			BIGINT,
		
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),  
		@sXMLStr				NVARCHAR(MAX)	-- For Update Record

	DECLARE
		@sDefaultCompNo			INT = 34,
		@sDefaultCageCodeIn		VARCHAR(14) = '3400000001',
		@sDefaultZoneCD			VARCHAR(5) = 'D',
		@sSysUsrRID				BIGINT = 1000000000,
		@sAdmissionID			BIGINT,
		@sAdmissionIDTo			BIGINT,
		@sTelbTranVer			INT

	DECLARE 
        @sHasTelebetTran		BIT = 0

	CREATE TABLE #vDataSet_SetProcessTelebet (
		RowID BIGINT,
		AdmissionID bigint,
		AdmissionIDTo BIGINT,
		TelbTranVer INT,
		ZoneCD VARCHAR(5),
		AgentCodeIn varchar(14),
		CustomerRID bigint,
		CustomerRIDTo bigint,
		CurrCode varchar(3),
		Ratio NUMERIC(18,4),
		Amount NUMERIC(18, 4),
		AmountC NUMERIC(18,4),
		AmountS NUMERIC(18,4),
		AmountI NUMERIC(18,4),
		AmountCI NUMERIC(18,4),
		AmountMI NUMERIC(18,4),
		WithdrawalCapital NUMERIC(18,4),
		WithdrawalWin NUMERIC(18,4),
		UUID VARCHAR(30),
		RefRid BIGINT
    );

	INSERT INTO #vDataSet_SetProcessTelebet
	(
		RowID, 
	    AdmissionID,
		AdmissionIDTo,
		TelbTranVer,
	    ZoneCD,
	    AgentCodeIn,
	    CustomerRID,
		CustomerRIDTo,
	    CurrCode,
	    Ratio,
	    Amount,
	    AmountC,
	    AmountS,
	    AmountI,
	    AmountCI,
	    AmountMI,
	    WithdrawalCapital,
	    WithdrawalWin,
	    UUID,
	    RefRid
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		AdmissionID = T.tmp.value('@AdmissionID', 'BIGINT'),
		AdmissionIDTo = T.tmp.value('@AdmissionIDTo', 'BIGINT'),
		TelbTranVer = T.tmp.value('@TelbTranVer', 'BIGINT'),
		ZoneCD = T.tmp.value('@ZoneCD', 'VARCHAR(5)'),
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		CustomerRID = T.tmp.value('@CustomerRID', 'BIGINT'),
		CustomerRIDTo = T.tmp.value('@CustomerRIDTo', 'BIGINT'),
		CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		Ratio = T.tmp.value('@Ratio', 'NUMERIC(18,4)'),
		Amount = T.tmp.value('@Amount', 'NUMERIC(18,4)'),
		AmountC = T.tmp.value('@AmountC', 'NUMERIC(18,4)'),
		AmountS = T.tmp.value('@AmountS', 'NUMERIC(18,4)'),
		AmountI = T.tmp.value('@AmountI', 'NUMERIC(18,4)'),
		AmountCI = T.tmp.value('@AmountCI', 'NUMERIC(18,4)'),
		AmountMI = T.tmp.value('@AmountMI', 'NUMERIC(18,4)'),
		WithdrawalCapital = T.tmp.value('@WithdrawalCapital', 'NUMERIC(18,4)'),
		WithdrawalWin = T.tmp.value('@WithdrawalWin', 'NUMERIC(18,4)'),
		UUID = T.tmp.value('@UUID', 'VARCHAR(30)'),
		RefRID = T.tmp.value('@RefRID', 'BIGINT')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	SET @sBeginTranCount = @@trancount;
	/* 
		Checking
		1. Check customer does not exist
		2. Check AdmissionID does not exist
	*/

	-- 1. Check ActionType RefRID unique 
	IF ((
		SELECT COUNT(1) 
		FROM dbo.TelebetTranDtl ttd
		INNER JOIN #vDataSet_SetProcessTelebet sdsp
			ON sdsp.AdmissionID = ttd.AdmissionID
				AND sdsp.RefRid = ttd.RefRID
		WHERE ttd.ActionType = @pActionType
		) > 0)
	BEGIN
		SET @pErrCode = 7007
		SET @pErrMsg = 'ERR_REFRID_IS_EXIST'
		RETURN;
	END

	-- 2. Check ActionType RefRID unique 
	IF ((
		SELECT COUNT(1) 
		FROM dbo.TelebetTranDtl ttd
		INNER JOIN #vDataSet_SetProcessTelebet sdsp
			ON sdsp.AdmissionID = ttd.AdmissionID
				AND sdsp.UUID = ttd.UUID
		WHERE ttd.ActionType = @pActionType
		) > 0)
	BEGIN
		SET @pErrCode = 7011
		SET @pErrMsg = 'ERR_UUID_IS_EXIST'
		RETURN;
	END

	-- 3. Check Previous action sysStatus
	IF ((
		SELECT COUNT(1) 
		FROM dbo.TelebetTranDtl ttd
		INNER JOIN #vDataSet_SetProcessTelebet sdsp
			ON sdsp.AdmissionID = ttd.AdmissionID
		WHERE ttd.ActionType = @pActionType AND --一個動作未完成，不可以進行下一個動作
			 (ttd.SysStatus = 'O' OR (ttd.SysStatus = 'C' AND ttd.ResponseStatus <> 'S'))
		) > 0)
	BEGIN
		SET @pErrCode = 7012
		SET @pErrMsg = 'ERR_PREVIOUS_ACTION_IS_NOT_COMPLETE'
		RETURN;
	END

	-- 3. Check Previous action sysStatus
	IF ((
		SELECT COUNT(1) 
		FROM dbo.TelebetTranDtl ttd
		INNER JOIN #vDataSet_SetProcessTelebet sdsp
			ON sdsp.AdmissionID = ttd.AdmissionID
		WHERE (ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST')) AND --FUND_IN 和 FUND_IN_REQUEST 如果有一個動作未完成，不可以進行下一個動作
			 (@pActionType IN ('FUND_IN', 'FUND_IN_REQUEST')) AND
			 (ttd.SysStatus = 'O' OR (ttd.SysStatus = 'C' AND ttd.ResponseStatus <> 'S'))
		) > 0)
	BEGIN
		SET @pErrCode = 7012
		SET @pErrMsg = 'ERR_PREVIOUS_ACTION_IS_NOT_COMPLETE'
		RETURN;
	END

	IF (@pActionType IN ('FUND_IN', 'FUND_IN_REQUEST'))
	BEGIN
		-- 4. Check customer does not exist
		IF (
			SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet sdsp
			INNER JOIN RollsMary.dbo.mCustomer mc
				ON mc.RowID = sdsp.CustomerRID
					AND mc.wAgentCodeIn = sdsp.AgentCodeIn
					AND mc.wTelbCurrCode = sdsp.CurrCode
			) = 0
		BEGIN
			SET @pErrCode = 4003
			SET @pErrMsg = 'ERR_CUST_NOT_FOUND'
			RETURN;
		END
		ELSE
		BEGIN
			SELECT TOP 1 
				@sCustomerRID = sdsp.CustomerRID,
				@sTelbTranVer = sdsp.TelbTranVer,
				@sAdmissionID = sdsp.AdmissionID
			FROM #vDataSet_SetProcessTelebet sdsp
			INNER JOIN RollsMary.dbo.mCustomer mc
				ON sdsp.CustomerRID = mc.RowID
					AND sdsp.AgentCodeIn = mc.wAgentCodeIn
					AND mc.wTelbCurrCode = sdsp.CurrCode
		END

		-- Check TelbVer have more than one Telebet admissionID in single customer
		IF (
			SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet sdsp
			INNER JOIN dbo.TelebetTran tt
				ON tt.AgentCodeIn = sdsp.AgentCodeIn
					AND tt.CustomerRID = sdsp.CustomerRID
					AND tt.TelbTranVer = sdsp.TelbTranVer
			WHERE tt.SysStatus = 'O'
				AND tt.AdmissionID <> @sAdmissionID
			) > 0
		BEGIN
			SET @pErrCode = 1002
			SET @pErrMsg = 'ERR_INVALID_ADMISSION_ID'
			RETURN;
		END

		-- Check ZoneCD
		IF (
			SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet s
			LEFT JOIN dbo.TelebetCompSet mtcs
				ON s.ZoneCD = mtcs.ZoneCD
			WHERE mtcs.ZoneCD IS NULL
			) > 0
		BEGIN
			SET @pErrCode = 1003
			SET @pErrMsg = 'ERR_INVALID_ZoneCD'
			RETURN;
		END

		-- 5. Check AdmissionID does not exist
		IF (SELECT COUNT(1) 
			FROM dbo.TelebetTran ecer
			INNER JOIN #vDataSet_SetProcessTelebet sdsp
				ON sdsp.AdmissionID = ecer.AdmissionID
			) > 0
		BEGIN 
			SET @sHasTelebetTran = 1
		END

		-- 6. Check the admissionID is equal to history record
		IF (@sHasTelebetTran = 1
			AND 
			(
				(
				SELECT COUNT(1) 
				FROM dbo.TelebetTran tt
				INNER JOIN #vDataSet_SetProcessTelebet sdsp
					ON sdsp.AdmissionID = tt.AdmissionID
						AND sdsp.AgentCodeIn = tt.AgentCodeIn
						AND sdsp.CustomerRID = tt.CustomerRID
						AND sdsp.CurrCode = tt.CurrCode
						--AND (sdsp.Ratio = tt.Ratio OR @pActionType = 'FUND_IN_REQUEST')  --FUND_IN_REQUEST的時候不需要判斷佔成，因為不會傳過來，FUND_IN的時候也不需要判斷，因為可能其他已經全部不批准了
				) = 0
				OR
                EXISTS(   --已經存在了已經完成的FUND_IN 和 FUND_IN_REQUEST 和 TRANSFER_FUND_IN，新加入的FUND_IN不可以佔成不同
					SELECT TOP 1 1
					FROM dbo.TelebetTranDtl ttd
					INNER JOIN #vDataSet_SetProcessTelebet sdsp ON sdsp.AdmissionID = ttd.AdmissionID
					INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID  = ttd.AdmissionID
					WHERE (ttd.SysStatus = 'C' AND ttd.ActionType IN ('FUND_IN','FUND_IN_REQUEST') AND sdsp.Ratio <> tt.Ratio AND @pActionType = 'FUND_IN') 
				)
			)
			)
		BEGIN
			SET @pErrCode = 7013
			SET @pErrMsg = 'ERR_RECORD_NOT_MATCH'
			RETURN;
		END

		--TRANSFER_FUND_IN不可以跟 FUND_IN 和 FUND_IN_REQUEST 同時存在
		--IF (@sHasTelebetTran = 1 
		--	AND
		--	(
		--		SELECT COUNT(1) 
		--		FROM dbo.TelebetTranDtl ttd
		--		INNER JOIN #vDataSet_SetProcessTelebet sdsp ON sdsp.AdmissionID = ttd.AdmissionID
		--		WHERE (ttd.SysStatus = 'C' AND ttd.ActionType = 'TRANSFER_FUND_IN') 
		--	) > 0
		--	)
		--BEGIN
		--	SET @pErrCode = 7015;
		--	SET @pErrMsg = 'ERR_WRONG_TYPE_FUND_IN'
		--	RETURN;
		--END
	END
	ELSE IF (@pActionType IN ('PREMIUM_FUND_IN', 'EASYBET_FUND_IN'))
	BEGIN 
		-- 5. Check AdmissionID does not exist
		IF (SELECT COUNT(1) 
			FROM dbo.TelebetTran ecer
			INNER JOIN #vDataSet_SetProcessTelebet sdsp
				ON sdsp.AdmissionIDTo = ecer.AdmissionID
			) > 0
		BEGIN 
			-- Special handle first time Reject record
			IF (SELECT COUNT(1)  
				FROM dbo.TelebetTran ecer
				INNER JOIN dbo.TelebetTranDtl ttd
					ON ecer.AdmissionID = ttd.AdmissionID 
				INNER JOIN #vDataSet_SetProcessTelebet sdsp
					ON sdsp.AdmissionIDTo = ecer.AdmissionID 
				WHERE ecer.SysStatus = 'C'
				) = 0
			BEGIN 
				UPDATE tt2
				SET tt2.AgentCodeIn = tt.AgentCodeIn,
					tt2.CurrCode = tt.CurrCode,
					tt2.Ratio = tt.Ratio
				--SELECT COUNT(1) 
				FROM #vDataSet_SetProcessTelebet sdsp
				INNER JOIN  dbo.TelebetTran tt
					ON tt.AdmissionID = sdsp.AdmissionID
				INNER JOIN  dbo.TelebetTran tt2
					ON tt2.AdmissionID = sdsp.AdmissionIDTo
			END

			SET @sHasTelebetTran = 1
		END

		-- 6. Check the admissionID is equal to history record
		IF (@sHasTelebetTran = 1
			AND 
			(
			SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet sdsp
			INNER JOIN  dbo.TelebetTran tt
				ON tt.AdmissionID = sdsp.AdmissionID
			INNER JOIN  dbo.TelebetTran tt2
				ON tt2.AdmissionID = sdsp.AdmissionIDTo
			WHERE tt2.AgentCodeIn = tt.AgentCodeIn
					AND tt2.CurrCode = tt.CurrCode
					AND tt2.Ratio = tt.Ratio
			) = 0
			)
		BEGIN
			SET @pErrCode = 7013
			SET @pErrMsg = 'ERR_RECORD_NOT_MATCH'
			RETURN;
		END

		IF (
			SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet s
			WHERE (s.WithdrawalCapital + s.WithdrawalWin) != (s.AmountC + s.AmountS + s.AmountI + s.AmountCI + s.AmountMI)
			) > 0
		BEGIN
			SET @pErrCode = 7013
			SET @pErrMsg = 'ERR_RECORD_NOT_MATCH'
			RETURN;
		END

		--TRANSFER_FUND_IN不可以跟 FUND_IN 和 FUND_IN_REQUEST 同時存在
		--IF (@sHasTelebetTran = 1 
		--	AND
		--	(
		--		SELECT COUNT(1) 
		--		FROM dbo.TelebetTranDtl ttd
		--		INNER JOIN #vDataSet_SetProcessTelebet sdsp ON sdsp.AdmissionIDTo = ttd.AdmissionID
		--		WHERE (ttd.SysStatus = 'C' AND ttd.ActionType IN ('FUND_IN','FUND_IN_REQUEST')) 
		--	) > 0
		--	)
		--BEGIN
		--	SET @pErrCode = 7015;
		--	SET @pErrMsg = 'ERR_WRONG_TYPE_FUND_IN'
		--	RETURN;
		--END
	END
	ELSE IF (@pActionType = 'FUND_OUT_REQUEST')
	BEGIN
		IF (SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet sdsp
			LEFT JOIN dbo.TelebetTran ecer
				ON sdsp.AdmissionID = ecer.AdmissionID
			WHERE ecer.AdmissionID IS NULL
			) > 0
		BEGIN 
			SET @pErrCode = 1002
			SET @pErrMsg = 'ERR_INVALID_ADMISSION_ID'
			RETURN;
		END

		-- Check ZoneCD
		IF (
			SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet s
			LEFT JOIN dbo.TelebetCompSet mtcs
				ON s.ZoneCD = mtcs.ZoneCD
			WHERE mtcs.ZoneCD IS NULL
			) > 0
		BEGIN
			SET @pErrCode = 1003
			SET @pErrMsg = 'ERR_INVALID_ZoneCD'
			RETURN;
		END

		IF (SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet sdsp
			WHERE (
					sdsp.WithdrawalCapital < 0
					OR sdsp.WithdrawalWin < 0
					OR sdsp.WithdrawalCapital + sdsp.WithdrawalWin <= 0
					)
			) > 0
		BEGIN 
			SET @pErrCode = 7014
			SET @pErrMsg = 'ERR_WITHDRAWAL_AMOUNT_MUST_GREATER_THAN_ZERO'
			RETURN;
		END
	END
	ELSE IF (@pActionType = 'PLAY_EXIT')
	BEGIN
		IF (SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet sdsp
			LEFT JOIN dbo.TelebetTran ecer
				ON sdsp.AdmissionID = ecer.AdmissionID
			WHERE ecer.AdmissionID IS NULL
			) > 0
		BEGIN 
			SET @pErrCode = 1002
			SET @pErrMsg = 'ERR_INVALID_ADMISSION_ID'
			RETURN;
		END

		IF (SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet sdsp
			INNER JOIN dbo.TelebetTranDtl ttd
				ON sdsp.AdmissionID = ttd.AdmissionID
			WHERE (ttd.SysStatus = 'O' OR (ttd.SysStatus = 'C' AND ttd.ResponseStatus <> 'S'))
			) > 0
		BEGIN 
			SET @pErrCode = 7012
			SET @pErrMsg = 'ERR_PREVIOUS_ACTION_IS_NOT_COMPLETE'
			RETURN;
		END
	END
	ELSE IF (@pActionType = 'FUND_IN_SUCCESS')
	BEGIN
		IF (SELECT COUNT(1) 
			FROM #vDataSet_SetProcessTelebet sdsp
			INNER JOIN dbo.TelebetTranDtl ttd
				ON ttd.RowID = sdsp.RowID
				AND ttd.AdmissionID = sdsp.AdmissionID
			) = 0
		BEGIN
			SET @pErrCode = 1002
			SET @pErrMsg = 'ERR_INVALID_ADMISSION_ID'
			RETURN;
		END
	END
	
	BEGIN TRY
		IF @sBeginTranCount = 0 
		BEGIN
	        BEGIN TRAN
	    END

		IF (@pActionType = 'FUND_IN')
		BEGIN
			IF (@sHasTelebetTran = 0)
			BEGIN 
				--New FUND_IN Record
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							mtcs.CompNo AS CompNo,
							mtcs.CageCodeIn AS CageCodeIn,
							ecs.wDate AS CageDate,
							ecs.wShift AS CageShift,
							ps.PitDate AS PitDate,
							ps.PitYear AS PitYear,
							ps.PitMonth AS PitMonth,
							@sNow AS CrtTimestamp,
							NULL AS CheckOutDT,
							s.AgentCodeIn AS AgentCodeIn,
							@sCustomerRID AS CustomerRID,
							s.TelbTranVer AS TelbTranVer,
							s.AdmissionID AS AdmissionID,
							s.CurrCode AS CurrCode,
							s.Ratio AS Ratio,
							'Y' AS IsSCGunner,
							'O' AS SysStatus,
							'303' AS SysStage,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetCompSet mtcs
							ON s.ZoneCD = mtcs.ZoneCD
						INNER JOIN RollsMary.dbo.eCompShift ecs
							ON ecs.wCompNo = mtcs.CompNo
								AND ecs.wCageCodeIn = mtcs.CageCodeIn
								AND ecs.wComplete = 0
						INNER JOIN dbo.PitShift ps
							ON ps.CompNo = mtcs.CompNo
								AND ps.CageCodeIn = mtcs.CageCodeIn
								AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)

				EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
											@pActionType = 'I',               -- char(1)
											@pMainCompNo = @pMainCompNo,                -- int
											@pTestMode = 0,                  -- int
											@pNonceToken = @pNonceToken,               -- varchar(64)
											@pReturnResultSet = 'N',          -- char(1)
											@pErrCode = @pErrCode OUTPUT,    -- int
											@pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
				--New FUND_IN Details Record
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.AdmissionID AS AdmissionID,
							s.TelbTranVer AS TelbTranVer,
							mtcs.CompNo AS CompNo,
							mtcs.CageCodeIn AS CageCodeIn,
							ps.PitDate AS PitDate,
							ps.PitYear AS PitYear,
							ps.PitMonth AS PitMonth,
							@sNow AS CrtTimestamp,
							@pActionType AS ActionType,
							s.Amount ,
							s.AmountC,
							s.AmountS,
							s.AmountI, 
							s.AmountCI,
							s.AmountMI,
							s.Amount AS TotAmount,
							s.AmountC AS TotAmountC,
							s.AmountS AS TotAmountS,
							s.AmountI AS TotAmountI, 
							s.AmountCI AS TotAmountCI,
							s.AmountMI AS TotAmountMI,
							0 AS WithdrawalCapital,
							0 AS WithdrawalWin,		
							'C' AS SysStatus,
							'S' AS ResponseStatus,
							s.UUID AS UUID,
							s.RefRID AS RefRID,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT,
							0 AS ReservedBy
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetCompSet mtcs
							ON s.ZoneCD = mtcs.ZoneCD
						INNER JOIN dbo.PitShift ps
							ON ps.CompNo = mtcs.CompNo
								AND ps.CageCodeIn = mtcs.CageCodeIn
								AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)

				EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												@pActionType = 'I',						-- char(1)
												@pMainCompNo = @pMainCompNo,						-- int
												@pTestMode = 0,							-- int
												@pNonceToken = @pNonceToken,						-- varchar(64)
												@pReturnResultSet = 'N',					-- char(1)
												@pErrCode = @pErrCode OUTPUT,			-- int
												@pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												@pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint

			END
			ELSE IF (@sHasTelebetTran = 1)
			BEGIN
				--handle曾經不批准了FundInRequest的記錄，現在FundIn的話，需要用新的Ratio和改SysStage為303
				IF NOT EXISTS(
					SELECT 1
					FROM dbo.TelebetTranDtl ttd
					INNER JOIN #vDataSet_SetProcessTelebet sdsp ON sdsp.AdmissionID = ttd.AdmissionID
					WHERE ttd.SysStatus = 'C' AND ttd.ActionType = 'FUND_IN_REQUEST') --SysStatus為O的話前面已經判斷了
				BEGIN
					SELECT @sXMLStr = (
						SELECT 
							tt.RowID,
							tt.CompNo,
							tt.CageCodeIn,
							tt.CageDate,
							tt.CageShift,
							tt.PitDate,
							tt.PitYear,
							tt.PitMonth,
							tt.CrtTimestamp,
							tt.CheckOutDT,
							tt.AgentCodeIn,
							tt.CustomerRID,
							tt.TelbTranVer,
							tt.AdmissionID,
							tt.CurrCode,
							s.Ratio,
							tt.IsSCGunner,
							tt.SysStatus AS SysStatus,
							'303' AS SysStage,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetTran tt
							ON tt.AdmissionID = s.AdmissionID
						FOR XML RAW('Record'),
							ROOT('DataSet')
					)

					EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
												@pActionType = 'U',               -- char(1)
												@pMainCompNo = @pMainCompNo,                -- int
												@pTestMode = 0,                  -- int
												@pNonceToken = @pNonceToken,               -- varchar(64)
												@pReturnResultSet = 'N',          -- char(1)
												@pErrCode = @pErrCode OUTPUT,    -- int
												@pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
				END

				--New FUND_IN Details Record
				;WITH cteOrgAdmissionIDInfo AS (
					SELECT ttd.AdmissionID,
						SUM(ttd.Amount) AS Amount,
						SUM(ttd.AmountC) AS AmountC,
						SUM(ttd.AmountS) AS AmountS,
						SUM(ttd.AmountI) AS AmountI,
						SUM(ttd.AmountCI) AS AmountCI,
						SUM(ttd.AmountMI) AS AmountMI
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTranDtl ttd
						ON ttd.AdmissionID = s.AdmissionID
					WHERE ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')
						AND ttd.SysStatus = 'C'
					GROUP BY ttd.AdmissionID
				)
				SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.AdmissionID AS AdmissionID,
						s.TelbTranVer AS TelbTranVer,
						mtcs.CompNo AS CompNo,
						mtcs.CageCodeIn AS CageCodeIn,
						ps.PitDate AS PitDate,
						ps.PitYear AS PitYear,
						ps.PitMonth AS PitMonth,
						@sNow AS CrtTimestamp,
						@pActionType AS ActionType,
						s.Amount ,
						s.AmountC,
						s.AmountS,
						s.AmountI, 
						s.AmountCI,
						s.AmountMI,
						ISNULL(coaii.Amount,0) + s.Amount AS TotAmount,
						ISNULL(coaii.AmountC,0) + s.AmountC AS TotAmountC,
						ISNULL(coaii.AmountS,0) + s.AmountS AS TotAmountS,
						ISNULL(coaii.AmountI,0) + s.AmountI AS TotAmountI,
						ISNULL(coaii.AmountCI,0) + s.AmountCI AS TotAmountCI,
						ISNULL(coaii.AmountMI,0) + s.AmountMI AS TotAmountMI,
						0 AS WithdrawalCapital,
						0 AS WithdrawalWin,		
						'C' AS SysStatus,
						'S' AS ResponseStatus,
						s.UUID AS UUID,
						s.RefRID AS RefRID,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT,
						0 AS ReservedBy
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetCompSet mtcs
						ON s.ZoneCD = mtcs.ZoneCD
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = mtcs.CompNo
							AND ps.CageCodeIn = mtcs.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
					LEFT JOIN cteOrgAdmissionIDInfo coaii
						ON coaii.AdmissionID = s.AdmissionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
				)

				EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												@pActionType = 'I',						-- char(1)
												@pMainCompNo = @pMainCompNo,						-- int
												@pTestMode = 0,							-- int
												@pNonceToken = @pNonceToken,						-- varchar(64)
												@pReturnResultSet = 'N',					-- char(1)
												@pErrCode = @pErrCode OUTPUT,			-- int
												@pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												@pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
			END
		END
		ELSE IF (@pActionType = 'FUND_IN_REQUEST')
		BEGIN
			IF (@sTelbTranVer = 1)
			BEGIN
				IF (@sHasTelebetTran = 0)
				BEGIN 
					--New FUND_IN Record
					SELECT @sXMLStr = (
							SELECT 0 AS RowID,
								mtcs.CompNo AS CompNo,
								mtcs.CageCodeIn AS CageCodeIn,
								ecs.wDate AS CageDate,
								ecs.wShift AS CageShift,
								ps.PitDate AS PitDate,
								ps.PitYear AS PitYear,
								ps.PitMonth AS PitMonth,
								@sNow AS CrtTimestamp,
								NULL AS CheckOutDT,
								s.AgentCodeIn AS AgentCodeIn,
								@sCustomerRID AS CustomerRID,
								s.TelbTranVer AS TelbTranVer,
								s.AdmissionID AS AdmissionID,
								s.CurrCode AS CurrCode,
								s.Ratio AS Ratio,
								'Y' AS IsSCGunner,
								'O' AS SysStatus,
								'301' AS SysStage,
								@pUpdBy AS UpdBy,
								@sNow AS UpdDT
							FROM #vDataSet_SetProcessTelebet s
							INNER JOIN dbo.TelebetCompSet mtcs
								ON s.ZoneCD = mtcs.ZoneCD
							INNER JOIN RollsMary.dbo.eCompShift ecs
								ON ecs.wCompNo = mtcs.CompNo
									AND ecs.wCageCodeIn = mtcs.CageCodeIn
									AND ecs.wComplete = 0
							INNER JOIN dbo.PitShift ps
								ON ps.CompNo = mtcs.CompNo
									AND ps.CageCodeIn = mtcs.CageCodeIn
									AND ps.EndDT = '2099-12-31 00:00:00'
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
												@pActionType = 'I',               -- char(1)
												@pMainCompNo = @pMainCompNo,                -- int
												@pTestMode = 0,                  -- int
												@pNonceToken = @pNonceToken,               -- varchar(64)
												@pReturnResultSet = 'N',          -- char(1)
												@pErrCode = @pErrCode OUTPUT,    -- int
												@pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
					--New FUND_IN Details Record
					SELECT @sXMLStr = (
							SELECT 0 AS RowID,
								s.AdmissionID AS AdmissionID,
								s.TelbTranVer AS TelbTranVer,
								mtcs.CompNo AS CompNo,
								mtcs.CageCodeIn AS CageCodeIn,
								ps.PitDate AS PitDate,
								ps.PitYear AS PitYear,
								ps.PitMonth AS PitMonth,
								@sNow AS CrtTimestamp,
								@pActionType AS ActionType,
								s.Amount ,
								s.AmountC,
								s.AmountS,
								s.AmountI, 
								s.AmountCI,
								s.AmountMI,
								s.Amount AS TotAmount,
								s.AmountC AS TotAmountC,
								s.AmountS AS TotAmountS,
								s.AmountI AS TotAmountI, 
								s.AmountCI AS TotAmountCI,
								s.AmountMI AS TotAmountMI,
								0 AS WithdrawalCapital,
								0 AS WithdrawalWin,					
								'O' AS SysStatus,
								'O' AS ResponseStatus,
								s.UUID AS UUID,
								s.RefRID AS RefRID,
								@pUpdBy AS UpdBy,
								@sNow AS UpdDT,
								0 AS ReservedBy
							FROM #vDataSet_SetProcessTelebet s
							INNER JOIN dbo.TelebetCompSet mtcs
								ON s.ZoneCD = mtcs.ZoneCD
							INNER JOIN dbo.PitShift ps
								ON ps.CompNo = mtcs.CompNo
									AND ps.CageCodeIn = mtcs.CageCodeIn
									AND ps.EndDT = '2099-12-31 00:00:00'
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												   @pActionType = 'I',						-- char(1)
												   @pMainCompNo = @pMainCompNo,						-- int
												   @pTestMode = 0,							-- int
												   @pNonceToken = @pNonceToken,						-- varchar(64)
												   @pReturnResultSet = 'N',					-- char(1)
												   @pErrCode = @pErrCode OUTPUT,			-- int
												   @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												   @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint

				END
				ELSE IF (@sHasTelebetTran = 1)
				BEGIN 
					-- Update SysStage
					SELECT @sXMLStr = (
						SELECT 
							tt.RowID,
							tt.CompNo,
							tt.CageCodeIn,
							tt.CageDate,
							tt.CageShift,
							tt.PitDate,
							tt.PitYear,
							tt.PitMonth,
							tt.CrtTimestamp,
							tt.CheckOutDT,
							tt.AgentCodeIn,
							tt.CustomerRID,
							tt.TelbTranVer,
							tt.AdmissionID,
							tt.CurrCode,
							tt.Ratio,
							tt.IsSCGunner,
							tt.SysStatus,
							'301' AS SysStage,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetTran tt
							ON tt.AdmissionID = s.AdmissionID
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)

					EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
												@pActionType = 'U',               -- char(1)
												@pMainCompNo = @pMainCompNo,                -- int
												@pTestMode = 0,                  -- int
												@pNonceToken = @pNonceToken,               -- varchar(64)
												@pReturnResultSet = 'N',          -- char(1)
												@pErrCode = @pErrCode OUTPUT,    -- int
												@pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
					--New FUND_IN Details Record
					SELECT @sXMLStr = (
							SELECT 0 AS RowID,
								s.AdmissionID AS AdmissionID,
								s.TelbTranVer AS TelbTranVer,
								mtcs.CompNo AS CompNo,
								mtcs.CageCodeIn AS CageCodeIn,
								ps.PitDate AS PitDate,
								ps.PitYear AS PitYear,
								ps.PitMonth AS PitMonth,
								@sNow AS CrtTimestamp,
								@pActionType AS ActionType,
								s.Amount ,
								s.AmountC,
								s.AmountS,
								s.AmountI, 
								s.AmountCI,
								s.AmountMI,
								0 AS TotAmount ,
								0 AS TotAmountC,
								0 AS TotAmountS,
								0 AS TotAmountI, 
								0 AS TotAmountCI,
								0 AS TotAmountMI,
								0 AS WithdrawalCapital,
								0 AS WithdrawalWin,					
								'O' AS SysStatus,
								'O' AS ResponseStatus,
								s.UUID AS UUID,
								s.RefRID AS RefRID,
								@pUpdBy AS UpdBy,
								@sNow AS UpdDT,
								0 AS ReservedBy
							FROM #vDataSet_SetProcessTelebet s
							INNER JOIN dbo.TelebetCompSet mtcs
								ON s.ZoneCD = mtcs.ZoneCD
							INNER JOIN dbo.PitShift ps
								ON ps.CompNo = mtcs.CompNo
									AND ps.CageCodeIn = mtcs.CageCodeIn
									AND ps.EndDT = '2099-12-31 00:00:00'
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												   @pActionType = 'I',						-- char(1)
												   @pMainCompNo = @pMainCompNo,						-- int
												   @pTestMode = 0,							-- int
												   @pNonceToken = @pNonceToken,						-- varchar(64)
												   @pReturnResultSet = 'N',					-- char(1)
												   @pErrCode = @pErrCode OUTPUT,			-- int
												   @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												   @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
				END
			END
			ELSE IF (@sTelbTranVer = 2)
			BEGIN
				IF (@sHasTelebetTran = 0)
				BEGIN 
					--New FUND_IN Record
					SELECT @sXMLStr = (
							SELECT 0 AS RowID,
								mtcs.CompNo AS CompNo,
								mtcs.CageCodeIn AS CageCodeIn,
								ecs.wDate AS CageDate,
								ecs.wShift AS CageShift,
								ps.PitDate AS PitDate,
								ps.PitYear AS PitYear,
								ps.PitMonth AS PitMonth,
								@sNow AS CrtTimestamp,
								NULL AS CheckOutDT,
								s.AgentCodeIn AS AgentCodeIn,
								@sCustomerRID AS CustomerRID,
								s.TelbTranVer AS TelbTranVer,
								s.AdmissionID AS AdmissionID,
								s.CurrCode AS CurrCode,
								s.Ratio AS Ratio,
								'Y' AS IsSCGunner,
								'O' AS SysStatus,
								'301' AS SysStage,
								@pUpdBy AS UpdBy,
								@sNow AS UpdDT
							FROM #vDataSet_SetProcessTelebet s
							INNER JOIN dbo.TelebetCompSet mtcs
								ON s.ZoneCD = mtcs.ZoneCD
							INNER JOIN RollsMary.dbo.eCompShift ecs
								ON ecs.wCompNo = mtcs.CompNo
									AND ecs.wCageCodeIn = mtcs.CageCodeIn
									AND ecs.wComplete = 0
							INNER JOIN dbo.PitShift ps
								ON ps.CompNo = mtcs.CompNo
									AND ps.CageCodeIn = mtcs.CageCodeIn
									AND ps.EndDT = '2099-12-31 00:00:00'
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
												@pActionType = 'I',               -- char(1)
												@pMainCompNo = @pMainCompNo,                -- int
												@pTestMode = 0,                  -- int
												@pNonceToken = @pNonceToken,               -- varchar(64)
												@pReturnResultSet = 'N',          -- char(1)
												@pErrCode = @pErrCode OUTPUT,    -- int
												@pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
					--New FUND_IN Details Record
					SELECT @sXMLStr = (
							SELECT 0 AS RowID,
								s.AdmissionID AS AdmissionID,
								s.TelbTranVer AS TelbTranVer,
								mtcs.CompNo AS CompNo,
								mtcs.CageCodeIn AS CageCodeIn,
								ps.PitDate AS PitDate,
								ps.PitYear AS PitYear,
								ps.PitMonth AS PitMonth,
								@sNow AS CrtTimestamp,
								@pActionType AS ActionType,
								s.Amount ,
								s.AmountC,
								s.AmountS,
								s.AmountI, 
								s.AmountCI,
								s.AmountMI,
								s.Amount AS TotAmount,
								s.AmountC AS TotAmountC,
								s.AmountS AS TotAmountS,
								s.AmountI AS TotAmountI, 
								s.AmountCI AS TotAmountCI,
								s.AmountMI AS TotAmountMI,
								0 AS WithdrawalCapital,
								0 AS WithdrawalWin,		
								'O' AS SysStatus,
								'O' AS ResponseStatus,
								s.UUID AS UUID,
								s.RefRID AS RefRID,
								@pUpdBy AS UpdBy,
								@sNow AS UpdDT,
								0 AS ReservedBy
							FROM #vDataSet_SetProcessTelebet s
							INNER JOIN dbo.TelebetCompSet mtcs
								ON s.ZoneCD = mtcs.ZoneCD
							INNER JOIN dbo.PitShift ps
								ON ps.CompNo = mtcs.CompNo
									AND ps.CageCodeIn = mtcs.CageCodeIn
									AND ps.EndDT = '2099-12-31 00:00:00'
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												   @pActionType = 'I',						-- char(1)
												   @pMainCompNo = @pMainCompNo,						-- int
												   @pTestMode = 0,							-- int
												   @pNonceToken = @pNonceToken,						-- varchar(64)
												   @pReturnResultSet = 'N',					-- char(1)
												   @pErrCode = @pErrCode OUTPUT,			-- int
												   @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												   @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint

				END
				ELSE IF (@sHasTelebetTran = 1)
				BEGIN 
					--New FUND_IN Details Record
					;WITH cteOrgAdmissionIDInfo AS (
						SELECT ttd.AdmissionID,
							SUM(ttd.Amount) AS Amount,
							SUM(ttd.AmountC) AS AmountC,
							SUM(ttd.AmountS) AS AmountS,
							SUM(ttd.AmountI) AS AmountI,
							SUM(ttd.AmountCI) AS AmountCI,
							SUM(ttd.AmountMI) AS AmountMI
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetTranDtl ttd
							ON ttd.AdmissionID = s.AdmissionID
						WHERE ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')
							AND ttd.SysStatus = 'C'
						GROUP BY ttd.AdmissionID
					)
					SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.AdmissionID AS AdmissionID,
							s.TelbTranVer AS TelbTranVer,
							mtcs.CompNo AS CompNo,
							mtcs.CageCodeIn AS CageCodeIn,
							ps.PitDate AS PitDate,
							ps.PitYear AS PitYear,
							ps.PitMonth AS PitMonth,
							@sNow AS CrtTimestamp,
							@pActionType AS ActionType,
							s.Amount ,
							s.AmountC,
							s.AmountS,
							s.AmountI, 
							s.AmountCI,
							s.AmountMI,
							ISNULL(coaii.Amount,0) + s.Amount AS TotAmount,
							ISNULL(coaii.AmountC,0) + s.AmountC AS TotAmountC,
							ISNULL(coaii.AmountS,0) + s.AmountS AS TotAmountS,
							ISNULL(coaii.AmountI,0) + s.AmountI AS TotAmountI,
							ISNULL(coaii.AmountCI,0) + s.AmountCI AS TotAmountCI,
							ISNULL(coaii.AmountMI,0) + s.AmountMI AS TotAmountMI,
							0 AS WithdrawalCapital,
							0 AS WithdrawalWin,		
							'O' AS SysStatus,
							'O' AS ResponseStatus,
							s.UUID AS UUID,
							s.RefRID AS RefRID,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT,
							0 AS ReservedBy
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetCompSet mtcs
							ON s.ZoneCD = mtcs.ZoneCD
						INNER JOIN dbo.PitShift ps
							ON ps.CompNo = mtcs.CompNo
								AND ps.CageCodeIn = mtcs.CageCodeIn
								AND ps.EndDT = '2099-12-31 00:00:00'
						LEFT JOIN cteOrgAdmissionIDInfo coaii
							ON coaii.AdmissionID = s.AdmissionID
						FOR XML RAW('Record'),
							ROOT('DataSet')
					)

					EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												   @pActionType = 'I',						-- char(1)
												   @pMainCompNo = @pMainCompNo,						-- int
												   @pTestMode = 0,							-- int
												   @pNonceToken = @pNonceToken,						-- varchar(64)
												   @pReturnResultSet = 'N',					-- char(1)
												   @pErrCode = @pErrCode OUTPUT,			-- int
												   @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												   @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
				END
			END 
		END
		ELSE IF (@pActionType = 'FUND_IN_SUCCESS')
		BEGIN
			SELECT @sXMLStr = (
					SELECT 
						tt.RowID,
                        tt.CompNo,
                        tt.CageCodeIn,
                        tt.CageDate,
                        tt.CageShift,
						tt.PitDate,
						tt.PitYear,
						tt.PitMonth,
                        tt.CrtTimestamp,
						tt.CheckOutDT,
                        tt.AgentCodeIn,
                        tt.CustomerRID,
                        tt.TelbTranVer,
                        tt.AdmissionID,
                        tt.CurrCode,
                        s.Ratio,
						tt.IsSCGunner,
						tt.SysStatus,
						'302' AS SysStage,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
			                            @pActionType = 'U',               -- char(1)
			                            @pMainCompNo = @pMainCompNo,                -- int
			                            @pTestMode = 0,                  -- int
			                            @pNonceToken = @pNonceToken,               -- varchar(64)
			                            @pReturnResultSet = 'N',          -- char(1)
			                            @pErrCode = @pErrCode OUTPUT,    -- int
			                            @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)

			-- Easybet FUND_IN_REQUEST Record Update
			SELECT @sXMLStr = (
					SELECT ttd.RowID,
                           ttd.AdmissionID,
                           ttd.TelbTranVer,
                           ttd.CompNo,
                           ttd.CageCodeIn,
                           ttd.PitDate,
                           ttd.PitYear,
                           ttd.PitMonth,
                           ttd.CrtTimestamp,
                           ttd.ActionType,
                           s.Amount ,
						   s.AmountC,
						   s.AmountS,
						   s.AmountI, 
						   s.AmountCI,
						   s.AmountMI,
						   s.Amount AS TotAmount,
						   s.AmountC AS TotAmountC,
						   s.AmountS AS TotAmountS,
						   s.AmountI AS TotAmountI, 
						   s.AmountCI AS TotAmountCI,
						   s.AmountMI AS TotAmountMI,
						   0 AS WithdrawalCapital,
						   0 AS WithdrawalWin,	
                           'C' AS SysStatus,
                           ttd.ResponseStatus,
                           s.UUID,
                           ttd.RefRID,
                           @pUpdBy AS UpdBy,
                           @sNow AS UpdDT,
						   ttd.ReservedBy 
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTranDtl ttd
						ON ttd.RowID = s.RowID
						AND ttd.AdmissionID = s.AdmissionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'U',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
		END
		ELSE IF (@pActionType = 'PREMIUM_FUND_IN')
		BEGIN
			--New TRANSFER_FUND_OUT Details Record
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.AdmissionID AS AdmissionID,
						2 AS TelbTranVer,
						mtcs.CompNo AS CompNo,
						mtcs.CageCodeIn AS CageCodeIn,
						ps.PitDate AS PitDate,
						ps.PitYear AS PitYear,
						ps.PitMonth AS PitMonth,
						@sNow AS CrtTimestamp,
						'TRANSFER_FUND_OUT' AS ActionType,
						s.WithdrawalCapital + s.WithdrawalWin AS Amount,
						0 AS AmountC,
						0 AS AmountS,
						0 AS AmountI, 
						0 AS AmountCI,
						0 AS AmountMI,
						s.WithdrawalCapital + s.WithdrawalWin AS TotAmount,
						0 AS TotAmountC,
						0 AS TotAmountS,
						0 AS TotAmountI, 
						0 AS TotAmountCI,
						0 AS TotAmountMI,
						s.WithdrawalCapital AS WithdrawalCapital,
						s.WithdrawalWin AS WithdrawalWin,					
						'C' AS SysStatus,
						'S' AS ResponseStatus,
						s.UUID AS UUID,
						s.RefRID AS RefRID,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT,
						0 AS ReservedBy
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionID
					INNER JOIN dbo.TelebetCompSet mtcs
						ON s.ZoneCD = mtcs.ZoneCD
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = mtcs.CompNo
							AND ps.CageCodeIn = mtcs.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'I',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
			
			IF (@sHasTelebetTran = 0)
			BEGIN
				--New FUND_IN Record
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							mtcs.CompNo AS CompNo,
							mtcs.CageCodeIn AS CageCodeIn,
							ecs.wDate AS CageDate,
							ecs.wShift AS CageShift,
							ps.PitDate AS PitDate,
							ps.PitYear AS PitYear,
							ps.PitMonth AS PitMonth,
							@sNow AS CrtTimestamp,
							NULL AS CheckOutDT,
							tt.AgentCodeIn AS AgentCodeIn,
							s.CustomerRIDTo AS CustomerRID,
							2 AS TelbTranVer,
							s.AdmissionIDTo AS AdmissionID,
							tt.CurrCode AS CurrCode,
							tt.Ratio AS Ratio,
							'Y' AS IsSCGunner,
							'O' AS SysStatus,
							'303' AS SysStage,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetTran tt
							ON tt.AdmissionID = s.AdmissionID
						INNER JOIN dbo.TelebetCompSet mtcs
							ON s.ZoneCD = mtcs.ZoneCD
						INNER JOIN RollsMary.dbo.eCompShift ecs
							ON ecs.wCompNo = mtcs.CompNo
								AND ecs.wCageCodeIn = mtcs.CageCodeIn
								AND ecs.wComplete = 0
						INNER JOIN dbo.PitShift ps
							ON ps.CompNo = mtcs.CompNo
								AND ps.CageCodeIn = mtcs.CageCodeIn
								AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)

				EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
											@pActionType = 'I',               -- char(1)
											@pMainCompNo = @pMainCompNo,                -- int
											@pTestMode = 0,                  -- int
											@pNonceToken = @pNonceToken,               -- varchar(64)
											@pReturnResultSet = 'N',          -- char(1)
											@pErrCode = @pErrCode OUTPUT,    -- int
											@pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
				--New FUND_IN Details Record
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.AdmissionIDTo AS AdmissionID,
							2 AS TelbTranVer,
							mtcs.CompNo AS CompNo,
							mtcs.CageCodeIn AS CageCodeIn,
							ps.PitDate AS PitDate,
							ps.PitYear AS PitYear,
							ps.PitMonth AS PitMonth,
							@sNow AS CrtTimestamp,
							'TRANSFER_FUND_IN' AS ActionType,
							s.WithdrawalCapital + s.WithdrawalWin AS Amount ,
							s.AmountC,
							s.AmountS,
							s.AmountI, 
							s.AmountCI,
							s.AmountMI,
							s.WithdrawalCapital + s.WithdrawalWin AS TotAmount ,
							s.AmountC AS TotAmountC,
							s.AmountS AS TotAmountS,
							s.AmountI AS TotAmountI, 
							s.AmountCI AS TotAmountCI, 
							s.AmountMI AS TotAmountMI, 
							0 AS WithdrawalCapital,
							0 AS WithdrawalWin,					
							'C' AS SysStatus,
							'S' AS ResponseStatus,
							s.UUID AS UUID,
							s.RefRID AS RefRID,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT,
							0 AS ReservedBy
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetCompSet mtcs
							ON s.ZoneCD = mtcs.ZoneCD
						INNER JOIN dbo.PitShift ps
							ON ps.CompNo = mtcs.CompNo
								AND ps.CageCodeIn = mtcs.CageCodeIn
								AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)

				EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												@pActionType = 'I',						-- char(1)
												@pMainCompNo = @pMainCompNo,						-- int
												@pTestMode = 0,							-- int
												@pNonceToken = @pNonceToken,						-- varchar(64)
												@pReturnResultSet = 'N',					-- char(1)
												@pErrCode = @pErrCode OUTPUT,			-- int
												@pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												@pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint

			END
			ELSE IF (@sHasTelebetTran = 1)
			BEGIN 
				--New FUND_IN Details Record
				;WITH cteOrgAdmissionIDInfo AS (
						SELECT ttd.AdmissionID,
							SUM(ttd.Amount) AS Amount,
							SUM(ttd.AmountC) AS AmountC,
							SUM(ttd.AmountS) AS AmountS,
							SUM(ttd.AmountI) AS AmountI,
							SUM(ttd.AmountCI) AS AmountCI,
							SUM(ttd.AmountMI) AS AmountMI
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetTranDtl ttd
							ON ttd.AdmissionID = s.AdmissionID
						WHERE ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')
							AND ttd.SysStatus = 'C'
						GROUP BY ttd.AdmissionID
				)
				SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.AdmissionIDTo AS AdmissionID,
						1 AS TelbTranVer,
						mtcs.CompNo AS CompNo,
						mtcs.CageCodeIn AS CageCodeIn,
						ps.PitDate AS PitDate,
						ps.PitYear AS PitYear,
						ps.PitMonth AS PitMonth,
						@sNow AS CrtTimestamp,
						'TRANSFER_FUND_IN' AS ActionType,
						s.WithdrawalCapital + s.WithdrawalWin AS Amount ,
						s.AmountC,
						s.AmountS,
						s.AmountI, 
						s.AmountCI,
						s.AmountMI,
						ISNULL(coaii.Amount,0) + s.WithdrawalCapital + s.WithdrawalWin AS TotAmount,
						ISNULL(coaii.AmountC,0) + s.AmountC AS TotAmountC,
						ISNULL(coaii.AmountS,0) + s.AmountS AS TotAmountS,
						ISNULL(coaii.AmountI,0) + s.AmountI AS TotAmountI,
						ISNULL(coaii.AmountCI,0) + s.AmountCI AS TotAmountCI,
						ISNULL(coaii.AmountMI,0) + s.AmountMI AS TotAmountMI,
						0 AS WithdrawalCapital,
						0 AS WithdrawalWin,					
						'C' AS SysStatus,
						'S' AS ResponseStatus,
						s.UUID AS UUID,
						s.RefRID AS RefRID,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT,
						0 AS ReservedBy
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetCompSet mtcs
						ON s.ZoneCD = mtcs.ZoneCD
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = mtcs.CompNo
							AND ps.CageCodeIn = mtcs.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
					LEFT JOIN cteOrgAdmissionIDInfo coaii
						ON coaii.AdmissionID = s.AdmissionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

				EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												@pActionType = 'I',						-- char(1)
												@pMainCompNo = @pMainCompNo,						-- int
												@pTestMode = 0,							-- int
												@pNonceToken = @pNonceToken,						-- varchar(64)
												@pReturnResultSet = 'N',					-- char(1)
												@pErrCode = @pErrCode OUTPUT,			-- int
												@pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												@pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
			END
		END
		ELSE IF (@pActionType = 'EASYBET_FUND_IN')
		BEGIN
			--New TRANSFER_FUND_OUT Details Record
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.AdmissionID AS AdmissionID,
						2 AS TelbTranVer,
						mtcs.CompNo AS CompNo,
						mtcs.CageCodeIn AS CageCodeIn,
						ps.PitDate AS PitDate,
						ps.PitYear AS PitYear,
						ps.PitMonth AS PitMonth,
						@sNow AS CrtTimestamp,
						'TRANSFER_FUND_OUT' AS ActionType,
						s.WithdrawalCapital + s.WithdrawalWin AS Amount,
						0 AS AmountC,
						0 AS AmountS,
						0 AS AmountI, 
						0 AS AmountCI,
						0 AS AmountMI,
						s.WithdrawalCapital + s.WithdrawalWin AS TotAmount,
						0 AS TotAmountC,
						0 AS TotAmountS,
						0 AS TotAmountI, 
						0 AS TotAmountCI,
						0 AS TotAmountMI,
						s.WithdrawalCapital AS WithdrawalCapital,
						s.WithdrawalWin AS WithdrawalWin,					
						'C' AS SysStatus,
						'S' AS ResponseStatus,
						s.UUID AS UUID,
						s.RefRID AS RefRID,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT,
						0 AS ReservedBy
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionID
					INNER JOIN dbo.TelebetCompSet mtcs
						ON s.ZoneCD = mtcs.ZoneCD
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = mtcs.CompNo
							AND ps.CageCodeIn = mtcs.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'I',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
			
			IF (@sHasTelebetTran = 0)
			BEGIN
				--New FUND_IN Record
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							mtcs.CompNo AS CompNo,
							mtcs.CageCodeIn AS CageCodeIn,
							ecs.wDate AS CageDate,
							ecs.wShift AS CageShift,
							ps.PitDate AS PitDate,
							ps.PitYear AS PitYear,
							ps.PitMonth AS PitMonth,
							@sNow AS CrtTimestamp,
							NULL AS CheckOutDT,
							tt.AgentCodeIn AS AgentCodeIn,
							tt.CustomerRID AS CustomerRID,
							1 AS TelbTranVer,
							s.AdmissionIDTo AS AdmissionID,
							tt.CurrCode AS CurrCode,
							tt.Ratio AS Ratio,
							'Y' AS IsSCGunner,
							'O' AS SysStatus,
							'303' AS SysStage,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetTran tt
							ON tt.AdmissionID = s.AdmissionID
						INNER JOIN dbo.TelebetCompSet mtcs
							ON s.ZoneCD = mtcs.ZoneCD
						INNER JOIN RollsMary.dbo.eCompShift ecs
							ON ecs.wCompNo = mtcs.CompNo
								AND ecs.wCageCodeIn = mtcs.CageCodeIn
								AND ecs.wComplete = 0
						INNER JOIN dbo.PitShift ps
							ON ps.CompNo = mtcs.CompNo
								AND ps.CageCodeIn = mtcs.CageCodeIn
								AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)

				EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
											@pActionType = 'I',               -- char(1)
											@pMainCompNo = @pMainCompNo,                -- int
											@pTestMode = 0,                  -- int
											@pNonceToken = @pNonceToken,               -- varchar(64)
											@pReturnResultSet = 'N',          -- char(1)
											@pErrCode = @pErrCode OUTPUT,    -- int
											@pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
				--New FUND_IN Details Record
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.AdmissionIDTo AS AdmissionID,
							1 AS TelbTranVer,
							mtcs.CompNo AS CompNo,
							mtcs.CageCodeIn AS CageCodeIn,
							ps.PitDate AS PitDate,
							ps.PitYear AS PitYear,
							ps.PitMonth AS PitMonth,
							@sNow AS CrtTimestamp,
							'TRANSFER_FUND_IN' AS ActionType,
							s.WithdrawalCapital + s.WithdrawalWin AS Amount ,
							s.AmountC,
							s.AmountS,
							s.AmountI, 
							s.AmountCI,
							s.AmountMI,
							s.WithdrawalCapital + s.WithdrawalWin AS TotAmount ,
							s.AmountC AS TotAmountC,
							s.AmountS AS TotAmountS,
							s.AmountI AS TotAmountI, 
							s.AmountCI AS TotAmountCI,
							s.AmountMI AS TotAmountMI,
							0 AS WithdrawalCapital,
							0 AS WithdrawalWin,					
							'C' AS SysStatus,
							'S' AS ResponseStatus,
							s.UUID AS UUID,
							s.RefRID AS RefRID,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT,
							0 AS ReservedBy
						FROM #vDataSet_SetProcessTelebet s
						INNER JOIN dbo.TelebetCompSet mtcs
							ON s.ZoneCD = mtcs.ZoneCD
						INNER JOIN dbo.PitShift ps
							ON ps.CompNo = mtcs.CompNo
								AND ps.CageCodeIn = mtcs.CageCodeIn
								AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)

				EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												@pActionType = 'I',						-- char(1)
												@pMainCompNo = @pMainCompNo,						-- int
												@pTestMode = 0,							-- int
												@pNonceToken = @pNonceToken,						-- varchar(64)
												@pReturnResultSet = 'N',					-- char(1)
												@pErrCode = @pErrCode OUTPUT,			-- int
												@pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												@pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint

			END
			ELSE IF (@sHasTelebetTran = 1)
			BEGIN 
				SELECT @sXMLStr = (
					SELECT 
						tt.RowID,
                        tt.CompNo,
                        tt.CageCodeIn,
                        tt.CageDate,
                        tt.CageShift,
						tt.PitDate,
						tt.PitYear,
						tt.PitMonth,
                        tt.CrtTimestamp,
						tt.CheckOutDT,
                        tt.AgentCodeIn,
                        tt.CustomerRID,
                        tt.TelbTranVer,
                        tt.AdmissionID,
                        tt.CurrCode,
                        tt.Ratio,
						tt.IsSCGunner,
						tt.SysStatus AS SysStatus,
						'303' AS SysStage,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionIDTo
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

				EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
											@pActionType = 'U',               -- char(1)
											@pMainCompNo = @pMainCompNo,                -- int
											@pTestMode = 0,                  -- int
											@pNonceToken = @pNonceToken,               -- varchar(64)
											@pReturnResultSet = 'N',          -- char(1)
											@pErrCode = @pErrCode OUTPUT,    -- int
											@pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)

				--New FUND_IN Details Record
				;WITH cteOrgAdmissionIDInfo AS (
					SELECT ttd.AdmissionID,
						SUM(ttd.Amount) AS Amount,
						SUM(ttd.AmountC) AS AmountC,
						SUM(ttd.AmountS) AS AmountS,
						SUM(ttd.AmountI) AS AmountI,
						SUM(ttd.AmountCI) AS AmountCI,
						SUM(ttd.AmountMI) AS AmountMI
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTranDtl ttd
						ON ttd.AdmissionID = s.AdmissionID
					WHERE ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')
						AND ttd.SysStatus = 'C'
					GROUP BY ttd.AdmissionID
				)
				SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.AdmissionIDTo AS AdmissionID,
						1 AS TelbTranVer,
						mtcs.CompNo AS CompNo,
						mtcs.CageCodeIn AS CageCodeIn,
						ps.PitDate AS PitDate,
						ps.PitYear AS PitYear,
						ps.PitMonth AS PitMonth,
						@sNow AS CrtTimestamp,
						'TRANSFER_FUND_IN' AS ActionType,
						s.WithdrawalCapital + s.WithdrawalWin AS Amount ,
						s.AmountC,
						s.AmountS,
						s.AmountI, 
						s.AmountCI,
						s.AmountMI,
						ISNULL(coaii.Amount,0) + s.WithdrawalCapital + s.WithdrawalWin AS TotAmount,
						ISNULL(coaii.AmountC,0) + s.AmountC AS TotAmountC,
						ISNULL(coaii.AmountS,0) + s.AmountS AS TotAmountS,
						ISNULL(coaii.AmountI,0) + s.AmountI AS TotAmountI,
						ISNULL(coaii.AmountCI,0) + s.AmountCI AS TotAmountCI,
						ISNULL(coaii.AmountMI,0) + s.AmountMI AS TotAmountMI,
						0 AS WithdrawalCapital,
						0 AS WithdrawalWin,					
						'C' AS SysStatus,
						'S' AS ResponseStatus,
						s.UUID AS UUID,
						s.RefRID AS RefRID,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT,
						0 AS ReservedBy
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetCompSet mtcs
						ON s.ZoneCD = mtcs.ZoneCD
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = mtcs.CompNo
							AND ps.CageCodeIn = mtcs.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
					LEFT JOIN cteOrgAdmissionIDInfo coaii
						ON coaii.AdmissionID = s.AdmissionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

				EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
												@pActionType = 'I',						-- char(1)
												@pMainCompNo = @pMainCompNo,						-- int
												@pTestMode = 0,							-- int
												@pNonceToken = @pNonceToken,						-- varchar(64)
												@pReturnResultSet = 'N',					-- char(1)
												@pErrCode = @pErrCode OUTPUT,			-- int
												@pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
												@pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
			END
		END
		ELSE IF (@pActionType = 'FUND_OUT_REQUEST')
		BEGIN
			--New FUND_OUT_REQUEST Details Record
			;WITH cteOrgAdmissionIDInfo AS (
					SELECT ttd.AdmissionID,
						SUM(ttd.Amount) AS Amount,
						SUM(ttd.AmountC) AS AmountC,
						SUM(ttd.AmountS) AS AmountS,
						SUM(ttd.AmountI) AS AmountI,
						SUM(ttd.AmountCI) AS AmountCI,
						SUM(ttd.AmountMI) AS AmountMI
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTranDtl ttd
						ON ttd.AdmissionID = s.AdmissionID
					WHERE ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')
						AND ttd.SysStatus = 'C'
					GROUP BY ttd.AdmissionID
			)
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.AdmissionID AS AdmissionID,
						tt.TelbTranVer AS TelbTranVer,
						mtcs.CompNo AS CompNo,
						mtcs.CageCodeIn AS CageCodeIn,
						ps.PitDate AS PitDate,
						ps.PitYear AS PitYear,
						ps.PitMonth AS PitMonth,
						@sNow AS CrtTimestamp,
						@pActionType AS ActionType,
						s.WithdrawalCapital + s.WithdrawalWin AS Amount,
						0 AS AmountC,
						0 AS AmountS,
						0 AS AmountI, 
						0 AS AmountCI,
						0 AS AmountMI,
						ISNULL(coaii.Amount, 0) AS TotAmount,
						ISNULL(coaii.AmountC,0) AS TotAmountC,
						ISNULL(coaii.AmountS,0) AS TotAmountS,
						ISNULL(coaii.AmountI,0) AS TotAmountI,
						ISNULL(coaii.AmountCI,0) AS TotAmountCI,
						ISNULL(coaii.AmountMI,0) AS TotAmountMI,
						s.WithdrawalCapital AS WithdrawalCapital,
						s.WithdrawalWin AS WithdrawalWin,					
						'O' AS SysStatus,
						'S' AS ResponseStatus,
						'' AS UUID,
						s.RefRID AS RefRID,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT,
						0 AS ReservedBy
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionID
					INNER JOIN dbo.TelebetCompSet mtcs
						ON s.ZoneCD = mtcs.ZoneCD
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = mtcs.CompNo
							AND ps.CageCodeIn = mtcs.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
					LEFT JOIN cteOrgAdmissionIDInfo coaii
						ON coaii.AdmissionID = s.AdmissionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'I',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
		END
		ELSE IF (@pActionType = 'FUND_OUT_SUCCESS')
		BEGIN
			-- FUND_OUT_REQUEST Record Update
			SELECT @sXMLStr = (
					SELECT ttd.RowID,
                           ttd.AdmissionID,
                           ttd.TelbTranVer,
                           ttd.CompNo,
                           ttd.CageCodeIn,
                           ttd.PitDate,
                           ttd.PitYear,
                           ttd.PitMonth,
                           ttd.CrtTimestamp,
                           ttd.ActionType,
                           ttd.Amount,
                           ttd.AmountC,
                           ttd.AmountS,
                           ttd.AmountI,
                           ttd.AmountCI,
                           ttd.AmountMI,
						   ttd.TotAmount,
                           ttd.TotAmountC,
                           ttd.TotAmountS,
                           ttd.TotAmountI,
                           ttd.TotAmountCI,
                           ttd.TotAmountMI,
                           ttd.WithdrawalCapital,
                           ttd.WithdrawalWin,
                           'C' AS SysStatus,
                           ttd.ResponseStatus,
                           s.UUID,
                           ttd.RefRID,
                           ttd.UpdBy,
                           @sNow AS UpdDT,
						   ttd.ReservedBy 
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTranDtl ttd
						ON ttd.AdmissionID = s.AdmissionID
						AND ttd.RefRID = s.RefRid
					WHERE ttd.ActionType = 'FUND_OUT_REQUEST'
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'U',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint

			-- FUND_OUT_SUCCESS record insert 
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
                           ttd.AdmissionID,
                           ttd.TelbTranVer,
                           ttd.CompNo,
                           ttd.CageCodeIn,
                           ttd.PitDate,
                           ttd.PitYear,
                           ttd.PitMonth,
                           ttd.CrtTimestamp,
                           'FUND_OUT_SUCCESS' AS ActionType,
                           ttd.Amount,
                           ttd.AmountC,
                           ttd.AmountS,
                           ttd.AmountI,
                           ttd.AmountCI,
                           ttd.AmountMI,
                           ttd.TotAmount,
                           ttd.TotAmountC,
                           ttd.TotAmountS,
                           ttd.TotAmountI,
                           ttd.TotAmountCI,
                           ttd.TotAmountMI,
                           ttd.WithdrawalCapital,
                           ttd.WithdrawalWin,
                           'C' AS SysStatus,
                           ttd.ResponseStatus,
                           s.UUID,
                           ttd.RefRID,
                           ttd.UpdBy,
                           @sNow AS UpdDT,
						   0 AS ReservedBy 
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTranDtl ttd
						ON ttd.AdmissionID = s.AdmissionID
						AND ttd.RefRID = s.RefRid
					WHERE ttd.ActionType = 'FUND_OUT_REQUEST'
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'I',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
		END
		ELSE IF (@pActionType = 'PLAY_EXIT')
		BEGIN
			SELECT @sXMLStr = (
					SELECT 
						tt.RowID,
                        tt.CompNo,
                        tt.CageCodeIn,
                        tt.CageDate,
                        tt.CageShift,
						tt.PitDate,
						tt.PitYear,
						tt.PitMonth,
                        tt.CrtTimestamp,
						@sNow AS CheckOutDT,
                        tt.AgentCodeIn,
                        tt.CustomerRID,
                        tt.TelbTranVer,
                        tt.AdmissionID,
                        tt.CurrCode,
                        tt.Ratio,
						tt.IsSCGunner,
						'C' AS SysStatus,
						'308' AS SysStage,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
			                            @pActionType = 'U',               -- char(1)
			                            @pMainCompNo = @pMainCompNo,                -- int
			                            @pTestMode = 0,                  -- int
			                            @pNonceToken = @pNonceToken,               -- varchar(64)
			                            @pReturnResultSet = 'N',          -- char(1)
			                            @pErrCode = @pErrCode OUTPUT,    -- int
			                            @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)

			-- PlayExit Record
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.AdmissionID AS AdmissionID,
						tt.TelbTranVer AS TelbTranVer,
						mtcs.CompNo AS CompNo,
						mtcs.CageCodeIn AS CageCodeIn,
						ps.PitDate AS PitDate,
						ps.PitYear AS PitYear,
						ps.PitMonth AS PitMonth,
						@sNow AS CrtTimestamp,
						@pActionType AS ActionType,
						0 AS Amount ,
						0 AS AmountC,
						0 AS AmountS,
						0 AS AmountI, 
						0 AS AmountCI,
						0 AS AmountMI,
						0 AS TotAmount ,
						0 AS TotAmountC,
						0 AS TotAmountS,
						0 AS TotAmountI, 
						0 AS TotAmountCI,
						0 AS TotAmountMI,
						0 AS WithdrawalCapital,
						0 AS WithdrawalWin,					
						'C' AS SysStatus,
						'S' AS ResponseStatus,
						'' AS UUID,
						s.RefRID AS RefRID,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT,
						0 AS ReservedBy
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionID
					INNER JOIN dbo.TelebetCompSet mtcs
						ON s.ZoneCD = mtcs.ZoneCD
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = mtcs.CompNo
							AND ps.CageCodeIn = mtcs.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'I',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint

		END
		ELSE IF (@pActionType = 'ROLLING')
		BEGIN
			-- ROLLING Record
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.AdmissionID AS AdmissionID,
						tt.TelbTranVer AS TelbTranVer,
						mtcs.CompNo AS CompNo,
						mtcs.CageCodeIn AS CageCodeIn,
						ps.PitDate AS PitDate,
						ps.PitYear AS PitYear,
						ps.PitMonth AS PitMonth,
						@sNow AS CrtTimestamp,
						@pActionType AS ActionType,
						0 AS Amount ,
						0 AS AmountC,
						0 AS AmountS,
						0 AS AmountI, 
						0 AS AmountCI,
						0 AS AmountMI,
						0 AS TotAmount ,
						0 AS TotAmountC,
						0 AS TotAmountS,
						0 AS TotAmountI, 
						0 AS TotAmountCI,
						0 AS TotAmountMI,
						0 AS WithdrawalCapital,
						0 AS WithdrawalWin,					
						'C' AS SysStatus,
						'S' AS ResponseStatus,
						'' AS UUID,
						s.RefRID AS RefRID,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT,
						0 AS ReservedBy
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionID
					INNER JOIN dbo.TelebetCompSet mtcs
						ON s.ZoneCD = mtcs.ZoneCD
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = mtcs.CompNo
							AND ps.CageCodeIn = mtcs.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'I',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint

		END
		ELSE IF (@pActionType = 'EXCHANGE')
		BEGIN
			-- Telebet Header Record Update
			SELECT @sXMLStr = (
					SELECT 
						tt.RowID,
                        tt.CompNo,
                        tt.CageCodeIn,
                        tt.CageDate,
                        tt.CageShift,
						tt.PitDate,
						tt.PitYear,
						tt.PitMonth,
                        tt.CrtTimestamp,
						tt.CheckOutDT,
                        tt.AgentCodeIn,
                        tt.CustomerRID,
                        tt.TelbTranVer,
                        tt.AdmissionID,
                        tt.CurrCode,
                        tt.Ratio,
						tt.IsSCGunner,
						'C' AS SysStatus,
						'309' AS SysStage,
						@pUpdBy AS UpdBy,
						@sNow AS UpdDT
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = s.AdmissionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTran] @pXML = @sXMLStr,                    -- xml
			                            @pActionType = 'U',               -- char(1)
			                            @pMainCompNo = @pMainCompNo,                -- int
			                            @pTestMode = 0,                  -- int
			                            @pNonceToken = @pNonceToken,               -- varchar(64)
			                            @pReturnResultSet = 'N',          -- char(1)
			                            @pErrCode = @pErrCode OUTPUT,    -- int
			                            @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)

			-- FUND_OUT_SUCCESS record insert 
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
                           ttd.AdmissionID,
                           ttd.TelbTranVer,
                           ttd.CompNo,
                           ttd.CageCodeIn,
                           ttd.PitDate,
                           ttd.PitYear,
                           ttd.PitMonth,
                           ttd.CrtTimestamp,
                           @pActionType AS ActionType,
                           ttd.Amount,
                           ttd.AmountC,
                           ttd.AmountS,
                           ttd.AmountI,
                           ttd.AmountCI,
                           ttd.AmountMI,
                           ttd.TotAmount,
                           ttd.TotAmountC,
                           ttd.TotAmountS,
                           ttd.TotAmountI,
                           ttd.TotAmountCI,
                           ttd.TotAmountMI,
                           ttd.WithdrawalCapital,
                           ttd.WithdrawalWin,
                           ttd.SysStatus,
                           ttd.ResponseStatus,
                           s.UUID,
                           s.RefRID,
                           ttd.UpdBy,
                           @sNow AS UpdDT,
						   0 AS ReservedBy 
					FROM #vDataSet_SetProcessTelebet s
					INNER JOIN dbo.TelebetTranDtl ttd
						ON ttd.AdmissionID = s.AdmissionID
					WHERE ttd.ActionType = 'PLAY_EXIT'
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetTelebetTranDtl] @pXML = @sXMLStr,							-- xml
			                               @pActionType = 'I',						-- char(1)
			                               @pMainCompNo = @pMainCompNo,						-- int
			                               @pTestMode = 0,							-- int
			                               @pNonceToken = @pNonceToken,						-- varchar(64)
			                               @pReturnResultSet = 'N',					-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,			-- int
			                               @pErrMsg = @pErrMsg OUTPUT,				-- nvarchar(200)
			                               @pReturnRID = @pTelebetTranDtlRid OUTPUT -- bigint
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

	IF OBJECT_ID('tempdb..#vDataSet_SetProcessTelebet') IS NOT NULL
        DROP TABLE #vDataSet_SetProcessTelebet;
END








GO
