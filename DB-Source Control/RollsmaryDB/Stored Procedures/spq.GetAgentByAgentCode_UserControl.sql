SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByAgentCode_UserControl]
(
	/*
		***********************************************************
		如果改動請通知UPDATE SUNERP-SERVER
		***********************************************************
	*/

	/*
		exec spq.GetAgentByAgentCode_UserControl '', 'AAV616', '', 0, 0
		exec spqGetAgentByAgentCode '', '0011', '', 0, 0
		exec spqGetAgentByAgentCode '', '001組 1', '', 0, 0
		exec spqGetAgentByAgentCode '', '001組 1671Y', '', 0, 0,'Y'
		exec spqGetAgentByAgentCode '', '001組 1', '', 0, 0,''
	*/
	@pLineGrp AS		NVARCHAR(10),
    @pAgentCode AS		NVARCHAR(20),
    @pAgentCodeIn AS	VARCHAR(14),
    @pCompNo AS			INT = 0,
    @pUserRid AS		BIGINT = 0,
	@pIncludeTerminate	VARCHAR='',
	@pLocation			VARCHAR(50)='macau'

)
AS
BEGIN
	SET NOCOUNT ON;	

	DECLARE	@sLineGrp AS		NVARCHAR(10) = @pLineGrp,
    @sAgentCode AS		NVARCHAR(20) = @pAgentCode,
    @sAgentCodeIn AS	VARCHAR(14) = @pAgentCodeIn,
    @sCompNo AS			INT = @pCompNo,
    @sUserRid AS		BIGINT = @pUserRid,
	@sIncludeTerminate	VARCHAR= @pIncludeTerminate,
	@sLocation			VARCHAR(50)= @pLocation
	
	--IF @@trancount = 0
	--	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	----for dbml
	DECLARE @ResultData TABLE (
	[RowID] BIGINT,
	[wCompNo] INT,
	[wCageCodeIn] VARCHAR(14),
	[wGroupNo] NVARCHAR(15),
	[wAgentNo] NVARCHAR(20),
	[wAgentCode] NVARCHAR(20),
	[wAgentCodeIn] VARCHAR(14),
	[wAgentCode_Src] NVARCHAR(20),
	[wAgentCode_Old] NVARCHAR(20),
	[wAgentCode_Display] NVARCHAR(30),
	[wShareGrp] NVARCHAR(10),
	[wRelateAgentCodeIn] VARCHAR(14),
	[wUpLvlAgentCodeIn] VARCHAR(14),
	[wAgentLevel] INT,
	[wCName] NVARCHAR(50),
	[wEName] NVARCHAR(40),
	[wNickName]	NVARCHAR(80),
	[wSex] CHAR(1) NOT NULL,
	[wLang1] VARCHAR(50),
	[wAccountType] VARCHAR(10),
	[wCreateDate] DATETIME2(7) NOT NULL,
	[wLineGrp] NVARCHAR(10),
	[wStatus] CHAR(1) NOT NULL,
	[wCurAgentCodeIn] VARCHAR(14),
	[wType] VARCHAR(50),
	[wWrittenLang] VARCHAR(50),
	[wStoreLock] CHAR(1),
	[wStoreNegative] CHAR(1),
	[wStoreNegativeAmt] NUMERIC(18,4) NOT NULL,
	[wIsDirectCreditAcc] CHAR(1),
	[wSmsSingleRoom] CHAR(1),
	[wAgentType] NVARCHAR(50),
	[wIDNo] VARCHAR(50),
	[wTel] NVARCHAR(150),
	[wTelSMS] VARCHAR(200),
	[wTelSMS_Roll] VARCHAR(200),
	[wTelSMS_IOU] VARCHAR(200),
	[wTelSMS_Exp] VARCHAR(200),
	[wIVRPwd] VARCHAR(64),
	[wNoIVR] VARCHAR(1),
	[wRemark] NVARCHAR(500),
	[wLevelType] NVARCHAR(50),
--	[wCreditDay] INT,
--	[wCreditAmt] NUMERIC(18,4),
--	[wPercent] NUMERIC(18,4),
--	[wCardNo] VARCHAR(50),
--	[wGrpTotAmt_Cash] NUMERIC(18,4),
--	[wMthInterestAmt] NUMERIC(18,4),
--	[wCapitalAmt] NUMERIC(18,4),
--	[wHighImportance] INT,
--	[wLowImportance] INT,
	[wEliteMember] VARCHAR(15),
	[wMarketLevelType] VARCHAR(20),
	[wIDType] VARCHAR(50),
	[wBirthDate] DATE,
--	[wHasLabel] VARCHAR(1),
	[wExpAutoTransfer] CHAR(1),
	[wNationality] VARCHAR(3),
	[wIsOtherLineGrp] CHAR(1),
	[wIsCF_INACTIVE] CHAR(1),
	[wIsCF_NON_STANDARD] CHAR(1),
	[wIsCF_NON_STANDARD_Label] CHAR(1)

	)

	--SELECT * FROM @ResultData
	--RETURN;


	SET @sCompNo = ISNULL(@sCompNo, 0); -- 如果不加，则ISNULL(wForCompNo, @sCompNo) = @sCompNo在pCompNo = NULL的情况下不成立
	IF (@sAgentCode != '' AND @sAgentCodeIn = '')
	BEGIN
		-- PRINT @sAgentCode;		
		SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM mAgent 
				WHERE ((@sIncludeTerminate != '' AND wStatus = 'I') OR wStatus='A' ) AND (wAgentCode=@sAgentCode Or wAgentCode_Old=@sAgentCode Or wAgentCode_Src=@sAgentCode) 
						And wType Not In ('AUTH')
	END

	-- 特別檢查, 巿場部不能使用查數易查 V 線 ----------------------------------------------
	--IF EXISTS(SELECT 1 FROM dbo.mUsr u WHERE wDept = 'DEVELOP' AND wLineGrp = '' AND RowID = @sUserRid) BEGIN
	--	IF EXISTS(SELECT 1 FROM dbo.mAgent a WHERE wAgentCodeIn = @sAgentCodeIn AND wLineGrp = 'V') BEGIN
	--		THROW 60000, N'沒有權限, 如有疑問, 請找資訊科技部協助', 1
	--		RETURN;
	--	END
	--END
	------------------------------------------------------------------------------------

	DECLARE
		@sUserDept AS	VARCHAR(15) = ''

	DECLARE @sExcludeLineGrp AS TABLE (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )
    
    INSERT INTO @sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM mCompanyLineGrp clg WHERE (wLineGrp != '' AND clg.wExpireYearMth = '' AND wHaveCounter IN (1,-2)) GROUP BY wLineGrp

	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	DELETE FROM @sExcludeLineGrp WHERE wLineGrp In ('Q', 'R')	

	-- P當外線
	IF (SELECT COUNT(*) FROM @sExcludeLineGrp WHERE wLineGrp ='P') =0 BEGIN
		INSERT INTO @sExcludeLineGrp(wLineGrp) SELECT 'P'	
	END

	SELECT @sUserDept = wDept FROM mUsr WHERE RowID = @sUserRid

	CREATE TABLE #sLabel (
	  wAgentCodeIn VARCHAR(14)
	  ,wLabel VARCHAR(20)
	  ,wSeq INT
	  ,wColorA VARCHAR(20)
	  ,wColorB VARCHAR(20)
	  ,wTitle NVARCHAR(100)
	  ,wTextColor VARCHAR(20)
	  )

