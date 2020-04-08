SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetSMSCentreIOUAmount]
(
	@pGuid		  AS varchar(30),
	@pAgentCodeIn AS varchar(14) = '',
	@pRollSource AS varchar(15) = '',
	@pExcludeRollSource AS varchar(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE @sIOUTranLst Table(
		wAgentCodeIn varchar(14),
		wTranType varchar(5),
		wType varchar(5),
		wReturnType varchar(10),
		wCurrCode varchar(3),
		wAmount numeric(18,4),
		wPenaltyRtnAmount numeric(18,4)
	)
     
	;WITH cteAllIOUTran AS (
		  SELECT wTranType, wReturnType, wCurrCode, wAmount, wPenaltyRtnAmount, wGuid, wAgentCodeIn, wRollSource FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wReturnType, wCurrCode, wAmount, wPenaltyRtnAmount, wGuid, wAgentCodeIn, wRollSource FROM arch.vwIOUTran AS vit
	)
	INSERT INTO @sIOUTranLst
	(
	    wAgentCodeIn,
	    wTranType,
		wType,
		wReturnType, 
	    wCurrCode,
	    wAmount,
		wPenaltyRtnAmount
	)
	SELECT @pAgentCodeIn, RIGHT(ei.wTranType, 1), '' AS wType, ei.wReturnType, ei.wCurrCode,ei.wAmount,ei.wPenaltyRtnAmount
	FROM cteAllIOUTran ei 
	WHERE ei.wGuid = @pGuid 
	AND (ei.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	AND (@pRollSource = '' OR @pRollSource = ISNULL(ei.wRollSource,''))
	AND (@pExcludeRollSource = '' OR @pExcludeRollSource <> ISNULL(ei.wRollSource,''))

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wTranType, wType, wReturnType, wCurrCode, wAmount, wPenaltyRtnAmount, wGuid, wAgentCodeIn, wRollSource FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wTranType, wType, wReturnType, wCurrCode, wAmount, wPenaltyRtnAmount, wGuid, wAgentCodeIn, wRollSource FROM arch.vwSpecialIOUTran AS vsit
	)
	INSERT INTO @sIOUTranLst
	(
	    wAgentCodeIn,
	    wTranType,
		wType,
		wReturnType,
	    wCurrCode,
	    wAmount,
		wPenaltyRtnAmount
	)
	SELECT @pAgentCodeIn, RIGHT(esi.wTranType, 1), esi.wType, esi.wReturnType, esi.wCurrCode,esi.wAmount,esi.wPenaltyRtnAmount
	FROM cteAllSpecialIOUTran esi 
	WHERE esi.wGuid = @pGuid 
	AND (esi.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	AND (@pRollSource = '' OR @pRollSource = ISNULL(esi.wRollSource,''))
	AND (@pExcludeRollSource = '' OR @pExcludeRollSource <> ISNULL(esi.wRollSource,''))


	SELECT sil.wAgentCodeIn, sil.wTranType, sil.wType, sil.wReturnType, sil.wCurrCode, sum(sil.wAmount) AS wAmount, sum(sil.wPenaltyRtnAmount) AS wPenaltyRtnAmount
	FROM @sIOUTranLst sil
	GROUP BY sil.wAgentCodeIn, sil.wTranType, sil.wType, sil.wReturnType, sil.wCurrCode
END

GO
