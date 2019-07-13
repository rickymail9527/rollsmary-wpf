SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--select * from mAgent where wAgentCode_Old like '%aa7788%'
--exec [dbo].[spqGetAgentInfoForRolling] 29, 29020000001, '1000034023', ''


CREATE PROCEDURE [dbo].[spqGetAgentInfoForRolling]
(
	@pCompNo AS					INT,
	@pCageCodeIn AS				VARCHAR(14),
	@pAgentCodeIn AS			VARCHAR(18),
    @pCardCode AS				VARCHAR(5)
)
AS
BEGIN
	SET NOCOUNT ON
	 DECLARE 
    	@sMaxPrtRow				INT,
    
    	@sIOUOutstanding		NUMERIC(22,4),
        @sRollDailyAmt			NUMERIC(22,4),
        @sRollMothlyAmt			NUMERIC(22,4),
        @sRollCageDailyAmt		NUMERIC(22,4),
        @sRollCageMonthlyAmt	NUMERIC(22,4),
        @sHasRollingThisMth		BIT,
        @sPrtPage				INT,
        @sPrtRow				INT,
        @sRollTranRolling		NUMERIC(22,4),
        @sDate					DATETIME,
        @sYear					VARCHAR(4),
        @sMonth					VARCHAR(2),
        @sAgentStaffName		NVARCHAR(50),
		@sRollDtlCount			INT,
		@sHasRollDtlTran		VARCHAR(1)
    
	SELECT @sDate = MAX(wDate) FROM eCompShift WITH (NOLOCK) WHERE wCompNo=@pCompNo;
    SELECT @sYear = wYear, @sMonth = wMonth FROM mSettlePeriod WITH (NOLOCK) WHERE wCompNo = @pCompNo AND @sDate BETWEEN wStartDate AND wEndDate
    SET @pCardCode = ISNULL(@pCardCode,'');
    
SELECT
	@sIOUOutstanding = SUM(wAmount - wTotSetAmt)
FROM
	eIOUTran WITH (NOLOCK)
WHERE
	wAgentCodeIn = @pAgentCodeIn
AND
	wStatus = 'O'
AND
	RIGHT(wTranType, 1) = 'O'
/*
SELECT
	TOP 1
    @sRollDailyAmt = rt.wDailyBal,
    @sRollMothlyAmt = rt.wMthBal
FROM
	eRollTranDtl AS rt WITH (NOLOCK)
INNER JOIN
	eRollTran AS r WITH (NOLOCK) ON rt.wTranNo = r.wTranNo
WHERE
	r.wAgentCodeIn = @pAgentCodeIn
AND
	r.wCardCode = @pCardCode 
ORDER BY
	rt.wRollDateTime DESC
*/
SELECT
	@sRollCageDailyAmt = SUM(CASE WHEN wCompNo = @pCompNo AND wDate = @sDate THEN wRolling ELSE 0 END),
    @sRollCageMonthlyAmt = SUM(CASE WHEN wCompNo = @pCompNo THEN wRolling ELSE 0 END),
    @sRollDailyAmt = SUM(CASE WHEN wDate = @sDate THEN wRolling ELSE 0 END),
    @sRollMothlyAmt = SUM(wRolling)
FROM
	eRollTranDtl WITH (NOLOCK)
WHERE
	wYear = @sYear
AND
	wMonth = @sMonth
AND
	wAgentCodeIn = @pAgentCodeIn
--AND
--	r.wCardCode = @pCardCode 

;WITH cteRollTran AS ( 
SELECT
    wRolling = SUM(wRolling),
    wAgentStaffName = MAX(wAgentStaffName)
FROM
	eRollTran WITH (NOLOCK)
WHERE
	wCageCodeIn = @pCageCodeIn
AND
	wAgentCodeIn = @pAgentCodeIn
AND
	wCardCode = @pCardCode 
AND
	wStatus = 'O'

)
SELECT
    @sRollTranRolling = wRolling,
    @sAgentStaffName = wAgentStaffName
FROM
	cteRollTran

set @sRollDtlCount =isnull(
	(SELECT Top 1 count(*)  
		FROM eRollTranDtl d WITH (NOLOCK)
		INNER JOIN  eRollTran h on h.wTranNo =d.wTranNo 
		WHERE 
			h.wCageCodeIn = @pCageCodeIn
		AND
			h.wAgentCodeIn = @pAgentCodeIn
		AND
			h.wCardCode = @pCardCode 
		AND
			h.wStatus = 'O'
		GROUP BY h.wTranNo
		ORDER BY count(*) desc
	),0)

if @sRollDtlCount>0 
	set @sHasRollDtlTran='Y'
else
	set @sHasRollDtlTran='N'
	


--Next Row for rolling card printout
SELECT @sMaxPrtRow = wValue FROM mSysTable WHERE wItemCode='PROW_ROLL'

SET @sPrtRow = ISNULL(@sPrtRow,0) + 1;
IF @sPrtRow > @sMaxPrtRow
	BEGIN
    	SET @sPrtPage = ISNULL(@sPrtPage, 1) + 1;
        SET @sPrtRow = 1;
    END

SELECT 
	wIOUOutstanding = ISNULL(@sIOUOutstanding,0),
    wRollCageDailyAmt = ISNULL(@sRollCageDailyAmt, 0),
    wRollCageMonthlyAmt = ISNULL(@sRollCageMonthlyAmt, 0),
    wRollDailyAmt = ISNULL(@sRollDailyAmt,0),
    wRollMothlyAmt = ISNULL(@sRollMothlyAmt,0),
    wHasRollingThisMth = ISNULL(@sHasRollingThisMth,0),
    wPrtPage = ISNULL(@sPrtPage,0),
    wPrtRow = ISNULL(@sPrtRow,0),
    wRollTranRolling = ISNULL(@sRollTranRolling,0),
    wAgentStaffName = ISNULL(@sAgentStaffName, ''),
	wHasRollDtlTran =ISNULL(@sHasRollDtlTran, '')
END




GO
