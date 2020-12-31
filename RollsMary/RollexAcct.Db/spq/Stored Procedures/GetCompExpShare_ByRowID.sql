CREATE PROCEDURE [spq].[GetCompExpShare_ByRowID]
(
-- 會計->公司比例設定 - > Dtl
	@pRowID bigint
)AS
BEGIN
	SET NOCOUNT ON;
	SELECT [RowID]
      ,[wCompNo]
      ,[wShareRate]
      ,[wEffectYearMth]
      ,[wExpireYearMth]
      ,[wUpdDt]
      ,[wUpdBy]
      ,[wOrdering]
      ,[wCompGrp]
  FROM [dbo].[CompExpShare]
  WHERE RowID = @pRowID;


END