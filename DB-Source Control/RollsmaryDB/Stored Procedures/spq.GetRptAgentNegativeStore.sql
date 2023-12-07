SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentNegativeStore](
	-- 可負數戶口報表
    /*
		版面:	可負數戶口報表
		Remark: 
		exec [spq].[GetRptAgentNegativeStore] '2014-03-01 00:00:00','2016-03-01 23:59:59','','1000010180','N','N'	
	*/
	@pFCreateDate AS			DATETIME2,
	@pTCreateDate AS			DATETIME2,
	@pLineGrp     AS            NVARCHAR(10),
	@pAgentCodeIn AS            VARCHAR(14),
	@pIncludeAll  AS			VARCHAR(1),			-- 'N' - status='A' only
	@pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	
/*	DECLARE  @rtn TABLE(
		wCreateDate datetime2,
		wAgentCode_Display  nvarchar(30),
		wCName nvarchar(50),
		wStoreNegative char(1),
		wStoreNegativeAmt  decimal(18, 4)
	)
	select * from @rtn return
	--*/ 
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
		UNIQUE Clustered (wAgentCodeIn)
	);

	----------------------------------------------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6), @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn varchar(14)
    -- Get AgentLevel List
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo And wCageCode='001'

    SELECT
    	@sYearMth = sp.wYear + sp.wMonth
    FROM
    	eCompShift cs 
    INNER JOIN
    	mSettlePeriod sp ON cs.wDate between sp.wStartDate And sp.wEndDate 
    WHERE 
    	sp.wCompNo = @sDefaultMainCompNo AND cs.wCompNo = @sDefaultMainCompNo AND cs.wComplete = 0
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn AND cs.wCageCodeIn = @sDefaultMainCageCodeIn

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
	/*
	;WITH cteChipBBal AS (
		SELECT 
		    ab.wAgentCodeIn,
    		wStoreCashChip = SUM(ab.wStoreCashChip * cur.wFxRate), 
            wMthInterestAmt = SUM(ab.wMthInterestAmt * cur.wFxRate),
            wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * cur.wFxRate)
		FROM
    		mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	mCompany mc ON ab.wCompNo = mc.wCompNo
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') AS cur ON ab.wCurrCode = cur.wCurr
		WHERE
    		(@pAgentCodeIn = '' OR ab.wAgentCodeIn = @pAgentCodeIn) 
		GROUP BY ab.wAgentCodeIn
	)
	*/
	SELECT m.wCreateDate, m.wAgentCode_Display, m.wCName, m.wStoreNegative,m.wStoreNegativeAmt
	FROM mAgent m WITH (NOLOCK)
	LEFT JOIN #sTmpShareLevelList s ON s.wAgentCodeIn=m.wAgentCodeIn
	--LEFT JOIN cteChipBBal b ON b.wAgentCodeIn = m.wAgentCodeIn
	--LEFT JOIN mAgentExt e ON e.wAgentCodeIn = m.wAgentCodeIn
	--LEFT JOIN mLookUp luAccountType
	--	ON m.wAccountType = luAccountType.wCode
	--		AND luAccountType.wType = 'AGENT_ACCT_TYPE'
	--		AND luAccountType.wActive = 'Y'
	--LEFT JOIN mLookUp luMarketLevelType 
	--    ON e.wMarketLevelType = luMarketLevelType.wCode  
	--	    AND luMarketLevelType.wType ='MarketLevelType'
	--		AND luMarketLevelType.wActive = 'Y'
	WHERE 
	     (m.wStatus ='A' or @pIncludeAll = 'Y' OR (@pIncludeInactiveAccount='Y' AND m.wStatus <> 'T')) and m.wStatus != 'H' and m.wType='AGENT' And m.wAgentLevel >1   And m.wIsShareGrp!='Y' 
		 And m.wCreateDate >= @pFCreateDate and m.wCreateDate <= @pTCreateDate 
		 And (s.wLvlAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
		 And m.wStoreNegative = 'Y'
		 AND (@pLineGrp = '' or m.wLineGrp = @pLineGrp or m.wViewGrp = @pLineGrp)	--20170516 R#30577 加上wLineGrp處理
	ORDER BY 
    	m.wSort1, m.wSort2, m.wSort3,m.wAgentCode

	IF OBJECT_ID('tempdb..#sTmpShareLevelList') IS NOT NULL 
		DROP TABLE #sTmpShareLevelList

END
GO
