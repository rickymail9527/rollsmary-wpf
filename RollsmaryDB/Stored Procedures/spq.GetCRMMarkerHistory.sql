SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMMarkerHistory]
(
	/*		
		exec spqGetCRMMarkerHistory '1000010016','201401','201407'
		exec spqGetCRMMarkerHistory '1000031746','201301','201407'
		exec spqGetCRMMarkerHistory '1000010180','201301','201407'
		exec spqGetCRMMarkerHistory '1600010270','201301','201407'
		;
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pFYearMth AS VARCHAR(6),
	@pTYearMth AS VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pFYearMth, '01'))

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wAmountHKD, wReturnType, wPeriodCodeIn, wAgentCodeIn, wTranType, wIsVoid , wIOUType, wCurDateTime
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wAmountHKD, wReturnType, wPeriodCodeIn, wAgentCodeIn, wTranType, wIsVoid , wIOUType, wCurDateTime
		  FROM arch.vwIOUTran AS vit WHERE @sUseArch = 'Y'
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wAmountHKD, wType, wReturnType, wCheckOutDateTime, wPeriodCodeIn, wAgentCodeIn, wTranType, wIsVoid
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wAmountHKD, wType, wReturnType, wCheckOutDateTime, wPeriodCodeIn, wAgentCodeIn, wTranType, wIsVoid 
		FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArch = 'Y'
	),
	cteMarker AS(
		SELECT 
			wRefNo,
			wAmountHKD,
			wIOUType,
			wReturnType,
			wRtnDate = wCurDateTime
		 
		FROM 
			cteAllIOUTran e
		INNER JOIN 
			mSettlePeriod ms on e.wPeriodCodeIn = ms.wPeriodCodeIn
		WHERE 
			(wYear + wMonth >= @pFYearMth And wYear + wMonth <= @pTYearMth)
		And
			wAgentCodeIn = @pAgentCodeIn
		And
			wTranType IN ('CIR','IR','SR')
		And
			ISNULL(wIsVoid,'')!='Y'
		And 
			wAmountHKD != 0
		UNION
		SELECT 
			wRefNo,
			wAmountHKD,
			wIOUType = wType,
			wReturnType,
			wRtnDate = wCheckOutDateTime
		 
		FROM 
			cteAllSpecialIOUTran e
		INNER JOIN 
			mSettlePeriod ms on e.wPeriodCodeIn = ms.wPeriodCodeIn
		WHERE 
			(wYear + wMonth >= @pFYearMth And wYear + wMonth <= @pTYearMth)
		And
			wAgentCodeIn = @pAgentCodeIn
		And
			wTranType IN ('CIR','IR','SR')
		And
			ISNULL(wIsVoid,'')!='Y'
		And 
			wAmountHKD != 0
	)
	SELECT ROW_NUMBER() OVER(ORDER BY wRefNo ) as RowID,* FROM cteMarker
END



GO
