SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAccountTypeUpV2] 
( 
	/* 
		版面：R#45597,OP#16177 新開戶及新會籍SMS,代理升級訊息 
 
		用途：獲取SMS的內容 
 
		exec [spq].[GetSMSAccountTypeUpV2] 1 
	*/ 
	@pAgentAccountTypeTranV2Rid BIGINT 
) 
AS 
BEGIN 
	SET NOCOUNT ON; 
 
	DECLARE @sAgentCodeIn VARCHAR(14), 
			@sNow DATETIME2 = dbo.fnUTC8Now(), 
			@sActionDt DATETIME2, 
			@sActionDt_Hour INT = 12, --默認是12點發送，可以在mSysTable裡面wItemCode = 'SMS_ACCOUNTTYPEUP_V2_ACTIONDT' 設置 
			@sIsExistMDFollow CHAR(1) = 'N', --是否有MD主跟進人，wDept = 'DEVELOP' 
			@sMDFollowStaffRid BIGINT, --MD主跟進人 wDept = 'DEVELOP' 
			@sMDFollowStaffCName NVARCHAR(30), 
			@sMDFollowStaffTel VARCHAR(20), 
			@sIsExistVIPFollow CHAR(1) = 'N', --是否有VIP主跟進人，wDept = 'HOUSEKEEPER' 
			@sVIPFollowStaffRid BIGINT, --VIP主跟進人 wDept = 'HOUSEKEEPER' 
			@sVIPFollowStaffCName NVARCHAR(30), 
			@sVIPFollowStaffTel VARCHAR(20) 
 
	DECLARE @sAgentFollowTemp TABLE( 
		wUsrRid BIGINT, 
		wDept VARCHAR(15) 
	) 
 
	SELECT @sActionDt_Hour = CONVERT(INT,wValue) 
	FROM dbo.mSysTable 
	WHERE wItemCode = 'SMS_ACCOUNTTYPEUP_V2_ACTIONDT' 
 
	SET @sActionDt = DATEADD(HOUR,@sActionDt_Hour,CONVERT(DATETIME2,CONVERT(DATE,@sNow))) --每天12點發送 
 
	SELECT @sAgentCodeIn = aattv.wAgentCodeIn 
	FROM dbo.eAgentAccountTypeTranV2 aattv 
	WHERE aattv.RowID = @pAgentAccountTypeTranV2Rid; 
 
	INSERT INTO @sAgentFollowTemp(wUsrRid,wDept) 
	SELECT mu.RowID, mu.wDept 
	FROM dbo.mAgentFollow mf 
	INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID 
	INNER JOIN dbo.mUsr mu ON mu.RowID = mfd.wUsrRid 
	WHERE mf.wAgentCodeIn = @sAgentCodeIn AND 
			mf.wStatus = 'A' AND 
			mfd.wStatus = 'A' AND 
			mfd.wIsMainInCharge = 'Y' AND 
			mfd.wYearMth = '' AND 
			mf.wYearMth = '' AND 
			mu.wDept IN ('DEVELOP','HOUSEKEEPER') 
 
	IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wDept = 'DEVELOP') 
	BEGIN 
		SELECT @sMDFollowStaffRid = aft.wUsrRid, @sMDFollowStaffCName = mu.wCName, @sMDFollowStaffTel = mu.wPrivateTel 
		FROM @sAgentFollowTemp aft 
		INNER JOIN dbo.mUsr mu ON mu.RowID = aft.wUsrRid 
		WHERE aft.wDept = 'DEVELOP' 
 
		SET @sIsExistMDFollow = 'Y' 
	END 
 
	IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wDept = 'HOUSEKEEPER') 
	BEGIN 
		SELECT @sVIPFollowStaffRid = aft.wUsrRid, @sVIPFollowStaffCName = mu.wCName, @sVIPFollowStaffTel = mu.wPrivateTel 
		FROM @sAgentFollowTemp aft 
		INNER JOIN dbo.mUsr mu ON mu.RowID = aft.wUsrRid 
		WHERE aft.wDept = 'HOUSEKEEPER' 
 
		SET @sIsExistVIPFollow = 'Y' 
	END 
 
	SELECT  aattv.wAgentCodeIn, ma.wAgentCode, ma.wAgentCode_Old, ma.wCName AS wAgentCName, ma.wSex,  
		    aattv.wAccountTypeFm, aattv.wAccountTypeTo, aattv.wStatus, lu.wTitle AS wAccountTypeName,  
			@sIsExistMDFollow AS wIsExistMDFollow, @sMDFollowStaffRid AS wMDFollowStaffRid,  
			@sMDFollowStaffCName AS wMDFollowStaffCName, @sMDFollowStaffTel AS wMDFollowStaffTel, 
			@sIsExistVIPFollow AS wIsExistVIPFollow,@sVIPFollowStaffRid AS wVIPFollowStaffRid,  
			@sVIPFollowStaffCName AS wVIPFollowStaffCName, @sVIPFollowStaffTel AS wVIPFollowStaffTel, 
			@sActionDt AS wActionDt 
    FROM    dbo.eAgentAccountTypeTranV2 aattv 
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = aattv.wAgentCodeIn 
	LEFT JOIN dbo.mLookUp lu ON lu.wType = 'AGENT_ACCT_TYPE' AND lu.wCode = aattv.wAccountTypeTo 
    WHERE   aattv.RowID = @pAgentAccountTypeTranV2Rid 
END
GO
