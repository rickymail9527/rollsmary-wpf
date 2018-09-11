SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTranMapping_ByChipTranRID]
	@pChipTranRID BIGINT,
	@pType		  VARCHAR(10)
AS
	SET NOCOUNT ON;


BEGIN

	DECLARE @sRefNo VARCHAR(20)

	;WITH cteAllChipTran AS (
		SELECT RowID, wRefNo FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT @sRefNo = ect.wRefNo FROM cteAllChipTran ect WHERE ect.RowID = @pChipTranRID
	;WITH
		cteAllChipTran AS (
			SELECT RowID, wRefNo FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo FROM arch.vwChipTran AS vct WITH (nolock) 
		),
		cteAllChipTranMapping AS (
			SELECT RowID, wChipTranRid, wType, wRefRid, wRefNo FROM dbo.eChipTranMapping AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wChipTranRid, wType, wRefRid, wRefNo FROM arch.vwChipTranMapping AS vct WITH (nolock) 
		),
		cteAllIOUTran AS (
		  SELECT RowID, wTranType FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wTranType FROM arch.vwIOUTran AS vit WITH (nolock)
		),
		cte_ChipTranI
		AS (SELECT ect.RowID
			FROM cteAllChipTran ect
			WHERE  ISNULL(@sRefNo,'') != '' AND ect.wRefNo = @sRefNo 
		   )

	SELECT ectm.RowID,
		   ectm.wChipTranRid,
		   ectm.wType,
		   ectm.wRefRid,
		   ectm.wRefNo,
		   eit.wTranType
	FROM cteAllChipTranMapping ectm
	INNER JOIN cte_ChipTranI cti
		ON ectm.wChipTranRid = cti.RowID
	INNER JOIN cteAllIOUTran AS eit
		ON eit.RowID = ectm.wRefRid
	WHERE ectm.wType = @pType;

END

GO