/*
	IF ISNULL(@sAgentCodeIn,'') != ''
	BEGIN
		INSERT INTO #sLabel
		EXEC [spq].[GetAgentLabel] @pAgentCodeIn,'AGENTSUMMARY'
	END
*/
	------------------------------------------------------------------------------------------------------------------------------------------

	--OP#44937 修改達標戶口使用舊錢Logic
	--所有人當哂不達標(特批除外)
	DECLARE @sCF_NON_STANDARD CHAR(1) = 'Y'

	--過數卡...公司戶口...SKIP
	SELECT @sCF_NON_STANDARD = 'N' FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn AND ma.wType NOT IN ('AGENT')
	DECLARE @sMaxAgentCategoryYearMth varchar(6) 
	SELECT TOP 1 @sMaxAgentCategoryYearMth = wYearMth FROM mAgentCategory ORDER BY wYearMth desc
	SELECT @sCF_NON_STANDARD = 'N' FROM mAgentCategory mc WHERE mc.wValue = @sAgentCodeIn AND mc.wType = 'COMP_ACC' AND mc.wYearMth = @sMaxAgentCategoryYearMth
	SELECT @sCF_NON_STANDARD = 'N' FROM dbo.mAgent ma WHERE 
	ma.wAgentCodeIn = @sAgentCodeIn 
	AND ma.wAgentCode_old IN (
	N'AA1'
	,N'A1凍結咭'   
	,N'AA67'
	,N'BB1'
	,N'BB2'
	,N'BB6'
	,N'B2'
	,N'B3B'
	,N'B6B'
	,N'CC31'
	,N'CC32'
	,N'CC1'
	,N'GG68'
	,N'GG1B'
	,N'KK618'
	,N'KK222B'
	,N'MM8'
	,N'YY1'
	) AND ma.wType IN ('AGENT','STORE')

	------------------------------------------------------------------------------------------------------------------------------------------
	;WITH cteMLookup AS (
    	SELECT 
        	* 
        FROM 
        	mLookup lu WITH (NOLOCK)
        WHERE 
        	wType IN ('AGENTLEVEL', 'AGENTTYPE')
        AND 
        	(lu.wUserLineGrp IS NULL OR lu.wUserLineGrp = @sLineGrp) 
        AND 
        	lu.wActive = 'Y'
    )
