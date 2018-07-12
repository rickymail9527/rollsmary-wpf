SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))

    /****** Script for SelectTopNRows command from SSMS  ******/
	;WITH cteAllChipIntTmp AS (
		SELECT RowID, wBatch, wYear, wMonth FROM dbo.eChipIntTmp AS ecit WITH (nolock)
		UNION ALL
		SELECT RowID, wBatch, wYear, wMonth FROM arch.vwChipIntTmp AS vcit WITH (nolock) WHERE @sUseArch = 'Y'
	)
	SELECT TOP 1 @pRtnBatchNo = ecit.wBatch FROM cteAllChipIntTmp ecit WHERE ecit.wYear = @pYear AND ecit.wMonth = @pMonth

	SELECT @pRtnBatchNo
END
GO
