SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtlRatio_ByReferRID_Queue]
(
	/*Get 所有Field, [eRollTranDtlRatio]
		For Sync to Cali sp */
	@pReferRID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/* 舊版 List<eRollTranDtlRatio> _rollRatioList = pDb.eRollTranDtlRatios.Where(c => c.wReferRID == _apiRollTranDtl.RowID).ToList();
		*/
     WITH cteAllRollTranDtlRatio AS (
		SELECT ertdr.RowID,
			  ertdr.wReferRID,
			  ertdr.wRollTypeCode,
			  ertdr.wRollInput,
			  ertdr.wRollRatio,
			  ertdr.wRatio,
			  ertdr.wUpdBy,
			  ertdr.wUpdDt FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT vrtdr.RowID,
			  vrtdr.wReferRID,
			  vrtdr.wRollTypeCode,
			  vrtdr.wRollInput,
			  vrtdr.wRollRatio,
			  vrtdr.wRatio,
			  vrtdr.wUpdBy,
			  vrtdr.wUpdDt FROM arch.vwRollTranDtlRatio AS vrtdr
	)
	SELECT rtdr.RowID
      ,rtdr.wReferRID
      ,rtdr.wRollTypeCode
      ,rtdr.wRollInput
      ,rtdr.wRollRatio
      ,rtdr.wRatio
      ,rtdr.wUpdBy
      ,rtdr.wUpdDt
	FROM cteAllRollTranDtlRatio AS rtdr
	WHERE rtdr.wReferRID = @pReferRID;
END
GO
