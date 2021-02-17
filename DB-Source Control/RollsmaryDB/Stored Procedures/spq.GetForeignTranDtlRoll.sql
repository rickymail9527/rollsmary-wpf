SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTranDtlRoll]
(
	@pForeignTranDtlRID	bigint
)
AS
BEGIN    
	WITH cteAllForeignTranDtlRoll AS (
		  SELECT eftdr.RowID,
			    eftdr.wForeignTranDtlRID,
			    eftdr.wCapitalType,
			    eftdr.wCapital,
			    eftdr.wRolling,
			    eftdr.wCommRate,
			    eftdr.wUpdBy,
			    eftdr.wUpdDt FROM dbo.eForeignTranDtlRoll AS eftdr
		  UNION ALL
		  SELECT vftdr.RowID,
			    vftdr.wForeignTranDtlRID,
			    vftdr.wCapitalType,
			    vftdr.wCapital,
			    vftdr.wRolling,
			    vftdr.wCommRate,
			    vftdr.wUpdBy,
			    vftdr.wUpdDt FROM arch.vwForeignTranDtlRoll AS vftdr
	)
	SELECT ftr.RowID ,
           ftr.wForeignTranDtlRID,
           ftr.wCapitalType ,
           ftr.wCapital ,
           ftr.wRolling ,
           ftr.wCommRate ,
           ftr.wUpdBy ,
           ftr.wUpdDt
		FROM cteAllForeignTranDtlRoll ftr
		WHERE 
			ftr.wForeignTranDtlRID = @pForeignTranDtlRID
END

GO
