SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentChipsByCage]
(
	/*
		exec dbo.spqGetAgentChipsByCage '', 'mac01', 'HKD'
		exec dbo.spqGetAgentChipsByCage '', 'philip01', 'PHP'
		exec dbo.spqGetAgentChipsByCage '', 'philip02', 'PHP'
	*/
	@pAgentCodeIn				AS VARCHAR(14),
	@pLocationGrp				AS VARCHAR(15),
    @pCurrCode					AS VARCHAR(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	Declare @sAddnLocationGrp varchar(15)
	SET @sAddnLocationGrp = ''
	--IF (@pLocationGrp = 'philip01') BEGIN
	--	SET @sAddnLocationGrp = 'philip02'
	--END
	--ELSE IF (@pLocationGrp = 'philip02') BEGIN
	--	SET @sAddnLocationGrp = 'philip01'
	--END


	------------------------------
	IF ISNULL(@pCurrCode, '') = '' BEGIN
    	SELECT TOP 1 @pCurrCode = wCurrCode FROM mCompany WHERE wLocationGrp = @pLocationGrp AND wStatus = 'A' ORDER BY wMain DESC, wCompNo
    END

	;WITH cteAgentBal AS (
    	SELECT
        	wCompNo, wCurrCode, wStoreCashChip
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
    	mCompany comp ON comp.wCompNo = cage.wCompNo AND comp.wStatus = 'A' AND comp.wLocationGrp In (@pLocationGrp, @sAddnLocationGrp)
    LEFT JOIN
    	cteAgentBal ab ON comp.wCompNo = ab.wCompNo
    LEFT JOIN
    	mAgent a WITH (NOLOCK) ON a.wAgentCodeIn = @pAgentCodeIn
    LEFT JOIN
    	mAgent aComp WITH (NOLOCK) ON aComp.wCompNo = comp.wCompNo AND aComp.wType='STOREC'
    	
END



GO
