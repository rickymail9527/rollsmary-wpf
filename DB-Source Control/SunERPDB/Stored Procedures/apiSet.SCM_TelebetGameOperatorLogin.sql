SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_TelebetGameOperatorLogin] (
	/*
		exec [apiSet].[SCM_TelebetGameOperatorLogin] 'Sg', 'nst02', 'Tester01', '+85223456789', '', 0, ''
		exec [apiSet].[SCM_TelebetGameOperatorLogin] 'Sg', 'nst02', 'Tester02', '+85223456789', '', 0, ''

		exec [apiSet].[SCM_TelebetGameOperatorLogin] 'SA', 'nst02', 'Tester02', '+85223456789', '', 0, ''
	*/
	@pCompanyCode VARCHAR(20),
	@pUserId VARCHAR(30),
	@pUserName NVARCHAR(60),
	@pCustTelSMS VARCHAR(200),
	@pTestMode	INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pCustomerRID BIGINT OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(500) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sTmpTel TABLE(
		RowID INT IDENTITY(1, 1),
		RefRowNum INT DEFAULT 0,
		Item NVARCHAR(100),
		DailCode INT DEFAULT 0,
		Tel VARCHAR(200)
	)

	DECLARE @TmpCustomer TABLE (
		RowNum INT IDENTITY(1, 1),
		CustType VARCHAR(30),
		CustomerRid BIGINT,
		Tel VARCHAR(500)
	)

	DECLARE @sCompCnt INT, @sCnt INT
	DECLARE @sRowID BIGINT, @sCustomerRid BIGINT
	DECLARE @sRustRowId BIGINT, @sPaddedID VARCHAR(5)
	DECLARE @sAgentCodeIn VARCHAR(14), @sAgentCode NVARCHAR(40), @sAgentCode_Old NVARCHAR(40), @sCompCurrCode VARCHAR(3)
	DECLARE @sTelbCustomerID VARCHAR(30)
	DECLARE @sUsrSMSRowID BIGINT = '10000000010000'
	DECLARE @sTelbNotifyAgent VARCHAR(10)
	DECLARE @sTelbBPlayRatio NUMERIC(18, 4) = 0
	DECLARE @sBeginTranCount INT = 0

	DECLARE @vLogInfo VARCHAR(300)
	SET @vLogInfo = CONCAT('pCompanyCode=', @pCompanyCode, '&pUserId=',@pUserId, '&pUserName=',@pUserName,'&pCustTelSMS=',@pCustTelSMS);

	SELECT @pErrCode = 0, @pErrMsg = '';
---------------------------------------------------------------------------------------------------------
	--Check Company code. 
	SELECT @sCompCnt = COUNT(*) 
	FROM RollsMary.dbo.mTelebetComp mtc
	WHERE mtc.wType = 'GAME_OPERATOR'
		AND mtc.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pCompanyCode

	IF (@sCompCnt = 0)
	BEGIN 
		SET @pCustomerRID = 0
		SET @pErrCode = 4001
		SET @pErrMsg = 'ERR_GAME_OPERATOR_NOT_EXIST'
		PRINT 'ErrCode ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'ErrMsg: ' + @pErrMsg
	END 
	ELSE 
	BEGIN 
---------------------------------------------------------------------------------------------------------
		--Find out the Agentcode, AgentCodeIn and currency from mTelebetComp table. 
		SELECT @sAgentCodeIn = mtc.wAgentCodeIn, 
			   @sAgentCode = ma.wAgentCode, 
			   @sAgentCode_Old = ma.wAgentCode_Old, 
			   @sCompCurrCode = mtc.wCompCurrCode
		FROM RollsMary.dbo.mTelebetComp mtc
		LEFT JOIN RollsMary.dbo.mAgent ma ON mtc.wAgentCodeIn = ma.wAgentCodeIn
		WHERE mtc.wType = 'GAME_OPERATOR'
			AND mtc.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pCompanyCode

---------------------------------------------------------------------------------------------------------
		--Check customer exist and active.
		SELECT @sCnt = count(*)
		FROM dbo.TelebetCreditBal tcb
		INNER JOIN RollsMary.dbo.mCustomer mc
			ON tcb.CustomerRID = mc.RowID
				AND mc.wStatus = 'A'
		WHERE tcb.CreditType = 'GAME_OPERATOR'
			AND tcb.CurrCode = @sCompCurrCode
			AND mc.wGameOpUserId = @pUserId
			AND tcb.AgentCodeIn = @sAgentCodeIn

		IF (@sCnt = 0)
		BEGIN
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			--Insert new telebet customer
			EXEC RollsMary.dbo.spaGetRowID 33, 'mCustomer', 1, @sRowID OUTPUT
			EXEC RollsMary.dbo.spaGetCustomerLoginSeqNo @sAgentCodeIn, @sRustRowId OUTPUT

			SET @sTelbCustomerID = CASE WHEN ISNULL(@sAgentCode_Old, '') = '' THEN @sAgentCode ELSE @sAgentCode_Old END + '-' + CASE WHEN (@sRustRowId > 9999) THEN CAST(@sRustRowId AS VARCHAR(10)) ELSE [dbo].[fnFillZero] (@sRustRowId, 4) END

			--
			IF (CASE WHEN ISNULL(@sAgentCode_Old, '') = '' THEN @sAgentCode ELSE @sAgentCode_Old END = 'AF139')
			BEGIN 
				SET @sTelbNotifyAgent = 'EVERY_TIME'
				SET @sTelbBPlayRatio = 50
			END 
---------------------------------------------------------------------------------------------------------
			--Insert eTelebetCustBal
			INSERT INTO dbo.TelebetCreditBal
			(
			    CreditType,
			    AgentCodeIn,
			    CustomerRID,
			    CurrCode,
			    Amount,
			    UpdDT
			)
			VALUES
			(
			    'GAME_OPERATOR', -- wType - VARCHAR
			    @sAgentCodeIn, -- wAgentCodeIn - VARCHAR
			    @sRowID, -- wCustomerRid - bigint
			    @sCompCurrCode, -- wCurrCode - VARCHAR
			    0, -- wAmount - numeric
			    GETDATE() -- wUpdDt - datetime2
			)

---------------------------------------------------------------------------------------------------------
			--Insert mCustomer
			INSERT INTO RollsMary.dbo.mCustomer (
				RowID,
				wCompNo,
				wCageCodeIn,
				wAgentCodeIn,
				wCustCName,
				wCustEName,
				wNickName,
				wFeatureRemark,
				wLikeRemark,
				wAddress,
				wOccupation,
				wPost,
				wSex,
				wBirthDate,
				wBirthNationality,
				wIDType,
				wIDNationality,
				wStatus,
				wType,
				wUpdBy,
				wUpdDt,
				wIDNo,
				wEliteCodeIn,
				wGroup,
				wImportRid,
				wIsTelbet,
				wTelbCustomerID,
				wTelbPw,
				wTelbSMS,
				wTelbCreditType,
				wTelbCredit,
				wTelbExpireDate,
				wTelbCurrCode,
				wTelbWrittenLang,
				wGameOpUserId,
				wTelbNotifyAgent,
				wTelbBPlayRatio
				)
			VALUES (
				@sRowID, -- RowID - bigint
				33, -- wCompNo - int
				'3300000001', -- wCageCodeIn - VARCHAR
				@sAgentCodeIn, -- wAgentCodeIn - VARCHAR
				@pUserName, -- wCustCName - nvarchar
				@pUserName, -- wCustEName - nvarchar
				@pUserName, -- wNickName - nvarchar
				NULL, -- wFeatureRemark - nvarchar
				NULL, -- wLikeRemark - nvarchar
				NULL, -- wAddress - nvarchar
				NULL, -- wOccupation - nvarchar
				NULL, -- wPost - nvarchar
				NULL, -- wSex - char
				NULL, -- wBirthDate - date
				NULL, -- wBirthNationality - nvarchar
				NULL, -- wIDType - VARCHAR
				NULL, -- wIDNationality - nvarchar
				'A', -- wStatus - char
				NULL, -- wType - VARCHAR
				0, -- wUpdBy - bigint
				GETDATE(), -- wUpdDt - datetime2
				NULL, -- wIDNo - VARCHAR
				NULL, -- wEliteCodeIn - VARCHAR
				NULL, -- wGroup - VARCHAR
				NULL, -- wImportRid - bigint
				'Y', -- wIsTelbet - char
				@sTelbCustomerID, -- wTelbCustomerID - VARCHAR
				'', -- wTelbPw - VARCHAR
				@pCustTelSMS, -- wTelbSMS - VARCHAR
				'', -- wTelbCreditType - VARCHAR
				0, -- wTelbCredit - numeric
				NULL, -- wTelbExpireDate - date
				@sCompCurrCode, -- wTelbCurrCode - char
				'HKG', -- wTelbWrittenLang - VARCHAR
				@pUserId, -- wGameOpUserId - VARCHAR
				@sTelbNotifyAgent,
				@sTelbBPlayRatio
				)

			-- Insert eUsrSMSTel
			INSERT INTO @TmpCustomer (CustType, CustomerRid, Tel)
			SELECT 'WTELBSMS', @sRowID, @pCustTelSMS

			INSERT INTO @sTmpTel (RefRowNum, Item)
			SELECT 1, REPLACE(REPLACE(@pCustTelSMS,'-',''), ' ', '')

			UPDATE tel
			SET tel.DailCode = c.wDialCode ,tel.Tel = REPLACE(tel.Item,CONCAT('+' , c.wDialCode),'')
			FROM @sTmpTel tel
			LEFT JOIN RollsMary.dbo.mCountry c ON RIGHT(LEFT(tel.Item, LEN(c.wDialCode)+1), LEN(c.wDialCode)) = CAST(c.wDialCode AS VARCHAR(10))
			WHERE c.wCountryCode IS NOT NULL AND tel.Item NOT LIKE '%[^0-9/+]%'
			
			EXEC RollsMary.spa.GetRowId '33', 'eUsrSMSTel', @sUsrSMSRowID OUTPUT
			
			--Insert Database
			
			INSERT INTO RollsMary.dbo.eUsrSMSTel
			(
			    RowID,
			    wAgentCodeIn,
			    wCustomerRid,
			    wType,
			    wUserLineGrp,
			    wDialCode,
			    wTel,
			    wSMSGrp,
			    wManageLvlAgentCodeIn
			)
			SELECT @sUsrSMSRowID,
				NULL AS wAgentCodeIn,
				a.CustomerRid,
				'CUST' AS wType,
				NULL AS wUserLineGrp,
				DailCode,
				tel.Tel,
				'SMS_GRP_TELEBET',
				NULL
			FROM 
				@TmpCustomer a 
			INNER JOIN
				@sTmpTel tel ON a.RowNum = tel.RefRowNum
			WHERE  DailCode != 0
			AND LEN(tel.Tel) < 14
			ORDER BY
				a.RowNum
---------------------------------------------------------------------------------------------------------
			IF @sBeginTranCount = 0 AND @@trancount > 0 
			BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END

			SET @pCustomerRID = @sRowID

			EXEC [RollsMary].[spa].[WriteApiLog]
				@pCompNo = 0,
				@pApiName = N'SCM_TelebetGameOperatorLogin',
				@pQueryStr = 'Insert',
				@pPostData = @vLogInfo,
				@pTranType = 'O',
				@pSrc = 'Rollex',
				@pResponse = @pErrMsg,
				@pFailCnt = 0,
				@pReferRID = @sRowID,
				@pStatus = 'C',
				@pActionDt = NULL,
				@pType = ''
		END
		ELSE IF (@sCnt = 1)
		BEGIN
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			--update telebet customer
			SELECT @sTelbCustomerID = mc.wTelbCustomerID, @sCustomerRid = mc.RowID
			FROM dbo.TelebetCreditBal tcb
			INNER JOIN RollsMary.dbo.mCustomer mc
				ON tcb.CustomerRID = mc.RowID
					AND mc.wStatus = 'A'
			WHERE tcb.CreditType = 'GAME_OPERATOR'
				AND tcb.CurrCode = @sCompCurrCode
				AND mc.wGameOpUserId = @pUserId

			UPDATE mc
			SET mc.wCustCName = @pUserName, mc.wCustEName = @pUserName, mc.wNickName = @pUserName, mc.wTelbSMS = @pCustTelSMS
			FROM dbo.TelebetCreditBal tcb
			INNER JOIN RollsMary.dbo.mCustomer mc
				ON tcb.CustomerRID = mc.RowID
					AND mc.wStatus = 'A'
			WHERE tcb.CreditType = 'GAME_OPERATOR'
				AND tcb.CurrCode = @sCompCurrCode
				AND mc.wGameOpUserId = @pUserId

			----------------------------------------------------------------------
			--Check GameOperator SMS phone
			IF (
				SELECT COUNT(1) 
				FROM RollsMary.dbo.eUsrSMSTel eust
				WHERE eust.wCustomerRid = @sCustomerRid
				) = 0
			BEGIN 
				-- Insert eUsrSMSTel
				INSERT INTO @TmpCustomer (CustType, CustomerRid, Tel)
				SELECT 'WTELBSMS', @sCustomerRid, @pCustTelSMS

				INSERT INTO @sTmpTel (RefRowNum, Item)
				SELECT 1, REPLACE(REPLACE(@pCustTelSMS,'-',''), ' ', '')

				UPDATE tel
				SET tel.DailCode = c.wDialCode ,tel.Tel = REPLACE(tel.Item,CONCAT('+' , c.wDialCode),'')
				FROM @sTmpTel tel
				LEFT JOIN RollsMary.dbo.mCountry c ON RIGHT(LEFT(tel.Item, LEN(c.wDialCode)+1), LEN(c.wDialCode)) = CAST(c.wDialCode AS VARCHAR(10))
				WHERE c.wCountryCode IS NOT NULL AND tel.Item NOT LIKE '%[^0-9/+]%'
					
				EXEC RollsMary.spa.GetRowId '33', 'eUsrSMSTel', @sUsrSMSRowID OUTPUT
				
				--Insert Database
				
				INSERT INTO RollsMary.dbo.eUsrSMSTel
				(
				    RowID,
				    wAgentCodeIn,
				    wCustomerRid,
				    wType,
				    wUserLineGrp,
				    wDialCode,
				    wTel,
				    wSMSGrp,
				    wManageLvlAgentCodeIn
				)
				SELECT @sUsrSMSRowID,
					NULL AS wAgentCodeIn,
					a.CustomerRid,
					'CUST' AS wType,
					NULL AS wUserLineGrp,
					tel.DailCode,
					tel.Tel,
					'SMS_GRP_TELEBET',
					NULL
				FROM 
					@TmpCustomer a 
				INNER JOIN
					@sTmpTel tel ON a.RowNum = tel.RefRowNum
				WHERE  tel.DailCode != 0
				AND LEN(tel.Tel) < 14
				ORDER BY
					a.RowNum
			END
            ELSE
            BEGIN
				-- Insert eUsrSMSTel
				INSERT INTO @TmpCustomer (CustType, CustomerRid, Tel)
				SELECT 'WTELBSMS', @sCustomerRid, @pCustTelSMS

				INSERT INTO @sTmpTel (RefRowNum, item)
				SELECT 1, REPLACE(REPLACE(@pCustTelSMS,'-',''), ' ', '')

				UPDATE tel
				SET tel.DailCode = c.wDialCode ,tel.Tel = REPLACE(tel.Item,CONCAT('+' , c.wDialCode),'')
				FROM @sTmpTel tel
				LEFT JOIN RollsMary.dbo.mCountry c ON RIGHT(LEFT(tel.Item, LEN(c.wDialCode)+1), LEN(c.wDialCode)) = CAST(c.wDialCode AS VARCHAR(10))
				WHERE c.wCountryCode IS NOT NULL AND tel.Item NOT LIKE '%[^0-9/+]%'

				UPDATE eust
				SET eust.wDialCode = tel.DailCode,
					wTel = tel.Tel
				FROM RollsMary.dbo.eUsrSMSTel eust
				INNER JOIN @TmpCustomer a
					ON a.CustomerRid = eust.wCustomerRid
				INNER JOIN @sTmpTel tel
					ON a.RowNum = tel.RefRowNum
				WHERE eust.wCustomerRid = @sCustomerRid
					AND tel.DailCode != 0
					AND LEN(tel.Tel) < 14

			END
			----------------------------------------------------------------------


			IF @sBeginTranCount = 0 AND @@trancount > 0 
			BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END

			SET @pCustomerRID = @sCustomerRid

			EXEC [RollsMary].[spa].[WriteApiLog]
			@pCompNo = 0,
			@pApiName = N'SCM_TelebetGameOperatorLogin',
			@pQueryStr = 'Update',
			@pPostData = @vLogInfo,
			@pTranType = 'O',
			@pSrc = 'Rollex',
			@pResponse = @pErrMsg,
			@pFailCnt = 0,
			@pReferRID = @sCustomerRid,
			@pStatus = 'C',
			@pActionDt = NULL,
			@pType = ''
		END
		ELSE IF (@sCnt > 1)
		BEGIN
			--Wrong condition
			SET @pCustomerRID = 0
			SET @pErrCode = 4002
			SET @pErrMsg = 'ERR_MULTI_CUST_EXIST'
			PRINT 'ErrCode: ' + CAST(@pErrCode AS VARCHAR(20))
			PRINT 'ErrMsg: ' + @pErrMsg
		END
		--*/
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

		DECLARE @sErrorMsg NVARCHAR(500)
		SET @sErrorMsg = @vLogInfo + CHAR(13)+CHAR(10) + 'SP ErrorMsg: ' + @pErrMsg
		EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', N'SCM_TelebetGameOperatorLogin', @sErrorMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END
	ELSE
		THROW
END CATCH
GO
