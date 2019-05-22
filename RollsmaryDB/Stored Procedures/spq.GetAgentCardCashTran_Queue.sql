SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardCashTran_Queue] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
    BEGIN TRANSACTION;

    ;WITH cteAllACCT AS
    (
	--    SELECT
	-- 	  vacct.RowID,
	-- 	  vacct.wCompNo,
	-- 	  vacct.wCageCodeIn,
	-- 	  vacct.wBal,
	-- 	  vacct.wCardCodeIn,
	-- 	  vacct.wCashInAmt,
	-- 	  vacct.wRemark,
	-- 	  vacct.wTxNo,
	-- 	  vacct.wUpdBy,
	-- 	  vacct.wUpdDt,
	-- 	  vacct.wCurDateTime
	--    FROM arch.vwAgentCardCashTran AS vacct
	--    WHERE vacct.RowID = @pRowID
	--    UNION ALL
	   SELECT
		  eacct.RowID,
		  eacct.wCompNo,
		  eacct.wCageCodeIn,
		  eacct.wBal,
		  eacct.wCardCodeIn,
		  eacct.wCashInAmt,
		  eacct.wRemark,
		  eacct.wTxNo,
		  eacct.wUpdBy,
		  eacct.wUpdDt,
		  eacct.wCurDateTime
	   FROM dbo.eAgentCardCashTran AS eacct
	   WHERE eacct.RowID = @pRowID
    )
    SELECT
	   [RowID],
	   [wCompNo],
	   [wCageCodeIn],
	   [wCardCodeIn],
	   [wCurDateTime],
	   [wCashInAmt],
	   [wBal],
	   [wRemark],
	   [wTxNo],
	   [wUpdBy],
	   [wUpdDt]
    FROM cteAllACCT
    WHERE RowID = @pRowID;
    COMMIT;
END;
GO
