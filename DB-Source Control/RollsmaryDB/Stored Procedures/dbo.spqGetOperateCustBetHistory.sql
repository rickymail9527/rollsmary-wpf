SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetOperateCustBetHistory]
(
    @pOperateTranRID	BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
    @sDt			DATETIME2,
    @sCustomerRID	BIGINT

    -- dun use rowid as distrubuted envirnoment caused problem
    SELECT
           @sDt = wCurDatetime,
           @sCustomerRID = wCustomerRID
    FROM eOperateTran
    WHERE rowid = @pOperateTranRID

    SELECT
    TOP 5
           ot.wCurDateTime,
           otd.wGameSite,
           ot.wMutiplyPercentage,
           ot.wCapitalHKD,
           ot.wWinLossHKD,
		 ot.wRollingHKD,
           otd.wCustBetRemark
    FROM
           eOperateTran ot
           LEFT JOIN eOperateTranDtl otd
           ON ot.RowID = otd.wOperateTranRID
          AND ot.wLastSeqNo = otd.wSeqNo
    WHERE
    ot.wCurDateTime <= @sDt
AND ot.RowID != @pOperateTranRID
AND ot.wCustomerRID = @sCustomerRID
    ORDER BY
             ot.wCurDateTime DESC

END



GO
