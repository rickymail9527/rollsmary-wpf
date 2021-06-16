

CREATE PROCEDURE [spq].[GetRoveCountryMapping] 
AS
BEGIN
	SET NOCOUNT ON

	SELECT [wCountryCode]
      ,[wPDFCode]
      ,[wName]
      ,[wSeqNo]
  FROM [RollsMary].[dbo].[mRoveCountryMapping]
   order by wPDFCode

END