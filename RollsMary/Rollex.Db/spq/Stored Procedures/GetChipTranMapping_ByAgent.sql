CREATE PROCEDURE [spq].[GetChipTranMapping_ByAgent]
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode	  VARCHAR(3),
	@pType		  VARCHAR(10)

/*
		EXEC [spq].[GetChipTranMapping_ByAgent] '1000048718','HKD','IOU'
	*/
AS
	SET NOCOUNT ON;

	SET @pCurrCode = ISNULL(@pCurrCode, '');

	;WITH
		cte_ChipTranI
		AS (SELECT ect.RowID
			FROM dbo.eChipTran ect
			WHERE ect.wAgentCodeIn = @pAgentCodeIn
				  AND
				  (
					  ect.wCurrCode = @pCurrCode
					  OR @pCurrCode = ''
				  )
				  AND ect.wType = 'I'
				  AND ect.wStatus = 'O'
		   )
	SELECT ectm.RowID,
		   ectm.wChipTranRid,
		   ectm.wType,
		   ectm.wRefRid,
		   ectm.wRefNo,			
		   eit.wTranType,
		   eit.wStatus AS wIOUStatus
	FROM dbo.eChipTranMapping ectm
	INNER JOIN cte_ChipTranI cti
		ON ectm.wChipTranRid = cti.RowID
	INNER JOIN dbo.eIOUTran AS eit
		ON eit.RowID = ectm.wRefRid
	WHERE ectm.wType = @pType;