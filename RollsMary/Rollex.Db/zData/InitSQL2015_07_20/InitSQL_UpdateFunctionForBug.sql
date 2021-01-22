UPDATE mFunction SET wStatus = 'T' WHERE wFunctionCd = 'BUYCHIPCURRMTH' AND wActionType = 'EXPORT';

UPDATE mFunction SET wStatus = 'T' WHERE wFunctionCd IN('COUNTERBAL','COUNTERBAL_B') AND wActionType = 'EXPORT';

