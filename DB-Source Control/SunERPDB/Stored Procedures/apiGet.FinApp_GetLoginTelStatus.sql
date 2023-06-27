SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetLoginTelStatus]
(
/*
	SunFinance Apps API
	1.1 Get Login Tel Status 獲取登錄電話的狀態

	EXEC [apiGet].[FinApp_GetLoginTelStatus] @pAppsId = '30DAEE0D-9176-4FFD-8054-1ABD3EE50047',
											 @pDialCode = '853',
											 @pTel = '66660000',
											 @pAppType = 'MACAU'
*/
	@pAppsId VARCHAR(80),
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAppType VARCHAR(20) --2021 Add AppType -kim 
)
AS
BEGIN
	SET NOCOUNT ON;

	--DBML
	--DECLARE @RTN  AS TABLE  ( [AppsStatus] varchar(1), [IsFirstLogin] varchar(1), [NeedSpecialOTP] varchar(1), [InactiveLogout] varchar(1), [NeedAuth] varchar(1), [IsResetPW] varchar(1), [IsTempPW] varchar(1), [IsAppForgetPw] varchar(1), [IsFirstLoginResetPw] varchar(1), [TargetAgentCodeIn] varchar(14), [RequestId] bigint, [SysStatus] varchar(1) )
	--SELECT * from @RTN
	--RETURN

	DECLARE @sNow					DATETIME2 = dbo.fnUTC8Now(),
			@sTempPWDTimeout		int,
			@sLoginPWDTimeout		int,
			@sRecStatus				CHAR(1);

	DECLARE @sAppsStatus			VARCHAR(1) = 'T',
			@sIsFirstLogin			VARCHAR(1) = 'Y',
			@sNeedSpecialOTP		VARCHAR(1) = 'N',
			@sInactiveLogout		VARCHAR(1) = 'N',
			@sNeedAuth				VARCHAR(1) = 'N',
			@sIsResetPW				VARCHAR(1) = 'N',
			@sIsTempPW				VARCHAR(1) = 'N',
			@sIsAppForgetPw			VARCHAR(1) = 'N',
			@sIsFirstLoginResetPw	VARCHAR(1) = 'N',
			@sSysStatus				VARCHAR(1) = '',
			@sTargetAgentCodeIn		VARCHAR(14),
			@sAgentCodeIn			VARCHAR(14),
			@sTempRequestId			BIGINT = 0,
			@sRequestId				BIGINT = 0;

	DECLARE @vRtn TABLE (
		AppsStatus			VARCHAR(1) NOT NULL,
		IsFirstLogin		VARCHAR(1) NOT NULL,
		NeedSpecialOTP		VARCHAR(1) NOT NULL,
		InactiveLogout		VARCHAR(1) NOT NULL,
		NeedAuth			VARCHAR(1) NOT NULL,
		IsResetPW			VARCHAR(1) NOT NULL,
		IsTempPW			VARCHAR(1) NOT NULL,
		IsAppForgetPw		VARCHAR(1) NOT NULL,
		IsFirstLoginResetPw	VARCHAR(1) NOT NULL,
		TargetAgentCodeIn	VARCHAR(14) NOT NULL,
		RequestId			BIGINT NOT NULL,
		SysStatus			VARCHAR(1) NOT NULL
	)

	---------- AppsStatus ----------

	DECLARE @vAgentList TABLE(
		AgentCodeIn VARCHAR(14) PRIMARY KEY
	)

	INSERT INTO @vAgentList
	(
	    AgentCodeIn
	)
	SELECT DISTINCT ma.wAgentCodeIn
	FROM Rollsmary.dbo.eUsrSMSTel eust
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
		eust.wDialCode = @pDialCode AND
		eust.wTel = @pTel AND
		eust.wType IN ('AGENT','AUTH') AND
		ma.wStatus IN ('A', 'I') AND
		ma.wType IN ('AGENT','AUTH') AND
		eust.wStatus <>'T'

	IF EXISTS(SELECT 1 FROM @vAgentList)
	BEGIN
		SELECT 
			@sSysStatus = SysStatus
		FROM dbo.FinAppLoginInfo ali 
		WHERE ali.DialCode = @pDialCode AND
			ali.Tel = @pTel AND
			ali.IsActive = 'Y' 
			--ali.appType = @pAppType --2021 Add AppType -kim 
		IF @@ROWCOUNT > 0 BEGIN
			SET @sAppsStatus = 'A'
		END
		ELSE
		BEGIN
			SET @sAppsStatus = 'I'
		END
	END
	ELSE
	BEGIN
		SET @sAppsStatus = 'T'
	END
	
	---------- IsFirstLogin ----------
	IF EXISTS(SELECT 1
			  FROM dbo.FinAppLoginInfoDtl alid
			  WHERE alid.AppsId = @pAppsId AND
					alid.DialCode = @pDialCode AND
					alid.Tel = @pTel AND
					alid.LoginStatus = 'SUCCESS'
					AND alid.appType = @pAppType --2021 Add AppType -kim 
					) AND @sAppsStatus = 'A' 
					

	BEGIN
		SET @sIsFirstLogin = 'N'
	END
	
	---------- NeedSpecialOTP ----------
	SET @sNeedSpecialOTP = ISNULL((SELECT TOP 1 fali.NeedSpecialOTP 
									FROM dbo.FinAppLoginInfo fali 
									WHERE fali.Tel = @pTel AND fali.DialCode = @pDialCode AND fali.IsActive = 'Y' 
									--AND fali.appType = @pAppType --2021 Add AppType -kim 
									),'N') 
	---------- NeedAuth ----------
	SET @sNeedAuth = ISNULL((SELECT TOP 1 fali.NeedAuth 
									FROM dbo.FinAppLoginInfo fali 
									WHERE fali.Tel = @pTel AND fali.DialCode = @pDialCode AND fali.IsActive = 'Y'
									--AND fali.appType = @pAppType --2021 Add AppType -kim 
									),'N')
	---------- NeedSpecialOTP ----------
	SET @sInactiveLogout = ISNULL((SELECT TOP 1 fali.InactiveLogout 
									FROM dbo.FinAppLoginInfo fali 
									WHERE fali.Tel = @pTel AND fali.DialCode = @pDialCode AND fali.IsActive = 'Y'
									--AND fali.appType = @pAppType --2021 Add AppType -kim 
									),'N')
	
	SELECT @sTempPWDTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
	SELECT @sLoginPWDTimeout = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為180s

	---------- IsAppsForgetPW ----------
	SELECT TOP (1) @sRecStatus = aaat.RecStatus, @sAgentCodeIn = AgentCodeIn, @sTempRequestId = RowID  FROM SUNERP.dbo.FinanceAppsApiAuthTran aaat WHERE 
	aaat.appType = @pAppType AND --2021 Add AppType -kim 
	aaat.RecType = 'PBX_API' AND aaat.ProcessType = 'APPS_FORGOT_PASSWORD' AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.CrtTimestamp > DATEADD(SECOND, -1 * @sLoginPWDTimeout, @sNow) ORDER BY aaat.CrtTimestamp DESC
	IF @@ROWCOUNT = 0  OR @sRecStatus <> 'O' BEGIN
		SET @sIsAppForgetPw = 'N'
		SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE 0 END 
	END
	ELSE BEGIN
		SET @sIsAppForgetPw = 'Y'
		SET @sRequestId = @sTempRequestId 
	END

	---------- IsResetPW ----------
	SELECT TOP (1) @sRecStatus = aaat.RecStatus, @sAgentCodeIn = aaat.AgentCodeIn, @sTempRequestId = aaat.RowID FROM SUNERP.dbo.FinanceAppsApiAuthTran aaat INNER JOIN SUNERP.dbo.FinanceAppsApiAuthTranDtl aatd ON aaat.RowID = aatd.RefRowID 
	WHERE 
	--aaat.appType = @pAppType AND --2021 Add AppType -kim 
	aaat.RecType = 'SFAPPS' AND aaat.ProcessType = 'BO_RESET_AGENT_PW' AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aatd.StartDateTime > DATEADD(SECOND, -1 * @sLoginPWDTimeout, @sNow) ORDER BY aaat.CrtTimestamp DESC

	IF @@ROWCOUNT = 0 OR @sRecStatus <> 'O' BEGIN
		SET @sIsResetPW = 'N'
		SET @sTargetAgentCodeIn = CASE WHEN @sTargetAgentCodeIn <> '' THEN @sTargetAgentCodeIn ELSE '' END
		SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE 0 END
	END
	ELSE BEGIN
		SET @sIsResetPW = 'Y'
		SET @sTargetAgentCodeIn = @sAgentCodeIn
		SET @sRequestId = @sTempRequestId
	END

	---------- IsTempPW ----------
	SELECT TOP (1) @sRecStatus = aaat.RecStatus, @sAgentCodeIn = AgentCodeIn FROM SUNERP.dbo.FinanceAppsApiAuthTran aaat 
	WHERE 
	aaat.appType = @pAppType AND --2021 Add AppType -kim 
	aaat.RecType = 'SFAPPS' AND aaat.ProcessType = 'BO_TEMP_AGENT_PW' AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.CrtTimestamp > DATEADD(SECOND, -1 * @sTempPWDTimeout, @sNow) ORDER BY aaat.CrtTimestamp DESC

	IF @@ROWCOUNT = 0  OR @sRecStatus <> 'O' BEGIN
		SET @sIsTempPW = 'N'
		SET @sTargetAgentCodeIn = CASE WHEN @sTargetAgentCodeIn <> '' THEN @sTargetAgentCodeIn ELSE '' END
		SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE 0 END
	END
	ELSE BEGIN
		SET @sIsTempPW = 'Y'
		SET @sTargetAgentCodeIn = CASE WHEN @sTargetAgentCodeIn <> '' THEN @sTargetAgentCodeIn ELSE @sAgentCodeIn END
		SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE @sTempRequestId END
	END

	---------- IsFirstResetPw ----------
	IF(SELECT COUNT(1) FROM SUNERP.dbo.FinAppFirstLoginResetPwdInfo afli WHERE afli.DialCode = @pDialCode AND afli.Tel = @pTel AND afli.Status = 'Y') = 0
	BEGIN
		SET @sIsFirstLoginResetPw = 'N'
		SET @sTargetAgentCodeIn = CASE WHEN @sTargetAgentCodeIn <> '' THEN @sTargetAgentCodeIn ELSE '' END
		SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE 0 END
	END
	ELSE BEGIN
		--SET @sIsFirstLoginResetPw = 'Y'
		--SET @sTargetAgentCodeIn = CASE WHEN @sTargetAgentCodeIn <> '' THEN @sTargetAgentCodeIn ELSE '' END
		--SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE @sTempRequestId END
		-- nick 2021-09-20: 暫時唔睇 by terry
		SET @sIsFirstLoginResetPw = 'N'
		SET @sTargetAgentCodeIn = CASE WHEN @sTargetAgentCodeIn <> '' THEN @sTargetAgentCodeIn ELSE '' END
		SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE 0 END

	END

	---------- Check Otp Vaild ----------
	
    SELECT * INTO #sApiAuthTran FROM dbo.FinanceAppsApiAuthTran WHERE RowID = @sRequestID AND RecStatus = 'O'
	--AND appType = @pAppType  --2021 Add AppType -kim 

    IF @@ROWCOUNT > 0 BEGIN
        DECLARE
            @sTimeOut_LimitKey            VARCHAR(50),
            @sTimeOut_Limit               INT = 0

		SELECT * INTO #sApiAuthTranDtl FROM dbo.FinanceAppsApiAuthTranDtl WHERE RefRowID = @sRequestID

		SELECT @sTimeOut_LimitKey = CASE WHEN ProcessType IN ('BO_TEMP_AGENT_PW') THEN 'TEMP_PWD_TIMEOUT' --臨時密碼的有效時間為24h
										 WHEN ProcessType IN ('BO_RESET_AGENT_PW', 'APPS_FORGOT_PASSWORD') THEN 'LOGIN_ONE_TIME_PWD_TIMEOUT' --登錄相關的有效時間為180s
				                         ELSE 'ONE_TIME_PWD_TIMEOUT' END --正常一次性密碼的有效時間是300s
		FROM #sApiAuthTran
        SET @sTimeOut_LimitKey = ISNULL(@sTimeOut_LimitKey, 'ONE_TIME_PWD_TIMEOUT')
		SELECT @sTimeOut_Limit = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = @sTimeOut_LimitKey

        IF (SELECT TOP 1 DATEDIFF(SECOND,StartDateTime,@sNow) FROM #sApiAuthTranDtl WHERE ProcessID = 'REQUEST') > @sTimeOut_Limit BEGIN
            SET @sRequestId = 0
            SET @sIsResetPW = 'N'
            SET @sIsTempPW = 'N'
            SET @sIsAppForgetPw = 'N'
		END
    END
    ELSE BEGIN
        SET @sRequestId = 0
        SET @sIsResetPW = 'N'
        SET @sIsTempPW = 'N'
        SET @sIsAppForgetPw = 'N'
    END
    -------------------------------------
	INSERT INTO @vRtn
	(
		AppsStatus,
		IsFirstLogin,
		NeedSpecialOTP,
		InactiveLogout,
		NeedAuth,
		IsResetPW,
		IsTempPW,
		IsAppForgetPw,
		IsFirstLoginResetPw,
		TargetAgentCodeIn,
		RequestId,
		SysStatus
	)
	VALUES(@sAppsStatus, @sIsFirstLogin, @sNeedSpecialOTP, @sInactiveLogout, @sNeedAuth, @sIsResetPW, @sIsTempPW, @sIsAppForgetPw, @sIsFirstLoginResetPw, @sTargetAgentCodeIn, @sRequestId, @sSysStatus)

	SELECT *
	FROM @vRtn vr

	IF OBJECT_ID('tempdb..#sApiAuthTran') IS NOT NULL
	DROP TABLE #sApiAuthTran
	IF OBJECT_ID('tempdb..#sApiAuthTranDtl') IS NOT NULL
	DROP TABLE #sApiAuthTranDtl
END







GO