/*    
    , cteChipBBal AS (
		SELECT 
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
    		ab.wAgentCodeIn = @sAgentCodeIn 
	),
	cteAgentRemark AS (
		SELECT
    		SUM(CASE WHEN wImportance >= 5 THEN 1 WHEN ISNULL(wForFunction,'') <> '' THEN 1 ELSE 0 END) AS wHighImportance,
			SUM(CASE WHEN wImportance < 5 THEN 1 ELSE 0 END) AS wLowImportance
		FROM
    		mAgentRemarkHis arh WITH (NOLOCK)
		WHERE
    		wAgentCodeIn = @sAgentCodeIn
		AND
    		ISNULL(arh.wExpireDatetime, '9999-12-31') >= GETDATE()
		--AND
  --  		ISNULL(wForCompNo, @sCompNo) = @sCompNo
		AND
    		(wLocation = '' OR ',' + wLocation + ',' LIKE '%,' + @sUserDept + ',%')
	), cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCreditDay, wCreditAmt, wPercent, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCreditDay, wCreditAmt, wPercent, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
*/

	



	SELECT 
		a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, a.wAgentCode, a.wAgentCodeIn, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wShareGrp,
		a.wRelateAgentCodeIn, a.wUpLvlAgentCodeIn, a.wAgentLevel, 
		a.wCName, a.wEName,a.wNickName, a.wSex, a.wLang1, a.wAccountType, a.wCreateDate, a.wLineGrp, a.wStatus, a.wCurAgentCodeIn, a.wType, a.wWrittenLang,
		a.wStoreLock, a.wStoreNegative, wStoreNegativeAmt = ISNULL(a.wStoreNegativeAmt, 0), a.wIsDirectCreditAcc,
        a.wSmsSingleRoom, wAgentType = luAT.wTitle,
		a.wIDNo, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wTelSMS_Exp, 
        a.wIVRPwd, a.wNoIVR,
		a.wRemark,
        wLevelType = luAL.wTitle,
		-- ct.wCreditDay, CONVERT(NUMERIC(18,4), ct.wCreditAmt) AS wCreditAmt, ct.wPercent,
		-- ac.wCardNo as wCardNo,
		-- ab.wStoreCashChip AS wGrpTotAmt_Cash, ab.wMthInterestAmt AS wMthInterestAmt, wCapitalAmt = ab.wCapitalAmt,
		-- arh.*,
		a.wEliteMember,
		CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END  AS wMarketLevelType, a.wIDType, a.wBirthDate,
        --CASE WHEN (SELECT COUNT(1) FROM #sLabel) > 0 THEN 'Y' ELSE 'N' END AS wHasLabel,
		a.wExpAutoTransfer,
		a.wNationality,
		CASE WHEN selg.wLineGrp IS NULL THEN 'N' ELSE 'Y' END AS wIsOtherLineGrp,
		ISNULL(mi1.wValue,'N')  AS wIsCF_INACTIVE,
		@sCF_NON_STANDARD  AS wIsCF_NON_STANDARD,
		ISNULL(mi2.wValue,'N')  AS wIsCF_NON_STANDARD_Label
	FROM
		mAgent a WITH (NOLOCK)
	LEFT JOIN
		mAgentExt mae WITH (NOLOCK) ON a.wAgentCodeIn = mae.wAgentCodeIn
	LEFT JOIN 
		mAgentIdentity mi ON a.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
	LEFT JOIN 
		mAgentIdentity mi1 ON a.wAgentCodeIn = mi1.wAgentCodeIn AND mi1.wType = 'CF_INACTIVE'
	LEFT JOIN 
		mAgentIdentity mi2 ON a.wAgentCodeIn = mi2.wAgentCodeIn AND mi2.wType = 'CF_NON_STANDARD'
--	LEFT JOIN
--		cteAllCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus='O'
--	LEFT JOIN
--		mAgentCard ac WITH (NOLOCK) ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType ='30'
    LEFT JOIN
    	cteMLookup luAL ON luAL.wType = 'AGENTLEVEL' AND luAL.wCode = a.wLevelType
    LEFT JOIN
    	cteMLookup luAT ON luAT.wType = 'AGENTTYPE' AND luAT.wCode = a.wLevelType
	LEFT JOIN 
		@sExcludeLineGrp selg ON selg.wLineGrp = a.wLineGrp
--	CROSS JOIN
--		cteChipBBal AS ab
--	CROSS JOIN
--		cteAgentRemark arh
	WHERE
		(@sLineGrp = '' OR a.wLineGrp = @sLineGrp OR a.wViewGrp = @sLineGrp)
	AND
		a.wAgentCodeIn = @sAgentCodeIn
	AND
		((@sIncludeTerminate != '' AND a.wStatus = 'I') OR a.wStatus='A' )
	AND
		a.wType IN ('AGENT','STORE','STOREC', 'SYS')
	--OPTION (RECOMPILE);


	IF object_id('tempdb..#sLabel') IS NOT NULL
		DROP TABLE #sLabel

END


GO
