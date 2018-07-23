CREATE PROCEDURE [spq].[GetChipIntTmpBatchNo]
(
	--@pRowID		  AS BIGINT,
	@pYear AS VARCHAR(4),
	@pMonth AS VARCHAR(2),
	@pRtnBatchNo         NVARCHAR(30) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON	
    /****** Script for SelectTopNRows command from SSMS  ******/
	SELECT TOP 1 @pRtnBatchNo = ecit.wBatch FROM dbo.eChipIntTmp ecit WHERE ecit.wYear = @pYear AND ecit.wMonth = @pMonth

	SELECT @pRtnBatchNo
END