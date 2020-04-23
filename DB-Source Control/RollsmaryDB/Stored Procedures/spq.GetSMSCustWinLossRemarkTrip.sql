SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCustWinLossRemarkTrip] (@pTripRid AS BIGINT = 0)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH cteTripCWL AS
    (
	   SELECT etd.wTableRid AS wCustWinLossTranRid
	   FROM dbo.eTrip AS et
	   INNER JOIN dbo.eTripDtl AS etd ON etd.wTripRid = et.RowID
								  AND etd.wTableName = 'eCustWinLossTran'
	   WHERE et.RowID = @pTripRid
		    AND et.wStatus = 'A'
		    AND etd.wStatus = 'A'
    ),
		cteAllCustWinLossRemark AS
    (
	   SELECT
		  RowID,
		  wRemarkType,
		  wAmt,
		  wAmtType,
		  wIsAddCapital,
		  wAction,
		  wCustWinLossTranRID,
		  wSeqNo,
		  wInputType
	   FROM dbo.eCustWinLossRemark AS ect WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wRemarkType,
		  wAmt,
		  wAmtType,
		  wIsAddCapital,
		  wAction,
		  wCustWinLossTranRID,
		  wSeqNo,
		  wInputType
	   FROM arch.vwCustWinLossRemark AS vct WITH (NOLOCK)
    )
    SELECT
	   ecwlr.wRemarkType,
	   ecwlr.wAmtType,
	   SUM(ecwlr.wAmt) AS wAmt,
	   ecwlr.wIsAddCapital,
	   ecwlr.wAction,
	   ecwlr.wInputType
    FROM cteAllCustWinLossRemark ecwlr
    INNER JOIN cteTripCWL AS t ON t.wCustWinLossTranRid = ecwlr.wCustWinLossTranRID
    WHERE ecwlr.wInputType = ''
    GROUP BY ecwlr.wSeqNo,
		   ecwlr.wRemarkType,
		   ecwlr.wAmtType,
		   wIsAddCapital,
		   ecwlr.wAction,
		   ecwlr.wInputType
    ORDER BY ecwlr.wSeqNo,
		   ecwlr.wRemarkType,
		   ecwlr.wAmtType,
		   wIsAddCapital,
		   ecwlr.wAction,
		   ecwlr.wInputType;
END;


GO
