SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetCreditApplicationList]
(   
	  @pAgentCodeIn VARCHAR(14),
	  @pCurrCode VARCHAR(3),
	  @pSubRecType VARCHAR(30),
	  @pRecStatusKeys VARCHAR(20),
	  @pIsCompleted BIT
)
AS
BEGIN
SET NOCOUNT ON
	--DECLARE @result TABLE(
	--	RowID BIGINT,
	--	CreditTranRID BIGINT,
	--	RefNo VARCHAR(30),
	--	CreatedBy BIGINT,
	--	CreatedByName NVARCHAR(30),
	--	RecStatus CHAR(1),
	--	CreditType VARCHAR(10),
	--	CurDateTime DATETIME,
	--	AgentCodeIn VARCHAR(14),
	--	AgentCode_Display NVARCHAR(30),
	--	AgentCName NVARCHAR(50),
	--	AgentEName NVARCHAR(40),
	--	AgentNickName NVARCHAR(40),
	--	AgentAccountType VARCHAR(10),
	--	AgentType VARCHAR(15),
	--	CurrCode VARCHAR(3),
	--	AppliedAmt NUMERIC(18,4),
	--	AppliedBy BIGINT,
	--	AppliedByName NVARCHAR(30),
	--	AppliedDt DATETIME2,
	--	AgentAccountTypeLabelTitle NVARCHAR(50),
	--	AgentAccountTypeLabelFontColor VARCHAR(20),
	--	AgentAccountTypeLabelBackGroundColor VARCHAR(20),
	--	AgentTypeLabelTitle NVARCHAR(50),
	--	AgentTypeLabelFontColor VARCHAR(20),
	--	AgentTypeLabelBackgroundColor VARCHAR(20)
	--)
	--SELECT * FROM @result
	DECLARE @sRecStatusKeys VARCHAR(20)

	SET @sRecStatusKeys = ISNULL(@pRecStatusKeys, '')
	DECLARE @selectedRecStatuses TABLE(
		RecStatusKey CHAR(1)
	)
	IF @sRecStatusKeys <> ''
	BEGIN
	INSERT INTO
		@selectedRecStatuses
	SELECT item FROM dbo.fnSplit(@pRecStatusKeys,'|') WHERE item <> ''
	END
		
	SELECT
		cp.RowID,
		aga.RefNo,
		STRING_AGG(CONVERT(VARCHAR(MAX),cadtl.MainType), '|')  MainType,
		STRING_AGG(CONVERT(NVARCHAR(MAX), mlp.Title), '|')  MainTypeString,
		cadtl.SubType,
		cp.CreditExpiryDate,
		cp.AppliedAmt
	FROM
		[dbo].[AgentApplication] aga
	INNER JOIN
		[dbo].[CreditApplication] cp
	ON
		(aga.AppRID = cp.RowID AND aga.RecType = 'CREDIT_APP')
	INNER JOIN
		[dbo].CreditApplicationDtl cadtl
	ON cp.RowID = cadtl.RefRID
	INNER JOIN 
		SUNERP.dbo.LookUpItem mlp
	ON mlp.RecCode = cadtl.MainType 
	WHERE
		(@sRecStatusKeys = '' OR EXISTS(SELECT 1 FROM @selectedRecStatuses WHERE RecStatusKey = aga.RecStatus))
	AND
		(ISNULL(@pSubRecType, '') = '' OR aga.SubRecType = @pSubRecType)
	AND
		(ISNULL(@pAgentCodeIn, '') = '' OR aga.AgentCodeIn = @pAgentCodeIn)
	AND
		((@pIsCompleted IS NULL) OR (@pIsCompleted = 1 AND cp.CreditTranRID IS NOT NULL) OR (@pIsCompleted = 0 AND CreditTranRID IS NULL))
	AND 
		((mlp.RecType = 'CREDIT_APP_LONG_MAIN_TYPE' AND @pSubRecType = 'CREDIT_LONG_APP') OR (mlp.RecType = 'CREDIT_APP_TEMP_MAIN_TYPE' AND @pSubRecType = 'CREDIT_TEMP_APP'))
	AND
		(cadtl.RecStatus = 'A')
	AND 
		(cp.CurrCode = @pCurrCode)
	GROUP BY
		cp.RowID,
		aga.RefNo,
		cadtl.SubType,
		cp.CreditExpiryDate,
		cp.AppliedAmt,
		aga.UpdDt
	ORDER BY aga.UpdDt DESC
END
GO
