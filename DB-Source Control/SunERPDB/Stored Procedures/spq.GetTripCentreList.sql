SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTripCentreList]
	/*
	
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	旅程 list SP

	Remarks: 
	********
	


	Example Execution:
	******************
	EXEC [spq].[GetTripCentreList]  @pJson = '[{"RefNo":"","AgentCodeIn":"","CustName":"Cust","RecStatusStr":"PENDING|EDITING","StartDate":null,"EndDate":null}]',
									@pPageNum = 1,
									@pPageSize = 10

									
	
	*/
	@pJson			NVARCHAR(MAX),
	@pPageNum		INT,
	@pPageSize		INT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE
	@sJson	NVARCHAR(MAX) = ISNULL(@pJson, ''),
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	
	/*
	DECLARE @sResult TABLE (
		RowID	BIGINT,
		RefNo	VARCHAR(30),
		AgentCodeIn	VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentName	NVARCHAR(50),
		CustName	NVARCHAR(50),
		RecTitle	NVARCHAR(100),
		RecStatus	VARCHAR(20),
		StartDate	DATE,
		EndDate		DATE,
		Remark		Nvarchar(2000),
		CurrCodeDisplay	NVARCHAR(20),
		TtlCapitalAmt	NUMERIC(18,4),
		RollingAmt		NUMERIC(18,4),
		BonusShareAmt	NUMERIC(18,4),
		BonusShareSettleAmt	NUMERIC(18,4),
		UpdDT	DATETIME2(7),
		UpdByCName NVARCHAR(30),
		RecordCount		INT
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	DECLARE
	@sRefNo varchar(30) = '',
	@sAgentCodeIn VARCHAR(14) = '',
	@sCustName NVARCHAR(50) = '',
	@sRecStatusStr VARCHAR(200) = '',
	@sStartDate DATE = NULL,
	@sEndDate DATE = NULL;


	DECLARE @selectedRecStatuses TABLE(
		RecStatusKey VARCHAR(20)
	)
	

	
	IF (@sJson <> '') BEGIN
	SELECT
	@sRefNo = ISNULL(RefNo, ''),
	@sAgentCodeIn = ISNULL(AgentCodeIn, ''),
	@sCustName = ISNULL(CustName, ''),
	@sRecStatusStr = ISNULL(RecStatusStr, ''),
	@sStartDate = StartDate,
	@sEndDate = EndDate
	FROM OPENJSON(@sJson) 
	WITH (	
	RefNo	varchar(30)	'$.RefNo',
	AgentCodeIn	varchar(14)	'$.AgentCodeIn',
	CustName	NVARCHAR(50)	'$.CustName',
	RecStatusStr	VARCHAR(200)	'$.RecStatusStr',
	StartDate	DATE	'$.StartDate',
	EndDate	DATE	'$.EndDate'
	)
	END


	IF @sRecStatusStr <> ''
	BEGIN
	INSERT INTO
		@selectedRecStatuses
	SELECT item FROM dbo.fnSplit(@sRecStatusStr,'|') WHERE item <> ''
	END


	
	;WITH cteResult AS (
		SELECT
        tc.RowID,
        tc.RefNo,
		tc.AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		ma.wCName AS AgentName,
        tc.CustName,
		tc.RecTitle,
		tc.RecStatus,
        tc.StartDate,
        tc.EndDate,
        tc.Remark,
		mc.wCName AS CurrCodeDisplay,
        tc.TtlCapitalAmt,
        tc.RollingAmt,
        tc.BonusShareAmt,
        tc.BonusShareSettleAmt,
        tc.UpdDT,
		mu.wCName AS UpdByCName,
		tc.CrtTimestamp
		FROM dbo.TripCentre tc
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = tc.AgentCodeIn
		INNER JOIN RollsMary.dbo.mCurrency AS mc
			ON mc.wCurrCode = tc.CurrCode
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = tc.UpdBy
		LEFT JOIN @selectedRecStatuses AS srs
			ON tc.RecStatus = srs.RecStatusKey
		WHERE
        (@sRefNo = '' OR tc.RefNo = @sRefNo)
		AND 
		(@sAgentCodeIn = '' OR tc.AgentCodeIn = @sAgentCodeIn)
		AND 
		(@sCustName = '' OR tc.CustName LIKE '%'+ @sCustName + '%')
		AND 
		(@sStartDate IS NULL OR tc.StartDate >= @sStartDate)
		AND 
		(@sEndDate IS NULL OR tc.EndDate <= @sEndDate)
		AND 
		(@sRecStatusStr = '' OR srs.RecStatusKey IS NOT NULL)
	), tCount AS (
		SELECT
		COUNT(*) AS RecordCount
		FROM cteResult cr

	)
	SELECT
    cr.RowID,
    cr.RefNo,
    cr.AgentCodeIn,
    cr.AgentCodeDisplay,
    cr.AgentName,
    cr.CustName,
    cr.RecTitle,
    cr.RecStatus,
    cr.StartDate,
    cr.EndDate,
    cr.Remark,
    cr.CurrCodeDisplay,
    cr.TtlCapitalAmt,
    cr.RollingAmt,
    cr.BonusShareAmt,
    cr.BonusShareSettleAmt,
    cr.UpdDT,
    cr.UpdByCName,
	tc.RecordCount
	FROM cteResult cr, tCount tc
	ORDER BY cr.CrtTimestamp desc
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;




END
GO
