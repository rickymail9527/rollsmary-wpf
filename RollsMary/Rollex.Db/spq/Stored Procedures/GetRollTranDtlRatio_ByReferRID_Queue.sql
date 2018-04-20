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
	SELECT [RowID]
      ,[wReferRID]
      ,[wRollTypeCode]
      ,[wRollInput]
      ,[wRollRatio]
      ,[wRatio]
      ,[wUpdBy]
      ,[wUpdDt]
	FROM [dbo].[eRollTranDtlRatio]
	WHERE wReferRID = @pReferRID;
END
