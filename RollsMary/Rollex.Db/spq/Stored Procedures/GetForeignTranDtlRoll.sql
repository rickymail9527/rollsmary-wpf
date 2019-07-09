CREATE PROCEDURE [spq].[GetForeignTranDtlRoll]
(
	@pForeignTranDtlRID	bigint
)
AS
BEGIN    
	SELECT ftr.RowID ,
           ftr.wForeignTranDtlRID,
           ftr.wCapitalType ,
           ftr.wCapital ,
           ftr.wRolling ,
           ftr.wCommRate ,
           ftr.wUpdBy ,
           ftr.wUpdDt
		FROM dbo.eForeignTranDtlRoll ftr
		WHERE 
			ftr.wForeignTranDtlRID = @pForeignTranDtlRID
END