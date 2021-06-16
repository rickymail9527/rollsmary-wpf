SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTranWithSameRefNo]
	@pRowID Bigint,
	@pRefNo AS varchar(15)
AS
    SET NOCOUNT ON;
	SET @pRefNo=ISNULL(@pRefNo,'');

	;WITH cteAllChipTran AS (
		SELECT RowID, wRefNo FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT COUNT(*) AS wRecordCount
	FROM cteAllChipTran
	WHERE RowID=@pRowID AND
	      (@pRefNo='' OR wRefNo=@pRefNo)

RETURN 0
GO
