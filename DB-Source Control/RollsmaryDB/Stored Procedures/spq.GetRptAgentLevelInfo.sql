SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentLevelInfo](
	-- 戶口身份級別報表
    /*
		版面:		 戶口身份級別報表
		Remark:		
		exec [spq].[GetRptAgentLevelInfo] '2014-03-01 00:00:00','2016-03-01 23:59:59', '', '1000010180','N',0,'N'
	*/
	@pFCreateDate AS			DATETIME2,
	@pTCreateDate AS			DATETIME2,
	@pLineGrp     AS            NVARCHAR(10),
	@pAgentCodeIn AS            VARCHAR(14),
	@pIncludeAll  AS			VARCHAR(1),			-- 'N' - status='A' only
	@pCompNo	  AS			int,
	@pIncludeInactiveAccount AS			VARCHAR(1)
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON
	--dbml
	
/*	DECLARE @sRtnList TABLE (
		[wCreateDate] datetime2(7), 
		[wAgentCodeIn] varchar(14),
		[wCompanyCName] nvarchar(30),
		[wAgentCode_Display] nvarchar(30), 
		[wCName] nvarchar(50),
		[wAccountTypeTitle] nvarchar(50), 
		[wIsShare] varchar(1), 
		[wIsShareInt] varchar(1), 
		[wIsDirectCreditAcc] char(1), 
		[wIsRoveAmt] varchar(1), 
		[wMarketLevelTypeTitle] varchar(5), 
		[wAgentType] nvarchar(50),
		[wProvince] nvarchar(50)
	);
	RETURN SELECT * FROM @sRtnList;   --*/
	


	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');

	--DECLARE @sTmpShareLevelList TABLE (
	CREATE TABLE #sTmpShareLevelList (		
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(50),
		wAgentCName NVARCHAR(50),
		wSort1 NVARCHAR(20),
		wSort2 NVARCHAR(20),
		wSort3 NVARCHAR(20),
		wlevel INT,
		wAgentLevel INT,
		wAllLevelAgentCodeIn VARCHAR(300)

	);
	-- CREATE TABLE #sAgentTypeRatioLst
	-- (
	-- 	wAgentCodeIn varchar(14),
	-- 	wAgentCount int,
	-- 	wGamblersCount int,
	-- 	wAgentCapital numeric(22,4),
	-- 	wGamblersCapital numeric(22,4),
	-- 	wAgentType varchar(15)
	-- )
	----------------------------------------------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6), @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn varchar(14)
    -- Get AgentLevel List
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCageCode ='001' And wCompNo = @sDefaultMainCompNo

    SELECT
    	@sYearMth = sp.wYear + sp.wMonth
    FROM
    	eCompShift cs 
    INNER JOIN
    	mSettlePeriod sp ON cs.wDate between sp.wStartDate And sp.wEndDate 
    WHERE 
    	sp.wCompNo = @sDefaultMainCompNo AND cs.wCompNo = @sDefaultMainCompNo AND cs.wComplete = 0
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn

	
	-- Get Agent/Gambler Ratio
		-- INSERT INTO #sAgentTypeRatioLst (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wAgentType)
		-- 	EXEC [spq].[GetAgentTypeRatioV2] '','','',0

	---- Get 股東表
	IF (@pAgentCodeIn != '') BEGIN
		INSERT #sTmpShareLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCode_Display, wAgentCName, wSort1, wSort2, wSort3, wLevel, wAgentLevel, wAllLevelAgentCodeIn)
			SELECT 
         		v.wAgentCodeIn, v.wLvlAgentCodeIn, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3,v.wLevel,m.wAgentLevel,m.wAllLevelAgentCodeIn
			FROM 
        		dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') v
			INNER JOIN 
        		mAgent m on m.wAgentCodeIn=v.wLvlAgentCodeIn 
			Where 
        		v.wLvlAgentCodeIn = @pAgentCodeIn
	END

	;WITH cteChipBBal AS (
		SELECT 
		    ab.wAgentCodeIn,
    		wStoreCashChip = SUM(ab.wStoreCashChip * cur.wFxRate), 
            wMthInterestAmt = SUM(ab.wMthInterestAmt * cur.wFxRate),
            wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * cur.wFxRate)
		FROM
    		mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	mCompany mc WITH (NOLOCK) ON ab.wCompNo = mc.wCompNo
		LEFT JOIN
			mCage cg WITH (NOLOCK) ON ab.wCageCodeIn = cg.wCageCodeIn
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') AS cur ON ab.wCurrCode = cur.wCurr
		WHERE
    		(@pAgentCodeIn = '' OR ab.wAgentCodeIn = @pAgentCodeIn) 
		GROUP BY ab.wAgentCodeIn
	)
	SELECT m.wCreateDate, m.wAgentCodeIn, c.wCName AS wCompanyCName, m.wAgentCode_Display, m.wCName, luAccountType.wTitle AS wAccountTypeTitle,
			(CASE WHEN ISNULL(b.wCapitalAmt, 0) > 0 THEN 'Y' ELSE 'N' END) AS wIsShare,
			(CASE WHEN ISNULL(b.wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END) AS wIsShareInt,
			ISNULL(m.wIsDirectCreditAcc,'N') AS wIsDirectCreditAcc,
			(CASE WHEN (ISNULL(b.wStoreCashChip, 0) + ISNULL(b.wMthInterestAmt, 0) >10000000) THEN 'Y' ELSE 'N' END) AS wIsRoveAmt,
			CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END  AS wMarketLevelTypeTitle,
			wAgentType=mlu.wTitle,
			country.wCName + (CASE WHEN (m.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
			    				     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE '' END) AS wProvince
	FROM mAgent m WITH (NOLOCK)
	LEFT JOIN #sTmpShareLevelList s ON s.wAgentCodeIn=m.wAgentCodeIn
	LEFT JOIN cteChipBBal b ON b.wAgentCodeIn = m.wAgentCodeIn
	LEFT JOIN mAgentExt e WITH (NOLOCK) ON e.wAgentCodeIn = m.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi WITH (NOLOCK) ON mi.wAgentCodeIn = m.wAgentCodeIn AND mi.wType = 'STAR'
	LEFT JOIN mLookUp luAccountType WITH (NOLOCK)
		ON m.wAccountType = luAccountType.wCode
			AND luAccountType.wType = 'AGENT_ACCT_TYPE'
			AND luAccountType.wActive = 'Y'
	LEFT JOIN mLookUp luMarketLevelType WITH (NOLOCK) 
	    ON e.wMarketLevelType = luMarketLevelType.wCode  
		    AND luMarketLevelType.wType ='MarketLevelType'
			AND luMarketLevelType.wActive = 'Y'
	-- LEFT JOIN #sAgentTypeRatioLst tat on tat.wAgentCodeIn=m.wAgentCodeIn
	LEFT JOIN dbo.mLookUp mlu WITH (NOLOCK) ON mlu.wType = 'AGENTTYPE' AND mlu.wCode = m.wAgentType
	INNER JOIN dbo.mCompany c ON c.wCompNo = m.wCompNo
	LEFT JOIN [dbo].[mCountry] country 
		ON m.wNationality = country.wCountryCode
	LEFT JOIN [dbo].[mCountryDtl] cd_Pro 
		ON e.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN [dbo].[mCountryDtl] cd_City 
		ON e.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN [dbo].[mCountryDtl] cd_Coun
		 ON e.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN [dbo].[mCountryDtl] cd_Street 
		ON e.wStreetCode = cd_Street.wCountryDtlCode
	WHERE 
		 ( m.wStatus<>'I' OR @pIncludeInactiveAccount='Y') and
	     ( m.wStatus<>'T' OR @pIncludeAll = 'Y')		 
		 AND m.wStatus != 'H' and m.wType='AGENT' And m.wAgentLevel >1   And m.wIsShareGrp!='Y' 
		 And m.wCreateDate >= @pFCreateDate and m.wCreateDate <= @pTCreateDate 
		 And (s.wLvlAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
		 AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)	--20170516 R#30577 加上wLineGrp處理
		 AND (@pCompNo = 0 OR m.wCompNo = @pCompNo)
	ORDER BY 
    	s.wSort1, s.wSort2, s.wSort3, m.wSort1, m.wSort2, m.wSort3,m.wAgentCode

	IF OBJECT_ID('tempdb..#sTmpShareLevelList') IS NOT NULL 
		DROP TABLE #sTmpShareLevelList
	-- IF OBJECT_ID('tempdb..#sAgentTypeRatioLst') IS NOT NULL 
	-- 	DROP TABLE #sAgentTypeRatioLst
END

GO
