SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentChipsByCageWithCompNo]
(
/*From Rollex.Web\Services\Wcf.QuerySP.cs  --> GetAgentChipsByCageWithCompNo*/
	@pAgentCodeIn		AS VARCHAR(20),
	@pCompNo			AS INT,
    @pCurrCode			AS VARCHAR(5) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dLocationGrp  AS VARCHAR(15);

	SELECT TOP 1 @dLocationGrp  = wLocationGrp FROM [dbo].[mCompany] WHERE wCompNo = @pCompNo;

	WITH cteAgentBal AS (
    	SELECT
        	wCompNo, wCurrCode, wStoreCashChip, wHoldChipAmt
        FROM
        	mAgentBal WITH (NOLOCK)
        WHERE
        	wAgentCodeIn = @pAgentCodeIn
        AND
        	wCurrCode = @pCurrCode
    )
	SELECT
    	ROW_NUMBER() OVER (ORDER BY  comp.wSortSeq) AS RowID,
        comp.wCompNo, comp.wCName AS wCompCName,
        cage.wCName AS wCageCName, cage.wCageCodeIn,
        @pAgentCodeIn AS wAgentCodeIn,
        --chip.wChipCode, 
        --ISNULL(chip.wIAmount, 0) AS wIAmount, 
        ISNULL(ab.wStoreCashChip, 0) AS wBAmount,
        wBAmountBindMax = CAST(
        CASE WHEN ISNULL(a.wStoreNegative,'') = 'Y' 
        	THEN dbo.fnMaximum(0, ISNULL(ab.wStoreCashChip, 0) - ISNULL(a.wStoreNegativeAmt, 0))
            ELSE dbo.fnMaximum(0, ISNULL(ab.wStoreCashChip, 0)) END AS NUMERIC(22, 6)),
        wWithdrawAmt = CAST(0 AS NUMERIC(18, 4)),
        aComp.wAgentCodeIn AS wStoreCardCodeIn,
        a.wLineGrp,
        'Y' AS wHasRight
    FROM
    	mCage cage
    INNER JOIN
    	mCompany comp ON comp.wCompNo = cage.wCompNo AND comp.wStatus = 'A' AND comp.wLocationGrp = @dLocationGrp
    LEFT JOIN
    	cteAgentBal ab ON comp.wCompNo = ab.wCompNo 
    LEFT JOIN
    	mAgent a WITH (NOLOCK) ON a.wAgentCodeIn = @pAgentCodeIn
    LEFT JOIN
    	mAgent aComp WITH (NOLOCK) ON aComp.wCompNo = comp.wCompNo AND aComp.wType='STOREC'

END
GO
