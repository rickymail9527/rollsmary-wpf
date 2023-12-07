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
	FROM dbo.eIOUTran ei 
	WHERE ei.wGuid = @pGuid 
	AND (ei.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	AND (@pRollSource = '' OR @pRollSource = ISNULL(ei.wRollSource,''))
	AND (@pExcludeRollSource = '' OR @pExcludeRollSource <> ISNULL(ei.wRollSource,''))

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
	FROM dbo.eSpecialIOUTran esi 
	WHERE esi.wGuid = @pGuid 
	AND (esi.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	AND (@pRollSource = '' OR @pRollSource = ISNULL(esi.wRollSource,''))
	AND (@pExcludeRollSource = '' OR @pExcludeRollSource <> ISNULL(esi.wRollSource,''))


	SELECT sil.wAgentCodeIn, sil.wTranType, sil.wType, sil.wReturnType, sil.wCurrCode, sum(sil.wAmount) AS wAmount, sum(wPenaltyRtnAmount) AS wPenaltyRtnAmount
	FROM @sIOUTranLst sil
	GROUP BY sil.wAgentCodeIn, sil.wTranType, sil.wType, sil.wReturnType, sil.wCurrCode
END