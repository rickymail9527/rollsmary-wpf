SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenIntroduceFollowStaffSMS](
	/*
		版面：1.市場部-->代理跟進管理 加 主跟進人
			  2.市場部-->員工跟進代理管理 加戶口，並且是主跟進人
			  3.戶口列表-->戶口popup的狀態從 不活躍變為有效的時候
			  4.轉碼-->賬房轉碼，戶口第一次入場轉碼的時候如果沒有人跟進的話，會判斷當值員工中跟進人數最少的同事跟進，如果是主跟進人的話需要發
			  5.市場部-->MD戶口批量管理-->匯入保存

		發送條件：新開戶代理(上線第三層) 需要是  代理 並且有 MD及VIP主跟進人
				  新開戶代理及股東下線（4-9層） 需要有 VIP 主跟進人
				  新開戶直對公司玩家(上線第三層) 需要是 玩家 並且有 MD主跟進人

		DECLARE @pXML XML, @pErrCode INT,@pErrMsg NVARCHAR(200);
		SET @pXML = CONVERT(XML,N'<DataSet>
		<Record wAgentCodeIn="1000010180"/>
		<Record wAgentCodeIn="1000010181"/>
		</DataSet>');

		EXEC [spa].[GenIntroduceFollowStaffSMS] @pXML, @pErrCode OUTPUT, @pErrMsg OUTPUT

		版面:獲取介紹助理插入數據到eQueProcs,再發給對應的戶口（2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分）
	*/
	@pXML XML,
	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle	INT,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sQueProcsXML XML,
			@sAgentCodeIn VARCHAR(14),
			@sTemplateType VARCHAR(50) = '', --發送介紹代理的模板類型
			@sIsNeedSend VARCHAR(1) = 'N', --判斷滿不滿足發送 介紹代理的條件
			@sAgentLevel INT, --層次
			@sAgentIdentity VARCHAR(20), --戶口身份
			@sIsExistMDFollow CHAR(1) = 'N', --是否有MD主跟進人，wDept = 'DEVELOP'
			@sIsExistVIPFollow CHAR(1) = 'N', --是否有VIP主跟進人，wDept = 'HOUSEKEEPER'
			@sUpLvl3AgentCodeIn VARCHAR(14) = '', --上線第3層
			@sUpLvl3AgentIdentity VARCHAR(20), --上線第3層戶口身份
			@sCurPeriod	VARCHAR(6) = FORMAT(dbo.fnUTC8Now(), 'yyyyMM');

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	SELECT  *
    INTO    #sDs_AgentList
    FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn VARCHAR(14)
	);

	DECLARE @sAgentFollowTemp TABLE(
		wRowNum INT,
		wAgentCodeIn VARCHAR(14),
		wAgentLevel INT,
		wIsExistMDFollow CHAR(1),
		wIsExistVIPFollow CHAR(1),
		wTemplateType VARCHAR(50),
		wIsNeedSend CHAR(1)
	)

	IF EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SMS_INTRODUCE_FOLLOWSTAFF' AND wValue = 'Y')
	BEGIN
		INSERT INTO @sAgentFollowTemp(wRowNum,wAgentCodeIn,wAgentLevel,wIsExistMDFollow,wIsExistVIPFollow)
		SELECT ROW_NUMBER() OVER (ORDER BY dsal.wAgentCodeIn), dsal.wAgentCodeIn, ma.wAgentLevel, 
			   IIF(SUM(IIF(mu.wDept = 'DEVELOP',1,0)) > 0,'Y','N'),IIF(SUM(IIF(mu.wDept = 'HOUSEKEEPER',1,0)) > 0,'Y','N')
		FROM #sDs_AgentList dsal
		INNER JOIN dbo.mAgentFollow mf WITH(NOLOCK) ON mf.wAgentCodeIn = dsal.wAgentCodeIn
		INNER JOIN dbo.mAgentFollowDtl mfd WITH(NOLOCK) ON mfd.wAgentFollowRid = mf.RowID
		INNER JOIN dbo.mUsr mu ON mu.RowID = mfd.wUsrRid
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = dsal.wAgentCodeIn
		WHERE mf.wStatus = 'A' AND
			  mfd.wStatus = 'A' AND
			  mfd.wIsMainInCharge = 'Y' AND
			  mfd.wYearMth = '' AND
			  mf.wYearMth = '' AND
			  mu.wDept IN ('DEVELOP','HOUSEKEEPER')
		GROUP BY dsal.wAgentCodeIn, ma.wAgentLevel

		SELECT @sRecCount = COUNT(1) FROM @sAgentFollowTemp;
		SET @sRuningIndex  = 1;
		WHILE(@sRuningIndex <= @sRecCount)
		BEGIN
			SET @sTemplateType = ''
			SET @sIsNeedSend = 'N'
			SET @sAgentIdentity = ''
			SET @sUpLvl3AgentCodeIn = ''
			SET @sUpLvl3AgentIdentity = ''

			SELECT @sAgentCodeIn = wAgentCodeIn, @sAgentLevel = wAgentLevel, @sIsExistMDFollow = wIsExistMDFollow, @sIsExistVIPFollow = wIsExistVIPFollow
			FROM @sAgentFollowTemp
			WHERE wRowNum = @sRuningIndex

			IF (@sIsExistMDFollow = 'Y' OR @sIsExistVIPFollow = 'Y') --有跟進人才有可能發
			BEGIN
				IF @sAgentLevel = 3
				BEGIN
					SELECT @sAgentIdentity = wAgentIdentity
					FROM dbo.fnGetAgentIdentity(@sAgentCodeIn)

					IF (@sAgentIdentity = 'AGENT' AND @sIsExistMDFollow = 'Y' AND @sIsExistVIPFollow = 'Y') --代理  新開戶代理(上線第三層) 需要MD及VIP都跟進
					BEGIN
						SET @sTemplateType = 'SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3'
						SET @sIsNeedSend = 'Y'
					END 
					ELSE IF(@sAgentIdentity = 'GAMBLERS' AND @sIsExistMDFollow = 'Y') --新開戶直對公司玩家(上線第三層) 只是 MD跟進
					BEGIN
						SET @sTemplateType = 'SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3'
						SET @sIsNeedSend = 'Y' 	
					END
				END
				ELSE IF @sAgentLevel BETWEEN 4 AND 9 --新開戶代理及股東下線（4-9層）只是VIP跟進
				BEGIN
					SELECT @sUpLvl3AgentCodeIn = mal.wLvlAgentCodeIn
					FROM dbo.mAgentLevel mal
					WHERE mal.wAgentCodeIn = @sAgentCodeIn AND
						 (mal.wEffectYearMth <= @sCurPeriod AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sCurPeriod)) AND
						 mal.wAgentLevel = 3

					SELECT @sUpLvl3AgentIdentity = wAgentIdentity
					FROM dbo.fnGetAgentIdentity(@sUpLvl3AgentCodeIn)

					IF(@sIsExistVIPFollow = 'Y' AND @sUpLvl3AgentIdentity <> 'GAMBLERS')
					BEGIN
						SET @sTemplateType = 'SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9'
						SET @sIsNeedSend = 'Y' 	 
					END
				END

				UPDATE @sAgentFollowTemp
				SET wTemplateType = @sTemplateType, wIsNeedSend = @sIsNeedSend
				WHERE wRowNum = @sRuningIndex
			END

			SET @sRuningIndex = @sRuningIndex + 1;
		END

		IF EXISTS(SELECT 1 FROM @sAgentFollowTemp WHERE wIsNeedSend = 'Y')
		BEGIN
			SELECT @sQueProcsXML = (SELECT aft.wAgentCodeIn, aft.wTemplateType
							FROM @sAgentFollowTemp aft
							WHERE aft.wIsNeedSend = 'Y'
							FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[SetQueProcs] 'INTRODUCEFOLLOWSTAFFSMS', @sQueProcsXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
		END
	END

	IF OBJECT_ID('tempdb..#sDs_AgentList') IS NOT NULL 
		DROP TABLE #sDs_AgentList
END 
GO
