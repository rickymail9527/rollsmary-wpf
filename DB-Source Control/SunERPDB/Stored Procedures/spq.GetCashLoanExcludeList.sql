SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanExcludeList]
(
	/*
		現金借貸白名單List
		exec [spq].[GetCashLoanExcludeList]
		@pFilterJson = N'
		{
			"AgentCodeIn": "1000010180",
			"RefNo": ""
		}'
	*/
	@pFilterJson					NVARCHAR(MAX)	= ''					-- 普通Filter Json
)
AS
BEGIN 
	SET NOCOUNT ON;

	/*
		DECLARE @RtnResult TABLE  (
			AgentCodeIn				VARCHAR(14),
			AgentCodeDisplay		NVARCHAR(30),
			AgentName				NVARCHAR(100),
			RefNo					VARCHAR(15),
			LoanDate				DATETIME2(7),
			CurrCode				VARCHAR(3),
			Amount					NUMERIC(18,4),
			Remark					NVARCHAR(1500),
			UpdDT					DATETIME2(7),
			UpdBy					BIGINT,
			UpdByName				NVARCHAR(30)
		)
	--*/

	DECLARE
		@sFilterJson					NVARCHAR(MAX)	= ISNULL(@pFilterJson, ''),		-- Filter
		
		-- Filter
		@sAgentCodeIn					VARCHAR(14) = '',		-- 戶口號碼		
		@sRefNo							VARCHAR(15) = ''		-- 單號


	IF (@sFilterJson <> '') BEGIN
		SELECT
			@sAgentCodeIn = ISNULL(AgentCodeIn, ''),			
			@sRefNo = ISNULL(RefNo, '')
		FROM OPENJSON(@sFilterJson) 
		WITH (
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 			
			RefNo					VARCHAR(15)		'$.RefNo'
		);
	END

	SELECT
		eit.wAgentCodeIn AS AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE ' (' + ISNULL(ma.wNickName, '') + ')' END AS AgentName,
		eit.wRefNo AS RefNo,
		eit.wCurDateTime AS LoanDate,
		eit.wCurrCode AS CurrCode,
		eit.wAmount AS Amount,
		ISNULL(eit.wRemark, '') AS Remark,
		clel.UpdDT,
		clel.UpdBy,
		ISNULL(mu.wCName, '') AS UpdByName
	FROM dbo.CashLoanExcludeLst clel
	INNER JOIN RollsMary.dbo.eIOUTran eit WITH (NOLOCK)
		ON eit.wRefNo = clel.RefNo
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = eit.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = clel.UpdBy
	WHERE 
		eit.wIOUType = 'CH'
		AND RIGHT(eit.wTranType, 1) = 'O'
		AND (@sAgentCodeIn = '' OR eit.wAgentCodeIn = @sAgentCodeIn)
		AND (@sRefNo = '' OR eit.wRefNo = @sRefNo)
		AND clel.RecStatus = 'A'

END
GO
