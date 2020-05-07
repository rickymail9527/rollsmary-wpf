SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCustWinLossRemark] (
	 @pPitTranRID BIGINT = 0,
	 @pRecType	VARCHAR(10) = ''
	 --@pPageSize INT = 20,
	 --@pPageNum INT = 1
 )
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE	
	@sPitTranRID BIGINT = @pPitTranRID,
	@sRecType VARCHAR(10) = @pRecType;
	--@sPageSize	INT = @pPageSize,
	--@sPageNum INT = @pPageNum;

	---OLD result ref.
	 --SELECT RowID,
		--   wCustWinLossTranRID,
		--   wRemarkType,
		--   wInputType,
		--   wAction,
		--   wAmt,
		--   wAmtType,
		--   wSeqNo,
		--   wUpdDt,
		--   wDate,
		--   wIsAddCapital
		--  FROM cteAllCustWinLossRemark
		--  WHERE wCustWinLossTranRID = @pTranRID
		--  AND wInputType = ''

	 SELECT 
		RowID,
		ptc.PitTranRID AS wCustWinLossTranRID, -- even the RID name has changed in new table, old name is still reserved for Rollex compatibility
		ptc.RecType AS RemarkType,
		ptc.LeaveAction AS wAction,
		ptc.Amt AS wAmt,
		ptc.AmtType	AS wAmtType,
		CAST (ptc.SeqNo AS SMALLINT) AS wSeqNo,
		ptc.UpdDT AS wUpdDt,
		ptc.PitDate AS wDate,
		ptc.IsAddCapital AS wIsAddCapital,
		CAST ('' AS VARCHAR(10) ) AS wInputType
		FROM SUNERP.dbo.PitTranCapital ptc WITH (NOLOCk)
		WHERE 
		(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
		AND
		(@sRecType ='' OR ptc.RecType = @sRecType)

END
GO
