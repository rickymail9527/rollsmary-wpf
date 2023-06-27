SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentLoginStatus]
	
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20),
	@pAppId VARCHAR(80)
AS
BEGIN

	SET NOCOUNT ON;

    
	DECLARE
	@sNow DATETIME2,--設定目前時間
	@sInvalidSecond INT = 300 -- Token and OTP 有效秒數300(五分鐘)

	SET @sNow = (SELECT dbo.fnUTC8Now())
	

	-- 設定回傳頁面狀態參數
	DECLARE
	@sAgentCodeIn VARCHAR(14) = NULL,
	@sAppsStatus BIT = 0, --Agent帳號有無權限APP
	@sIsFirstLogin	BIT = 0 , --Login頁面	
	@sIsRegister BIT = 0, --註冊頁面
	@sIsForgetPw	BIT = 0, --忘記密碼
	@sRequestId	BIGINT = 0 -- 產生OTP

	

	--檢查Agent目前有無使用APP權限
	--IF(@pAgentCode <> N'')
	--	BEGIN
	--		SELECT @sAgentCodeIn = eust.wAgentCodeIn FROM Rollsmary.dbo.eUsrSMSTel eust
	--		INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
	--		WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
	--		eust.wDialCode = @pDialCode AND
	--		eust.wTel = @pTel AND
	--		eust.wStatus <>'T' AND
	--		ma.wAgentCode = @pAgentCode AND
	--		ma.wStatus IN ('A', 'I') AND
	--		ma.wType IN ('AGENT','AUTH')
	--	END
	--ELSE
	SELECT @sAgentCodeIn = eust.wAgentCodeIn 
		FROM Rollsmary.dbo.eUsrSMSTel eust
			INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
		WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
			eust.wDialCode = @pDialCode AND
			eust.wTel = @pTel AND
			eust.wStatus <>'T' AND
			ma.wStatus IN ('A', 'I') AND
			ma.wType IN ('AGENT','AUTH')
	
	IF(@sAgentCodeIn IS NOT NULL)
		BEGIN
		    SET @sAppsStatus = 1
		END

	--Check is first login
	IF NOT EXISTS(SELECT TOP(1) 1 FROM SUNERP.dbo.AgentAppUserLoginDtl aald WHERE aald.DialCode = @pDialCode AND aald.Tel = @pTel AND aald.AppId = @pAppId AND aald.ApiName = 'user_login')
		BEGIN
			SET @sIsFirstLogin = 1
		END
			
	IF NOT EXISTS(SELECT TOP(1) 1 FROM dbo.AgentAppAuthTran aaat
				WHERE 
						aaat.DialCode = @pDialCode
						AND aaat.Tel = @pTel
						AND aaat.ProcessType = 'user_first_login'
						AND aaat.Status = 'C'
						ORDER BY aaat.CrtdDT DESC)
	BEGIN
		SET @sIsFirstLogin = 1
	END

	IF EXISTS(SELECT TOP(1) 1 FROM dbo.AgentAppAuthTran aaat
				WHERE 
						aaat.DialCode = @pDialCode
						AND aaat.Tel = @pTel
						AND aaat.ProcessType = 'user_first_login'
						AND aaat.Status = 'O'
						AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow
						ORDER BY aaat.CrtdDT DESC)
	BEGIN
		SET @sIsFirstLogin = 1
	END

	--Check is register
	IF NOT EXISTS(SELECT TOP(1) 1 FROM SUNERP.dbo.AgentAppUserLoginDtl aald WHERE aald.DialCode = @pDialCode AND aald.Tel = @pTel AND aald.AppId = @pAppId AND aald.ApiName = 'register_agent')
		BEGIN
			SET @sIsRegister = 1
		END

	IF NOT EXISTS(SELECT TOP(1) 1 FROM dbo.AgentAppAuthTran aaat
					WHERE 
						aaat.DialCode = @pDialCode
						AND aaat.Tel = @pTel
						AND aaat.ProcessType = 'register_agent'
						AND aaat.Status = 'C'
						ORDER BY aaat.CrtdDT DESC)
	BEGIN
		SET @sIsRegister = 1
	END

	IF EXISTS(SELECT TOP(1) 1 FROM dbo.AgentAppAuthTran aaat
					WHERE 
						aaat.DialCode = @pDialCode
						AND aaat.Tel = @pTel
						AND aaat.ProcessType = 'register_agent'
						AND aaat.Status = 'O'
						AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow
						ORDER BY aaat.CrtdDT DESC)
	BEGIN
		SET @sIsRegister = 1
	END

	--Check is forget pw
	IF EXISTS(SELECT TOP(1) 1 FROM dbo.AgentAppAuthTran aaat
					WHERE 
						aaat.DialCode = @pDialCode
						AND aaat.Tel = @pTel
						AND aaat.ProcessType = 'forget_password'
						AND aaat.Status = 'O'
						AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow
						ORDER BY aaat.CrtdDT DESC)
		BEGIN
		    SET @sIsForgetPw = 1
		END

	--取得OTP頁面
	IF EXISTS (SELECT TOP(1) 1 FROM dbo.AgentAppAuthTran aaat
				WHERE 
				aaat.DialCode = @pDialCode 
				AND aaat.Tel = @pTel 
				AND aaat.Status = 'O'
				AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow
				ORDER BY aaat.CrtdDT DESC)
		BEGIN
			-- 取出OTP 在時間內代表OTP有效
			SELECT @sRequestId = aaat.RowID FROM dbo.AgentAppAuthTran aaat
			WHERE aaat.DialCode = @pDialCode
					AND aaat.Tel = @pTel 
					AND aaat.Status = 'O' --有效
					AND DATEADD(SECOND, @sInvalidSecond , aaat.CrtdDT ) > @sNow
		END
	ELSE
		BEGIN
		  -- 沒有到OTP頁面
		  SET @sRequestId = 0
		END

	-----Return teable----
	SELECT @sAppsStatus AS AppsStatus,
			@sIsFirstLogin AS IsFirstLogin,
			@sIsRegister AS IsRegister,
			@sIsForgetPw AS IsForgetPw,
			@sRequestId AS  RequestId

	
END
GO
