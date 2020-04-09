SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRM_GetAgentInfo]
(	
	-- exec apiGet.CRM_GetAgentInfo '','AA1'
	-- exec apiGet.CRM_GetAgentInfo '1000010180',''

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(50)		-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON
	
	declare @sRtnLst as TABLE
	(
		wAgentCodeIn		VARCHAR(14) NOT NULL,	-- AgentCodeIn
		wAgentCode			NVARCHAR(20) NOT NULL,	-- AgentCode
		wAgentCode_Old		NVARCHAR(20) NOT NULL,	-- AgentCodeOld
		wAgentCode_Src		NVARCHAR(20) NOT NULL,	-- AgentCode_Src
		wAgentCName			NVARCHAR(50) NOT NULL,	-- Agent中文名稱
		wLvlAgentCodeIn		VARCHAR(14) NOT NULL,	-- 上線
		wAgentType			VARCHAR(15),	-- AGENT / GAMBLER
		wLevelType			VARCHAR(50),	-- DEVELOPING / ROLLING / COMPOSITEDEV
		wAccountType		VARCHAR(10) NOT NULL,	-- 級別, 1 - 7 see below
		wAgentTiers			VARCHAR(10)	NOT NULL,   -- 尊華會級別
		wType				VARCHAR(50),	-- AGENT, STRORE .....
		--wAccountTypeName	NVARCHAR(5),	-- 1:太陽客戶, 2:金太陽, 3:卓越, 4:非凡, 5:奇蹟, 6:傳奇, 7:至尊
		wIsShare			CHAR(1),		-- 股東 Y/N
		wIsHighDeposit		CHAR(1),		-- 大額 Y/N
		wIsMthInterest		CHAR(1),		-- 月息 Y/N
		wIsNewAcct			CHAR(1),		-- 新開戶 Y/N
		wIsDirectCreditAcc	CHAR(1),		-- 直接信貸 Y/N
		wIsExpTerminate		CHAR(1),		-- 停止消費 Y/N
		wIsIOUTerminate		CHAR(1),		-- 停M Y/N
		wIsCommTerminate	CHAR(1),		-- 停佣		
		wFollowGroup		NVARCHAR(50),	-- 跟進組別 Y/N
		wRatioGambler		DECIMAL(6,3),	-- 玩% ; 100-玩% = %代; REF 查數易「類型」
		wCreateDate			DATE NOT NULL,			-- 開戶日期
		wUpdDt				DATETIME2(7),			-- Last update Datetime
		wCompNo				INT NOT NULL,			-- CompNo
		wStatus				VARCHAR(1) NOT NULL,	-- 狀態 A/T
		wAgentLevel			INT NOT NULL,		-- 層數
		wExpAutoTransfer	CHAR(1),			-- 消費自動轉帳											
		wCardNo				VARCHAR(50),		-- 卡號
		wCardType			VARCHAR(5),			-- 卡型
		wCardExpiryDate		DATE NULL,			-- 有效日期
		
		wNationality		NVARCHAR(200),			--國藉
		wProvince			NVARCHAR(100),		--省份
		wBirthDate			DATE,				--出生日期
		wAddress			NVARCHAR(400)		--聯絡地址
	);
	
	
	-- dhml
	--select * from @sRtnLst
	--return	
	

	--DECLARE @sSearchKey NVARCHAR(50) = replace(@pAgentCode,' ','')
	DECLARE @sSearchKey NVARCHAR(50) = @pAgentCode
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	-- Get Current Date of Shift----------------------------------------------------------------------------------------------------	
	--DECLARE @sCutOffDate DATETIME
	DECLARE @sYearMth VARCHAR(6)
			--@sYear VARCHAR(4), @sMonth VARCHAR(2)
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--SET @sCutOffDate = CONVERT(DATE, Getdate())
	SET @sYearMth = convert(varchar(6), getdate(), 112)
	
	--SET @sYear = CONVERT(VARCHAR(4), YEAR(@sCutOffDate))
	--SET @sMonth = right('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)),2)
	

	--SELECT @sYearMth
	--------------------------------------------------------------------------------------------------------------------------------
	--Find AgentCodeIn if use key to search
	IF ISNULL(@pAgentCodeIn, '') = ''
		AND NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
		SELECT Top 1 @sAgentCodeIn = wAgentCodeIn 
		FROM mAgent a with (nolock)
		WHERE
			--(@sSearchKey = '' Or replace(a.wAgentCode,' ','') = @sSearchKey Or replace(a.wAgentCode_Old,' ','') = @sSearchKey 
			--Or replace(a.wAgentCode_Src,' ','') = @sSearchKey Or replace(a.wCName,' ','') like '%'+@sSearchKey+'%') 
			(a.wAgentCode = @sSearchKey 
				Or a.wAgentCode_Old= @sSearchKey 
				Or a.wAgentCode_Src = @sSearchKey 
				Or a.wCName=@sSearchKey
			) 
			AND wType in ('AGENT','STORE') 
			--AND wStatus = 'A'
		ORDER BY wType
	END

	-------------------------------------------------------------------------------------
	-- Checking
	-- 如果CRM 射 TYPE = AUTH 的 AgentCodeIn 給Rollsmary 時, Rollsmary 直接 return error
	declare
		@sChkType varchar(50)

	Select @sChkType=wType from mAgent with (nolock) where wAgentCodeIn=@sAgentCodeIn
	if @sChkType='AUTH' or @sChkType is null
	begin
		select * from @sRtnLst
		return	
	end
	--------------------------------------------------------------------------

	--Select wType, * from mAgent where wAgentCodeIn=@sAgentCodeIn	

	--SELECT @sAgentCodeIn
	-- For Agent customer type ratio -----------------------------------------------------------------------------------------------
	CREATE TABLE #sTableRatio (
	    wAgentCodeIn		VARCHAR(14),
		wAgentCount			INT,
		wGamblersCount		INT,
		wAgentCapital		NUMERIC(18, 4),
		wGamblersCapital	NUMERIC(18, 4),	 
		wYearMonth			VARCHAR(6)
	)
	
	INSERT INTO #sTableRatio (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wYearMonth)
	EXEC [spq].[GetAgentTypeRatio] @sAgentCodeIn

    DECLARE
    	@sRatioGambler	NUMERIC(18, 4)

	--DECLARE
 --       @sTableRatio TABLE (
 --       	wRowID		INT,
 --           wYearMth	VARCHAR(6),
 --           wCntGambler	INT,
 --           wCntAgent	INT
 --       )
	
 --   INSERT INTO @sTableRatio exec spq.GetAgentSummaryCustRatio '', '', @sAgentCodeIn, 0, '', '', @sYearMth
    SELECT
    	@sRatioGambler = SUM(wGamblersCount) / SUM(wGamblersCount + wAgentCount)
    FROM
    	#sTableRatio
    WHERE
    	wGamblersCount + wAgentCount > 0
	
    SET @sRatioGambler = ISNULL(@sRatioGambler * 100, 0)
	--SELECT @sRatioGambler
	--------------------------------------------------------------------------------------------------------------------------------
	;With cteStore AS
	(
		SELECT TOP 1 wAgentCodeIn, wGrpTotAmt_Cash 
		FROM eChipTran with (nolock) 
		WHERE wAgentCodeIn = @sAgentCodeIn AND wType = 'B' ORDER By wCurDateTime
	),
	cteCreditTran AS
	(
		Select	wAgentCodeIn, 
				max(wCapitalAmt) as wCapitalAmt, 				
				max(wForeignCapitalAmt) as wForeignCapitalAmt,
				max(wMthInterestAmt) as wMthInterestAmt, 
				max((case when wURemark='PAUSE' then 'PAUSE' else '' end)) as wURemark
		from 
			eCreditTran cr  with (nolock)
		where 
			cr.wAgentCodeIn = @sAgentCodeIn AND cr.wStatus = 'O'
		group by 
			cr.wAgentCodeIn
	),
	cteAssistance AS
	(
		Select wAgentCodeIn, wMainResponseStaff, wBdGroup, wMarketResponseStaff, wOverseaResponseStaff
		from mAgentAssistance ass  with (nolock)
		where  ass.wAgentCodeIn = @sAgentCodeIn
	),
	cteAgentCard AS
	(
		Select Top 1 wAgentCodeIn, wCardNo, wType, wExpireDate
		from mAgentCard agCard  with (nolock)
		where  agCard.wAgentCodeIn = @sAgentCodeIn
			and isnull(wMainCardCodeIn,'')=''
			and wStatus='A'
	)
	SELECT 
		a.wAgentCodeIn
		,a.wAgentCode
		,a.wAgentCode_Old
		,a.wAgentCode_Src
		,wAgentCName = a.wCName
		,wLvlAgentCodeIn = a.wUpLvlAgentCodeIn
		,a.wAgentType
		,a.wLevelType
		,'1' AS wAccountType
		,a.wAccountType AS wAgentTiers
		,a.wType
		--,wAccountTypeName = luAccountType.wTitle
		-- 股東:股本>0
		,wIsShare = CASE WHEN (cr.wCapitalAmt > 0 or cr.wForeignCapitalAmt > 0) THEN 'Y' ELSE 'N' END
		-- 大額: 集團結存 + 月息 >=  1000萬
		,wIsHighDeposit  = CASE WHEN ISNULL(cc.wGrpTotAmt_Cash, 0) + ISNULL(cr.wCapitalAmt, 0) >= 10000000 THEN 'Y' ELSE 'N' END
		-- 月息: 月息>0
		,wIsMthInterest = CASE WHEN ISNULL(cr.wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END
		--新開戶: 開戶15日內
		,wIsNewAcct = CASE WHEN DATEDIFF(hh, a.wCreateDate, GETDATE()) <= 15 THEN 'Y' ELSE 'N' END
		,wIsDirectCreditAcc = CASE WHEN a.wIsDirectCreditAcc = 'Y' THEN 'Y' ELSE 'N' END
		,wIsExpTerminate = CASE WHEN a.wExpTerminate = 'Y' THEN 'Y' ELSE 'N' END 
		--停M:URemark = 'PAUSE'
		,wIsIOUTerminate= CASE WHEN cr.wURemark = 'PAUSE' THEN 'Y' ELSE 'N' END
		,wIsCommTerminate = 'N' --?unknown
		,wFollowGroup = (
			CASE WHEN ass.wMainResponseStaff IS NULL
					AND ass.wBdGroup IS NULL
					AND ass.wMarketResponseStaff IS NULL
					AND ass.wOverseaResponseStaff IS NULL THEN '' ELSE ISNULL(ass.wMainResponseStaff, '') + ' | ' + ISNULL(ass.wBdGroup, '') + ' | ' + ISNULL(ass.wMarketResponseStaff, '') + ' | ' + ISNULL(ass.wOverseaResponseStaff, '') END
			)
		,wRatioGambler = @sRatioGambler
		,a.wCreateDate
		,a.wUpdDt
		,a.wCompNo
		,a.wStatus
		,a.wAgentLevel			
		,isnull(a.wExpAutoTransfer,'N') as wExpAutoTransfer
		,agCard.wCardNo
		,agCard.wType		as wCardType
		,agCard.wExpireDate as wCardExpiryDate

		
		,isnull(mc.wCName,'') AS wNationality
		,(CASE WHEN (a.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
															     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE '' END) AS wProvince
		,a.wBirthDate
		,ISNULL(a.wAddress,'') as wAddress
	FROM mAgent a with (nolock)
	/*(
		SELECT wAgentCodeIn, wAgentCode, wAgentCode_Old, wAgentCode_Src, wCName
				,wUpLvlAgentCodeIn
				,wAgentType
				,wLevelType
				,wAccountType
				,wIsDirectCreditAcc
				,wExpTerminate
				,wCreateDate
				,wUpdDt
				,wCompNo
				,wStatus
		FROM mAgent with (nolock)
		WHERE wAgentCodeIn = @sAgentCodeIn
		) AS a
		*/
	--LEFT JOIN eCreditTran cr  with (nolock)
	--	ON cr.wAgentCodeIn = a.wAgentCodeIn and cr.wAgentCodeIn = @sAgentCodeIn
	--		AND cr.wStatus = 'O'
	LEFT JOIN cteCreditTran cr 
		ON cr.wAgentCodeIn = a.wAgentCodeIn and cr.wAgentCodeIn = @sAgentCodeIn 
	LEFT JOIN cteStore cc
		ON cc.wAgentCodeIn = a.wAgentCodeIn and cc.wAgentCodeIn = @sAgentCodeIn
	--LEFT JOIN mAgentAssistance ass  with (nolock)
	--	ON ass.wAgentCodeIn = a.wAgentCodeIn and ass.wAgentCodeIn = @sAgentCodeIn
	LEFT JOIN cteAssistance ass 
		ON ass.wAgentCodeIn = a.wAgentCodeIn and ass.wAgentCodeIn = @sAgentCodeIn
	--LEFT JOIN mLookUp luAccountType
	--	ON a.wAccountType = luAccountType.wCode
	--		AND luAccountType.wType = 'AGENT_ACCT_TYPE'
	--		AND luAccountType.wActive = 'Y'
	LEFT JOIN cteAgentCard agCard
		ON agCard.wAgentCodeIn =a.wAgentCodeIn
	INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mCountry AS mc ON a.wNationality = mc.wCountryCode
	LEFT JOIN mCountryDtl cd_Pro ON mae.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_City ON mae.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_Coun ON mae.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_Street ON mae.wStreetCode = cd_Street.wCountryDtlCode
	WHERE a.wAgentCodeIn = @sAgentCodeIn
END

GO
GRANT EXECUTE ON  [apiGet].[CRM_GetAgentInfo] TO [ITUserSU]
GO
