SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetChipTranMapping_ByAgent_Offline]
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
		cteAllWriteChipTran AS (
			SELECT RowID, wAgentCodeIn, wCurrCode, wType, wStatus FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurrCode, wType, wStatus FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (NOLOCK) 
		),
		cteAllReadChipTran AS (
			SELECT ect.RowID, ect.wAgentCodeIn, ect.wCurrCode, ect.wType, ect.wStatus FROM dbo.eChipTran AS ect WITH (NOLOCK)
			LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
			WHERE wct.RowID IS NULL
			UNION ALL
			SELECT vct.RowID, vct.wAgentCodeIn, vct.wCurrCode, vct.wType, vct.wStatus FROM arch.vwChipTran AS vct WITH (NOLOCK) 
			LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = vct.RowID
			WHERE wct.RowID IS NULL
		),
		cteAllChipTran AS (
			SELECT RowID, wAgentCodeIn, wCurrCode, wType, wStatus FROM cteAllWriteChipTran
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurrCode, wType, wStatus FROM cteAllReadChipTran 
		),
		cteAllChipTranMapping AS (
			SELECT RowID, wChipTranRid, wType, wRefRid, wRefNo FROM RollsMary.dbo.eChipTranMapping AS ect WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wChipTranRid, wType, wRefRid, wRefNo FROM RollsMary.arch.vwChipTranMapping AS vct WITH (NOLOCK) 
			UNION ALL
            SELECT RowID, wChipTranRid, wType, wRefRid, wRefNo FROM RollsMary_Offline.dbo.eChipTranMapping AS ect WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wChipTranRid, wType, wRefRid, wRefNo FROM RollsMary_Offline.arch.vwChipTranMapping AS vct WITH (NOLOCK) 
		),
		cteAllIOUTran AS (
		  SELECT RowID, wTranType, wStatus FROM RollsMary.dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wTranType, wStatus FROM RollsMary.arch.vwIOUTran AS vit WITH (NOLOCK)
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
