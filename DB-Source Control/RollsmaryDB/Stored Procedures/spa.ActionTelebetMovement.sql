SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ActionTelebetMovement]

    /* wRollingStatus: 0: 已入場(無用), 1: 已買碼, 2: 己離場, 3:已買碼但未入場, 5: 未買碼, 9: Invalid */

    /*
exec ActionTelebetMovement 'u', 'BUYCHIPONCE', 'CAGE', 'AA0910-0016', -33264, 3300020167, 10000, null.null, null, null, 'CNY', 'S', 33264, 1000000124, '', ''
*/

    @pAction		 CHAR(1),		-- i: insert, u: update
    @pLogType		 NVARCHAR(20), -- BUYCHIP / BUYCHIPONCE / PLAYEXIT / CUSTLOG; LOGIN move to spqGetTelbCustLogin
							--@pRollType		VARCHAR(10),  -- ONETIME / LONGTERM; not used
    @pOperateType	 VARCHAR(10),	-- CAGE / PLACE
    @pTelbCustId	 VARCHAR(25),
    @pSessionID	 BIGINT		 = -1,
    @pRollTranID	 BIGINT		 = -1,
    @pRolling		 DECIMAL(18, 4),
    @pCompNo		 INT,
    @pCageCodeIn	 VARCHAR(14),
    @pCreditType	 VARCHAR(10),
    @pCustomerRid	 BIGINT,
    @pTelSMS		 NVARCHAR(200),
    @pCurrCode		 VARCHAR(3),
    @pRtnStatus	 CHAR(1),
    @pRtnResponse	 VARCHAR(MAX),
    @pUpdBy		 BIGINT,
    @pReservationRid BIGINT,
	@pIsVoiceCall    VARCHAR(1) = 'Y', --2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注
    @pRtnCode		 VARCHAR(10)	 = '' OUTPUT,
    @pErrMessage	 NVARCHAR(2000) = '' OUTPUT,
    @pRtnRequestRid	 BIGINT		 = 0 OUTPUT,
    @pRtnSessionID	 BIGINT		 = 0 OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    --SELECT 0;
    --/*
    DECLARE
	   @sRID			BIGINT,
	   @sAgentCodeIn	VARCHAR(14),
	   @sCustomerRid	BIGINT,
	   @sDate			DATE,
	   @sShift		CHAR(1),
	   @sCurDateTime	DATETIME2(7),
	   @sRollingStatus	CHAR(1),
	   @sRolling		DECIMAL(18, 4),
	   @sCustExpireDate DATE,
	   @sCustStatus	VARCHAR(2),
	   @sIsTelbet		CHAR(1),
	   @sAgentStatus	VARCHAR(2),
	   @sTelbPwd		VARCHAR(64),
	   @sTelSMS		NVARCHAR(200),
	   @sAvailcredit	NUMERIC(18, 4),
	   @sCreditType	VARCHAR(10),
	   @sRecCount		INT = 0;

    DECLARE
	   @sInnerRtnCode	 BIGINT		= 0,
	   @sInnerRtnMessage NVARCHAR(200) = '';

    DECLARE
	   @sLogRowId		  BIGINT	    = -1,
	   @sLogSessionId	  BIGINT	    = -1,
	   @sLogRollTranId	  BIGINT	    = -1,
	   @sLogCustRid	  VARCHAR(25) = '',
	   @sLogRollingStatus CHAR(1)	    = '',
	   @sLogCompNo		  INT	    = 0,
	   @sLogCageCodeIn	  VARCHAR(14) = '',
	   @sLogExtNo		  INT	    = 0,
	   @sTmpSessionId	  BIGINT	    = -1;

    DECLARE
	   @sUpdBPlayRefNo VARCHAR(30),
	   @sRidForApiLog  BIGINT;

    DECLARE
	   @sAPILogRtnCode INT,
	   @sAPILogErrMsg  NVARCHAR(2000),
	   @vLogInfo	    NVARCHAR(MAX);

    DECLARE
	   @sTelbCreditAvaliable NUMERIC(18, 4),
	   @sTelbCreditType		VARCHAR(20),
	   @sTelbCashType		VARCHAR(20),
	   @sTelbNotifyAgent	VARCHAR(20),
	   @sTelbBPlayRatio		NUMERIC(18, 4),
	   @sRemark			NVARCHAR(200),
	   @sIsAddCapital		VARCHAR(1) = '';

    DECLARE @sIsUnlimit CHAR(1);

    DECLARE @sProc NVARCHAR(50) = 'ActionTelebetMovement';

    --EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, NULL, @pLogType, @pTelbCustId, -1, -1, 'TEST_SP', 'I', NULL, NULL, 0, NULL, @pCompNo, NULL, 'O', NULL, NULL, @pTelSMS, @pCurrCode, @sInnerRtnCode output, @sInnerRtnMessage output

    IF (ISNULL(@pRtnResponse, '') != '')
    BEGIN
	   --PRINT 'Has Rid ' + @pRtnResponse
	   IF ISNUMERIC(@pRtnResponse) = 1
	   BEGIN
		  SET @sRidForApiLog = CAST(@pRtnResponse AS BIGINT);
	   END;
    END;
    ELSE
    BEGIN
	   --PRINT 'No RID... USE CustId to search'
	   SELECT TOP 1
		  @sRidForApiLog = RowID
	   FROM mCustomerTelebetLog
	   WHERE wCustomerID = @pTelbCustId AND wSessionID = @pSessionID --AND wRollTranID = @pRollTranID
		    AND wType = @pLogType AND (ISNULL(@pOperateType, '') = '' OR wOperateType = @pOperateType)
	   ORDER BY wCurDateTime DESC;
    END;
    SELECT @pSessionID = wSessionID FROM mCustomerTelebetLog WHERE RowID = @sRidForApiLog ORDER BY wUpdDt DESC;

    --for edmx 
    --SELECT @sRID AS RowID RETURN;

    SET @sCurDateTime = dbo.fnUTC8Now();

    SET @pLogType = UPPER(@pLogType);
    SET @pOperateType = UPPER(@pOperateType);
    SET @pTelbCustId = UPPER(@pTelbCustId);
    --SET @pRollType = UPPER(@pRollType)
    SET @sIsUnlimit = 'N';

	SET @pIsVoiceCall = IIF(ISNULL(@pIsVoiceCall,'') = '','Y',@pIsVoiceCall) --2018-02-23 R#44396,OP#15894 一次性買碼時加入讓客人選擇[語音]/[非語音]投注,默認為Y

    SELECT @sAgentCodeIn = wAgentCodeIn, @sCustomerRid = RowID FROM dbo.mCustomer WHERE wTelbCustomerID = @pTelbCustId;

    -- Get customer info at that time
    SELECT
	   @sTelbCreditType = mc.wTelbCreditType,
	   @sTelbCashType = CASE
						WHEN (mc.wTelbNotifyAgent != 'EVERY_TIME') AND (mc.wTelbCreditType = 'CHIPB') THEN N'CHIPB'
						WHEN (mc.wTelbNotifyAgent != 'EVERY_TIME') AND (mc.wTelbCreditType = 'CREDIT') THEN N'CREDIT'
						ELSE N''
					END,
	   @sTelbNotifyAgent = mc.wTelbNotifyAgent,
	   @sTelbBPlayRatio = mc.wTelbBPlayRatio,
	   @sRemark = mc.wRemark
    FROM dbo.mCustomer AS mc
    WHERE mc.RowID = @sCustomerRid;

    -- Calculate TelbCreditAvaliable at that time
    WITH cteActiveTelbCust AS
    (
	   SELECT mctl.wSessionID
	   FROM dbo.mCustomerTelebetLog mctl
	   WHERE mctl.wCompNo = @pCompNo AND mctl.wType = 'CUSTLOG' AND mctl.wRollingStatus NOT IN ('2', '9') AND mctl.wRollTranID > 0
    ),
	    cteTelbRolling AS
    (
	   SELECT
		  mctl.wCustomerRid,
		  SUM(mctl.wRolling) AS wRollingAmt
	   FROM cteActiveTelbCust catc
	   INNER JOIN dbo.mCustomerTelebetLog mctl ON mctl.wSessionID = catc.wSessionID
	   WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE') AND mctl.wRequestStatus = 'S' AND mctl.wCustomerRid = @sCustomerRid
	   GROUP BY mctl.wCustomerRid
    ),
	    ctePoint AS
    (
	   SELECT
		  etcb.wCustomerRid,
		  SUM(wAmount * cl.wFxRate) AS wTotAmount
	   FROM eTelebetCustBal etcb
	   LEFT JOIN dbo.mCustomer mc ON mc.RowID = etcb.wCustomerRid
	   LEFT JOIN (SELECT * FROM dbo.fnGetCurrListByDate('', '', NULL) ) cl ON etcb.wCurrCode = cl.wCurr AND mc.wTelbCurrCode = cl.wToCurr
	   WHERE etcb.wCustomerRid = @sCustomerRid
	   GROUP BY etcb.wCustomerRid
    )
    SELECT @sTelbCreditAvaliable = ISNULL(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0)
    FROM ctePoint AS cp
    LEFT JOIN cteTelbRolling AS ctr ON ctr.wCustomerRid = cp.wCustomerRid;

    BEGIN TRY
	   /* Initial Checking */
	   --SELECT 'Initial Checking'
	   --IF (@pCompNo NOT IN (SELECT mclg.wCompNo FROM dbo.mCompanyLineGrp mclg WHERE mclg.wLineGrp = '' AND mclg.wIsTelbSite = 'Y' AND wExpireYearMth = '' GROUP BY mclg.wCompNo))
	   --BEGIN
	   --	SET @pRtnCode = '1001'
	   --	SET @pErrMessage=N'輸入不正確: 此場館不能買碼'
	   --	GOTO SPReturn;
	   --END
	   --IF ((@pCompNo NOT IN (34, 36, 39, 41)) AND @pCurrCode = 'PHP')
	   --BEGIN
	   --	SET @pRtnCode = '1001'
	   --	SET @pErrMessage=N'輸入不正確: 此場館不能披索買碼'
	   --	GOTO SPReturn;
	   --END
	   IF (@pCageCodeIn NOT IN (	 SELECT mclg.wCageCodeIn
							 FROM dbo.mCompanyLineGrp mclg
							 WHERE mclg.wLineGrp = '' AND mclg.wIsTelbSite = 'Y' AND wExpireYearMth = ''
							 GROUP BY mclg.wCageCodeIn
						  )
		 )
	   BEGIN
		  SET @pRtnCode = '1001';
		  SET @pErrMessage = N'輸入不正確: 此場館不能買碼';
		  GOTO SPReturn;
	   END;
	   IF ((@pCageCodeIn NOT IN ('3400000001', '3600000001', '3900000001', '4100000001', '4300000001')) AND @pCurrCode = 'PHP')
	   BEGIN
		  SET @pRtnCode = '1001';
		  SET @pErrMessage = N'輸入不正確: 此場館不能披索買碼';
		  GOTO SPReturn;
	   END;
	   IF (@pLogType NOT IN ('BUYCHIP', 'BUYCHIPONCE', 'PLAYEXIT') OR @pAction NOT IN ('I', 'U'))
	   BEGIN
		  SET @pRtnCode = '5000';
		  SET @pErrMessage = N'輸入不正確: Type / action';
		  GOTO SPReturn;
	   END;
	   IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE', 'PLAYEXIT') AND @pOperateType NOT IN ('CAGE', 'PLACE'))
	   BEGIN
		  SET @pRtnCode = '5000';
		  SET @pErrMessage = N'輸入不正確: OperateType';
		  GOTO SPReturn;
	   END;
	   IF (ISNULL(@pTelbCustId, '') = '')
	   BEGIN
		  SET @pRtnCode = '5000';
		  SET @pErrMessage = N'輸入不正確: CustomerID';
		  GOTO SPReturn;
	   END;
	   IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE') AND ISNULL(@pRolling, 0) = 0)
	   BEGIN
		  SET @pRtnCode = '7003';
		  SET @pErrMessage = N'轉碼數不能為零';
		  GOTO SPReturn;
	   END;
	   IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE') AND @pAction = 'I')
	   BEGIN

		  IF ((SELECT TOP 1 mc.wStatus FROM dbo.mCustomer mc WITH (NOLOCK) WHERE mc.wTelbCustomerID = @pTelbCustId) <> 'A')
		  BEGIN
			 SET @pRtnCode = '5005';
			 SET @pErrMessage = N'客人狀態已被終止，不能再買碼/一次性買碼';
			 GOTO SPReturn;
		  END;

	   END;
	   IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE') AND @pAction = 'I')
	   BEGIN
		  IF EXISTS (	 SELECT 1
					 FROM dbo.mCustomerTelebetLog mctl WITH (NOLOCK)
					 WHERE mctl.wRequestStatus = 'I' AND mctl.wType = 'RESERVATION' AND mctl.wCustomerID = @pTelbCustId
				  )
		  BEGIN
			 SET @pRtnCode = '7045';
			 SET @pErrMessage = N'客人已預約出碼，不能再買碼/一次性買碼';
			 GOTO SPReturn;
		  END;

	   END;
	   IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE') AND @pAction = 'I')
	   BEGIN
		  SELECT @sRecCount = COUNT(*)
		  FROM mCustomerTelebetLog
		  WHERE wCustomerID = @pTelbCustId AND wRequestStatus = 'I' AND wOperateType = 'CAGE' AND wType IN ('BUYCHIP');
		  IF (@sRecCount > 0)
		  BEGIN

			 SET @pRtnCode = '4007';
			 SET @pErrMessage = N'客人於此場的上次買碼仍在準備中，請先完成上次買碼';
			 GOTO SPReturn;
		  END;

		  SELECT @sRecCount = COUNT(*)
		  FROM mCustomerTelebetLog
		  WHERE wCustomerID = @pTelbCustId AND wRequestStatus = 'I' AND wOperateType = 'CAGE' AND wType IN ('BUYCHIPONCE');
		  IF (@sRecCount > 0)
		  BEGIN

			 SET @pRtnCode = '4009';
			 SET @pErrMessage = N'客人於此場的上次買碼仍在準備中，請先完成上次買碼';
			 GOTO SPReturn;
		  END;
	   END;
	   IF (@pLogType IN ('BUYCHIPONCE') AND @pAction = 'I')
	   BEGIN
		  SELECT @sRecCount = COUNT(*)
		  FROM mCustomerTelebetLog
		  WHERE wCustomerID = @pTelbCustId AND wSessionID < 0 AND wType = 'CUSTLOG' AND wRollingStatus IN ('1', '5');
		  IF (@sRecCount > 0)
		  BEGIN

			 SET @pRtnCode = '4009';
			 SET @pErrMessage = N'一次性買碼進行中, 不能重覆';
			 GOTO SPReturn;
		  END;

		  SELECT @sRecCount = COUNT(*)
		  FROM mCustomerTelebetLog
		  WHERE wCustomerID = @pTelbCustId AND wType = 'CUSTLOG' AND wRollingStatus IN ('1', '3');
		  IF (@sRecCount > 0)
		  BEGIN

			 SET @pRtnCode = '4007';
			 SET @pErrMessage = N'已買碼, 不能再一次性買碼';
			 GOTO SPReturn;
		  END;
		  WITH cteActiveTelbCust AS
		  (
			 SELECT mctl.wSessionID
			 FROM dbo.mCustomerTelebetLog mctl
			 WHERE mctl.wType = 'CUSTLOG' AND mctl.wRollTranID > 0 AND mctl.wRollingStatus NOT IN ('2', '9')
		  ),
			  cteTelbRolling AS
		  (
			 SELECT
				mctl.wAgentCodeIn,
				mctl.wCustomerRid,
				SUM(mctl.wRolling) AS wRollingAmt
			 FROM dbo.mCustomerTelebetLog mctl
			 INNER JOIN cteActiveTelbCust catc ON mctl.wSessionID = catc.wSessionID
			 WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE') AND mctl.wRequestStatus = 'S'
			 GROUP BY mctl.wAgentCodeIn,
					mctl.wCustomerRid
		  ),
			  ctePoint AS
		  (
			 SELECT
				etcb.wAgentCodeIn,
				etcb.wCustomerRid,
				SUM(wAmount * cl.wFxRate) AS wTotAmount
			 FROM eTelebetCustBal etcb
			 LEFT JOIN dbo.mCustomer mc ON mc.RowID = etcb.wCustomerRid
			 LEFT JOIN (SELECT * FROM dbo.fnGetCurrListByDate('', '', NULL) ) cl ON etcb.wCurrCode = cl.wCurr AND mc.wTelbCurrCode = cl.wToCurr
			 GROUP BY etcb.wAgentCodeIn,
					etcb.wCustomerRid
		  )
		  SELECT @sAvailcredit = ISNULL(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0)
		  FROM dbo.mCustomer mc
		  LEFT JOIN ctePoint cp ON cp.wCustomerRid = mc.RowID AND cp.wAgentCodeIn = mc.wAgentCodeIn
		  LEFT JOIN cteTelbRolling ctr ON ctr.wCustomerRid = mc.RowID AND ctr.wAgentCodeIn = mc.wAgentCodeIn
		  WHERE mc.wTelbCustomerID = @pTelbCustId;

		  SELECT @sIsUnlimit = mtc.wIsUnlimit FROM dbo.mTelebetComp mtc WHERE mtc.wAgentCodeIn = @sAgentCodeIn;

		  IF (@pRolling > @sAvailcredit AND @sIsUnlimit = 'N')
		  BEGIN

			 SET @pRtnCode = '2004';
			 SET @pErrMessage = N'點數不足, 不能一次性買碼';
			 GOTO SPReturn;
		  END;
	   END;

	   IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE'))
	   BEGIN
		  SET @sIsAddCapital
			 = CASE
				   WHEN (	  SELECT COUNT(1) AS Cnt
						  FROM dbo.mCustomerTelebetLog mctl
						  WHERE mctl.wCompNo = @pCompNo AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE') AND mctl.wRequestStatus <> 'F' AND mctl.wSessionID = @pSessionID AND mctl.wSessionID > 0
					   ) > 0 THEN 'Y'
				   ELSE 'N'
			   END;
	   END;

	   /* Insert Initial record */
	   IF (@pAction = 'I')
	   BEGIN
		  --PRINT 'Insert Initial record'
		  IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE'))
		  BEGIN
			 --PRINT 'INSERT BUYCHIP'

			 IF (@pLogType = 'BUYCHIP')
			 BEGIN
				SELECT @sRecCount = COUNT(*)
				FROM mCustomerTelebetLog
				WHERE wCustomerID = @pTelbCustId AND wSessionID = @pSessionID AND wType = 'CUSTLOG' AND wRollingStatus IN ('0', '1', '3', '5') AND wSessionID <> -1;
			 END;
			 ELSE
			 BEGIN --BUYCHIPONCE
				SELECT @sRecCount = COUNT(*)
				FROM mCustomerTelebetLog
				WHERE wCustomerID = @pTelbCustId AND wType = 'CUSTLOG' AND wRollingStatus IN ('0', '1', '3', '5');
			 END;
			 --PRINT '@sRecCount' + CAST (@sRecCount AS VARCHAR(10))
			 IF (@sRecCount = 0) --insert new custLog if not exists
			 BEGIN

				IF (@pLogType = 'BUYCHIP')
				BEGIN
				    --PRINT 'INSERT BUYCHIP' + CAST (@sCurDateTime AS VARCHAR(20)) + ',' + CAST(@pTelbCustId AS VARCHAR(30)) + ',' + CAST(@pSessionID AS VARCHAR(30)) + CAST(@pRollTranID AS VARCHAR(30)) + CAST(@pCompNo AS VARCHAR(5)) + CAST(@pCageCodeIn AS VARCHAR(14)) + CAST(@pCreditType AS VARCHAR(5))
				    EXEC [spa].[WriteCustTelebetLog]
					   -1,
					   NULL,
					   NULL,
					   @sCurDateTime,
					   @sAgentCodeIn,
					   @pTelbCustId,
					   @pSessionID,
					   @pRollTranID,
					   'CUSTLOG',
					   NULL,
					   '5',
					   NULL,
					   @pRolling,
					   NULL,
					   @pCompNo,
					   @pCageCodeIn,
					   NULL,
					   NULL,
					   @pOperateType,
					   @sCustomerRid,
					   NULL,
					   NULL,
					   @pUpdBy,
					   'N',
					   NULL,
					   @pReservationRid,
					   @sTelbCreditAvaliable,
					   @sTelbCreditType,
					   @sTelbCashType,
					   @sTelbNotifyAgent,
					   @sTelbBPlayRatio,
					   @sRemark,
					   @sIsAddCapital,
					   @pIsVoiceCall,
					   @sInnerRtnCode OUTPUT,
					   @sInnerRtnMessage OUTPUT;
				END;
				ELSE -- 
				BEGIN
				    --PRINT 'INSERT BUYCHIPONCE'
				    EXEC [spa].[WriteCustTelebetLog]
					   -1,
					   NULL,
					   NULL,
					   @sCurDateTime,
					   @sAgentCodeIn,
					   @pTelbCustId,
					   0,
					   @pRollTranID,
					   'CUSTLOG',
					   NULL,
					   '5',
					   NULL,
					   @pRolling,
					   NULL,
					   @pCompNo,
					   @pCageCodeIn,
					   NULL,
					   NULL,
					   @pCreditType,
					   @sCustomerRid,
					   NULL,
					   NULL,
					   @pUpdBy,
					   'N',
					   NULL,
					   @pReservationRid,
					   @sTelbCreditAvaliable,
					   @sTelbCreditType,
					   @sTelbCashType,
					   @sTelbNotifyAgent,
					   @sTelbBPlayRatio,
					   @sRemark,
					   @sIsAddCapital,
					   @pIsVoiceCall,
					   @sInnerRtnCode OUTPUT,
					   @sInnerRtnMessage OUTPUT;
				END;
			 END;

			 IF (@pLogType = 'BUYCHIP')
			 BEGIN
				--PRINT 'INSERT BUYCHIP' + CAST (@sCurDateTime AS VARCHAR(20)) + ',' + CAST(@pTelbCustId AS VARCHAR(30)) + ',' + CAST(@pSessionID AS VARCHAR(30)) + CAST(@pRollTranID AS VARCHAR(30)) + CAST(@pCompNo AS VARCHAR(5)) + CAST(@pCageCodeIn AS VARCHAR(14)) + CAST(@pCreditType AS VARCHAR(5))
				EXEC [spa].[WriteCustTelebetLog]
				    -1,
				    NULL,
				    NULL,
				    @sCurDateTime,
				    @sAgentCodeIn,
				    @pTelbCustId,
				    @pSessionID,
				    @pRollTranID,
				    @pLogType,
				    'I',
				    NULL,
				    NULL,
				    @pRolling,
				    NULL,
				    @pCompNo,
				    @pCageCodeIn,
				    'CAGE',
				    'O',
				    @pCreditType,
				    @sCustomerRid,
				    @pTelSMS,
				    @pCurrCode,
				    @pUpdBy,
				    'N',
				    NULL,
				    @pReservationRid,
				    @sTelbCreditAvaliable,
				    @sTelbCreditType,
				    @sTelbCashType,
				    @sTelbNotifyAgent,
				    @sTelbBPlayRatio,
				    @sRemark,
				    @sIsAddCapital,
					@pIsVoiceCall,
				    @sInnerRtnCode OUTPUT,
				    @sInnerRtnMessage OUTPUT;

				SET @pRtnSessionID = @pSessionID;
				SET @pRtnRequestRid = @sInnerRtnCode;

				--SELECT * FROM dbo.mCustomerTelebetLog mctl WHERE mctl.wSessionID = @pSessionID AND mctl.wType = 'CUSTLOG' AND mctl.wRollingStatus = 5 AND mctl.wCompNo <> @pCompNo 
				UPDATE mctl
				SET
				    mctl.wCompNo = @pCompNo,
				    mctl.wCageCodeIn = @pCageCodeIn
				FROM dbo.mCustomerTelebetLog mctl
				WHERE mctl.wSessionID = @pSessionID AND mctl.wType = 'CUSTLOG' AND mctl.wRollingStatus = 5 AND mctl.wCompNo <> @pCompNo AND mctl.wCageCodeIn <> @pCageCodeIn;
			 END;
			 ELSE -- 
			 BEGIN
				--PRINT 'INSERT BUYCHIPONCE'
				EXEC [spa].[WriteCustTelebetLog]
				    -1,
				    NULL,
				    NULL,
				    @sCurDateTime,
				    @sAgentCodeIn,
				    @pTelbCustId,
				    0,
				    @pRollTranID,
				    @pLogType,
				    'I',
				    NULL,
				    NULL,
				    @pRolling,
				    NULL,
				    @pCompNo,
				    @pCageCodeIn,
				    @pOperateType,
				    'O',
				    @pCreditType,
				    @sCustomerRid,
				    @pTelSMS,
				    @pCurrCode,
				    @pUpdBy,
				    'N',
				    NULL,
				    @pReservationRid,
				    @sTelbCreditAvaliable,
				    @sTelbCreditType,
				    @sTelbCashType,
				    @sTelbNotifyAgent,
				    @sTelbBPlayRatio,
				    @sRemark,
				    @sIsAddCapital,
					@pIsVoiceCall,
				    @sInnerRtnCode OUTPUT,
				    @sInnerRtnMessage OUTPUT;

				SET @pRtnSessionID = @sInnerRtnCode * -1;
				SET @pRtnRequestRid = @sInnerRtnCode;
			 END;


		  END;
		  ELSE IF (@pLogType = 'PLAYEXIT')
		  BEGIN
			 EXEC [spa].[WriteCustTelebetLog]
				-1,
				NULL,
				NULL,
				@sCurDateTime,
				NULL,
				@pTelbCustId,
				@pSessionID,
				@pRollTranID,
				@pLogType,
				'I',
				NULL,
				NULL,
				0,
				NULL,
				@pCompNo,
				@pCageCodeIn,
				'CAGE',
				'O',
				NULL,
				NULL,
				@pTelSMS,
				@pCurrCode,
				@pUpdBy,
				'N',
				NULL,
				@pReservationRid,
				@sTelbCreditAvaliable,
				@sTelbCreditType,
				@sTelbCashType,
				@sTelbNotifyAgent,
				@sTelbBPlayRatio,
				@sRemark,
				@sIsAddCapital,
				@pIsVoiceCall,
				@sInnerRtnCode OUTPUT,
				@sInnerRtnMessage OUTPUT;
			 EXEC [spa].[WriteCustTelebetLog]
				-1,
				NULL,
				NULL,
				@sCurDateTime,
				NULL,
				@pTelbCustId,
				@pSessionID,
				@pRollTranID,
				@pLogType,
				'I',
				NULL,
				NULL,
				0,
				NULL,
				@pCompNo,
				@pCageCodeIn,
				'PLACE',
				'O',
				NULL,
				NULL,
				@pTelSMS,
				@pCurrCode,
				@pUpdBy,
				'N',
				NULL,
				@pReservationRid,
				@sTelbCreditAvaliable,
				@sTelbCreditType,
				@sTelbCashType,
				@sTelbNotifyAgent,
				@sTelbBPlayRatio,
				@sRemark,
				@sIsAddCapital,
				@pIsVoiceCall,
				@sInnerRtnCode OUTPUT,
				@sInnerRtnMessage OUTPUT;
		  END;

		  IF (@sInnerRtnCode = '-1')
		  BEGIN
			 --PRINT 'INSERT TelebetLog FAILED'
			 SET @pRtnCode = '999';
			 SET @pErrMessage = N'系統錯誤: Insert log failed';
			 GOTO SPReturn;
		  END;
		  ELSE
		  BEGIN
			 /* rtn rid */
			 --PRINT 'INSERT initial success: ' + CAST (@sInnerRtnCode AS VARCHAR(20))
			 --SELECT 'debug: Rid = ' + CAST(@pRtnCode AS VARCHAR(20))

			 SET @sRID = @sInnerRtnCode;
			 SET @sRidForApiLog = @sInnerRtnCode;
			 IF (@pLogType = 'BUYCHIPONCE' AND @pAction = 'I')
			 BEGIN
				-- tmpSessionId
				UPDATE mCustomerTelebetLog
				SET wSessionID = @sRID * -1
				WHERE wCustomerID = @pTelbCustId AND ((wRequestStatus = 'I' AND wType = 'BUYCHIPONCE') OR (wRollingStatus = '5' AND wType = 'CUSTLOG'));

			 END;
		  END;
	   END;

	   /* validate input parameters */
	   --IF (@pLogType IN ('BUYCHIP','PLAYEXIT') AND (@pRollTranID = -1 OR @pSessionID = -1))
	   --BEGIN
	   --	SET @pRtnCode = '5000'
	   --	SET @pErrMessage='Invalid parameters: RollTranID / SessionID'
	   --	GOTO SPFail;
	   --END

	   /* Validate custLog */
	   IF (ISNULL(@pSessionID, -1) != -1 AND ISNULL(@pSessionID, -1) != 1) --AND ISNULL(@pRollTranID, -1) != -1)
	   BEGIN
		  --PRINT 'Has session start'
		  SELECT
			 @sLogRowId = RowID,
			 @sLogCustRid = wCustomerID,
			 @sLogSessionId = wSessionID,
			 @sLogRollTranId = wRollTranID,
			 @sLogRollingStatus = wRollingStatus,
			 @sLogCompNo = wCompNo,
			 @sLogCageCodeIn = wCageCodeIn
		  FROM mCustomerTelebetLog
		  WHERE wCustomerID = @pTelbCustId AND wSessionID = @pSessionID AND wType = 'CUSTLOG' AND wRollingStatus <> '9'
		  ORDER BY wCurDateTime DESC;
		  --PRINT 'rid =' + CAST(@sLogRowId AS VARCHAR(30))
		  --SELECT @sLogRowId, @pSessionID, @pTelbCustId

		  IF (@pLogType = 'PLAYEXIT' AND @sLogRowId = -1) OR (@pLogType = 'BUYCHIP' AND @sLogRowId = -1)
		  BEGIN
			 --PRINT 'Previous Log Record not found'
			 SET @pRtnCode = '7001';
			 SET @pErrMessage = N'系統錯誤: Log Record not found';
			 GOTO SPFail;
		  END;
		  ELSE IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE') AND @sLogSessionId = @pSessionID AND @sLogRollingStatus = 2)
		  BEGIN
			 --PRINT 'Customer has exited, cannot buychip'
			 SET @pRtnCode = '7006';
			 SET @pErrMessage = N'客人已離場，不能買碼';
			 GOTO SPFail;
		  END;
		  --ELSE IF (@pLogType = 'PLAYEXIT' AND @sLogSessionId = @pSessionID AND @sLogRollingStatus = 2 AND @pAction = 'I')
		  --BEGIN
		  --	SELECT 'Customer has already exited'
		  --	SET @pRtnCode = '7006'
		  --	SET @pErrMessage= N'客人已離場'
		  --	GOTO SPFail;
		  --END
		  --ELSE IF (ISNULL(@sLogRollingStatus, '0') != '0' AND (@sLogSessionId = -1 OR @sLogRollTranId = -1))
		  --BEGIN
		  --	SET @pRtnCode = '5000'
		  --	SET @pErrMessage='SessionID / RollTranID '
		  --	GOTO SPFail;
		  --END

		  IF (@pSessionID != -1 AND @sLogSessionId != @pSessionID AND @sLogRollingStatus != '2')
		  BEGIN
			 --update last session as invalid.
			 --PRINT 'update last session as invalid.'
			 UPDATE mCustomerTelebetLog SET wRollingStatus = '9' WHERE RowID = @sLogRowId;
			 IF (@pLogType IN ('BUYCHIP', 'PLAYEXIT'))
			 BEGIN
				-- insert new custLog
				--PRINT 'insert new custLog'
				DECLARE @sRID2 BIGINT;
				EXEC spaGetRowID 0, 'mCustomerTelebetLog', 1, @sRID2 OUTPUT;
				INSERT INTO dbo.mCustomerTelebetLog (	RowID,
												wDate,
												wShift,
												wCurDateTime,
												wAgentCodeIn,
												wCustomerID,
												wSessionID,
												wRollTranID,
												wType,
												wRequestStatus,
												wRollingStatus,
												wResponse,
												wUpdDt,
												wRolling,
												wExtNo,
												wCompNo,
												wCageCodeIn,
												wOperateType,
												wCallBackStatus,
												wCreditType,
												wCustomerRid,
												wTelSMS,
												wCurrCode,
												wUpdby,
												wTelbCreditAvaliable,
												wTelbCreditType,
												wTelbCashType,
												wTelbNotifyAgent,
												wTelbBPlayRatio,
												wRemark
											 )
				SELECT
				    @sRID2,
				    wDate,
				    wShift,
				    @sCurDateTime,
				    wAgentCodeIn,
				    wCustomerID,
				    @pSessionID,
				    @pRollTranID,
				    'CUSTLOG',
				    wRequestStatus,
				    wRollingStatus,
				    wResponse,
				    @sCurDateTime,
				    wRolling,
				    wExtNo,
				    wCompNo,
				    wCageCodeIn,
				    wOperateType,
				    'O',
				    @pCreditType,
				    @pCustomerRid,
				    @pTelSMS,
				    @pCurrCode,
				    @pUpdBy,
				    @sTelbCreditAvaliable,
				    @sTelbCreditType,
				    @sTelbCashType,
				    @sTelbNotifyAgent,
				    @sTelbBPlayRatio,
				    @sRemark
				FROM mCustomerTelebetLog
				WHERE RowID = @sLogRowId;
			 END;
		  END;

	   END;
	   ELSE
	   BEGIN -- SessionID is -1
		  --PRINT 'SessionID is -1'	
		  SELECT TOP 1
			 @sLogRowId = RowID,
			 @sLogCustRid = wCustomerID,
			 @sLogSessionId = wSessionID,
			 --@sLogRollTranId = wRollTranID,
			 @sLogRollTranId = @pRollTranID,
			 @sLogRollingStatus = wRollingStatus
		  FROM mCustomerTelebetLog
		  WHERE wCustomerID = @pTelbCustId AND wType = 'CUSTLOG' AND wRollingStatus <> '9'
		  ORDER BY wCurDateTime DESC;

		  --BUYCHIP應有ROLLTRAN ID
		  IF (@pLogType IN ('BUYCHIPONCE', 'BUYCHIP') AND @pAction = 'U' AND @pRtnStatus != 'F')
		  BEGIN
			 SELECT @sRecCount = COUNT(*)FROM eRollTran rt WHERE RowID = @pRollTranID;
			 IF @sRecCount = 0
			 BEGIN
				SET @pRtnCode = '7002';
				SET @pErrMessage = N'系統錯誤: Invalid RollTranID';
				GOTO SPFail;
			 END;
		  END;

		  --SELECT 'SessionId -1, last SessionId=' + @sLogSessionId
		  IF (@pLogType = 'BUYCHIP' AND @pAction = 'I' AND ISNULL(@sLogSessionId, -1) <> -1 AND @sLogRollingStatus <> '2')
		  BEGIN
			 SET @pRtnCode = '7001';
			 SET @pErrMessage = N'系統錯誤: Last SessionId ' + CAST(ISNULL(@sLogSessionId, '') AS VARCHAR(20)) + ' has not end';
			 GOTO SPFail;
		  END;
	   END;

	   --PRINT 'validate Customer, Agent'
	   /* validate Customer, Agent */
	   SELECT @sRecCount = COUNT(*)FROM dbo.mCustomer WHERE wTelbCustomerID = @pTelbCustId;
	   IF @sRecCount = 0
	   BEGIN
		  --PRINT 'MEMBER NOT FOUND'
		  SET @pRtnCode = '5004';
		  SET @pErrMessage = N'找不到客人紀錄';
		  GOTO SPFail;
	   END;
	   ELSE IF (@sRecCount) > 1 -- custId should be unique
	   BEGIN
		  --PRINT 'Multiple members found'
		  SET @pRtnCode = '5007';
		  SET @pErrMessage = N'系統錯誤: Duplicated CustomerID';
		  GOTO SPFail;
	   END;
	   ELSE
	   BEGIN
		  --PRINT 'validate Customer'
		  SELECT
			 @sCustExpireDate = wTelbExpireDate,
			 @sCustStatus = wStatus,
			 @sAgentCodeIn = wAgentCodeIn,
			 @sIsTelbet = wIsTelbet,
			 @sTelbPwd = wTelbPw,
			 @sCustomerRid = RowID,
			 @sTelSMS = wTelbSMS,
			 @sCreditType = wTelbCreditType
		  FROM dbo.mCustomer
		  WHERE wTelbCustomerID = @pTelbCustId;
	   /*
			IF (@pLogType = 'LOGIN' AND @pRollType = 'LONGTERM')
			BEGIN --longterm login check password
				SELECT 'longterm login check password'
				IF (ISNULL(@pTelbPw, '') != @sTelbPwd)
				BEGIN
					SET @pRtnCode = '5003'
					SET @pErrMessage='MEMBER PASSWORD MISMATCH'
					GOTO SPFail;
				END
				ELSE IF (@sCustStatus != 'A' OR CONVERT (DATE, GETDATE()) > @sCustExpireDate)
				BEGIN
					SET @pRtnCode = '5005'
					SET @pErrMessage='Customer expired'
					GOTO SPFail;
				END
			END
			*/
	   END;

	   --PRINT 'validate agent'
	   SELECT @sRecCount = COUNT(*)FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn AND wStatus IN ('A', 'I');
	   --AND (ISNULL(@pAgentCode, '') = '' OR @pAgentCode = wAgentCode)
	   IF (@sRecCount = 0)
	   BEGIN
		  --PRINT 'Invalid Agent / Agent not found'
		  SET @pRtnCode = '5007';
		  SET @pErrMessage = N'找不到上線';
		  GOTO SPFail;
	   END;

	   /**** RollTran checking pass to Rollex check ***/
	   /*
		IF (@pRollTranID != -1)
		BEGIN
			SELECT 'validate RollTran'
			SELECT	@sDate = wDate, 
					@sShift = wShift,  
					@sRolling = wRolling,
					@sCompNo = wCompNo
			FROM eRollTran where RowID = @pRollTranID

			IF (@sDate is NULL or @sShift is NULL or @sRolling is NULL or @sCompNo is NULL)
			BEGIN
				SELECT 'Missing Date / Shift / Rolling / CompNo, TranNo: ' + CAST (@pRollTranID AS VARCHAR(20))
				SET @pRtnCode = '5000'
				SET @pErrMessage= 'Missing Date / Shift / Rolling / CompNo, TranNo: ' + CAST (@pRollTranID AS VARCHAR(20))
				GOTO SPFail;
			END
		END
		*/

	   IF (@pAction = 'U')
	   BEGIN
		  --PRINT 'START UPDATE FLOW'
		  IF (ISNULL(@pRtnResponse, '') != '')
		  BEGIN
			 --PRINT 'Has Rid ' + @pRtnResponse
			 IF ISNUMERIC(@pRtnResponse) = 1
			 BEGIN
				SET @sRID = CAST(@pRtnResponse AS BIGINT);
			 END;
		  END;
		  ELSE
		  BEGIN
			 --PRINT 'No RID... USE CustId to search'
			 SELECT TOP 1
				@sRID = RowID
			 FROM mCustomerTelebetLog
			 WHERE wCustomerID = @pTelbCustId AND wSessionID = @pSessionID --AND wRollTranID = @pRollTranID
				  AND wType = @pLogType AND (ISNULL(@pOperateType, '') = '' OR wOperateType = @pOperateType)
			 ORDER BY wCurDateTime DESC;
		  END;

		  IF (ISNULL(@sRID, -1) != -1)
		  BEGIN
			 /*gather rolling info*/
			 SELECT
				@sAgentCodeIn = wAgentCodeIn,
				--@sCompNo = wCompNo,
				@sDate = wDate,
				@sShift = wShift
			 FROM eRollTran rt
			 WHERE RowID = @pRollTranID;

			 UPDATE mCustomerTelebetLog
			 SET
				wRollTranID = CASE WHEN @pRollTranID IS NOT NULL THEN @pRollTranID ELSE wRollTranID END,
				--wRolling = CASE WHEN @pRolling IS NOT NULL THEN @pRolling ELSE wRolling END,
				wRequestStatus = @pRtnStatus,
				wResponse = @pRtnResponse,
				wUpdDt = dbo.fnUTC8Now(),
				wAgentCodeIn = @sAgentCodeIn,
				wCompNo = CASE WHEN @pCompNo IS NOT NULL THEN @pCompNo ELSE wCompNo END,
				wCageCodeIn = CASE WHEN @pCageCodeIn IS NOT NULL THEN @pCageCodeIn ELSE wCageCodeIn END,
				wDate = @sDate,
				wShift = @sShift,
				wCreditType = CASE WHEN @pCreditType IS NOT NULL THEN @pCreditType ELSE wCreditType END,
				wCustomerRid = @sCustomerRid,
				--wTelSMS = CASE WHEN wTelSms IS NOT NULL THEN wTelSms ELSE @sTelSMS END,
				wCurrCode = CASE WHEN @pCurrCode IS NOT NULL THEN @pCurrCode ELSE wCurrCode END,
				wUpdby = @pUpdBy
			 FROM mCustomerTelebetLog
			 WHERE RowID = @sRID;

			 UPDATE mCustomerTelebetLog
			 SET
				wRollingStatus = CASE
								  WHEN (@pLogType = 'BUYCHIP' AND @pOperateType = 'CAGE' AND @pRtnStatus = 'S') THEN '1' --OR (@pLogType = 'BUYCHIPONCE' AND @pOperateType = 'PLACE')
								  WHEN (@pLogType = 'PLAYEXIT' AND @pOperateType = 'CAGE') THEN '2'
								  WHEN (@pLogType = 'BUYCHIPONCE' AND @pOperateType = 'CAGE' AND @pRtnStatus = 'S') THEN '3'
								  WHEN (@pOperateType = 'CAGE' AND @pRtnStatus = 'F' AND ISNULL(@pRollTranID, -1) = -1) THEN '9'
								  ELSE wRollingStatus
							  END,
				wRollTranID = CASE WHEN ISNULL(@pRollTranID, -1) != -1 THEN @pRollTranID ELSE wRollTranID END,
				wUpdby = @pUpdBy,
				wUpdDt = dbo.fnUTC8Now()
			 FROM mCustomerTelebetLog
			 WHERE RowID = @sLogRowId;

		  --IF  (@pLogType = 'BUYCHIP' AND @pRtnStatus = 'S')
		  --BEGIN
		  --	-- Update RollTran and BPlay
		  --	UPDATE eRollTran 
		  --		SET wTelbSessionID = @pSessionID
		  --		WHERE RowID = @pRollTranID

		  --	SELECT @sUpdBPlayRefNo = wRefNoBPlay
		  --		FROM eRollTran 
		  --		WHERE RowID = @pRollTranID
		  --	IF (ISNULL(@sUpdBPlayRefNo, '') <> '')
		  --	BEGIN
		  --		UPDATE eBPlayTran 
		  --			SET wTelbSessionID = @pSessionID
		  --			WHERE wRefNo = @sUpdBPlayRefNo
		  --	END
		  --END 
		  END;
		  ELSE
		  BEGIN
			 --PRINT 'record not found'
			 SET @pRtnCode = '7001';
			 SET @pErrMessage = N'系統錯誤: 找不到相關紀錄';
			 GOTO SPReturn;
		  END;
	   END;

	   -----------------------------------------------
	   /*Action Success */
	   IF (@pLogType = 'PLAYEXIT')
	   BEGIN
		  --PRINT 'update PLAYEXIT, logRowID=' + CAST(@sLogRowId AS VARCHAR(30))
		  UPDATE mCustomerTelebetLog
		  SET
			 wRollingStatus = '2',
			 --wExtNo = @sLogExtNo, 
			 wUpdby = @pUpdBy,
			 wUpdDt = dbo.fnUTC8Now()
		  FROM mCustomerTelebetLog
		  WHERE RowID = @sLogRowId;
		  UPDATE mCustomerTelebetLog
		  SET
			 wAgentCodeIn = @sAgentCodeIn,
			 wCustomerRid = @sCustomerRid,
			 wCompNo = @sLogCompNo,
			 wCageCodeIn = @sLogCageCodeIn,
			 --wExtNo = @sLogExtNo, 
			 wUpdby = @pUpdBy,
			 wUpdDt = dbo.fnUTC8Now()
			 --wRequestStatus = 'S'
		  FROM mCustomerTelebetLog
		  WHERE wSessionID = @pSessionID AND wCustomerID = @pTelbCustId
			   --AND wOperateType = 'CAGE'
			   AND @pLogType = 'PLAYEXIT';
		  IF (@pAction = 'U' AND @pRtnResponse = 'S')
		  BEGIN
			 --PRINT 'UPDATE RID ' + CAST(@sRid AS VARCHAR(20))
			 UPDATE mCustomerTelebetLog SET wRequestStatus = 'S' FROM mCustomerTelebetLog WHERE RowID = @sRID;
		  END;
	   END;
	   ELSE IF (@pLogType IN ('BUYCHIP', 'BUYCHIPONCE'))
	   BEGIN
		  -- 第一次買碼 add 場面
		  IF (@pLogType = 'BUYCHIP' AND @pAction = 'U' AND @pRtnResponse = 'S')
		  BEGIN
			 SELECT @sRecCount = COUNT(*)
			 FROM mCustomerTelebetLog
			 WHERE wCustomerID = @pTelbCustId AND wSessionID = @pSessionID AND wType = 'BUYCHIP' AND wOperateType = 'CAGE' AND wRequestStatus = 'S';
			 IF (@sRecCount = 0)
				EXEC [spa].[WriteCustTelebetLog]
				    -1,
				    NULL,
				    NULL,
				    @sCurDateTime,
				    @sAgentCodeIn,
				    @pTelbCustId,
				    @pSessionID,
				    @pRollTranID,
				    'CHECKIN',
				    'I',
				    NULL,
				    NULL,
				    @pRolling,
				    NULL,
				    @sLogCompNo,
				    @sLogCageCodeIn,
				    'PLACE',
				    'O',
				    @pCreditType,
				    NULL,
				    NULL,
				    @pCurrCode,
				    @pUpdBy,
				    'N',
				    NULL,
				    @pReservationRid,
				    @sTelbCreditAvaliable,
				    @sTelbCreditType,
				    @sTelbCashType,
				    @sTelbNotifyAgent,
				    @sTelbBPlayRatio,
				    @sRemark,
				    @sIsAddCapital,
					@pIsVoiceCall,
				    @sInnerRtnCode OUTPUT,
				    @sInnerRtnMessage OUTPUT;
		  END;
		  UPDATE mCustomerTelebetLog
		  SET
			 wAgentCodeIn = @sAgentCodeIn,
			 wCustomerRid = @sCustomerRid,
			 wTelSMS = CASE WHEN @pAction = 'U' THEN wTelSMS WHEN ISNULL(@pTelSMS, '') != '' THEN @pTelSMS ELSE @sTelSMS END
		  FROM mCustomerTelebetLog
		  WHERE RowID = @sRID;

		  UPDATE mCustomerTelebetLog
		  SET
			 wAgentCodeIn = @sAgentCodeIn,
			 wCustomerRid = @sCustomerRid,
			 wCreditType = @sCreditType,
			 wRollTranID = @pRollTranID
		  WHERE RowID = @sLogRowId;
	   END;

	   -- TEMP: 未完成買碼FLOW前, 強行return一個rolltranID當成功
	   --IF (@pLogType = 'BUYCHIP' AND @sLogRollTranId = -1  AND @pAction = 'I') BEGIN
	   --	EXEC spaGetRowID 10, 'eRollTran', 1, @sLogRollTranId OUT;

	   --	update mCustomerTelebetLog
	   --		SET wRollTranID = @sLogRollTranId,
	   --			wRollingStatus = 1
	   --		FROM mCustomerTelebetLog
	   --		WHERE RowID = @sLogRowId
	   --	UPDATE mCustomerTelebetLog
	   --		SET wRollTranID = @sLogRollTranId,
	   --			wRequestStatus = 'S'
	   --		FROM mCustomerTelebetLog
	   --		WHERE RowID = @sRID
	   --END
	   -- END TEMP
	   -----------------------------------------------
	   SET @pRtnCode = '0001';
	   RAISERROR(@pErrMessage, 10, 1)WITH NOWAIT; -- Write The Error Message in The Windows Application Event Log

	   SET @vLogInfo
		  = N''
		    + CONCAT(
					 'pAction=', @pAction, '&pLogType=', @pLogType, '&pOperateType=', @pOperateType, '&pTelCustId=', @pTelbCustId, '&pSessionId=', @pSessionID, '&pRollTranId=', @pRollTranID,
					 '&pRolling=', @pRolling, '&pCompNo=', @pCompNo, '&pCageCodeIn=', @pCageCodeIn, '&pCreditType=', @pCreditType, '&pCustomerRid=', @pCustomerRid, '&pTelSMS=', @pTelSMS,
					 '&pCurrCode=', @pCurrCode, '&pUpdBy=', @pUpdBy, '&pIsVoiceCall=',@pIsVoiceCall
				  );
	   EXEC [spa].[WriteApiLog]
		  @pCompNo = 0,
		  @pApiName = N'ActionTelebetMovement',
		  @pQueryStr = @pLogType,
		  @pPostData = @vLogInfo,
		  @pTranType = 'O',
		  @pSrc = 'Rollex',
		  @pResponse = @pErrMessage,
		  @pFailCnt = 0,
		  @pReferRID = @sRidForApiLog,
		  @pStatus = 'C',
		  @pActionDt = NULL,
		  @pType = '',
		  @pRtnCode = @sAPILogRtnCode OUTPUT,
		  @pErrMsg = @sAPILogErrMsg OUTPUT;
	   RETURN ISNULL(@@IDENTITY, 0);

    END TRY
    BEGIN CATCH
	   ROLLBACK;

	   --- Write Error Log
	   DECLARE @vLog NVARCHAR(4000);
	   SET @vLog
		  = '<pAction:' + fns.ToString(@pAction) + '>' + '<pLogType:' + fns.ToString(@pLogType) + '>' + '<pOperateType:' + fns.ToString(@pOperateType) + '>' + '<pTelbCustId:'
		    + fns.ToString(@pTelbCustId) + '>' + '<pSessionID:' + fns.ToString(@pSessionID) + '>' + '<pRollTranId:' + fns.ToString(@pRollTranID) + '>' + '<pRolling:' + fns.ToString(@pRolling) + '>'
		    + '<pCompNo:' + fns.ToString(@pCompNo) + '>' + '<pCageCodeIn:' + fns.ToString(@pCageCodeIn) + '>' + '<pCreditType:' + fns.ToString(@pCreditType) + '>' + '<pCustomerRid:'
		    + fns.ToString(@pCustomerRid) + '>' + '<pTelSMS:' + fns.ToString(@pTelSMS) + '>' + '<pCurrCode:' + fns.ToString(@pCurrCode) + '>' + '<pUpdBy:' + fns.ToString(@pUpdBy) + '>' + '<pIsVoiceCall:' + fns.ToString(@pIsVoiceCall) + '>'
		    + '<pErrorMessage:' + ERROR_MESSAGE() + '>';

	   EXEC spa.WriteErrorLog 33, 33, @sProc, @vLog, @pRtnCode OUTPUT; --, @pErrMessage output

	   /*
		SELECT 'ERROR CATCH'

		 Set @pRtnCode = -1
		 RaisError(@pErrMessage, 10, 1) with NoWait;  -- Write The Error Message in The Windows Application Event Log
		 		
			SET @vLogInfo = CONCAT('pAction=', @pAction, '&pLogType=',@pLogType, '&pOperateType=',@pOperateType,'&pTelCustId=',@pTelbCustId,'&pSessionId=',@pSessionID,'&pRollTranId=',@pRollTranID,'&pRolling=',@pRolling,'&pCompNo=',@pCompNo,'&pCreditType=',@pCreditType,'&pCustomerRid=',@pCustomerRid,'&pTelSMS=',@pTelSMS,'&pCurrCode=',@pCurrCode,'&pUpdBy=',@pUpdBy);
			EXEC [spa].[WriteApiLog]
					@pCompNo = 0,
					@pApiName = N'ActionTelebetMovement',
					@pQueryStr = @pLogType,
					@pPostData = @vLogInfo,
					@pTranType = 'O',
					@pSrc = 'Rollex',
					@pResponse = @pErrMessage,
					@pFailCnt = 0,
					@pReferRID = @sRidForApiLog,
					@pStatus = 'C',
					@pActionDt = NULL,
					@pType = '',
					@pRtnCode = @sAPILogRtnCode OUTPUT,
					@pErrMsg = @sAPILogErrMsg OUTPUT

		 		DECLARE @vLogInfo NVARCHAR(max)
		SET @vLogInfo = '<SessionInfo: >' + (
				SELECT *
				FROM mCustomerTelebetLog WHERE RowID = @sRID
				FOR XML AUTO
				)
			EXEC spa.WriteErrorLog 10,
				10,
				N'ActionTelebetMovement SP Error',
				@vLogInfo,
				@pRtnCode OUTPUT
				*/
	   RETURN -1;
    END CATCH;

    SPFail:
    --PRINT 'Fail, update ' + CAST(@sRID AS VARCHAR(20))
    --EXEC [spa].[WriteCustTelebetLog] @sRID, @sDate, @sShift, @sCurDateTime, NULL, @pTelbCustId, @pSessionID, @pRollTranID, @pLogType, 'F', NULL, @pErrMessage, 0, NULL, 0, ''
    UPDATE mCustomerTelebetLog
    SET
	   wRequestStatus = 'F',
	   wResponse = @pErrMessage,
	   wUpdDt = dbo.fnUTC8Now()
    FROM mCustomerTelebetLog
    WHERE RowID = @sRidForApiLog;


    SPReturn:
    SET @vLogInfo
	   = CONCAT(
				'pAction=', @pAction, '&pLogType=', @pLogType, '&pOperateType=', @pOperateType, '&pTelCustId=', @pTelbCustId, '&pSessionId=', @pSessionID, '&pRollTranId=', @pRollTranID,
				'&pRolling=', @pRolling, '&pCompNo=', @pCompNo, '&pCageCodeIn=', @pCageCodeIn, '&pCreditType=', @pCreditType, '&pCustomerRid=', @pCustomerRid, '&pTelSMS=', @pTelSMS,
				'&pCurrCode=', @pCurrCode, '&pUpdBy=', @pUpdBy, '&pIsVoiceCall=', @pIsVoiceCall
			 );
    EXEC [spa].[WriteApiLog]
	   @pCompNo = 0,
	   @pApiName = N'ActionTelebetMovement',
	   @pQueryStr = @pLogType,
	   @pPostData = @vLogInfo,
	   @pTranType = 'O',
	   @pSrc = 'Rollex',
	   @pResponse = @pErrMessage,
	   @pFailCnt = 0,
	   @pReferRID = @sRidForApiLog,
	   @pStatus = 'C',
	   @pActionDt = NULL,
	   @pType = '',
	   @pRtnCode = @sAPILogRtnCode OUTPUT,
	   @pErrMsg = @sAPILogErrMsg OUTPUT;
    RETURN -1;
--*/
END;

GO
