SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetAgentTelLock]
(
/*
	版面: 15.14 [BO] Get Agent Tel Lock Status 獲取戶口電話鎖定狀態

	EXEC [apiGet].[FinApp_GetAgentTelLock] @pAgentCodeIn = '1000010856', @pDialCode = '853', @pTel = '66660000'
*/
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode			VARCHAR(5),
	@pTel				VARCHAR(20)
	
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sNow				    DATETIME2 = dbo.fnUTC8Now(),
			@sFailLockTime          INT = 10, --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，會暫時停止交易/密碼核實
			@sResetLockTime         INT = 1440,
			@sIVRFailFristLockTime  INT = 60,  --IVR密碼連續錯誤輸入3次後, 鎖住的時間(分鐘)
		    @sIVRFailSecondLockTime INT = 120, --IVR密碼連續錯誤輸入6次後, 鎖住的時間(分鐘)
		    @sIVRFailOtherLockTime  INT = 1440 --IVR密碼連續錯誤輸入6次以上及為3的倍數後, 鎖住的時間(分鐘)

	--DBML
	IF 1 = 0 BEGIN
		SELECT 
			CONVERT(VARCHAR(50), '') AS ProcessType,
			CONVERT(VARCHAR(50), '') AS ProcessID,
			CONVERT(VARCHAR(20), '') AS AppType,
			@sNow AS StartDateTime
	END

	SELECT @sFailLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME'
	SELECT @sResetLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_RESET_LOCK_TIME'
	SELECT @sIVRFailFristLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_FIRST_LOCK_TIME' 
	SELECT @sIVRFailSecondLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_SECOND_LOCK_TIME'
	SELECT @sIVRFailOtherLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_OTHER_LOCK_TIME'

	-- select last active record of each kind of lock
	SELECT otpl.ProcessType, otpl.ProcessID, otpl.AppType, otpl.StartDateTime FROM (
		SELECT
			aat.RowID,
			aat.ProcessType,  
			aatd.ProcessID,
			aat.AppType,
			aatd.StartDateTime,
			ROW_NUMBER() OVER (
				PARTITION BY CASE WHEN aatd.ProcessID LIKE 'IVR_LOCK%' THEN 'IVR_LOCK' ELSE aatd.ProcessID END
				ORDER BY aatd.StartDateTime DESC
			) AS rn
		FROM [dbo].[FinanceAppsApiAuthTran] aat
		INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID AND aat.RecStatus <> 'C'
		LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND 'FREE_'+aatd.ProcessID LIKE unlockinfo.ProcessID+'%'
		WHERE aat.DialCode = ISNULL(@pDialCode, '') AND
		      aat.Tel = ISNULL(@pTel, '') AND
		      aatd.ProcessID LIKE 'OTP_%LOCK' AND 
			  unlockinfo.StartDateTime IS NULL AND (
				  (aatd.StartDateTime >= DATEADD(MINUTE, @sFailLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_LOCK') OR
				  (aatd.StartDateTime >= DATEADD(MINUTE, @sResetLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_RESET_LOCK')
			  )
	) otpl WHERE rn = 1 
	UNION ALL
	SELECT * FROM (
		SELECT TOP (1)
			aat.ProcessType,  
			CASE WHEN aatd.ProcessID LIKE 'IVR_LOCK%' THEN 'IVR_LOCK' ELSE aatd.ProcessID END AS ProcessID,
			aat.AppType,
			aatd.StartDateTime
		FROM [dbo].[FinanceAppsApiAuthTran] aat
		INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID AND aat.RecStatus <> 'C'
		LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND 'FREE_'+aatd.ProcessID LIKE unlockinfo.ProcessID+'%'
		WHERE (aat.AgentCodeIn = ISNULL(@pAgentCodeIn, '') OR aat.AgentCodeIn = '') AND
				aat.DialCode = ISNULL(@pDialCode, '') AND
				aat.Tel = ISNULL(@pTel, '') AND
				aatd.ProcessID LIKE 'IVR_LOCK%' AND 
				unlockinfo.StartDateTime IS NULL AND (
					(aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailFristLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_3') OR
					(aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailSecondLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_6') OR
					(aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailOtherLockTime * -1, @sNow) AND aatd.ProcessID LIKE 'IVR_LOCK_%' AND aatd.ProcessID NOT IN ('IVR_LOCK_3', 'IVR_LOCK_6'))
				)
		ORDER BY aatd.StartDateTime DESC
	) ivrl
	UNION ALL
	SELECT 
		'LOGIN' AS ProcessType, 
		'ACCOUNT_LOCK' AS ProcessID,
		als.AppType AS AppType,
		als.AppsLastLock AS StartDateTime
	FROM [dbo].[FinAppLoginStatus] als
	WHERE als.DialCode = ISNULL(@pDialCode, '') AND
		  als.Tel = ISNULL(@pTel, '') AND
		  --als.AgentCodeIn = '' AND
	      (als.AppsLastLock >= als.AppsLastFreeLock OR als.AppsLastFreeLock IS NULL) AND (
		      (als.AppsLastLock >= DATEADD(MINUTE, -15, @sNow) AND als.AppsLastLockContinueFailCnt = 5) OR  --鎖15分鐘，
		      (als.AppsLastLock >= DATEADD(MINUTE, -30, @sNow) AND als.AppsLastLockContinueFailCnt = 8) OR  --鎖30分鐘，
		      (als.AppsLastLock >= DATEADD(MINUTE, -45, @sNow) AND als.AppsLastLockContinueFailCnt = 10) OR --鎖45分鐘，
		      (als.AppsLastLock >= DATEADD(MINUTE, -60, @sNow) AND als.AppsLastLockContinueFailCnt = 11) OR 
		      (als.AppsLastLock >= DATEADD(YEAR, -999, @sNow) AND als.AppsLastLockContinueFailCnt = 12)
	      )

END
GO
