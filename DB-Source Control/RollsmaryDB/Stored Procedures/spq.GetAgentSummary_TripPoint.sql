SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentSummary_TripPoint] (
	@pAgentCodeIn	VARCHAR(14),
	@pYear			VARCHAR(4) ='2020',
	@pMonth			VARCHAR(2) ='01',
	@pPageNum		INT ='1',
	@pPageSize		INT  ='50'
)
	/*
		exec spq.[GetAgentSummary_TripPoint] '1000010180'

		REF :[GetExpenseDtl_BF]
	*/
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sYear VARCHAR(4) = @pYear;
	DECLARE @sMonth VARCHAR(2) = @pMonth;


	DECLARE @result AS TABLE (
		wYearMth				  VARCHAR(6)	NOT NULL,
		wCompCName				  NVARCHAR(30) NOT NULL,
		wAmount					  DECIMAL(18,4),
		wSettleAmt_CurMthEnd_Inst Decimal(18,4),
		wOutstandAmt			  DECIMAL(18,4),
		wExpirePeriod			  VARCHAR(6)	NOT NULL,
		wRemark_Instant			  DECIMAL(18,4),
		wRemarks				  NVARCHAR(150)
		
	)

	IF 1 = 0 BEGIN
		SELECT * FROM @result r
		RETURN 
	END

	INSERT @result
	(
	    wYearMth,
	    wCompCName,
	    wAmount,
	    wSettleAmt_CurMthEnd_Inst,
	    wOutstandAmt,
	    wExpirePeriod,
	    wRemark_Instant,
	    wRemarks
	)
	Select 
		m.wYear + m.wMonth AS wYearMth,
		mc.wCName AS wCompCName,
		ISNULL((bft.wAmount * -1),0) AS wAmount,
		Sum((CASE WHEN m.wYear + m.wMonth = @sYear 
						And (isnull(e.wSettleTranNo,'') != '' Or isnull(e.wSettleInstantTranNo,'') !='') 
							THEN bft.wAmount ELSE 0 END)) AS wSettleAmt_CurMthEnd_Inst,
		ISNULL(e.wOutAmt,0) AS wOutstandAmt,
		e.wExpirePeriod AS wExpirePeriod,
		ISNULL(e.wSettleInstantTranNo,0) AS wRemark_Instant,
		e.wRemark AS wRemarks
	FROM dbo.eBFTran e
	LEFT JOIN dbo.eBFTranSettle bft ON e.RowID = bft.wBFRID 
	LEFT JOIN mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
	LEFT JOIN mSettlePeriod m2 on m2.wPeriodCodeIn=e.wPeriodCodeIn_Process
	LEFT JOIN dbo.mCompany mc on mc.wCompNo = e.wCompNo
	LEFT JOIN mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
	Where e.wPointType = 'TRIP_POINT'--新果個TYPE
		--AND (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
		--AND (m2.wYear < @sYear Or (m2.wYear = @sYear And m2.wMonth<=@sMonth))
		--And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
		--And e.wExpirePeriod >= @sYear+@sMonth
	GROUP BY m.wYear + m.wMonth,
             ISNULL((bft.wAmount * -1), 0),
             mc.wCName,
             e.wOutAmt,
             e.wExpirePeriod,
             e.wSettleInstantTranNo,
             e.wRemark

	SELECT * FROM @result r
	ORDER BY wYearMth
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

END
GO
