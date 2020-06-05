SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIntroduceFollowStaffTemplateType] 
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
 
		用途：用於判斷是否需要發 介紹助理的SMS 
 
		exec [spq].[GetSMSIntroduceFollowStaffTemplateType] '1000010180' 
	*/ 
	@pAgentCodeIn AS VARCHAR(14) 
) 
AS 
BEGIN 
	SET NOCOUNT ON; 
 
	DECLARE @sTemplateType VARCHAR(50) = '', --發送介紹代理的模板類型 
			@sIsNeedSend VARCHAR(1) = 'N', --判斷滿不滿足發送 介紹代理的條件 
			@sAgentLevel INT, --層次 
			@sAgentType VARCHAR(20), --戶口身份 
			@sIsExistMDFollow CHAR(1) = 'N', --是否有MD主跟進人，wDept = 'DEVELOP' 
			@sIsExistVIPFollow CHAR(1) = 'N', --是否有VIP主跟進人，wDept = 'HOUSEKEEPER' 
			@sUpLvl3AgentCodeIn VARCHAR(14), --上線第3層戶口
			@sUpLvl3AgentType VARCHAR(20) --上線第3層戶口身份 
 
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
		SET @sIsExistMDFollow = 'Y' 
	END 
 
	IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wDept = 'HOUSEKEEPER') 
	BEGIN 
		SET @sIsExistVIPFollow = 'Y' 
	END 
 
	SELECT @sAgentLevel = wAgentLevel 
	FROM dbo.mAgent 
	WHERE wAgentCodeIn = @pAgentCodeIn 
 
	IF (@sIsExistMDFollow = 'Y' OR @sIsExistVIPFollow = 'Y') --有跟進人才有可能發 
	BEGIN 
		IF @sAgentLevel = 3 
		BEGIN 
			SELECT @sAgentType = wAgentType 
			FROM dbo.fnGetAgentIdentity(@pAgentCodeIn) 
 
			IF (@sAgentType = 'AGENT' AND @sIsExistMDFollow = 'Y' AND @sIsExistVIPFollow = 'Y') --代理  新開戶代理(上線第三層) 需要MD及VIP都跟進 
			BEGIN 
				SET @sTemplateType = 'SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3' 
				SET @sIsNeedSend = 'Y' 
			END  
			ELSE IF(@sAgentType = 'GAMBLERS' AND @sIsExistMDFollow = 'Y') --新開戶直對公司玩家(上線第三層) 只是 MD跟進 
			BEGIN 
				SET @sTemplateType = 'SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3' 
				SET @sIsNeedSend = 'Y' 	 
			END 
		END 
		ELSE IF @sAgentLevel BETWEEN 4 AND 9 --新開戶代理及股東下線（4-9層）只是VIP跟進 
		BEGIN 
			IF(@sIsExistVIPFollow = 'Y') 
			BEGIN
				SELECT @sUpLvl3AgentCodeIn = wLvlAgentCodeIn
				FROM dbo.mAgentLevel
				WHERE wAgentCodeIn = @pAgentCodeIn AND
					  wExpireYearMth = '' AND
					  wAgentLevel = 3

				SELECT @sUpLvl3AgentType = wAgentType 
				FROM dbo.fnGetAgentIdentity(@sUpLvl3AgentCodeIn) 

				IF(@sUpLvl3AgentType <> 'GAMBLERS') --上線第3層為玩家的時候不發
				BEGIN
					SET @sTemplateType = 'SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9' 
					SET @sIsNeedSend = 'Y' 	 
				END
			END 
		END 
	END 
 
	SELECT @sTemplateType AS wTemplateType, @sIsNeedSend  AS wIsNeedSend 
END   
GO
