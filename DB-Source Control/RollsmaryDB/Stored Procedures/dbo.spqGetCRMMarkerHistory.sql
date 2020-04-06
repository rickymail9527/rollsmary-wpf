SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCRMMarkerHistory]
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
	;WITH cteMarker AS(
		SELECT 
			wRefNo,
			wAmountHKD,
			wIOUType,
			wReturnType,
			wRtnDate = wCurDateTime
		 
		FROM 
			eIOUTran e
		INNER JOIN 
			mSettlePeriod ms on e.wPeriodCodeIn = ms.wPeriodCodeIn
		WHERE 
			(wYear + wMonth >= @pFYearMth And wYear + wMonth <= @pTYearMth)
		And
			wAgentCodeIn = @pAgentCodeIn
		And
			wTranType IN ('CIR','IR','SR','PR')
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
			eSpecialIOUTran e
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

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spqGetAgentSummary_IOUStatus]    Script Date: 10/23/2012 23:05:59 ******/
SET ANSI_NULLS ON





GO
