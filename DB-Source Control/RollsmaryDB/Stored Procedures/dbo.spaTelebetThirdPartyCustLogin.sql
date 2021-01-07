SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaTelebetThirdPartyCustLogin] (
	/*
		exec dbo.spaTelebetThirdPartyCustLogin 'Sg', 'nst01', 'Tester01', '+85212345678', '', 0, ''
		exec dbo.spaTelebetThirdPartyCustLogin 'Sg', 'nst02', 'Tester02', '+85223456789', '', 0, ''

		exec dbo.spaTelebetThirdPartyCustLogin 'SA', 'nst02', 'Tester02', '+85223456789', '', 0, ''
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

	DECLARE @sCompCnt int, @sCnt INT
	DECLARE @rowId BIGINT, @sCustomerRid bigint
	DECLARE @custRowId bigint, @sPaddedID varchar(5)
	DECLARE @sAgentCodeIn VARCHAR(14), @sAgentCode nvarchar(40), @sAgentCode_Old nvarchar(40), @sCompCurrCode varchar(3)
	DECLARE @sTelbCustomerID varchar(30)
	DECLARE @vLogInfo VARCHAR(300)
	SET @vLogInfo = CONCAT('pthirdPartyCompCode=', @pthirdPartyCompCode, '&pthirdPartyUserID=',@pthirdPartyUserID, '&pthirdPartyUserDesc=',@pthirdPartyUserDesc,'&pthirdPartyUserTelSms=',@pthirdPartyUserTelSms);
---------------------------------------------------------------------------------------------------------
	--Check third party company code. 
	SELECT @sCompCnt = COUNT(*) FROM dbo.eTelebet3rdCompMap etcm
	WHERE etcm.w3rdComparyCode = @pthirdPartyCompCode

	IF (@sCompCnt = 0)
	BEGIN 
		SET @pRtnCustID = ''
		SET @pRtnCode = '1039'
		SET @pMessage = 'Company not exist.'
	END 
	ELSE 
	BEGIN 
---------------------------------------------------------------------------------------------------------
		--Find out the AgentCodeIn of third party company. 
		SELECT @sAgentCodeIn = etcm.wAgentCodeIn, @sAgentCode = ma.wAgentCode, @sAgentCode_Old = ma.wAgentCode_Old, @sCompCurrCode = etcm.wCompCurrCode
		FROM dbo.eTelebet3rdCompMap etcm
		LEFT JOIN dbo.mAgent ma ON etcm.wAgentCodeIn = ma.wAgentCodeIn
		WHERE etcm.w3rdComparyCode = @pthirdPartyCompCode

---------------------------------------------------------------------------------------------------------
		--Check third party customer exist and active.
		SELECT @sCnt = count(*)
		FROM dbo.eTelebet3rdCustBal etcb
		LEFT JOIN dbo.mCustomer mc ON etcb.wCustomerRid = mc.RowID AND mc.wStatus = 'A'
		WHERE etcb.w3rdUserID = @pthirdPartyUserID  
			AND etcb.wAgentCodeIn = @sAgentCodeIn
			AND mc.RowID IS NOT NULL
		
		--SELECT @sPaddedID = REPLACE(STR(1, 4), SPACE(1), '0') 
		--SELECT @sCnt, @sAgentCodeIn, @sAgentCode, @sAgentCode_Old, @sPaddedID

		--/*
		IF (@sCnt = 0)
		BEGIN
			BEGIN TRAN t1

			--Insert new telebet customer
			EXEC dbo.spaGetRowID 33, 'mCustomer', 1, @rowId OUTPUT
			EXEC dbo.spaGetCustomerLoginSeqNo @sAgentCodeIn, @custRowId OUTPUT

			SET @sTelbCustomerID = CASE WHEN isnull(@sAgentCode_Old, '') = '' THEN @sAgentCode ELSE @sAgentCode_Old END + '-' + REPLACE(STR(@custRowId, 4), SPACE(1), '0')
			SET @pRtnCustID = @sTelbCustomerID
---------------------------------------------------------------------------------------------------------
			--Insert eTelebet3rdCustBal
			INSERT INTO dbo.eTelebet3rdCustBal
			(
			    dbo.eTelebet3rdCustBal.wAgentCodeIn,
			    dbo.eTelebet3rdCustBal.wCustomerRid,
			    dbo.eTelebet3rdCustBal.w3rdUserID,
			    dbo.eTelebet3rdCustBal.wCashBal
			)
			VALUES
			(
			    @sAgentCodeIn, -- wAgentCodeIn - varchar
			    @rowId, -- wCustomerRid - bigint
			    @pthirdPartyUserID, -- w3rdUserID - varchar
			    0 -- wCashBal - numeric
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
				wTelbWrittenLang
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
				'HKG' -- wTelbWrittenLang - varchar
				)

---------------------------------------------------------------------------------------------------------
			COMMIT TRAN t1

			SET @pRtnCustID = @sTelbCustomerID
			SET @pRtnCode = '0001'
			SET @pMessage = 'Success'

			EXEC [spa].[WriteApiLog]
			@pCompNo = 0,
			@pApiName = N'TelebetThirdPartyCustLogin',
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
			BEGIN TRAN t1

			--update telebet customer
			SELECT @sTelbCustomerID = mc.wTelbCustomerID, @sCustomerRid = mc.RowID
			FROM dbo.eTelebet3rdCustBal etcb
			LEFT JOIN dbo.mCustomer mc ON etcb.wCustomerRid = mc.RowID AND mc.wStatus = 'A'
			WHERE etcb.w3rdUserID = @pthirdPartyUserID AND mc.RowID IS NOT NULL

			UPDATE mc
			SET mc.wCustCName = @pthirdPartyUserDesc, mc.wCustEName = @pthirdPartyUserDesc, mc.wNickName = @pthirdPartyUserDesc, mc.wTelbSMS = @pthirdPartyUserTelSms
			FROM dbo.eTelebet3rdCustBal etcb
			LEFT JOIN dbo.mCustomer mc ON etcb.wCustomerRid = mc.RowID AND mc.wStatus = 'A'
			WHERE etcb.w3rdUserID = @pthirdPartyUserID AND mc.RowID IS NOT NULL

			Commit TRAN t1

			SET @pRtnCustID = @sTelbCustomerID
			SET @pRtnCode = '0001'
			SET @pMessage = 'Success'

			EXEC [spa].[WriteApiLog]
			@pCompNo = 0,
			@pApiName = N'TelebetThirdPartyCustLogin',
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
		END
		--*/
	END

END TRY

BEGIN CATCH
	EXEC spa.WriteErrorLog 0, 0, N'spaTelebetThirdPartyCustLogin', @vLogInfo, 0, ''
END CATCH
GO
