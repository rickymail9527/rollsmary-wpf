SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
		cteAllChipTran AS (
			SELECT RowID, wAgentCodeIn, wCurrCode, wType, wStatus FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurrCode, wType, wStatus FROM arch.vwChipTran AS vct WITH (nolock) 
		),
		cteAllChipTranMapping AS (
			SELECT RowID, wChipTranRid, wType, wRefRid, wRefNo FROM dbo.eChipTranMapping AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wChipTranRid, wType, wRefRid, wRefNo FROM arch.vwChipTranMapping AS vct WITH (nolock) 
		),
		cteAllIOUTran AS (
		  SELECT RowID, wTranType, wStatus FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wTranType, wStatus FROM arch.vwIOUTran AS vit WITH (nolock)
		),
		cte_ChipTranI
		AS (SELECT ect.RowID
			FROM cteAllChipTran ect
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
	FROM cteAllChipTranMapping ectm
	INNER JOIN cte_ChipTranI cti
		ON ectm.wChipTranRid = cti.RowID
	INNER JOIN cteAllIOUTran AS eit
		ON eit.RowID = ectm.wRefRid
	WHERE ectm.wType = @pType;



GO
