SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetLoginTelStatus]
(
/*
	SunFinance Apps API
	1.1 Get Login Tel Status 獲取登錄電話的狀態

	--EXEC [apiGet].[Finance_GetLoginTelStatus] @pAppsId = 'd1886858f3f94b44885476e84924d11509382f14',
	--										 @pDialCode = '853',
	--										 @pTel = '62880000'
*/
	@pAppsId VARCHAR(80),
    @pDialCode VARCHAR(5),
	@pTel VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAppsStatus			VARCHAR(1) = 'T',
			@sIsFirstLogin			VARCHAR(1) = 'Y',
			@sNeedSpecialOTP		VARCHAR(1) = 'N',
			@sIsResetPW				VARCHAR(1) = 'N',
			@sIsTempPW				VARCHAR(1) = 'N',
			@sSysStatus				VARCHAR(1) = '',
			@sTargetAgentCodeIn		VARCHAR(14),
			@sAgentCodeIn			VARCHAR(14),
			@sTempRequestId			BIGINT = 0,
			@sRequestId				BIGINT = 0;
	DECLARE @vRtn TABLE (
		AppsStatus			VARCHAR(1) NOT NULL,
		IsFirstLogin		VARCHAR(1) NOT NULL,
		NeedSpecialOTP		VARCHAR(1) NOT NULL,
		IsResetPW			VARCHAR(1) NOT NULL,
		IsTempPW			VARCHAR(1) NOT NULL,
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
	SELECT ma.wAgentCodeIn
	FROM Rollsmary.dbo.eUsrSMSTel eust
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
		eust.wDialCode = @pDialCode AND
		eust.wTel = @pTel AND
		eust.wType IN ('AGENT','AUTH') AND
		ma.wStatus = 'A' AND
		ma.wType IN ('AGENT','AUTH') AND
		eust.wStatus <>'T'

	IF EXISTS(SELECT 1 FROM @vAgentList)
	BEGIN
		SELECT 
			@sSysStatus = SysStatus
		FROM dbo.FinanceAppsLoginInfo ali 
		INNER JOIN @vAgentList val ON val.AgentCodeIn = ali.AgentCodeIn
		WHERE ali.DialCode = @pDialCode AND
			ali.Tel = @pTel AND
			ali.IsActive = 'Y'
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
			  FROM dbo.FinanceAppsLoginInfoDtl alid
			  WHERE alid.AppsId = @pAppsId AND
					alid.DialCode = @pDialCode AND
					alid.Tel = @pTel AND
					alid.LoginStatus = 'SUCCESS') AND @sAppsStatus = 'A'
	BEGIN
		SET @sIsFirstLogin = 'N'
	END
	
	---------- NeedSpecialOTP ----------
	SET @sNeedSpecialOTP = ISNULL((SELECT TOP 1 fali.NeedSpecialOTP 
									FROM dbo.FinanceAppsLoginInfo fali 
									WHERE fali.Tel = @pTel AND fali.DialCode = @pDialCode AND fali.IsActive = 'Y'),'N')
	
	---------- IsResetPW ----------
	SELECT TOP (1) @sAgentCodeIn = AgentCodeIn, @sTempRequestId = RowID FROM SUNERP.dbo.FinanceAppsApiAuthTran aaat WHERE aaat.RecType = 'SFAPPS' AND aaat.ProcessType = 'BO_RESET_AGENT_PW' AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.RecStatus = 'O'
	IF @@ROWCOUNT = 0 BEGIN
		SET @sIsResetPW = 'N'
		SET @sTargetAgentCodeIn = ''
		SET @sRequestId = 0
	END
	ELSE BEGIN
		SET @sIsResetPW = 'Y'
		SET @sTargetAgentCodeIn = @sAgentCodeIn
		SET @sRequestId = @sTempRequestId
	END

	---------- IsTempPW ----------
	SELECT TOP (1) @sAgentCodeIn = AgentCodeIn FROM SUNERP.dbo.FinanceAppsApiAuthTran aaat WHERE aaat.RecType = 'SFAPPS' AND aaat.ProcessType = 'BO_TEMP_AGENT_PW' AND aaat.DialCode = @pDialCode AND aaat.Tel = @pTel AND aaat.RecStatus = 'O'
	IF @@ROWCOUNT = 0 BEGIN
		SET @sIsTempPW = 'N'
		SET @sTargetAgentCodeIn = CASE WHEN @sTargetAgentCodeIn <> '' THEN @sTargetAgentCodeIn ELSE '' END
		SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE 0 END
	END
	ELSE BEGIN
		SET @sIsTempPW = 'Y'
		SET @sTargetAgentCodeIn = CASE WHEN @sTargetAgentCodeIn <> '' THEN @sTargetAgentCodeIn ELSE @sAgentCodeIn END
		SET @sRequestId = CASE WHEN @sRequestId > 0 THEN @sRequestId ELSE @sTempRequestId END
	END

	INSERT INTO @vRtn
	(
		AppsStatus,
		IsFirstLogin,
		NeedSpecialOTP,
		IsResetPW,
		IsTempPW,
		TargetAgentCodeIn,
		RequestId,
		SysStatus
	)
	VALUES(@sAppsStatus, @sIsFirstLogin, @sNeedSpecialOTP, @sIsResetPW, @sIsTempPW, @sTargetAgentCodeIn, @sRequestId, @sSysStatus)

	SELECT *
	FROM @vRtn vr
	
END





GO
