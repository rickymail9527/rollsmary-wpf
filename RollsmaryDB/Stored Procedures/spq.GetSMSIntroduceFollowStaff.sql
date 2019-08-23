SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIntroduceFollowStaff]
(
	/*
		版面：1.市場部-->代理跟進管理 加 主跟進人
			  2.市場部-->員工跟進代理管理 加戶口，並且是主跟進人
			  3.戶口列表-->戶口popup的狀態從 不活躍變為有效的時候
			  4.轉碼-->賬房轉碼，戶口第一次入場轉碼的時候如果沒有人跟進的話，會判斷當值員工中跟進人數最少的同事跟進，如果是主跟進人的話需要發
			  5.市場部-->MD戶口批量管理-->匯入保存

		發送條件：新開戶代理(上線第三層) 需要是  代理 並且有 MD及VIP主跟進人
				  新開戶代理及股東下線（4-9層） 需要有 VIP 主跟進人
				  新開戶直對公司玩家(上線第三層) 需要是 玩家 並且有 MD主跟進人

		用途：獲取SMS的內容

		exec [spq].[GetSMSIntroduceFollowStaff] '1000010180'
	*/
	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sMDFollowStaffRid BIGINT, --MD主跟進人 wDept = 'DEVELOP'
			@sMDFollowStaffCName NVARCHAR(30),
			@sMDFollowStaffTel VARCHAR(20),
			@sVIPFollowStaffRid BIGINT, --VIP主跟進人 wDept = 'HOUSEKEEPER'
			@sVIPFollowStaffCName NVARCHAR(30),
			@sVIPFollowStaffTel VARCHAR(20)

	DECLARE @sAgentFollowTemp TABLE(
		wUsrRid BIGINT,
		wDept VARCHAR(15)
	)

	INSERT INTO @sAgentFollowTemp(wUsrRid,wDept)
	SELECT mu.RowID, mu.wDept
	FROM dbo.mAgentFollow mf
	INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID
	INNER JOIN dbo.mUsr mu ON mu.RowID = mfd.wUsrRid
	WHERE mf.wAgentCodeIn = @pAgentCodeIn AND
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
	END

	IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wDept = 'HOUSEKEEPER')
	BEGIN
		SELECT @sVIPFollowStaffRid = aft.wUsrRid, @sVIPFollowStaffCName = mu.wCName, @sVIPFollowStaffTel = mu.wPrivateTel
		FROM @sAgentFollowTemp aft
		INNER JOIN dbo.mUsr mu ON mu.RowID = aft.wUsrRid
		WHERE aft.wDept = 'HOUSEKEEPER'
	END

	SELECT wAgentCodeIn, wCName AS wAgentCName, wAgentCode, wAgentCode_Old, wSex, 
		   @sMDFollowStaffRid AS wMDFollowStaffRid, @sMDFollowStaffCName AS wMDFollowStaffCName, @sMDFollowStaffTel AS wMDFollowStaffTel, 
		   @sVIPFollowStaffRid AS wVIPFollowStaffRid, @sVIPFollowStaffCName AS wVIPFollowStaffCName, @sVIPFollowStaffTel AS wVIPFollowStaffTel
		   ,CASE WHEN wAccountType = 'G01' OR wAccountType = 'G02' OR wAccountType = 'G03' THEN 'Infinity'   --OP#25439,尊悦/尊盈/尊皇卡 Infinity/Premier/Royal
		         WHEN wAccountType = 'A01' OR wAccountType = 'A02' OR wAccountType = 'A03' THEN 'Premier' 
				 WHEN wAccountType = 'S01' OR wAccountType = 'S02' THEN 'Royal'  
				 ELSE '' END AS wCardTypeName   
	FROM dbo.mAgent
	WHERE wAgentCodeIn = @pAgentCodeIn
END
GO
