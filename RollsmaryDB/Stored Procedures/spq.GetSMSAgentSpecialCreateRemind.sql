SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentSpecialCreateRemind]
(
	/*
		版面：2018-07-23 OP#20576,會計開戶條件，特批開戶不達標提醒

		用途：獲取SMS的內容

		exec [spq].[GetSMSAgentSpecialCreateRemind] '1000010181','AGENT','30Day'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pRemindAgentType VARCHAR(15), -- 發給戶口或直屬上線 AGENT/UPLVLAGENT
	@pRemindType VARCHAR(15) --30天提醒或者45天提醒 30Day/45Day
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sIsExistMDFollow			CHAR(1) = 'N', --是否有MD主跟進人，wDept = 'DEVELOP' 
			@sIsExistVIPFollow			CHAR(1) = 'N', --是否有VIP主跟進人，wDept = 'HOUSEKEEPER' 
			@sUpLvlIsExistMDFollow		CHAR(1) = 'N', --上線是否有MD主跟進人，wDept = 'DEVELOP' 
			@sUpLvlIsExistVIPFollow		CHAR(1) = 'N', --上線是否有VIP主跟進人，wDept = 'HOUSEKEEPER' 
			@sUpLvlAgentCodeIn			VARCHAR(14) = '', --上線, 外線線組只發給線頭
			@sLineGrp					NVARCHAR(10) --Agent的線組
	
	--Agent和上線的MD和VIP跟進人
	DECLARE @sAgentFollowTemp TABLE( 
		wAgentCodeIn VARCHAR(14),
		wUsrRid BIGINT, 
		wDept VARCHAR(15) 
	)

	DECLARE @sForeignLineGrp TABLE(
		wLineGrp NVARCHAR(10)
	)
	
	IF(ISNULL(@pAgentCodeIn,'') <> '')
	BEGIN
		--判斷是否為外線組
		INSERT INTO @sForeignLineGrp (wLineGrp)
		SELECT DISTINCT wLineGrp
		FROM dbo.mCompanyLineGrp mclg WITH(NOLOCK)
		WHERE mclg.wExpireYearMth = '' AND
			  (mclg.wHaveCounter = 1 OR mclg.wHaveCounter = -1) AND
			  mclg.wLineGrp <> ''

		SELECT @sLineGrp = ma.wLineGrp
		FROM dbo.mAgent ma WITH(NOLOCK)
		WHERE ma.wAgentCodeIn = @pAgentCodeIn

		IF EXISTS(SELECT 1
				  FROM @sForeignLineGrp flg 
				  WHERE flg.wLineGrp = @sLineGrp)
		BEGIN
			--外線線組只發給線頭，即是上線第3層
			SELECT @sUpLvlAgentCodeIn = wLvlAgentCodeIn
			FROM dbo.mAgentLevel
			WHERE wExpireYearMth = '' AND 
				  wAgentCodeIn = @pAgentCodeIn AND
				  wAgentLevel = 3
		END
		ELSE
		BEGIN
			SELECT @sUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
			FROM dbo.mAgent ma WITH (NOLOCK)
			WHERE ma.wAgentCodeIn = @pAgentCodeIn
		END
 
		INSERT INTO @sAgentFollowTemp(mf.wAgentCodeIn,wUsrRid,wDept) 
		SELECT mf.wAgentCodeIn, mu.RowID, md.wCode 
		FROM dbo.mAgentFollow mf WITH (NOLOCK)
		INNER JOIN dbo.mAgentFollowDtl mfd WITH (NOLOCK) ON mfd.wAgentFollowRid = mf.RowID 
		INNER JOIN dbo.mUsr mu WITH (NOLOCK) ON mu.RowID = mfd.wUsrRid 
		INNER JOIN dbo.mDepartment md WITH (NOLOCK) ON md.RowID = mf.wDeptRid
		WHERE mf.wAgentCodeIn IN (@pAgentCodeIn,@sUpLvlAgentCodeIn) AND 
				mf.wStatus = 'A' AND 
				mfd.wStatus = 'A' AND 
				md.wActive = 'A' AND
				--mfd.wIsMainInCharge = 'Y' AND 
				mfd.wYearMth = '' AND 
				mf.wYearMth = '' AND 
				md.wCode IN ('DEVELOP','HOUSEKEEPER') 
 
		IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wAgentCodeIn = @pAgentCodeIn AND wDept = 'DEVELOP') 
		BEGIN 
			SET @sIsExistMDFollow = 'Y' 
		END 
 
		IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wAgentCodeIn = @pAgentCodeIn AND wDept = 'HOUSEKEEPER') 
		BEGIN 
			SET @sIsExistVIPFollow = 'Y' 
		END 

		IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wAgentCodeIn = @sUpLvlAgentCodeIn AND wDept = 'DEVELOP') 
		BEGIN 
			SET @sUpLvlIsExistMDFollow = 'Y' 
		END 

		IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wAgentCodeIn = @sUpLvlAgentCodeIn AND wDept = 'HOUSEKEEPER') 
		BEGIN 
			SET @sUpLvlIsExistVIPFollow = 'Y' 
		END 
	END

	SELECT @pRemindAgentType AS wRemindAgentType, @pRemindType AS wRemindType, mauplvl.wAgentCodeIn AS wUpLvlAgentCodeIn,
		   mauplvl.wCName AS wUpLvlAgentCName, mauplvl.wAgentCode AS wUpLvlAgentCode, mauplvl.wAgentCode_Display AS wUpLvlAgentCode_Display,
		   mauplvl.wAgentCode_Old AS wUpLvlAgentCode_Old, mauplvl.wSex AS wUpLvlSex,@sUpLvlIsExistMDFollow AS wUpLvlIsExistMDFollow,
		   @sUpLvlIsExistVIPFollow AS wUpLvlIsExistVIPFollow, ma.wAgentCodeIn, ma.wCName AS wAgentCName, ma.wAgentCode, ma.wAgentCode_Display, 
		   ma.wAgentCode_Old, ma.wSex, @sIsExistMDFollow AS wIsExistMDFollow, @sIsExistVIPFollow AS wIsExistVIPFollow
	FROM dbo.mAgent ma WITH (NOLOCK)
	LEFT JOIN dbo.mAgent mauplvl WITH (NOLOCK) ON mauplvl.wAgentCodeIn = @sUpLvlAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

END
GO
