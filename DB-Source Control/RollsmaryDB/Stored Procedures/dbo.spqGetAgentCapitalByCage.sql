SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentCapitalByCage]
(
	/*
		exec spqGetAgentCapitalByCage '1000048637'
	*/
	@pAgentCodeIn				AS VARCHAR(14)
)
AS
BEGIN
	SELECT
    	ROW_NUMBER() OVER (ORDER BY  comp.wSortSeq) AS RowID,
        comp.wCompNo, comp.wCName AS wCompCName,
        cage.wCName AS wCageCName, cage.wCageCodeIn,
        @pAgentCodeIn AS wAgentCodeIn,
        capital.wChipCode, ISNULL(capital.wYAmount, 0) AS wYAmount, ISNULL(capital.wFAmount, 0) AS wFAmount,ISNULL(capital.wSAmount, 0) AS wSAmount,
		ISNULL(capital.wCAmount, 0) AS wCAmount, ISNULL(capital.wHAmount, 0) AS wHAmount,ISNULL(capital.wOAmount, 0) AS wOAmount,
	    CAST(0 AS NUMERIC(18,4)) AS wWithdrawAmt,
        aComp.wAgentCodeIn AS wStoreCardCodeIn,
        a.wLineGrp,
        'Y' AS wHasRight
    FROM
    	mCage cage
    INNER JOIN
    	mCompany comp ON comp.wCompNo = cage.wCompNo AND comp.wStatus = 'A'
    LEFT JOIN
    	(SELECT
        	wCageCodeIn,
            wChipCode,
            SUM(CASE WHEN wType = 'Y' THEN (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount ) ELSE 0 END) AS wYAmount,	
            SUM(CASE WHEN wType = 'F' THEN (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END *  wAmount ) ELSE 0 END) AS wFAmount,	
			SUM(CASE WHEN wType = 'S' THEN (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount ) ELSE 0 END) AS wSAmount,	-- 股本
			SUM(CASE WHEN wType = 'C' THEN (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount ) ELSE 0 END) AS wCAmount,	-- 海外股本
			SUM(CASE WHEN wType = 'H' THEN (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount ) ELSE 0 END) AS wHAmount,
			SUM(CASE WHEN wType = 'O' THEN (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount ) ELSE 0 END) AS wOAmount			
			
        FROM
        	eCapitalTran
        WHERE
        	wAgentCodeIn = @pAgentCodeIn
        GROUP BY
        	wCageCodeIn, wChipCode
        ) AS capital ON capital.wCageCodeIn=cage.wCageCodeIn
    LEFT JOIN
    	mAgent a ON a.wAgentCodeIn = @pAgentCodeIn
    LEFT JOIN
    	mAgent aComp ON aComp.wCompNo = comp.wCompNo AND aComp.wType='STOREC'
END





GO
