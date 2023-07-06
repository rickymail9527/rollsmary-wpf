SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetSMSChipBalance]
(
	/*
		exec spq.GetSMSChipBalance 1000010180
	
	*/
	@pAgentCodeIn AS			NVARCHAR(18)
)
AS
BEGIN
	SET NOCOUNT ON;
    
		DECLARE @results varchar(500), @sCFLabel VARCHAR(30)
		SELECT DISTINCT @results = coalesce(@results + ',', '') +  wCurrCodeAvailable
		FROM mCompany GROUP BY wCurrCodeAvailable

		----------------------------------------------------------------------------------------------------------------------------------------------
		--get cf label
		SELECT @sCFLabel = mai.wType
		FROM RollsMary.dbo.mAgentIdentity AS mai
		WHERE mai.wValue = 'Y'
		AND mai.wAgentCodeIn = @pAgentCodeIn
		AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' )-- OP#45202[SMS]合資不活躍/合資不達標label
		----------------------------------------------------------------------------------------------------------------------------------------------
		IF (@sCFLabel IS NULL)
		BEGIN
			;WITH cteStore AS(
				SELECT cur.item + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip),0) AS NVARCHAR(30)) AS wAmt  
				
				FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
				LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
				ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @pAgentCodeIn
				GROUP BY cur.item,wCurrCode
				HAVING ISNULL(SUM(mab.wStoreCashChip),0) <> 0 
			)

			SELECT  @pAgentCodeIn AS wAgentCodeIn,ISNULL((SELECT wAmt + '||' FROM (
				SELECT * FROM cteStore 
				) mab 
			GROUP BY wAmt FOR XML PATH('')), '') AS wChipBalance
		END ELSE
        BEGIN
			;WITH cteStore AS(
				SELECT 'ALLSTORE' + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip * ISNULL( ca.wFxRate, 1 )),0) AS NVARCHAR(30)) AS wAmt  -- OP#45202[SMS]合資不活躍/合資不達標label結餘顯示, 折合港幣匯率
				
				FROM (SELECT item FROM dbo.fnSplit(@results,',')) cur
				LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
				ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @pAgentCodeIn
				LEFT JOIN dbo.fnGetCurrList_All('', 'HKD', '', '') as ca ON mab.wCurrCode = ca.wCurrCode--折合港幣匯率
				HAVING ISNULL(SUM(mab.wStoreCashChip * ISNULL( ca.wFxRate, 1 )),0) <> 0 
			)
			SELECT  @pAgentCodeIn AS wAgentCodeIn,ISNULL((SELECT wAmt + '||' FROM (
				SELECT * FROM cteStore 
				) mab 
			GROUP BY wAmt FOR XML PATH('')), '') AS wChipBalance
		END
END




GO
