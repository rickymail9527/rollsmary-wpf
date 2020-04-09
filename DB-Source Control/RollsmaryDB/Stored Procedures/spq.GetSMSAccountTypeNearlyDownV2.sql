SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAccountTypeNearlyDownV2] 
( 
	/* 
		版面：R#45597,OP#16177 新開戶及新會籍SMS,代理即將降級訊息 
 
		用途：獲取SMS的內容 
 
		exec [spq].[GetSMSAccountTypeNearlyDownV2] 2 
	*/ 
	@pAgentAccountTypeTranV2Rid BIGINT 
) 
AS 
BEGIN 
	SET NOCOUNT ON; 
 
	DECLARE @sAgentCodeIn VARCHAR(14), 
			@sNow DATETIME2 = dbo.fnUTC8Now(), 
			@sCurPeriod	VARCHAR(6), 
			@sActionDt DATETIME2, 
			@sActionDt_Hour INT = 12, --默認是12點發送，可以在mSysTable裡面wItemCode = 'SMS_ACCOUNTTYPENEARLYDOWN_V2_ACTIONDT' 設置 
			@sMDFollowStaffCName NVARCHAR(30), 
			@sMDFollowStaffTel VARCHAR(20), 
			@sNextRolling NUMERIC(22, 4), 
			@sRolling NUMERIC(22, 4), 
			@sAccountTypeTo NVARCHAR(30) 
 
	SET @sCurPeriod = FORMAT(@sNow, 'yyyyMM'); 
 
	SELECT @sActionDt_Hour = CONVERT(INT,wValue) 
	FROM dbo.mSysTable 
	WHERE wItemCode = 'SMS_ACCOUNTTYPENEARLYDOWN_V2_ACTIONDT' 
 
	SET @sActionDt = DATEADD(HOUR,@sActionDt_Hour,CONVERT(DATETIME2,CONVERT(DATE,@sNow))) --每天12點發送 
 
	--分成兩次select,一次select太多table會影響效率 
	SELECT @sAgentCodeIn = aattv.wAgentCodeIn, @sAccountTypeTo = aattv.wAccountTypeTo 
	FROM dbo.eAgentAccountTypeTranV2 aattv 
	WHERE aattv.RowID = @pAgentAccountTypeTranV2Rid; 
 
	SELECT @sMDFollowStaffCName = mu.wCName, @sMDFollowStaffTel = mu.wPrivateTel 
	FROM dbo.mAgentFollow mf 
	INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID 
	INNER JOIN dbo.mUsr mu ON mu.RowID = mfd.wUsrRid 
	WHERE mf.wAgentCodeIn = @sAgentCodeIn AND 
			mf.wStatus = 'A' AND 
			mfd.wStatus = 'A' AND 
			mfd.wIsMainInCharge = 'Y' AND 
			mfd.wYearMth = '' AND 
			mf.wYearMth = '' AND 
			mu.wDept = 'DEVELOP' 
 
	SELECT @sNextRolling = IIF(@sAccountTypeTo = 'A03',500000000,100000000) --這個sp只有上一個月上級的只有卓越（A02）和至尊(A03) 
 
	SELECT @sRolling = SUM(ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0)) 
	FROM dbo.mAgentLevel mal 
	LEFT JOIN dbo.mAgentBalRollingMonth mabrm ON mabrm.wAgentCodeIn = mal.wAgentCodeIn AND mabrm.wYearMth = @sCurPeriod 
	WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND 
		  (mal.wEffectYearMth <= @sCurPeriod AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sCurPeriod)) 
 
	SELECT  aattv.wAgentCodeIn, ma.wAgentCode, ma.wAgentCode_Old, ma.wCName AS wAgentCName, ma.wSex,  
			@sNow AS wToday, @sRolling AS wRolling, (@sNextRolling - @sRolling) AS wRollingLeft, 
			aattv.wAccountTypeFm, aattv.wAccountTypeTo, aattv.wStatus, lu.wTitle AS wAccountTypeName,  
			@sMDFollowStaffCName AS wMDFollowStaffCName, @sMDFollowStaffTel AS wMDFollowStaffTel, 
			@sActionDt AS wActionDt 
    FROM    dbo.eAgentAccountTypeTranV2 aattv 
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = aattv.wAgentCodeIn 
	LEFT JOIN dbo.mLookUp lu ON lu.wType = 'AGENT_ACCT_TYPE' AND lu.wCode = aattv.wAccountTypeTo 
    WHERE   aattv.RowID = @pAgentAccountTypeTranV2Rid 
END
GO
