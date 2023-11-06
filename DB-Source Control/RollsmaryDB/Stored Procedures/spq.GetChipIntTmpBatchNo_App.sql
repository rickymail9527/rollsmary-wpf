SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipIntTmpBatchNo_App]
(
	@pRowID			BIGINT,
	@pBatchNo		NVARCHAR(30),
	@pRtnBatchNo         NVARCHAR(30) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sTable VARCHAR(50),
	--		@sDateTime VARCHAR(20),
	--		@sUseArcheChipIntTmp VARCHAR(1);

	--SET @sTable = 'eChipIntTmp';
	--SET @sDateTime = CONCAT(@pYear, @pMonth, '01') ;
	--EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
	--					@pDateTime = @sDateTime,  -- varchar(20)
	--					@pUseArch =  @sUseArcheChipIntTmp OUTPUT;

    /****** Script for SelectTopNRows command from SSMS  ******/
	--;WITH cteAllChipIntTmp AS (
	--	SELECT RowID, wBatch, wYear, wMonth, wStatus FROM dbo.eChipIntTmp AS ecit WITH (nolock)
	--	--UNION ALL
	--	--SELECT RowID, wBatch, wYear, wMonth, wst FROM arch.vwChipIntTmp AS vcit WITH (nolock) WHERE @sUseArcheChipIntTmp = 'Y'
	--)
	SELECT TOP 1 @pRtnBatchNo = ecit.wBatch FROM eChipIntTmp ecit WHERE ecit.wStatus = 'C' AND ecit.wBatch = @pBatchNo AND ecit.RowID = @pRowID

	SELECT @pRtnBatchNo
END
GO
