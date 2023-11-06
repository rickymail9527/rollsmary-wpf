SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileCheckInSMSSet]
(
   /*
	  版面：sms 獲取下線接收現金開工信息設定
	  exec [spq].[GetAgentProfileCheckInSMSSet] '1000010180'
	  2019-06-28 更改取下線方式
	  2019-08-20 R#61525,OP#32952 股東下線設定 附屬功能 提示優化, 如股東沒有開啟股東下線功能，不提示股東下線相關提示
	  2019-08-27 R#61729,OP#33119 股東下線設定, 股東接收現金開工信息的下線獨立戶口logic的修改:如果股東設定了下線獨立戶口接收現金開工信息,就需要發給股東

	  Remark: 
	  如果AA1 是股東， AA10是股東的直接下線

      A:如果現在是AA10轉碼(即是下線轉碼)
	  (1).對於AA1來說,如果AA1在編輯戶口勾選了收下線訊息（轉碼及上下數） 或者 AA1在個人化設定了獨立戶口AA10接收現金開工信息，就需要發SMS給AA1
	  (2).對於AA10來說，跟個人化的設定沒有關係，原先AA10在編輯戶口勾選了收下線訊息（轉碼及上下數）就收，否則不收（至於原先為什麼AA10也是用收下線訊息來判斷就不清楚了，看sp: GetAgentLevelLst_ByAgentCodeIn）
	  
	  B:如果現在是AA1轉碼(即是股東轉碼)
	  (1).如果AA1在編輯戶口設定了收 或者 個人化本戶設定了收，就要發SMS

	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtnTable TABLE(
		AgentCodeIn VARCHAR(14),
		UpLvlAgentCodeIn VARCHAR(14),
		IsReceiveCashCheckInSMS VARCHAR(1)
	)

	DECLARE @sUpLvlIsShare VARCHAR(1) = 'N', --上線是否股東
			@sUpLvlEnableAppsSetting VARCHAR(1) = 'N', --上線是否開啟了Apps Setting
			@sUpLvlAgentCodeIn VARCHAR(14) = ''

	SELECT @sUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	SET @sUpLvlIsShare = dbo.fnGetAgentIsShare(@sUpLvlAgentCodeIn,'N')
	SET @sUpLvlEnableAppsSetting = dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@sUpLvlAgentCodeIn,'N')

	--如果上線是股東，並且股東開了Apps Settting,並且下線獨立戶口設定了要收現金開工信息，就要發給上線，即是股東
	IF(@sUpLvlIsShare = 'Y' AND @sUpLvlEnableAppsSetting = 'Y')
	BEGIN
		;WITH cteAgentLvl AS (
			SELECT @pAgentCodeIn AS wAgentCodeIn,
				   @sUpLvlAgentCodeIn AS wUpLvlAgentCodeIn
		)
		INSERT INTO @sRtnTable
		(
		    AgentCodeIn,
		    UpLvlAgentCodeIn,
		    IsReceiveCashCheckInSMS
		)
		SELECT al.wAgentCodeIn, 
			   al.wUpLvlAgentCodeIn, 
			   CASE WHEN @sUpLvlEnableAppsSetting = 'Y' AND ap1.RowID IS NOT NULL THEN ap1.IsReceiveCashCheckInSMS 
					WHEN @sUpLvlEnableAppsSetting = 'Y' AND ap2.RowID IS NOT NULL THEN ap2.IsReceiveCashCheckInSMS 
					ELSE 'N' END
		FROM cteAgentLvl al
		LEFT JOIN dbo.AgentProfileConditionSet ap1 
			   ON ap1.AgentCodeIn = al.wAgentCodeIn 
			  AND ap1.IsDefaultSetting = 'N'
			  AND ap1.ProfileTranType = 'I' 
			  AND ap1.RecStatus = 'A'
		LEFT JOIN dbo.AgentProfileConditionSet ap2 
			   ON ap2.AgentCodeIn = al.wUpLvlAgentCodeIn 
			  AND ap2.ProfileTranType = 'D' 
			  AND ap2.RecStatus = 'A'	   
	END
	ELSE
	BEGIN
		INSERT INTO @sRtnTable
		(
		    AgentCodeIn,
		    UpLvlAgentCodeIn,
		    IsReceiveCashCheckInSMS
		)
		SELECT @pAgentCodeIn, 
			   @sUpLvlAgentCodeIn,
			   'N'
	END

	SELECT *
	FROM @sRtnTable

	
END
GO
