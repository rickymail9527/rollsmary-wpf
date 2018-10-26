CREATE PROCEDURE [spq].[GetChipTranMapping_ByChipTranRID]
	@pChipTranRID BIGINT,
	@pType		  VARCHAR(10)
AS
	SET NOCOUNT ON;


BEGIN

	DECLARE @sRefNo VARCHAR(20)

	SELECT @sRefNo = ect.wRefNo FROM dbo.eChipTran ect WHERE ect.RowID = @pChipTranRID
	;WITH
		cte_ChipTranI
		AS (SELECT ect.RowID
			FROM dbo.eChipTran ect
			WHERE ect.wRefNo = @sRefNo
		   )

	SELECT ectm.RowID,
		   ectm.wChipTranRid,
		   ectm.wType,
		   ectm.wRefRid,
		   ectm.wRefNo,
		   eit.wTranType
	FROM dbo.eChipTranMapping ectm
	INNER JOIN cte_ChipTranI cti
		ON ectm.wChipTranRid = cti.RowID
	INNER JOIN dbo.eIOUTran AS eit
		ON eit.RowID = ectm.wRefRid
	WHERE ectm.wType = @pType;

END