SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetIOURecordHis]
(
	
	/*
		exec apiGet.UO_GetIOURecordHis '123456'
	*/
	@pRefNo varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
	-- dbml
	/*
	declare @sRtnLst as TABLE
	( 
		RowId		 bigint,	
		wCurDateTime datetime2(7),	
		wPenaltyAmt	 numeric(18,4),
		wAmount		 numeric(18,4)
     );
	select * from  @sRtnLst
	return
	*/

	;WITH cteRtn AS (	
    SELECT
    	wCurDateTime = ISNULL(wCheckOutDateTime, wCurDateTime), 
        wPenaltyAmt = CAST(0 AS NUMERIC(18,4)), 
        wAmount = CAST(CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END * wAmountHKD AS NUMERIC(18,4))
    FROM
    	eIOUTran
    WHERE
    	wRefNo = @pRefNo
	UNION
	SELECT
    	iouPD.wUpdDt, iouPD.wCurPenalty, 0
	FROM
		eIOUPenalty iouP
    INNER JOIN
    	eIOUPenaltyDtl iouPD ON iouP.RowID = iouPD.wPenaltyRID
    WHERE
    	iouP.wRefNo = @pRefNo
    AND
    	iouP.wActionType=''
	AND
		iouP.wMType = 'IOU'
	UNION
	SELECT
    	iouPS.wUpdDt, iouPS.wAmountHKD AS wAmount, 0
	FROM
		eIOUPenalty iouP
    INNER JOIN
    	eIOUPenaltySettle iouPS ON iouP.RowID = iouPS.wPenaltyRID
    WHERE
    	iouP.wRefNo = @pRefNo
    AND
    	iouP.wActionType=''
	AND
		iouP.wMType = 'IOU'
    )
    
    SELECT ROW_NUMBER() OVER(ORDER BY wCurDatetime DESC) AS RowId, * FROM cteRtn ORDER by wCurDatetime DESC
    
    
END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetIOURecordHis] TO [ITUserSU]
GO
