SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--UI: MDWinLossWin
CREATE PROCEDURE [spq].[GetMDAgentCredit_AgentCodeIn]

	--exec [spq].[GetMDAgentCredit_AgentCodeIn] '1000010180','','',1,20
	--exec [spq].[GetAgentCredit_AgentCodeIn] '1000010180',''
	@pAgentCodeIn	VARCHAR(14),
	@pLineGrp		NVARCHAR(10),
	@pSort VARCHAR(200),
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
	SET NOCOUNT ON;
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pLineGrp = ISNULL(@pLineGrp ,'');

	Declare @FromDate Datetime;
	Declare @ToDate	Datetime;

	Set @FromDate = DATEADD(mm, DATEDIFF(mm, 0, DATEADD(MONTH, -3, GETDATE())), 0);
	Set @ToDate = GETDATE();

	IF @pPageSize <= 0
			SET @pPageSize = 0;
	
	With cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCageCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt, wMthInterestAmt, wUpdDt,
		wMasterCasinoCreditAmt, wRemark, wURemark, wCreditAmtForeign, wIOUContractNo, wForeignCapitalAmt, wCurrCode, wStatus,
		wCurDateTime, wCreateDate, wUpdBy
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCageCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt, wMthInterestAmt, wUpdDt,
		-- wMasterCasinoCreditAmt, wRemark, wURemark, wCreditAmtForeign, wIOUContractNo, wForeignCapitalAmt, wCurrCode, wStatus,
		-- wCurDateTime, wCreateDate, wUpdBy 
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	), cteAllCreditTranPreset AS (
		SELECT RowID, wCreditTranRefRID, wRemark FROM dbo.eCreditTranPreset AS ectp WITH (nolock)
		UNION ALL
		SELECT RowID, wCreditTranRefRID, wRemark FROM arch.vwCreditTranPreset AS vctp WITH (nolock)
	),cteData As(
	SELECT ct.RowID,ct.wCageCodeIn,ct.wAgentCodeIn,
			/*wCreditDay = ISNULL(ps.wCreditDay,0),*/ ct.wCreditAmt, wCashLoanAmt = ISNULL(ct.wCashLoanAmt,0),
			ct.wCapitalAmt,	ISNULL(ct.wCreditCapitalAmt,0) AS wCreditCapitalAmt,
			ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt,u.wCName AS wUserCName,
			ISNULL(agBal.wStoreCashChip,0) AS wStoreCashChip,ct.wUpdDt,
			ISNULL(ct.wMasterCasinoCreditAmt,0) AS wMasterCasinoCreditAmt,
			/*ISNULL(ps.wPenaltyRate,0) AS wPercent,*/
			CASE WHEN ectp.RowID IS NULL THEN ISNULL(ct.wRemark, '') ELSE ISNULL(ectp.wRemark, '') END as wRemark,  
			ISNULL(ct.wURemark, '') as wURemark, ISNULL(ct.wCreditAmtForeign,0) AS wCreditAmtForeign, 
			a.wAgentCode, a.wCName,	ct.wIOUContractNo, ISNULL(ct.wForeignCapitalAmt,0) AS wForeignCapitalAmt
			,ct.wCurrCode, ct.wStatus, ISNULL(ct.wCurDateTime, ct.wCreateDate) AS wSetAmtDate
	FROM
		cteAllCreditTran ct
	INNER JOIN
		dbo.mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		dbo.mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	LEFT JOIN 
		cteAllCreditTranPreset ectp ON ectp.wCreditTranRefRID = ct.RowID
	LEFT JOIN 
		  (SELECT wAgentCodeIn,SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
		  SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
		  SUM(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,SUM(wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
		  FROM dbo.mAgentBal ma
		  LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
				) mcp
				ON ma.wCurrCode = mcp.wCurr
		   WHERE ma.wAgentCodeIn = @pAgentCodeIn
		   
		   GROUP BY wAgentCodeIn)
		   agBal ON ct.wAgentCodeIn = agBal.wAgentCodeIn
	WHERE (ct.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND
		  (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
		  AND (
			  ct.wStatus = 'O'
			  OR (
				ct.wStatus = 'C'
				AND ISNULL(ct.wCurDateTime, ct.wCreateDate) >= @FromDate 
				AND ISNULL(ct.wCurDateTime, ct.wCreateDate) <= @ToDate
			  )
		  )
	--ORDER BY ct.wStatus DESC, ct.wCurDateTime DESC
	),cteCnt
		AS ( SELECT   COUNT(*) AS wRecordCount
			FROM     cteData cd
			)
	 SELECT  *
            FROM    cteData cd ,
                    cteCnt cc
            ORDER BY cd.wStatus DESC, cd.wSetAmtDate DESC

	OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION
				( RECOMPILE );
END

GO
