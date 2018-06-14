SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[TelebetGameOpCustLogin] (
	/*
		exec dbo.spaTelebetGameOpCustLogin 'Sg', 'nst02', 'Tester01', '+85223456789', '', 0, ''
		exec dbo.spaTelebetGameOpCustLogin 'Sg', 'nst02', 'Tester02', '+85223456789', '', 0, ''

		exec dbo.spaTelebetGameOpCustLogin 'SA', 'nst02', 'Tester02', '+85223456789', '', 0, ''
	*/
	@pthirdPartyCompCode VARCHAR(20),
	@pthirdPartyUserID VARCHAR(30),
	@pthirdPartyUserDesc NVARCHAR(60),
	@pthirdPartyUserTelSms VARCHAR(200),
	@pRtnCustID varchar(30) OUTPUT,
	@pRtnCode varchar(4) OUTPUT,
	@pMessage NVARCHAR(500) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sTmpTel TABLE(
		RowID INT IDENTITY(1, 1),
		RefRowNum INT DEFAULT 0,
		item NVARCHAR(100),
		wDailCode INT DEFAULT 0,
		wTel VARCHAR(200)
	)

	DECLARE @TmpmCustomer TABLE (
		RowNum INT IDENTITY(1, 1),
		wType VARCHAR(30),
		wCustomerRid bigint,
		wTel VARCHAR(500)
	)

	DECLARE @sCompCnt int, @sCnt INT
	DECLARE @rowId BIGINT, @sCustomerRid bigint
	DECLARE @custRowId bigint, @sPaddedID varchar(5)
	DECLARE @sAgentCodeIn VARCHAR(14), @sAgentCode nvarchar(40), @sAgentCode_Old nvarchar(40), @sCompCurrCode varchar(3)
	DECLARE @sTelbCustomerID varchar(30)
	DECLARE @UsrSMSRowID BIGINT = '10000000010000'
	DECLARE @sTelbNotifyAgent VARCHAR(10)
	DECLARE @sTelbBPlayRatio NUMERIC(18, 4) = 0

	DECLARE @vLogInfo VARCHAR(300)
	SET @vLogInfo = CONCAT('pthirdPartyCompCode=', @pthirdPartyCompCode, '&pthirdPartyUserID=',@pthirdPartyUserID, '&pthirdPartyUserDesc=',@pthirdPartyUserDesc,'&pthirdPartyUserTelSms=',@pthirdPartyUserTelSms);
---------------------------------------------------------------------------------------------------------
	--Check third party Company code. 
	SELECT @sCompCnt = COUNT(*) 
	FROM dbo.mTelebetComp mtc
	WHERE mtc.wType = 'GAME_OPERATOR'
		AND mtc.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pthirdPartyCompCode

	IF (@sCompCnt = 0)
	BEGIN 
		SET @pRtnCustID = ''
		SET @pRtnCode = '1039'
		SET @pMessage = 'Company not exist.'
		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage
	END 
	ELSE 
	BEGIN 
---------------------------------------------------------------------------------------------------------
		--Find out the Agentcode, AgentCodeIn and currency from mTelebetComp table. 
		SELECT @sAgentCodeIn = mtc.wAgentCodeIn, 
			   @sAgentCode = ma.wAgentCode, 
			   @sAgentCode_Old = ma.wAgentCode_Old, 
			   @sCompCurrCode = mtc.wCompCurrCode
		FROM dbo.mTelebetComp mtc
		LEFT JOIN dbo.mAgent ma ON mtc.wAgentCodeIn = ma.wAgentCodeIn
		WHERE mtc.wType = 'GAME_OPERATOR'
			AND mtc.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pthirdPartyCompCode

---------------------------------------------------------------------------------------------------------
		--Check third party customer exist and active.
		SELECT @sCnt = count(*)
		FROM dbo.eTelebetCustBal etcb
		INNER JOIN dbo.mCustomer mc
			ON etcb.wCustomerRid = mc.RowID
				AND mc.wStatus = 'A'
		WHERE etcb.wType = 'GAME_OPERATOR'
			AND etcb.wCurrCode = @sCompCurrCode
			AND mc.wGameOpUserId = @pthirdPartyUserID
			AND etcb.wAgentCodeIn = @sAgentCodeIn

		--SELECT @sPaddedID = REPLACE(STR(1, 4), SPACE(1), '0') 
		--SELECT @sCnt, @sAgentCodeIn, @sAgentCode, @sAgentCode_Old, @sPaddedID

		--/*
		IF (@sCnt = 0)
		BEGIN
			BEGIN TRANSACTION

			--Insert new telebet customer
			EXEC dbo.spaGetRowID 33, 'mCustomer', 1, @rowId OUTPUT
			EXEC dbo.spaGetCustomerLoginSeqNo @sAgentCodeIn, @custRowId OUTPUT

			SET @sTelbCustomerID = CASE WHEN isnull(@sAgentCode_Old, '') = '' THEN @sAgentCode ELSE @sAgentCode_Old END + '-' + CASE WHEN (@custRowId > 9999) THEN CAST(@custRowId AS VARCHAR(10)) ELSE [dbo].[fnFillZero] (@custRowId, 4) END
			SET @pRtnCustID = @sTelbCustomerID

			--
			IF (CASE WHEN isnull(@sAgentCode_Old, '') = '' THEN @sAgentCode ELSE @sAgentCode_Old END = 'AF139')
			BEGIN 
				SET @sTelbNotifyAgent = 'EVERY_TIME'
				SET @sTelbBPlayRatio = 50
			END 
---------------------------------------------------------------------------------------------------------
			--Insert eTelebetCustBal
			INSERT INTO dbo.eTelebetCustBal
			(
			    wType,
			    wAgentCodeIn,
			    wCustomerRid,
			    wCurrCode,
			    wAmount,
			    wUpdDt
			)
			VALUES
			(
			    'GAME_OPERATOR', -- wType - varchar
			    @sAgentCodeIn, -- wAgentCodeIn - varchar
			    @rowId, -- wCustomerRid - bigint
			    @sCompCurrCode, -- wCurrCode - varchar
			    0, -- wAmount - numeric
			    GETDATE() -- wUpdDt - datetime2
			)

---------------------------------------------------------------------------------------------------------
			--Insert mCustomer
			INSERT INTO dbo.mCustomer (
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
				@rowId, -- RowID - bigint
				33, -- wCompNo - int
				'3300000001', -- wCageCodeIn - varchar
				@sAgentCodeIn, -- wAgentCodeIn - varchar
				@pthirdPartyUserDesc, -- wCustCName - nvarchar
				@pthirdPartyUserDesc, -- wCustEName - nvarchar
				@pthirdPartyUserDesc, -- wNickName - nvarchar
				NULL, -- wFeatureRemark - nvarchar
				NULL, -- wLikeRemark - nvarchar
				NULL, -- wAddress - nvarchar
				NULL, -- wOccupation - nvarchar
				NULL, -- wPost - nvarchar
				NULL, -- wSex - char
				NULL, -- wBirthDate - date
				NULL, -- wBirthNationality - nvarchar
				NULL, -- wIDType - varchar
				NULL, -- wIDNationality - nvarchar
				'A', -- wStatus - char
				NULL, -- wType - varchar
				0, -- wUpdBy - bigint
				GETDATE(), -- wUpdDt - datetime2
				NULL, -- wIDNo - varchar
				NULL, -- wEliteCodeIn - varchar
				NULL, -- wGroup - varchar
				NULL, -- wImportRid - bigint
				'Y', -- wIsTelbet - char
				@sTelbCustomerID, -- wTelbCustomerID - varchar
				'', -- wTelbPw - varchar
				@pthirdPartyUserTelSms, -- wTelbSMS - varchar
				'', -- wTelbCreditType - varchar
				0, -- wTelbCredit - numeric
				NULL, -- wTelbExpireDate - date
				@sCompCurrCode, -- wTelbCurrCode - char
				'HKG', -- wTelbWrittenLang - varchar
				@pthirdPartyUserID, -- wGameOpUserId - varchar
				@sTelbNotifyAgent,
				@sTelbBPlayRatio
				)

			-- Insert eUsrSMSTel
			INSERT INTO @TmpmCustomer (wType, wCustomerRid, wTel)
			SELECT 'WTELBSMS', @rowId, @pthirdPartyUserTelSms

			INSERT INTO @sTmpTel (RefRowNum, item)
			SELECT 1, REPLACE(REPLACE(@pthirdPartyUserTelSms,'-',''), ' ', '')

			UPDATE tel
			SET wDailCode = c.wDialCode ,wTel = REPLACE(tel.item,CONCAT('+' , c.wDialCode),'')
			FROM @sTmpTel tel
			LEFT JOIN dbo.mCountry c ON RIGHT(LEFT(item, LEN(c.wdialCode)+1), LEN(c.wdialCode)) = CAST(c.wDialCode AS VARCHAR(10))
			WHERE c.wCountryCode IS NOT NULL AND ITEM NOT LIKE '%[^0-9/+]%'
			
			EXEC spa.GetRowId '33', 'eUsrSMSTel', @UsrSMSRowID OUTPUT
			
			--Insert Database
			
			INSERT INTO dbo.eUsrSMSTel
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
			SELECT @UsrSMSRowID,
				NULL AS wAgentCodeIn,
				a.wCustomerRid,
				'CUST' AS wType,
				NULL AS wUserLineGrp,
				wDailCode,
				tel.wTel,
				'SMS_GRP_TELEBET',
				NULL
			FROM 
				@TmpmCustomer a 
			INNER JOIN
				@sTmpTel tel ON a.RowNum = tel.RefRowNum
			WHERE  wDailCode != 0
			AND LEN(tel.wTel) < 14
			ORDER BY
				a.RowNum
---------------------------------------------------------------------------------------------------------
			COMMIT TRANSACTION

			SET @pRtnCustID = @sTelbCustomerID
			SET @pRtnCode = '0001'
			SET @pMessage = 'Success'

			EXEC [spa].[WriteApiLog]
				@pCompNo = 0,
				@pApiName = N'TelebetGameOpCustLogin',
				@pQueryStr = 'Insert',
				@pPostData = @vLogInfo,
				@pTranType = 'O',
				@pSrc = 'Rollex',
				@pResponse = @pMessage,
				@pFailCnt = 0,
				@pReferRID = @rowId,
				@pStatus = 'C',
				@pActionDt = NULL,
				@pType = ''
		END
		ELSE IF (@sCnt = 1)
		BEGIN
			BEGIN TRANSACTION

			--update telebet customer
			SELECT @sTelbCustomerID = mc.wTelbCustomerID, @sCustomerRid = mc.RowID
			FROM dbo.eTelebetCustBal etcb
			INNER JOIN dbo.mCustomer mc
				ON etcb.wCustomerRid = mc.RowID
					AND mc.wStatus = 'A'
			WHERE etcb.wType = 'GAME_OPERATOR'
				AND etcb.wCurrCode = @sCompCurrCode
				AND mc.wGameOpUserId = @pthirdPartyUserID

			UPDATE mc
			SET mc.wCustCName = @pthirdPartyUserDesc, mc.wCustEName = @pthirdPartyUserDesc, mc.wNickName = @pthirdPartyUserDesc, mc.wTelbSMS = @pthirdPartyUserTelSms
			FROM dbo.eTelebetCustBal etcb
			INNER JOIN dbo.mCustomer mc
				ON etcb.wCustomerRid = mc.RowID
					AND mc.wStatus = 'A'
			WHERE etcb.wType = 'GAME_OPERATOR'
				AND etcb.wCurrCode = @sCompCurrCode
				AND mc.wGameOpUserId = @pthirdPartyUserID

			----------------------------------------------------------------------
			--Check GameOperator SMS phone
			IF (
				SELECT COUNT(1) 
				FROM dbo.eUsrSMSTel eust
				WHERE eust.wCustomerRid = @sCustomerRid
				) = 0
			BEGIN 
				-- Insert eUsrSMSTel
				INSERT INTO @TmpmCustomer (wType, wCustomerRid, wTel)
				SELECT 'WTELBSMS', @sCustomerRid, @pthirdPartyUserTelSms

				INSERT INTO @sTmpTel (RefRowNum, item)
				SELECT 1, REPLACE(REPLACE(@pthirdPartyUserTelSms,'-',''), ' ', '')

				UPDATE tel
				SET wDailCode = c.wDialCode ,wTel = REPLACE(tel.item,CONCAT('+' , c.wDialCode),'')
				FROM @sTmpTel tel
				LEFT JOIN dbo.mCountry c ON RIGHT(LEFT(item, LEN(c.wdialCode)+1), LEN(c.wdialCode)) = CAST(c.wDialCode AS VARCHAR(10))
				WHERE c.wCountryCode IS NOT NULL AND ITEM NOT LIKE '%[^0-9/+]%'
					
				EXEC spa.GetRowId '33', 'eUsrSMSTel', @UsrSMSRowID OUTPUT
				
				--Insert Database
				
				INSERT INTO dbo.eUsrSMSTel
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
				SELECT @UsrSMSRowID,
					NULL AS wAgentCodeIn,
					a.wCustomerRid,
					'CUST' AS wType,
					NULL AS wUserLineGrp,
					wDailCode,
					tel.wTel,
					'SMS_GRP_TELEBET',
					NULL
				FROM 
					@TmpmCustomer a 
				INNER JOIN
					@sTmpTel tel ON a.RowNum = tel.RefRowNum
				WHERE  wDailCode != 0
				AND LEN(tel.wTel) < 14
				ORDER BY
					a.RowNum
			END
            ELSE
            BEGIN
				-- Insert eUsrSMSTel
				INSERT INTO @TmpmCustomer (wType, wCustomerRid, wTel)
				SELECT 'WTELBSMS', @sCustomerRid, @pthirdPartyUserTelSms

				INSERT INTO @sTmpTel (RefRowNum, item)
				SELECT 1, REPLACE(REPLACE(@pthirdPartyUserTelSms,'-',''), ' ', '')

				UPDATE tel
				SET wDailCode = c.wDialCode ,wTel = REPLACE(tel.item,CONCAT('+' , c.wDialCode),'')
				FROM @sTmpTel tel
				LEFT JOIN dbo.mCountry c ON RIGHT(LEFT(item, LEN(c.wdialCode)+1), LEN(c.wdialCode)) = CAST(c.wDialCode AS VARCHAR(10))
				WHERE c.wCountryCode IS NOT NULL AND ITEM NOT LIKE '%[^0-9/+]%'

				UPDATE eust
				SET eust.wDialCode = wDailCode,
					wTel = tel.wTel
				FROM dbo.eUsrSMSTel eust
				INNER JOIN @TmpmCustomer a
					ON a.wCustomerRid = eust.wCustomerRid
				INNER JOIN @sTmpTel tel
					ON a.RowNum = tel.RefRowNum
				WHERE eust.wCustomerRid = @sCustomerRid
					AND wDailCode != 0
					AND LEN(tel.wTel) < 14

			END
			----------------------------------------------------------------------


			Commit TRANSACTION

			SET @pRtnCustID = @sTelbCustomerID
			SET @pRtnCode = '0001'
			SET @pMessage = 'Success'

			EXEC [spa].[WriteApiLog]
			@pCompNo = 0,
			@pApiName = N'TelebetGameOpCustLogin',
			@pQueryStr = 'Update',
			@pPostData = @vLogInfo,
			@pTranType = 'O',
			@pSrc = 'Rollex',
			@pResponse = @pMessage,
			@pFailCnt = 0,
			@pReferRID = @sCustomerRid,
			@pStatus = 'C',
			@pActionDt = NULL,
			@pType = ''
		END
		ELSE IF (@sCnt > 1)
		BEGIN
			--Wrong condition
			SET @pRtnCustID = ''
			SET @pRtnCode = '5009'
			SET @pMessage = 'Multi customer existing.'
			PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
			PRINT 'Message: ' + @pMessage
		END
		--*/
	END

END TRY

BEGIN CATCH
	ROLLBACK;
	EXEC spa.WriteErrorLog 0, 0, N'TelebetGameOpCustLogin', @vLogInfo, 0, ''
END CATCH
GO
