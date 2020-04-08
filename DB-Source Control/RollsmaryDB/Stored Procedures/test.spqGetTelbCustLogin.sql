SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetTelbCustLogin] (
	/*
	EXEC [test].[spqGetTelbCustLogin] '00109100016', 'SwQhD9RHTPHmoQGzbXdIEA==', 'N', '', ''
*/
	@pTelbCustId AS VARCHAR(30),
	@pTelbPw AS VARCHAR(64),
	@pByPass AS CHAR(1) = 'N'
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sType				  VARCHAR(10) = '' --NormalID, NumberID, ShadowID
	DECLARE @sLoginType			  VARCHAR(10) = ''

	DECLARE @sRtnCode VARCHAR(4),
			@sMessage NVARCHAR(500) 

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
			@sLogExtNo			  VARCHAR(10)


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

	IF (@@ROWCOUNT = 1)
	BEGIN
		--Check password.
		IF (@pByPass = 'N')
		BEGIN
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
				@sLogCompNo = wCompNo
		FROM mCustomerTelebetLog 
		WHERE wCustomerID = @pTelbCustId
			AND wType = N'CUSTLOG'
		ORDER BY wUpdDt DESC

		SELECT @sLogType = wType,
			   @sLogRolling = wRolling,
			   @sLogExtNo = wExtNo,
			   @sLogCompNo = wCompNo,
			   @sLogCreditType = wCreditType,
			   @sLogCustRid = wCustomerRid,
			   @sTelbSMS = wTelSMS
		FROM mCustomerTelebetLog
		WHERE wCustomerID = @pTelbCustId AND wSessionID = @sLogSessionId AND wOperateType = 'CAGE'
		ORDER BY wUpdDt DESC

		IF (@sType = 'NormalID' OR @sType = 'NumberID') 
		BEGIN
			SET @sLoginType = 'CUSTOMER'
			EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, @sCurDateTime, @sAgentCodeIn, @pTelbCustId, -1, -1, 'LOGIN', 'S', NULL, NULL, 0, NULL, 0, '',NULL, NULL, @sCustomerRid, @sTelbSMS, NULL, 1000000001
			
			IF (@sLogType = 'BUYCHIPONCE')
			BEGIN
				-- 一次性客人成功LOGIN 當入場

				SELECT @sRecCount = COUNT(*) FROM dbo.mCustomerTelebetLog where wSessionID = @sLogSessionId AND wType = 'CHECKIN'
				IF (@sRecCount) = 0
				BEGIN
					EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, @sCurDateTime, @sAgentCodeIn, @pTelbCustId, @sLogSessionId, 
					@sLogRollTranId, 'CHECKIN', 'I', NULL, NULL, @sLogRolling, @sLogExtNo, @sLogCompNo, 'PLACE', NULL, @sLogCreditType,@sLogCustRid, @sTelbSms, NULL, 1000000001,
					@sInnerRtnCode output, @sInnerRtnMessage output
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

		GOTO SPRetrun;
	END
	ELSE
	BEGIN
		--SELECT @sMessage
		EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, @sCurDateTime, NULL, @pTelbCustId, -1, -1, 'LOGIN', 'F', @sMessage, NULL, 0, NULL, 0, '',NULL, NULL, NULL, NULL, NULL, 1000000001
	END
END TRY
BEGIN CATCH
	--SELECT @vLogInfo
	EXEC spa.WriteErrorLog 0, 0, N'spqGetTelbCustLogin', @vLogInfo, 0, ''
END CATCH

return;
SPFail:
	--SELECT @sMessage
	EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, @sCurDateTime, NULL, @pTelbCustId, -1, -1, 'LOGIN', 'F', NULL, @sMessage, 0, NULL, 0, '',NULL, NULL,NULL, NULL, NULL, 1000000001
	SELECT	@sLoginType AS wLoginType,
			wRtnCode = @sRtnCode,
			wMessage = @sMessage,
			wAgentCodeIn = '',
			wAgentCode = '',
			wCustId = '',
			wCustName = '',
			wCredit = CAST(0 AS NUMERIC(18,4)),
			wTelbCurrCode = '',
			wAvailCredit = CAST(0 AS NUMERIC(18,4)),
			wTelbSms = '',
			wSessionID = CAST (-1 AS INT),
			wRollTranID = CAST (-1 AS BIGINT)

---------------------------------------------------------------------------------------------------------
	--Return information
return;
SPRetrun:
	;With cteCust AS
		(
			SELECT	RowID as wCustomerRid,
					wCustCName as wCustCName,
					wTelbCredit as wTelbCredit,
					wTelbCurrCode as wTelbCurrCode,
					wTelbCustomerID as wTelbCustomerID,
					wTelbSMS as wTelbSMS,
					wTelbCreditType as wTelbCreditType,
					wTelbExpireDate as wTelbExpireDate,
					wAgentCodeIn AS wAgentCodeIn
				FROM dbo.mCustomer where wTelbCustomerID = @sTelbCustomerID
		), 
		cteTelbGameOpBal AS (
			SELECT etcb.wAgentCodeIn,
				etcb.wCustomerRid,
				SUM(etcb.wAmount * cl.wFxRate) AS wAmountCNY
			FROM dbo.eTelebetCustBal etcb
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', 'CNY', NULL)
				) cl
				ON etcb.wCurrCode = cl.wCurr
			WHERE etcb.wType = 'GAME_OPERATOR'
			GROUP BY etcb.wAgentCodeIn,
				etcb.wCustomerRid

		),
		cteTelbPointBal AS (
			SELECT etcb.wAgentCodeIn,
				etcb.wCustomerRid,
				SUM(etcb.wAmount * cl.wFxRate) AS wAmountCNY
			FROM dbo.eTelebetCustBal etcb
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', 'CNY', NULL)
				) cl
				ON etcb.wCurrCode = cl.wCurr
			WHERE etcb.wType = 'POINT'
			GROUP BY etcb.wAgentCodeIn,
				etcb.wCustomerRid

		),
		cteTelbWinLossBal AS (
			SELECT etcb.wAgentCodeIn,
				etcb.wCustomerRid,
				SUM(etcb.wAmount * cl.wFxRate) AS wAmountCNY
			FROM dbo.eTelebetCustBal etcb
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', 'CNY', NULL)
				) cl
				ON etcb.wCurrCode = cl.wCurr
			WHERE etcb.wType = 'WIN_LOSS'
			GROUP BY etcb.wAgentCodeIn,
				etcb.wCustomerRid
		),
		cteIOUSessionID AS (
			SELECT (
					SELECT TOP 1 item
					FROM dbo.fnSplit(ei.wTelbSessionID, '_')
					) AS wSessionID,
				*
			FROM dbo.eIOUTran ei
			WHERE ei.wTelbSessionID IS NOT NULL
				AND ei.wTelbSessionID NOT LIKE 'T%'
			),
		cteCustTelebetLog AS (
			SELECT mctl.wAgentCodeIn,
				mctl.wCustomerID,
				mctl.wSessionID
			FROM dbo.mCustomerTelebetLog mctl
			WHERE mctl.wType = 'CUSTLOG'
				AND mctl.wSessionID > 0
				AND mctl.wRollTranID > 0
				AND mctl.wRollingStatus NOT IN ('2', '9')
			),
		cteIOUTran AS (
			SELECT ei.wAgentCodeIn,
					ei.wCustomerRid,
					ei.wRefNo,
					ei.wAmount,
					ei.wTotSetAmt,
					(ei.wAmount * cl.wFxRate) AS wAmountCNY,
					(ei.wTotSetAmt * cl.wFxRate) AS wTotSetAmtCNY,
					ei.wCurrCode
			FROM cteCustTelebetLog cctl
			INNER JOIN cteIOUSessionID ei
				ON cctl.wSessionID = ei.wSessionID
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', 'CNY', NULL)
				) cl
				ON ei.wCurrCode = cl.wCurr
			WHERE RIGHT(ei.wTranType, 1) = 'O'
				AND ei.wStatus = 'O'
		)
		SELECT	@sLoginType AS wLoginType,
				@sRtnCode  AS wRtnCode,
				@sMessage AS wMessage,
				wAgentCodeIn = MAX(cust.wAgentCodeIn),
				wAgentCode = MAX(a.wAgentCode),
				wCustId = MAX(cust.wTelbCustomerID),
				wCustName = MAX(cust.wCustCName),
				wCredit = MAX(ISNULL(cust.wTelbCredit, 0)),
				wTelbCurrCode = MAX(cust.wTelbCurrCode), 
				--wAvailCredit = MAX(ISNULL(cust.wTelbCredit, 0)) - SUM(ISNULL(ci.wAmountCNY, 0) - ISNULL(ci.wTotSetAmtCNY, 0)),
				wAvailCredit = SUM(isnull(ctgob.wAmountCNY, 0)) + SUM(isnull(ctpb.wAmountCNY, 0)) + SUM(isnull(ctwlb.wAmountCNY, 0)) - SUM(ISNULL(ci.wAmountCNY, 0) - ISNULL(ci.wTotSetAmtCNY, 0)),
				wTelbSms = MAX(cust.wTelbSMS),
				wSessionID = CASE WHEN @sLogRollingStatus IN ('1','0','3','5') THEN CAST(@sLogSessionId AS INT) ELSE -1 END,
				wRollTranID = CASE WHEN @sLogRollingStatus IN ('1','0','3') THEN @sLogRollTranId ELSE CAST(-1 AS BIGINT) END
			FROM cteCust cust
			--/*
			LEFT JOIN cteTelbGameOpBal ctgob ON ctgob.wCustomerRid = cust.wCustomerRid
			LEFT JOIN cteTelbPointBal ctpb ON ctpb.wCustomerRid = cust.wCustomerRid
			LEFT JOIN cteTelbWinLossBal ctwlb ON ctwlb.wCustomerRid = cust.wCustomerRid
			--*/
			LEFT JOIN cteIOUTran ci ON ci.wCustomerRid = cust.wCustomerRid
			LEFT JOIN dbo.mAgent a ON cust.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN dbo.eTelebetCustBal etcb ON etcb.wCustomerRid = cust.wCustomerRid AND etcb.wType = 'GAME_OPERATOR'
			GROUP BY cust.wCustomerRid
	---------------------------------------------------------------------------------------------------------	
GO
