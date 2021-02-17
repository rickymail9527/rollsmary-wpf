SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCustomerChipsByCage]
(
	@pCustomerRid				AS BIGINT,
	@pLocationGrp				AS VARCHAR(15),
    @pCurrCode					AS VARCHAR(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	IF ISNULL(@pCurrCode, '') = '' BEGIN
    	SELECT TOP 1 @pCurrCode = wCurrCode FROM mCompany WHERE wLocationGrp = @pLocationGrp AND wStatus = 'A' ORDER BY wMain DESC, wCompNo
    END

	;WITH cteCustomerBal AS (
    	SELECT
        	wCompNo, wCurrCode, wTelBChip
        FROM
        	mCustomerBal  WITH (NOLOCK)
        WHERE
        	wCustomerRID = @pCustomerRid
        AND
        	wCurrCode = @pCurrCode
    )

	SELECT
    	ROW_NUMBER() OVER (ORDER BY  comp.wSortSeq) AS RowID,
        comp.wCompNo, comp.wCName AS wCompCName,
        cage.wCName AS wCageCName, cage.wCageCodeIn,
        @pCustomerRid AS wCustomerRid,
        --chip.wChipCode, 
        --ISNULL(chip.wIAmount, 0) AS wIAmount, 
        ISNULL(ab.wTelBChip, 0) AS wBAmount,
        aComp.wAgentCodeIn AS wStoreCardCodeIn,
		ma.wLineGrp,
        'Y' AS wHasRight
    FROM
    	mCage cage
    INNER JOIN
    	mCompany comp ON comp.wCompNo = cage.wCompNo AND comp.wStatus = 'A' AND comp.wLocationGrp = @pLocationGrp
    LEFT JOIN
    	cteCustomerBal ab ON comp.wCompNo = ab.wCompNo
    LEFT JOIN 
		mCustomer mc ON mc.RowID = @pCustomerRid 
	LEFT JOIN 
		dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = mc.wAgentCodeIn
    LEFT JOIN
    	mAgent aComp WITH (NOLOCK) ON aComp.wCompNo = comp.wCompNo AND aComp.wType='STOREC'
    	
END



GO
