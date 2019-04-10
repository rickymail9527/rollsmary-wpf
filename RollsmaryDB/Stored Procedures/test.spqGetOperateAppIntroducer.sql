SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetOperateAppIntroducer]
(
	/*
		exec test.spqGetOperateAppIntroducer '1000031423', '2013/11/01', '2013/12/26'
	*/
	@pAgentCodeIn		NVARCHAR(20),
    @pFromDatetime		DATETIME2 = '0001-01-01',
    @pToDatetime		DATETIME2 = '2099-12-31'
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
    	@sShare			NUMERIC(18, 4) = 0,
        @sTelSMS		NVARCHAR(500) = '',
        @sRemark		NVARCHAR(500) = ''
    ----------------------------------------------------------------------------------   
    SELECT 
    	@sShare = ocd.wShare,
        @sTelSMS = ocd.wTelSMS,
        @sRemark = ocd.wRemark
    FROM
    	mOperateComp oc
    INNER JOIN
    	mOperateCompDtl ocd ON oc.RowID = ocd.wOperateCompRID
    WHERE 
    	oc.wMain = 1 
    AND 
    	ocd.wAgentCodeIn = @pAgentCodeIn
    AND
    	ocd.wStatus = 'A'
	----------------------------------------------------------------------------------
    ;WITH cteOperateTranDtl AS (
    	SELECT *
        FROM
        	eOperateTranDtl
        WHERE
        	wSeqNo = 1
    )
    SELECT
    	ot.wCurDatetime, ot.wAgentCodeIn, ot.wRefNo,
        ot.wCapitalHKD, ot.wRollingHKD, ot.wWinLossHKD,
        wOpCapitalSubmittedHKD = ot.wCapitalHKD * (ot.wMutiplyPercentage / 100),
        wAgentCode = a.wAgentCode, wAgentCName = ISNULL(a.wCName, otd.wExternalAgentCodeName),
        otd.wCapitalCurrCode, 
        wShare = @sShare, wTelSMS = @sTelSMS, wRemark = @sRemark
		--sum(ot.wCapitalHKD * (ot.wMutiplyPercentage / 100))
    FROM
    	eOperateTran ot
    LEFT JOIN
    	cteOperateTranDtl otd ON ot.RowID = otd.wOperateTranRID
    LEFT JOIN
    	mAgent a ON ot.wAgentCodeIn = a.wAgentCodeIn
    WHERE
    	(@pAgentCodeIn = '' Or ot.wIntroducer = @pAgentCodeIn)
    AND
    	ot.wStartDate BETWEEN @pFromDatetime AND @pToDatetime
    AND
    	ot.wStatus != '1'
    ORDER BY
    	ot.wrefno
END



GO
