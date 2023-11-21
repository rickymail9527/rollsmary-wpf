SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFinanceAppsAgentTelLock]
(
/*
	OP#40958,R#5724,[UI] UnLock IVR & Account V2
	
	版面: Agent Summary > Get Agent Tel Lock Status 獲取戶口電話鎖定狀態

	EXEC [spq].[GetFinanceAppsAgentTelLock]  '1000010856' , 'ALL'
	EXEC [spq].[GetFinanceAppsAgentTelLock]  '1000010856' , 'ACCOUNT_LOCK'
	EXEC [spq].[GetFinanceAppsAgentTelLock]  '1000010856' , 'IVR_LOCK'

*/
	@pAgentCodeIn		VARCHAR(14),

	@pType				NVARCHAR(14) = '' , --ALL/ACCOUNT_LOCK/IVR_LOCK/OTP_LOCK/OTP_RESET_LOCK

	@pPageNum			INT = 1,
	@pPageSize		    INT = 50
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sNow				    DATETIME2 = dbo.fnUTC8Now(),
			@sFailLockTime          INT = 10, --一次性密碼在設定的時間(分鐘)範圍內由於多次輸錯密碼，會暫時停止交易/密碼核實
			@sResetLockTime         INT = 1440,
			@sIVRFailFristLockTime  INT = 60,   --IVR密碼連續錯誤輸入3次後, 鎖住的時間(分鐘)
		    @sIVRFailSecondLockTime INT = 120, --IVR密碼連續錯誤輸入6次後, 鎖住的時間(分鐘)
		    @sIVRFailOtherLockTime  INT = 1440 --IVR密碼連續錯誤輸入6次以上及為3的倍數後, 鎖住的時間(分鐘)
	--SELECT 
	--CONVERT(VARCHAR(50), '44668822') AS Tel,
	--CONVERT(VARCHAR(50), '853') AS DialCode,
	--CONVERT(NVARCHAR(30), '+85344668822') AS TelStr, --OP#41838
	--CONVERT(VARCHAR(20), 'MACAU') AS AppType, --OP#41838, add AppType
	--CONVERT(VARCHAR(14), '1000049257') AS AgentCodeIn,
	--CONVERT(VARCHAR(10), 'MDBOSS') AS wAuthIdentity, --OP#41838
	--CONVERT(NVARCHAR(50), N'001組 9999') AS wAgentCode,
	--CONVERT(NVARCHAR(50), N'(AA) 001組 9999') AS wAgentCode_Display,
	--CONVERT(NVARCHAR(50), 'AA9999') AS wAgentCode_Old,
	--CONVERT(NVARCHAR(50), '0019999') AS wAgentCode_Src,
	--CONVERT(NVARCHAR(50), N'陳姓口') AS wCName,
	--CONVERT(NVARCHAR(50), 'AUTH') AS wType,
	--CONVERT(NVARCHAR(50), '1000031235') AS wUpLvlAgentCodeIn,
	--CONVERT(VARCHAR(50), 'LOGIN') AS ProcessType,
	--CONVERT(VARCHAR(50), 'ACCOUNT_LOCK') AS ProcessID,
	--@sNow AS StartDateTime,
	--CONVERT(INT, '1') AS wRecordCount
	--RETURN
	--DBML
	IF 1 = 0 BEGIN
		SELECT 
			CONVERT(VARCHAR(50), '') AS Tel,
			CONVERT(VARCHAR(50), '') AS DialCode,
			CONVERT(NVARCHAR(30), '') AS TelStr, --OP#41838
			CONVERT(VARCHAR(20), '') AS AppType, --OP#41838, add AppType
			CONVERT(VARCHAR(14), '') AS AgentCodeIn,
			CONVERT(VARCHAR(10), '') AS wAuthIdentity, --OP#41838
			CONVERT(NVARCHAR(50), '') AS wAgentCode,
			CONVERT(NVARCHAR(50), '') AS wAgentCode_Display,
			CONVERT(NVARCHAR(50), '') AS wAgentCode_Old,
			CONVERT(NVARCHAR(50), '') AS wAgentCode_Src,
			CONVERT(NVARCHAR(50), '') AS wCName,
			CONVERT(NVARCHAR(50), '') AS wType,
			CONVERT(NVARCHAR(50), '') AS wUpLvlAgentCodeIn,
			CONVERT(VARCHAR(50), '') AS ProcessType,
			CONVERT(VARCHAR(50), '') AS ProcessID,
			@sNow AS StartDateTime,
			CONVERT(INT, '') AS wRecordCount
	END

	SELECT @sFailLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_FAIL_LOCK_TIME'
	SELECT @sResetLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'ONE_TIME_PWD_CONTINUE_RESET_LOCK_TIME'
	SELECT @sIVRFailFristLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_FIRST_LOCK_TIME' 
	SELECT @sIVRFailSecondLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_SECOND_LOCK_TIME'
	SELECT @sIVRFailOtherLockTime = ISNULL(CAST(ItemValue AS INT),0) FROM dbo.SysTable WHERE ItemCode = 'IVR_PWD_CONTINUE_FAIL_OTHER_LOCK_TIME'

	DECLARE @sAgentTable TABLE (
		[wAgentCodeIn]  VARCHAR(14)
	)


	INSERT INTO @sAgentTable
	(
	    wAgentCodeIn
	)
	SELECT ma.wAgentCodeIn 
	FROM RollsMary.dbo.mAgent ma
	WHERE (ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType ='AUTH') 
		OR (ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType ='AGENT')

	;WITH ctePreData AS 
	(
		-- select last active record of each kind of lock
		SELECT otpl.Tel, otpl.DialCode, otpl.TelStr, otpl.AppType, otpl.AgentCodeIn, otpl.wAuthIdentity, otpl.wAgentCode, otpl.wAgentCode_Display, otpl.wAgentCode_Old, otpl.wAgentCode_Src, otpl.wCName, otpl.wType, otpl.wUpLvlAgentCodeIn, otpl.ProcessType, otpl.ProcessID, otpl.StartDateTime FROM (
			SELECT
				aat.Tel,
				aat.DialCode,
				('+' + aat.Tel + aat.DialCode ) AS TelStr,--OP#41838
				aat.AppType, --OP#41838, add AppType
				aat.AgentCodeIn,
				ma.wAuthIdentity, --OP#41838
				ma.wAgentCode,
				ma.wAgentCode_Display,
				ma.wAgentCode_Old,
				ma.wAgentCode_Src,
				ma.wCName,
				ma.wType,
				ma.wUpLvlAgentCodeIn,
				aat.RowID,
				aat.ProcessType,  
				CASE WHEN aatd.ProcessID LIKE 'IVR_LOCK%' THEN 'IVR_LOCK' ELSE aatd.ProcessID END AS ProcessID,
				aatd.StartDateTime,
				ROW_NUMBER() OVER (
					PARTITION BY CASE WHEN aatd.ProcessID LIKE 'IVR_LOCK%' THEN 'IVR_LOCK' ELSE aatd.ProcessID END
					ORDER BY aatd.StartDateTime DESC
				) AS rn
			FROM @sAgentTable agt
			INNER JOIN [dbo].[FinanceAppsApiAuthTran] aat ON aat.AgentCodeIn = agt.wAgentCodeIn
			INNER JOIN [dbo].[FinanceAppsApiAuthTranDtl] aatd ON aatd.RefRowID = aat.RowID AND aat.RecStatus <> 'C'
			LEFT JOIN [dbo].[FinanceAppsApiAuthTranDtl] unlockinfo ON unlockinfo.RefRowID = aat.RowID AND unlockinfo.StartDateTime >= aatd.StartDateTime AND 'FREE_'+aatd.ProcessID LIKE unlockinfo.ProcessID+'%'
			LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = aat.AgentCodeIn
			WHERE aatd.ProcessID LIKE '%LOCK%' AND aatd.ProcessID NOT LIKE 'FREE_%_LOCK' AND 
				  unlockinfo.StartDateTime IS NULL AND (
					  (aatd.StartDateTime >= DATEADD(MINUTE, @sFailLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_LOCK') OR
					  (aatd.StartDateTime >= DATEADD(MINUTE, @sResetLockTime * -1, @sNow) AND aatd.ProcessID = 'OTP_RESET_LOCK') OR
					  (aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailFristLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_3') OR
					  (aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailSecondLockTime * -1, @sNow) AND aatd.ProcessID = 'IVR_LOCK_6') OR
					  (aatd.StartDateTime >= DATEADD(MINUTE, @sIVRFailOtherLockTime * -1, @sNow) AND aatd.ProcessID LIKE 'IVR_LOCK_%' AND aatd.ProcessID NOT IN ('IVR_LOCK_3', 'IVR_LOCK_6'))
				  )
		) otpl 
		UNION ALL
		SELECT 
			als.Tel,
			als.DialCode,
			('+' + aat.Tel + aat.DialCode ) AS TelStr,--OP#41838
			als.AppType, --OP#41838, add AppType
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wAuthIdentity, --OP#41838
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			ma.wAgentCode_Src,
			ma.wCName,
			ma.wType,
			ma.wUpLvlAgentCodeIn,
			'LOGIN' AS ProcessType, 
			'ACCOUNT_LOCK' AS ProcessID,
			als.AppsLastLock AS StartDateTime
		FROM @sAgentTable agt
		INNER JOIN [dbo].[FinanceAppsApiAuthTran] aat ON aat.AgentCodeIn = agt.wAgentCodeIn
		INNER JOIN [dbo].FinAppLoginStatus als ON als.AppType = aat.AppType AND als.DialCode = aat.DialCode AND als.Tel = aat.Tel  --OP#41838, use FinAppLoginStatus replace FinanceAppsLoginStatus
		LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = agt.wAgentCodeIn
		WHERE   (als.AppsLastLock >= als.AppsLastFreeLock OR als.AppsLastFreeLock IS NULL) AND (
				  (als.AppsLastLock >= DATEADD(MINUTE, -15, @sNow) AND als.AppsLastLockContinueFailCnt = 5) OR  --鎖15分鐘，
				  (als.AppsLastLock >= DATEADD(MINUTE, -30, @sNow) AND als.AppsLastLockContinueFailCnt = 8) OR  --鎖30分鐘，
				  (als.AppsLastLock >= DATEADD(MINUTE, -45, @sNow) AND als.AppsLastLockContinueFailCnt = 10) OR --鎖45分鐘，
				  (als.AppsLastLock >= DATEADD(MINUTE, -60, @sNow) AND als.AppsLastLockContinueFailCnt = 11) OR 
				  (als.AppsLastLock >= DATEADD(YEAR, -999, @sNow) AND als.AppsLastLockContinueFailCnt = 12)
			  )
	) , cteData AS (
		SELECT * FROM ctePreData cpd WHERE cpd.ProcessID = @pType OR @pType = 'ALL'
	), cteCnt AS
    (
	   SELECT COUNT(*) AS wRecordCount FROM cteData cd
    )
	SELECT * 
	FROM cteData cd, cteCnt cc
	ORDER BY StartDateTime DESC 
		OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY

END
GO
