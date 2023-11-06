SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBPlayTranDtl_Base] (
	/*
		for popup bplay
	*/
	
	@pBPlayTranRefNo VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;


	;With cteBPlayTran
	AS (
		SELECT otd.RowID, otd.wBPlayTranRID, ot.wRefNo, otd.wCapitalType, ot.wCapLimit, ot.wRollSource, ot.wRateType
			FROM eBPlayTran AS ot WITH (NOLOCK)
				INNER JOIN eBPlayTranDtl AS otd WITH (NOLOCK) ON ot.RowID = otd.wBPlayTranRID
			WHERE ot.wRefNo = @pBPlayTranRefNo
				
		UNION ALL
		SELECT otd.RowID, otd.wBPlayTranRID, ot.wRefNo, otd.wCapitalType, ot.wCapLimit, ot.wRollSource, ot.wRateType
			FROM arch.vwBPlayTran AS ot WITH (NOLOCK)
				INNER JOIN arch.vwBPlayTranDtl AS otd WITH (NOLOCK) ON ot.RowID = otd.wBPlayTranRID
			WHERE  ot.wRefNo = @pBPlayTranRefNo
	)

    SELECT bt.RowID,
           bt.wBPlayTranRID,
           bt.wRefNo,
           bt.wCapitalType,
           bt.wCapLimit,
           bt.wRollSource,
           bt.wRateType 
	FROM cteBPlayTran bt

END






GO
