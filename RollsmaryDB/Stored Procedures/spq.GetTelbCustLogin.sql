SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelbCustLogin] (
	/*
	EXEC [spq].[GetTelbCustLogin] '00109100016', 'SwQhD9RHTPHmoQGzbXdIEA==', 'N', '', ''
*/
	@pTelbCustId AS VARCHAR(30),
	@pTelbPw AS VARCHAR(64),
	@pByPass AS CHAR(1) = 'N',
	@pPlatform AS VARCHAR(20)
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	/* for EDMX
	DECLARE @sRtn TABLE (
		wCustomerRid BIGINT,
		wLoginType  VARCHAR(10),
		wRtnCode		CHAR(4),
		wMessage	NVARCHAR(2000),
		wAgentCodeIn	VARCHAR(14),
		wAgentCode		NVARCHAR(30),
		wTelbCustomerId	varchar(30),
		wTelbCustomerNumId	varchar(30),
		wTelbShadowLoginId	varchar(30),
		wCustName		NVARCHAR(30),
		wCredit		NUMERIC(18,4),
		wTelbCurrCode varchar(3),
		wAvailCredit	NUMERIC(18,4),
		wTelbSms		VARCHAR(200),
		wSessionID		INT,
		wSessionID_V2		INT,
		wRollTranID	BIGINT,
		wIsFirstLogin char(1),
		wUpLvlCustomerRid BIGINT,
		wUpLvlCustomerID varchar(30),
		wTelbBPlayRatio NUMERIC(18,4)
	)
	SELECT * FROM @sRtn
	Return;
	--*/

	DECLARE @sType				  VARCHAR(10) = '' --NormalID, NumberID, ShadowID
	DECLARE @sLoginType			  VARCHAR(10) = ''

	DECLARE @sRtnCode			  VARCHAR(4),
			@sMessage			  NVARCHAR(500) 

	DECLARE @sAgentCodeIn		  VARCHAR(14), -- Customer information
			@sCustomerRid	      BIGINT = -1, 
			@sTelbExpireDate      DATE,
			@sCustStatus	      CHAR(1),
			@sTelbCustomerId      varchar(30),
			@sTelbCustomerNumId	  varchar(30),
			@sTelbPwd		      VARCHAR(64),
			@sTelbShadowLoginId	  varchar(30),
			@sTelbShadowLoginPW   VARCHAR(64),
			@sTelbSMS			  varchar(200)

	DECLARE @sInnerRtnCode		  INT = 0,
			@sInnerRtnMessage	  NVARCHAR(200) = '',
			@sCurDateTime		  datetime2(7),
			@sSuccess			  char(1) = 'N'

	DECLARE @sLogRowId			  BIGINT = -1,
			@sLogSessionId		  BIGINT = -1,
			@sLogRollTranId		  BIGINT = -1,
			@sLogCustRid		  VARCHAR(25) ='',
			@sLogRollingStatus    CHAR(1) = '',
			@sLogType			  VARCHAR(20),
			@sRecCount			  INT,
			@sLogRolling		  NUMERIC(18,4),
			@sLogCreditType		  VARCHAR(10),
			@sLogCompNo			  INT,
			@sLogCageCodeIn       VARCHAR(14),
			@sLogExtNo			  VARCHAR(10),
			@sLogIsVoiceCall      VARCHAR(1) --2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注

	DECLARE @sSessionID_V2		  BIGINT


	DECLARE @vLogInfo			  VARCHAR(300)
	SET @vLogInfo = CONCAT('pTelbCustId=', @pTelbCustId, '&pTelbPw=',@pTelbPw, '&pByPass=',@pByPass);

	SET @pTelbCustId = UPPER(@pTelbCustId)
	SET @sCurDateTime = dbo.fnUTC8Now()
	---------------------------------------------------------------------------------------------------------
	--Check login Type.
	---------------------------------------------------------------------------------------------------------
	-- Normal formal eg.AA9999-0001
	SELECT @sAgentCodeIn = mc.wAgentCodeIn,
		   @sCustomerRid = mc.RowID,
	       @sTelbExpireDate = wTelbExpireDate,
		   @sCustStatus = mc.wStatus,
		   @sTelbCustomerId = mc.wTelbCustomerID,
		   @sTelbCustomerNumId = mc.wTelbCustomerNumID,
		   @sTelbPwd = mc.wTelbPw,
		   @sTelbShadowLoginId = mc.wTelbShadowLoginID,
		   @sTelbShadowLoginPw = mc.wTelbShadowLoginPw
	FROM dbo.mCustomer mc
	WHERE mc.wTelbCustomerID = @pTelbCustId
		AND (mc.wStatus = 'A' OR CONVERT(DATE, GETDATE()) > @sTelbExpireDate)
		AND wIsTelbet = 'Y'
		AND mc.wTelbAcctVer = 1
		AND mc.wPlatform = @pPlatform

	IF (@@ROWCOUNT = 1)
	BEGIN
		--Check password.
		IF (@pByPass = 'N')
		BEGIN
			IF (ISNULL(@sTelbPwd, '') = @pTelbPw)
			BEGIN 
				SET @sType = 'NormalID'
				SET @sSuccess = 'Y'
			END
			ELSE
			BEGIN
				SET @sRtnCode = '5003'
				SET @sMessage = N'MEMBER PASSWORD MISMATCH'
				GOTO SPFail;
			END
		END
		ELSE
		BEGIN 
			SET @sSuccess = 'Y'
			SET @sType = 'ByPass'
			SET @sRtnCode = '0001'
			SET @sMessage = N'Success.' 
		END
	END
	
	---------------------------------------------------------------------------------------------------------
	-- Number formal eg.00199990001
	SELECT @sAgentCodeIn = mc.wAgentCodeIn,
		   @sCustomerRid = mc.RowID,
	       @sTelbExpireDate = wTelbExpireDate,
		   @sCustStatus = mc.wStatus,
		   @sTelbCustomerId = mc.wTelbCustomerID,
		   @sTelbCustomerNumId = mc.wTelbCustomerNumID,
		   @sTelbPwd = mc.wTelbPw,
		   @sTelbShadowLoginId = mc.wTelbShadowLoginID,
		   @sTelbShadowLoginPw = mc.wTelbShadowLoginPw,
		   @sTelbSMS = mc.wTelbSMS
	FROM dbo.mCustomer mc
	WHERE mc.wTelbCustomerNumID = @pTelbCustId
		AND (mc.wStatus = 'A' OR CONVERT(DATE, GETDATE()) > @sTelbExpireDate)
		AND wIsTelbet = 'Y'
		AND mc.wTelbAcctVer = 1
		AND mc.wPlatform = @pPlatform

	IF (@@ROWCOUNT = 1)
	BEGIN
		--Check password.
		IF (@pByPass = 'N')
		BEGIN
			IF (ISNULL(@sTelbPwd, '') = @pTelbPw)
			BEGIN 
				SET @sType = 'NumberID'
				SET @sSuccess = 'Y'
			END
			ELSE
			BEGIN
				SET @sRtnCode = '5003'
				SET @sMessage = N'MEMBER PASSWORD MISMATCH'
				GOTO SPFail;
			END
		END
		ELSE
		BEGIN 
			SET @sSuccess = 'Y'
			SET @sType = 'ByPass'
			SET @sRtnCode = '0001'
			SET @sMessage = N'Success.' 
		END
	END
	
	---------------------------------------------------------------------------------------------------------
	-- Shadow Login eg.S00199990001
	SELECT @sAgentCodeIn = mc.wAgentCodeIn,
		   @sCustomerRid = mc.RowID,
	       @sTelbExpireDate = wTelbExpireDate,
		   @sCustStatus = mc.wStatus,
		   @sTelbCustomerId = mc.wTelbCustomerID,
		   @sTelbCustomerNumId = mc.wTelbCustomerNumID,
		   @sTelbPwd = mc.wTelbPw,
		   @sTelbShadowLoginId = mc.wTelbShadowLoginID,
		   @sTelbShadowLoginPw = mc.wTelbShadowLoginPw
	FROM dbo.mCustomer mc
	WHERE mc.wTelbShadowLoginID = @pTelbCustId
		AND (mc.wStatus = 'A' OR CONVERT(DATE, GETDATE()) > @sTelbExpireDate)
		AND wIsTelbet = 'Y'
		AND mc.wTelbAcctVer = 1
		AND mc.wPlatform = @pPlatform

	IF (@@ROWCOUNT = 1)
	BEGIN
		--Check password.
		--IF (@pByPass = 'N')
		--BEGIN
			IF (ISNULL(@sTelbShadowLoginPw, '') = @pTelbPw)
			BEGIN 
				SET @sType = 'ShadowID'
				SET @sSuccess = 'Y'
			END
			ELSE
			BEGIN
				SET @sRtnCode = '5003'
				SET @sMessage = N'MEMBER PASSWORD MISMATCH'
				GOTO SPFail;
			END
		--END
		--ELSE
		--BEGIN 
		--	SET @sSuccess = 'Y'
		--	SET @sType = 'ByPass'
		--	SET @sRtnCode = '0001'
		--	SET @sMessage = N'Success.' 
		--END
	END
	
	---------------------------------------------------------------------------------------------------------
	-- Return response.
	IF (@sType = '')
	BEGIN
		SET @sRtnCode = '5004'
		SET @sMessage = N'MEMBER NOT FOUND'
		
		--SELECT @sRtnCode, @sMessage
		GOTO SPFail;
	END

	IF (@sSuccess = 'Y')
	BEGIN
		SET @sRtnCode = '0001'
		SET @sMessage = N'Success.' 

		/* Get customer recently record*/
		SELECT TOP 1
				@sLogRowId = RowID, 
				@sLogSessionId = wSessionId,
				@sLogRollTranId = wRollTranID,
				@sLogRollingStatus = wRollingStatus,
				@sTelbSMS = wTelSMS,
				@sLogCompNo = wCompNo,
				@sLogCageCodeIn = wCageCodeIn
		FROM mCustomerTelebetLog 
		WHERE wCustomerID = @sTelbCustomerId
			AND wType = 'CUSTLOG'
			AND wRollingStatus <> '9'
		ORDER BY wUpdDt DESC

		SELECT @sLogType = wType,
			   @sLogRolling = wRolling,
			   @sLogExtNo = wExtNo,
			   @sLogCompNo = wCompNo,
			   @sLogCageCodeIn = wCageCodeIn,
			   @sLogCreditType = wCreditType,
			   @sLogCustRid = wCustomerRid,
			   @sTelbSMS = wTelSMS,
			   @sLogIsVoiceCall = wIsVoiceCall
		FROM mCustomerTelebetLog
		WHERE wCustomerID = @sTelbCustomerId AND wSessionID = @sLogSessionId AND wOperateType = 'CAGE'
		ORDER BY wUpdDt DESC
		
		;WITH cteAllTelebetTran AS (
			SELECT RowID, wSysStage, wSessionID, wCustomerRid, wStatus FROM dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSysStage, wSessionID, wCustomerRid, wStatus FROM arch.vwTelebetTran AS vtt WITH (nolock)
		)
		SELECT TOP 1 @sSessionID_V2 = CASE WHEN (ett.wSysStage IN ('208','209')) THEN 0 ELSE ett.wSessionID END 
		FROM cteAllTelebetTran ett
		WHERE ett.wCustomerRid = @sCustomerRid
			AND ett.wStatus = 'O'

		IF (@sType = 'NormalID' OR @sType = 'NumberID') 
		BEGIN
			SET @sLoginType = 'CUSTOMER'
			EXEC [spa].[WriteApiLog]
			@pCompNo = 0,
			@pApiName = N'TelebetCustLogin',
			@pQueryStr = 'Insert',
			@pPostData = @vLogInfo,
			@pTranType = 'O',
			@pSrc = 'Rollex',
			@pResponse = 'Success',
			@pFailCnt = 0,
			@pReferRID = @sCustomerRid,
			@pStatus = 'C',
			@pActionDt = NULL,
			@pType = ''
			--EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, @sCurDateTime, @sAgentCodeIn, @sTelbCustomerId, -1, -1, 'LOGIN', 'S', NULL, NULL, 0, NULL, 0, '',NULL, NULL, @sCustomerRid, @sTelbSMS, NULL, 1000000001, 'N', null
			
			IF (@sLogType = 'BUYCHIPONCE')
			BEGIN
				-- 一次性客人成功LOGIN 當入場

				SELECT @sRecCount = COUNT(*) FROM dbo.mCustomerTelebetLog where wSessionID = @sLogSessionId AND wType = 'CHECKIN'
				IF (@sRecCount) = 0
				BEGIN
				    EXEC [spa].[WriteCustTelebetLog]
					   -1,
					   NULL,
					   NULL,
					   @sCurDateTime,
					   @sAgentCodeIn,
					   @sTelbCustomerId,
					   @sLogSessionId,
					   @sLogRollTranId,
					   'CHECKIN',
					   'I',
					   NULL,
					   NULL,
					   @sLogRolling,
					   @sLogExtNo,
					   @sLogCompNo,
					   @sLogCageCodeIn,
					   'PLACE',
					   NULL,
					   @sLogCreditType,
					   @sLogCustRid,
					   @sTelbSMS,
					   NULL,
					   1000000001,
					   'N',
					   NULL,
					   NULL,
					   0,
					   '',
					   '',
					   '',
					   0,
					   '',
					   '',
					   @sLogIsVoiceCall, --2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注
					   @sInnerRtnCode OUTPUT,
					   @sInnerRtnMessage OUTPUT;
				END

				UPDATE mCustomerTelebetLog
				SET wRollingStatus = 1
				FROM mCustomerTelebetLog
				WHERE RowID = @sLogRowId
					AND wRollingStatus = 3

			END
		END
		ELSE IF	(@sType = 'ShadowID') 
		BEGIN
			SET @sLoginType = 'FOLLOWER'
		END
		ELSE IF (@sType = 'byPass') 
		BEGIN
			SET @sLoginType = 'CUSTOMER'
		END

		GOTO SPRetrun;
	END
	ELSE
	BEGIN
		--SELECT @sMessage
		EXEC [spa].[WriteApiLog]
			@pCompNo = 0,
			@pApiName = N'TelebetCustLogin',
			@pQueryStr = 'Insert',
			@pPostData = @vLogInfo,
			@pTranType = 'O',
			@pSrc = 'Rollex',
			@pResponse = @sMessage,
			@pFailCnt = 0,
			@pReferRID = @sCustomerRid,
			@pStatus = 'C',
			@pActionDt = NULL,
			@pType = ''

		--EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, @sCurDateTime, NULL, @pTelbCustId, -1, -1, 'LOGIN', 'F', @sMessage, NULL, 0, NULL, 0, '',NULL, NULL, NULL, NULL, NULL, 1000000001, 'N', null
	END
END TRY
BEGIN CATCH
	--SELECT @vLogInfo
	EXEC spa.WriteErrorLog 0, 0, N'spqGetTelbCustLogin', @vLogInfo, 0, ''
END CATCH

return;
SPFail:
	--SELECT @sMessage
	--EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, @sCurDateTime, NULL, @pTelbCustId, -1, -1, 'LOGIN', 'F', NULL, @sMessage, 0, NULL, 0, '',NULL, NULL,NULL, NULL, NULL, 1000000001, 'N', NULL
	--EXEC [spa].[WriteApiLog]
	--		@pCompNo = 0,
	--		@pApiName = N'TelebetCustLogin',
	--		@pQueryStr = 'Insert',
	--		@pPostData = @vLogInfo,
	--		@pTranType = 'O',
	--		@pSrc = 'Rollex',
	--		@pResponse = @sMessage,
	--		@pFailCnt = 0,
	--		@pReferRID = @sCustomerRid,
	--		@pStatus = 'C',
	--		@pActionDt = NULL,
	--		@pType = ''

	SELECT	@sLoginType AS wLoginType,
			wRtnCode = @sRtnCode,
			wMessage = @sMessage,
			wAgentCodeIn = '',
			wAgentCode = '',
			wTelbCustomerId = '',
			wTelbCustomerNumId = '',
			wTelbShadowLoginId = '',
			wCustName = '',
			wCredit = CAST(0 AS NUMERIC(18,4)),
			wTelbCurrCode = '',
			wAvailCredit = CAST(0 AS NUMERIC(18,4)),
			wTelbSms = '',
			wSessionID = CAST (-1 AS INT),
			wRollTranID = CAST (-1 AS BIGINT),
			wIsFirstLogin = 'Y'

---------------------------------------------------------------------------------------------------------
	--Return information
return;
SPRetrun:
	;With cteAllTelebetCustBal AS (
			SELECT RowID, wAgentCodeIn, wType, wAmount, wCustomerRid, wCurrCode FROM dbo.eTelebetCustBal AS etcb WITH (nolock)
			--UNION ALL
			--SELECT RowID, wAgentCodeIn, wType, wAmount, wCustomerRid, wCurrCode FROM arch.vwTelebetCustBal AS vtcb WITH (nolock)
			),
		cteCust AS
		(
			SELECT top 1 mc1.RowID as wCustomerRid,
					     mc1.wCustCName as wCustCName,
					     mc1.wTelbCredit as wTelbCredit,
					     mc1.wTelbCurrCode as wTelbCurrCode,
					     mc1.wTelbCustomerID as wTelbCustomerID,
					     mc1.wTelbCustomerNumID as wTelbCustomerNumID,
					     mc1.wTelbShadowLoginID as wTelbShadowLoginID,
					     mc1.wTelbSMS as wTelbSMS,
					     mc1.wTelbCreditType as wTelbCreditType,
					     mc1.wTelbExpireDate as wTelbExpireDate,
					     mc1.wAgentCodeIn AS wAgentCodeIn,
						 mc1.wIsSysTelbPw as wIsFirstLogin,
						 mc1.wUpLvlCustomerRid AS wUpLvlCustomerRid,
						 mc2.wTelbCustomerID AS wUpLvlCustomerID,
						 mc1.wTelbBPlayRatio AS wTelbBPlayRatio
				FROM dbo.mCustomer mc1
				LEFT JOIN dbo.mCustomer mc2 
					ON mc1.wUpLvlCustomerRid = mc2.RowID
				where mc1.wTelbCustomerID = @sTelbCustomerID
					AND mc1.wStatus = 'A'
		), 
		cteActiveTelbCust AS (
			SELECT mctl.wSessionID
			FROM dbo.mCustomerTelebetLog mctl
			WHERE mctl.wType = 'CUSTLOG'
				AND mctl.wRollTranID > 0
				AND mctl.wRollingStatus NOT IN ('2', '9')
			),
		cteTelbRolling
		AS (
			SELECT mctl.wAgentCodeIn,
				mctl.wCustomerRid,
				SUM(mctl.wRolling) AS wRollingAmt
			FROM dbo.mCustomerTelebetLog mctl
			INNER JOIN cteActiveTelbCust catc
				ON mctl.wSessionID = catc.wSessionID
			WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
				AND mctl.wRequestStatus = 'S'
			GROUP BY mctl.wAgentCodeIn,
				mctl.wCustomerRid
			),
		ctePoint AS (
			SELECT etcb.wAgentCodeIn,
				etcb.wCustomerRid,
				SUM(CASE WHEN etcb.wType = 'POINT' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountPoint,
				SUM(CASE WHEN etcb.wType = 'WIN_LOSS' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountWinLoss,
				SUM(CASE WHEN etcb.wType = 'GAME_OPERATOR' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountGameOp,
				SUM(wAmount * cl.wFxRate) AS wTotAmount
			FROM cteAllTelebetCustBal etcb
			LEFT JOIN dbo.mCustomer mc
				ON mc.RowID = etcb.wCustomerRid
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', '', NULL)
				) cl
				ON etcb.wCurrCode = cl.wCurr
					AND mc.wTelbCurrCode = cl.wToCurr
			GROUP BY etcb.wAgentCodeIn,
				etcb.wCustomerRid

			)
		SELECT	cust.wCustomerRid AS wCustomerRid,
				@sLoginType AS wLoginType,
				@sRtnCode  AS wRtnCode,
				@sMessage AS wMessage,
				wAgentCodeIn = cust.wAgentCodeIn,
				wAgentCode = CASE WHEN (a.wAgentCode_old IS NULL OR a.wAgentCode_Old = '') THEN a.wAgentCode ELSE a.wAgentCode_Old END,
				wTelbCustomerID = cust.wTelbCustomerID,
				wTelbCustomerNumID = cust.wTelbCustomerNumID,
				wTelbShadowLoginID = cust.wTelbShadowLoginID,
				wCustName = cust.wCustCName,
				wCredit = ISNULL(cust.wTelbCredit, 0),
				wTelbCurrCode = cust.wTelbCurrCode, 
				--wAvailCredit = MAX(ISNULL(cust.wTelbCredit, 0)) - SUM(ISNULL(ci.wAmountCNY, 0) - ISNULL(ci.wTotSetAmtCNY, 0)),
				wAvailCredit = isnull(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0),--ISNULL(cp.wTotAmount, 0) + ISNULL(ctcw.wCashChip, 0) - (CASE WHEN (isnull(cp.wAmountWinLoss, 0) > 0) THEN isnull(cp.wAmountWinLoss, 0) ELSE 0 END) - ISNULL(ctr.wRollingAmt, 0),
				wTelbSms = cust.wTelbSMS,
				wSessionID = CASE WHEN @sLogRollingStatus IN ('1','0','3','5') THEN CAST(@sLogSessionId AS INT) ELSE -1 END,
				wSessionID_V2 = CAST(ISNULL(@sSessionID_V2,-1) AS INT),
				wRollTranID = CASE WHEN @sLogRollingStatus IN ('1','0','3') THEN @sLogRollTranId ELSE CAST(-1 AS BIGINT) END,
				wIsFirstLogin = cust.wIsFirstLogin,
				wUpLvlCustomerRid = cust.wUpLvlCustomerRid,
				wUpLvlCustomerID = cust.wUpLvlCustomerID,
				wTelbBPlayRatio = cust.wTelbBPlayRatio
			FROM cteCust cust
			LEFT JOIN ctePoint cp ON cp.wCustomerRid = cust.wCustomerRid
			LEFT JOIN cteTelbRolling ctr ON ctr.wCustomerRid = cust.wCustomerRid
			LEFT JOIN dbo.mAgent a ON cust.wAgentCodeIn = a.wAgentCodeIn
			--GROUP BY cust.wCustomerRid
	---------------------------------------------------------------------------------------------------------	
GO
