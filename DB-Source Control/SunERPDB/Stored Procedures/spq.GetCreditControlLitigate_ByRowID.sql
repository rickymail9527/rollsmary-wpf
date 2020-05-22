SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlLitigate_ByRowID]
/*
	Description:
	************
	This SP Get records from  dbo.CreditControlLitigate

	Remarks: 
	********
	用法:
	case 1: 新增時 -> @pRowID : 0 , @pAgentCodeIn 照入
	case 2: GET 現有RECORD 時 -> @pRowID , @pAgentCodeIn 都照入


	Example Execution:
	******************
	case 1:
	EXEC [spq].[GetCreditControlLitigate_ByRowID] 0 , 1000010317
	case 2:
	EXEC [spq].[GetCreditControlLitigate_ByRowID] 10000000010000 , 1000010317


	*/
    @pRowID BIGINT,
	@pAgentCodeIn VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;
	
	DECLARE 
	@sRowID BIGINT = @pRowID,
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	@sNow  DATETIME2(7) = dbo.fnUTC8Now(),
	@sNowDate DATE = CAST(dbo.fnUTC8Now() AS DATE) 

	/*
	DECLARE @sResult TABLE
	(
		RowID					BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		CrtTimestamp			DATETIME2(7),
		AgentCodeIn				VARCHAR(14),
		AgentCodeDisplay		NVARCHAR(30),		-- 户口
		-- additional data
		CreditAmt				NUMERIC(22,4),		-- 批額  跟V4LIST  CreditAmt (信貸額)
		IsMarkerPause			CHAR(1)	,			-- 停M

		LitigateStartDate		DATE,		-- 開始訴訟日期
		LitigateEndDate			DATE,		-- 訴訟結束日期
		CaseLocation			NVARCHAR(200),		-- 案件地區
		CaseRefNo				VARCHAR(50),		-- 案件編號
		LitigateRemark			NVARCHAR(2000),		-- 備註
		LawFirm					NVARCHAR(2000),		-- 律師樓
		LoanCertCurrCode		VARCHAR(3),			-- 借款憑證CurrCode
		LoanCertAmt				NUMERIC(18,4),		-- 借款憑證金額
		CaseInterestCurrCode	VARCHAR(3),			-- 案件利益CurrCode
		CaseInterestAmt			NUMERIC(18,4),		-- 案件利益值
		RecStatus				CHAR(1),
		UpdBy					BIGINT,
	    UpdDT					DATETIME2(7)
	)
	*/


	CREATE TABLE #sCurrRate_CreditAmt
	(
		CurrCode VARCHAR(3),
		FxRate DECIMAL(18,6),
		ToCurrCode VARCHAR(3)
	)

	CREATE TABLE #sCreditAmt(
		AgentCodeIn	VARCHAR(14),
		CreditAmt		NUMERIC(22,4)
	)


	-- CreditAmt 相關用既CurrList
	INSERT INTO #sCurrRate_CreditAmt
	(
	    CurrCode,
	    FxRate,
	    ToCurrCode
	)
	SELECT 
		wCurrCode AS CurrCode,
		wFxRate AS FxRate,
		wToCurrCode AS ToCurrCode
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')




	INSERT INTO	#sCreditAmt
	(
	    AgentCodeIn,
	    CreditAmt
	)
	SELECT
	ect.wAgentCodeIn AS wAgentCodeIn,
	SUM(ect.wCreditAmt * 1/scrca.FxRate) AS CreditAmt
	FROM  
	RollsMary.dbo.eCreditTran ect
	INNER JOIN #sCurrRate_CreditAmt scrca 
		ON scrca.CurrCode = 'HKD'
		AND ect.wCurrCode = scrca.ToCurrCode
	WHERE 
	ect.wAgentCodeIn = @sAgentCodeIn
	AND
	ect.wStatus = 'O'
	GROUP BY ect.wAgentCodeIn



	SELECT
	ISNULL(sccl.RowID, 0) AS RowID,
    ISNULL(sccl.CompNo, 0 ) AS CompNo,
    ISNULL(sccl.CageCodeIn, '') AS CageCodeIn,
    ISNULL(sccl.CrtTimestamp, @sNow) AS CrtTimestamp,
    ma.wAgentCodeIn AS AgentCodeIn,
	ISNULL(ma.wAgentCode_Display, N'') AS AgentCodeDisplay,
	ISNULL(sca.CreditAmt, 0) AS CreditAmt,
	ISNULL(mae.wStopM, 'N') AS IsMarkerPause,
    ISNULL(sccl.LitigateStartDate, @sNowDate) AS LitigateStartDate,
    sccl.LitigateEndDate,
    ISNULL(sccl.CaseLocation, N'') AS CaseLocation,
    ISNULL(sccl.CaseRefNo, '') AS CaseRefNo,
    ISNULL(sccl.LitigateRemark, N'') AS LitigateRemark,
    ISNULL(sccl.LawFirm , N'') AS LawFirm,
    ISNULL(sccl.LoanCertCurrCode, '') AS LoanCertCurrCode,
    ISNULL(sccl.LoanCertAmt, 0) AS LoanCertAmt,
    ISNULL(sccl.CaseInterestCurrCode, '') AS CaseInterestCurrCode,
    ISNULL(sccl.CaseInterestAmt , 0) AS CaseInterestAmt,
    ISNULL(sccl.RecStatus,'') AS RecStatus,
    ISNULL(sccl.UpdBy, 0 ) AS UpdBy,
    ISNULL(sccl.UpdDT, @sNow) AS UpdDT
	FROM RollsMary.dbo.mAgent AS ma 
	INNER JOIN RollsMary.dbo.mAgentExt mae 
		ON mae.wAgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN #sCreditAmt AS sca 
		ON sca.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.CreditControlLitigate AS sccl
		ON sccl.AgentCodeIn = ma.wAgentCodeIn
		AND sccl.RowID = @sRowID
	WHERE
	ma.wAgentCodeIn = @sAgentCodeIn
		
	
	
	
	IF OBJECT_ID('tempdb..#sCurrRate_CreditAmt') IS NOT NULL
		DROP TABLE #sCurrRate_CreditAmt
	IF OBJECT_ID('tempdb..#sCreditAmt') IS NOT NULL
		DROP TABLE #sCreditAmt

		

END
GO
