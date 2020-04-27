SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetCreditApplicationList]
(   
	  @pAgentCodeIn VARCHAR(14),
	  @pCreditType VARCHAR(10),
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
		RefNo,
		cp.EffectiveDate,
		cp.CreditExpiryDate,
		AppliedAmt
	FROM
		[dbo].[CreditApplication] cp
	WHERE
		(@sRecStatusKeys = '' OR cp.RecStatus IN (SELECT RecStatusKey FROM @selectedRecStatuses))
	AND
		(ISNULL(@pCreditType, '') = '' OR cp.CreditType = @pCreditType)
	AND
		(ISNULL(@pAgentCodeIn, '') = '' OR cp.AgentCodeIn = @pAgentCodeIn)
	AND
		((@pIsCompleted IS NULL) OR (@pIsCompleted = 1 AND CreditTranRID IS NOT NULL) OR (@pIsCompleted = 0 AND CreditTranRID IS NULL))
	ORDER BY CurDateTime DESC
END
GO
