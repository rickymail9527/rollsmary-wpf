SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftAgentByAgentCode]
(
	/*
		exec [SUNERP].spq.GetAgentByAgentCode_UserControl '', 'AAV616', '', 0, 0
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
--	DECLARE @ResultData TABLE (
--	[RowID] BIGINT,
--	[wCompNo] INT,
--	[wCageCodeIn] VARCHAR(14),
--	[wGroupNo] NVARCHAR(15),
--	[wAgentNo] NVARCHAR(20),
--	[wAgentCode] NVARCHAR(20),
--	[wAgentCodeIn] VARCHAR(14),
--	[wAgentCode_Src] NVARCHAR(20),
--	[wAgentCode_Old] NVARCHAR(20),
--	[wAgentCode_Display] NVARCHAR(30),
--	[wShareGrp] NVARCHAR(10),
--	[wRelateAgentCodeIn] VARCHAR(14),
--	[wUpLvlAgentCodeIn] VARCHAR(14),
--	[wAgentLevel] INT,
--	[wCName] NVARCHAR(50),
--	[wEName] NVARCHAR(40),
--	[wNickName]	NVARCHAR(80),
--	[wSex] CHAR(1) NOT NULL,
--	[wLang1] VARCHAR(50),
--	[wAccountType] VARCHAR(10),
--	[wCreateDate] DATETIME2(7) NOT NULL,
--	[wLineGrp] NVARCHAR(10),
--	[wStatus] CHAR(1) NOT NULL,
--	[wCurAgentCodeIn] VARCHAR(14),
--	[wType] VARCHAR(50),
--	[wWrittenLang] VARCHAR(50),
--	[wStoreLock] CHAR(1),
--	[wStoreNegative] CHAR(1),
--	[wStoreNegativeAmt] NUMERIC(18,4) NOT NULL,
--	[wIsDirectCreditAcc] CHAR(1),
--	[wSmsSingleRoom] CHAR(1),
--	[wAgentType] NVARCHAR(50),
--	[wIDNo] VARCHAR(50),
--	[wTel] NVARCHAR(150),
--	[wTelSMS] VARCHAR(200),
--	[wTelSMS_Roll] VARCHAR(200),
--	[wTelSMS_IOU] VARCHAR(200),
--	[wTelSMS_Exp] VARCHAR(200),
--	[wIVRPwd] VARCHAR(64),
--	[wNoIVR] VARCHAR(1),
--	[wRemark] NVARCHAR(500),
--	[wLevelType] NVARCHAR(50),
----	[wCreditDay] INT,
----	[wCreditAmt] NUMERIC(18,4),
----	[wPercent] NUMERIC(18,4),
----	[wCardNo] VARCHAR(50),
----	[wGrpTotAmt_Cash] NUMERIC(18,4),
----	[wMthInterestAmt] NUMERIC(18,4),
----	[wCapitalAmt] NUMERIC(18,4),
----	[wHighImportance] INT,
----	[wLowImportance] INT,
--	[wEliteMember] VARCHAR(15),
--	[wMarketLevelType] VARCHAR(20),
--	[wIDType] VARCHAR(50),
--	[wBirthDate] DATE,
----	[wHasLabel] VARCHAR(1),
--	[wExpAutoTransfer] CHAR(1),
--	[wNationality] VARCHAR(3),
--	[wIsOtherLineGrp] CHAR(1)
--	)

--	SELECT * FROM @ResultData
--	RETURN;


	SET @sCompNo = ISNULL(@sCompNo, 0); -- 如果不加，则ISNULL(wForCompNo, @sCompNo) = @sCompNo在pCompNo = NULL的情况下不成立
	IF (@sAgentCode != '' AND @sAgentCodeIn = '')
	BEGIN
		-- PRINT @sAgentCode;		
		SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM RollsMary.dbo.mAgent 
				WHERE ((@sIncludeTerminate = '' AND wStatus = 'I') OR wStatus='A') AND (wAgentCode=@sAgentCode Or wAgentCode_Old=@sAgentCode Or wAgentCode_Src=@sAgentCode) 
						And wType Not In ('AUTH')
	END

	-- 特別檢查, 巿場部不能使用查數易查 V 線 ----------------------------------------------
	--IF EXISTS(SELECT 1 FROM RollsMary.dbo.mUsr u WHERE wDept = 'DEVELOP' AND wLineGrp = '' AND RowID = @sUserRid) BEGIN
	--	IF EXISTS(SELECT 1 FROM RollsMary.dbo.mAgent a WHERE wAgentCodeIn = @sAgentCodeIn AND wLineGrp = 'V') BEGIN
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
	SELECT wLineGrp FROM RollsMary.dbo.mCompanyLineGrp clg WHERE (wLineGrp != '' AND clg.wExpireYearMth = '' AND wHaveCounter IN (1,-2)) GROUP BY wLineGrp

	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	DELETE FROM @sExcludeLineGrp WHERE wLineGrp In ('Q', 'R')	

	-- P當外線
	IF (SELECT COUNT(*) FROM @sExcludeLineGrp WHERE wLineGrp ='P') =0 BEGIN
		INSERT INTO @sExcludeLineGrp(wLineGrp) SELECT 'P'	
	END

	SELECT @sUserDept = wDept FROM RollsMary.dbo.mUsr WHERE RowID = @sUserRid

	CREATE TABLE #sLabel (
        wAgentCodeIn VARCHAR(14)
        ,wLabel VARCHAR(20)
        ,wSeq INT
        ,wColorA VARCHAR(20)
        ,wColorB VARCHAR(20)
        ,wTitle NVARCHAR(100)
        ,wTextColor VARCHAR(20)
    )


	---------------------------------------------------------------------

	;WITH cteMLookup AS (
    	SELECT 
        	* 
        FROM 
        	RollsMary.dbo.mLookup lu WITH (NOLOCK)
        WHERE 
        	wType IN ('AGENTLEVEL', 'AGENTTYPE')
        AND 
        	(lu.wUserLineGrp IS NULL OR lu.wUserLineGrp = @sLineGrp) 
        AND 
        	lu.wActive = 'Y'
    )
    ,cteLineGrp AS (
        SELECT mclg.wLineGrp 
        FROM RollsMary.dbo.mCompanyLineGrp mclg
        WHERE mclg.wLineGrp <> ''
        AND mclg.wExpireYearMth = ''
    ) 
	SELECT 
		a.RowID, 
		a.wCompNo AS CompNo, 
		a.wCageCodeIn AS CageCodeIn,
		a.wGroupNo AS GroupNo,
		a.wAgentNo AS AgentNo,
		a.wAgentCode AS AgentCode,
		a.wAgentCodeIn AS AgentCodeIn,
		a.wAgentCode_Src AS AgentCode_Src,
		a.wAgentCode_Old AS AgentCode_Old,
		ISNULL(a.wAgentCode_Display, '') AS AgentCode_Display,
		a.wShareGrp AS ShareGrp,
		a.wRelateAgentCodeIn AS RelateAgentCodeIn,
		a.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn,
		a.wAgentLevel AS AgentLevel, 
		a.wCName AS CName,
		a.wEName AS EName,
		a.wNickName AS NickName,
		a.wSex AS Sex,
		a.wLang1 AS Lang1,
		a.wAccountType AS AccountType,
		a.wCreateDate AS CreateDate,
		a.wLineGrp AS LineGrp,
		a.wStatus AS AgentStatus, -- result col name changed to avoid reserved words 
		a.wCurAgentCodeIn AS CurAgentCodeIn,
		a.wType AS AgType,  -- result col name changed to avoid reserved words 
		a.wWrittenLang AS WrittenLang,
		a.wStoreLock AS StoreLock,
		a.wStoreNegative AS StoreNegative,
		ISNULL(a.wStoreNegativeAmt, 0) AS StoreNegativeAmt,
		a.wIsDirectCreditAcc AS IsDirectCreditAcc,
        a.wSmsSingleRoom AS SmsSingleRoom,
		luAT.wTitle AS AgentType, 
		a.wIDNo AS IDNo,
		a.wTel AS Tel,
		a.wTelSMS AS TelSMS,
		a.wTelSMS_Roll AS TelSMS_Roll,
		a.wTelSMS_IOU AS TelSMS_IOU,
		a.wTelSMS_Exp AS TelSMS_Exp, 
        a.wIVRPwd AS IVRPwd,
		a.wNoIVR AS NoIVR,
		a.wRemark AS Remark,
        luAL.wTitle AS LevelType,

		a.wEliteMember AS EliteMember,
		CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END AS MarketLevelType,
		a.wIDType AS IDType,
		a.wBirthDate AS BirthDate,
		a.wExpAutoTransfer AS ExpAutoTransfer,
		a.wNationality AS Nationality,
		CASE WHEN selg.wLineGrp IS NULL THEN 'N' ELSE 'Y' END AS IsOtherLineGrp
	FROM
		RollsMary.dbo.mAgent a WITH (NOLOCK)
	LEFT JOIN
		RollsMary.dbo.mAgentExt mae WITH (NOLOCK) ON a.wAgentCodeIn = mae.wAgentCodeIn
	LEFT JOIN 
		RollsMary.dbo.mAgentIdentity mi ON a.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
    LEFT JOIN
    	cteMLookup luAL ON luAL.wType = 'AGENTLEVEL' AND luAL.wCode = a.wLevelType
    LEFT JOIN
    	cteMLookup luAT ON luAT.wType = 'AGENTTYPE' AND luAT.wCode = a.wLevelType
	LEFT JOIN 
		@sExcludeLineGrp selg ON selg.wLineGrp = a.wLineGrp
    LEFT JOIN cteLineGrp c
        ON c.wLineGrp = a.wLineGrp
    LEFT JOIN cteLineGrp cc
        ON cc.wLineGrp = a.wShareGrp
    WHERE a.wType = 'AGENT'
    AND a.wStatus IN ('A','I')
    --AND c.wLineGrp IS NULL
    --AND cc.wLineGrp IS NULL
    AND a.wAgentLevel >= 3 
	AND a.wAgentCodeIn = @sAgentCodeIn

	IF object_id('tempdb..#sLabel') IS NOT NULL
		DROP TABLE #sLabel

END


GO
