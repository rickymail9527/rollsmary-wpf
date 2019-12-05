SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[WeeklyDataIntegrityCheck]
AS
BEGIN
	SET NOCOUNT ON;
    
    --Check IOU Bonus I Missing 'Adjust to C' Rolltrandtl
    DECLARE
    	@sCntIOUBonusI			INT = 0,
        @sMailSubject			NVARCHAR(4000),
        @sMailMessage			NVARCHAR(4000),
        @sMailRecipients		NVARCHAR(4000)
        
    ;WITH cteAllRollTranDtl AS (
		  SELECT ertd.RowID, ertd.wTranNo, ertd.wRemark FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
		  UNION ALL
		  SELECT vrtd.RowID, vrtd.wTranNo, vrtd.wRemark FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK)
		),
		cteAllIOUBonus AS (
		  SELECT wRollTranNo, wStatus, wUpdDt FROM dbo.eIOUBonus AS eib WITH (NOLOCK)
		  UNION ALL
		  SELECT wRollTranNo, wStatus, wUpdDt FROM arch.vwIOUBonus AS vib WITH (NOLOCK)
		)
    	SELECT  
    	@sCntIOUBonusI = COUNT(*) 
    FROM 
	    cteAllIOUBonus ioub
	LEFT JOIN
		cteAllRollTranDtl rtd WITH (NOLOCK) ON ioub.wRollTranNo = rtd.wTranNo AND rtd.wRemark = 'adjust to c'
	WHERE
		ioub.wStatus = 'I'
	AND
		rtd.RowID is null
    AND
    	YEAR(ioub.wUpdDt) >= 2013

	IF @sCntIOUBonusI > 0 BEGIN
		BEGIN TRY
        	SELECT 
            	@sMailRecipients = 'jay@alliance.hk',
                @sMailSubject = 'WeeklyDataIntegrityCheck - IOUBONUS I Missing RollTranDtl Adjust to C',
                @sMailMessage = 'Cnt: ' + CAST(@sCntIOUBonusI AS NVARCHAR(10))
                
			EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sMailRecipients,
					@subject = @sMailSubject,
					@body = @sMailMessage,
					@body_format = 'TEXT';
		END TRY
		BEGIN CATCH    
		END CATCH
    END
    
    
    
-- Rolling vs Rolling Ratio
;WITH cteAllRollTran AS
(
    SELECT ert.wAgentCodeIn, ert.wTranNo FROM dbo.eRollTran AS ert
    UNION ALL
    SELECT vrt.wAgentCodeIn, vrt.wTranNo FROM arch.vwRollTran AS vrt
),
	cteAllRollTranDtl AS
(
    SELECT
	   ertd.wCompNo,
	   ertd.wTranNo,
	   ertd.wDate,
	   ertd.wShift,
	   ertd.wPeriodCodeIn,
	   ertd.RowID,
	   ertd.wRolling,
	   ertd.wSetType,
	   ertd.wRemark,
	   ertd.wUpdDt,
	   ertd.wRollDateTime
    FROM dbo.eRollTranDtl AS ertd
    UNION ALL
    SELECT
	   vrtd.wCompNo,
	   vrtd.wTranNo,
	   vrtd.wDate,
	   vrtd.wShift,
	   vrtd.wPeriodCodeIn,
	   vrtd.RowID,
	   vrtd.wRolling,
	   vrtd.wSetType,
	   vrtd.wRemark,
	   vrtd.wUpdDt,
	   vrtd.wRollDateTime
    FROM arch.vwRollTranDtl AS vrtd
),
cteAllRollTranDtlRatio AS (
    SELECT wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
    UNION ALL
    SELECT wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr
)
SELECT
    m.wAgentCode,
    rd.wCompNo,
    rd.wTranNo,
    rd.wDate,
    rd.wShift,
    rd.wPeriodCodeIn,
    rd.RowID,
    rd.wRolling,
    rr.wRollRatio,
    rd.wSetType,
    rd.wRemark,
    rd.wUpdDt,
    rd.wRollDateTime
FROM cteAllRollTranDtl rd
LEFT JOIN
	(   SELECT
		   rr.wReferRID,
		   SUM(rr.wRollRatio) AS wRollRatio
	    FROM cteAllRollTranDtlRatio rr
	    LEFT JOIN cteAllRollTranDtl t ON t.RowID = rr.wReferRID
	    GROUP BY rr.wReferRID
	) AS rr ON rd.RowID = rr.wReferRID
LEFT JOIN cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = rt.wAgentCodeIn
WHERE rd.wRolling <> rr.wRollRatio
ORDER BY m.wAgentCode,
	    rd.wDate;
 
-- Check Any eIOUTran, CS wTotSetAmt not match CR
;WITH cteAllIOUTran AS (
    SELECT wRefNo, wAmount, wAmountHKD, wTranType, wCompNo, wTotSetAmt, wCurDateTime, wCurrCode, wFxRate, wLastSettleDate, wRemark FROM dbo.eIOUTran AS eit
    UNION ALL
    SELECT wRefNo, wAmount, wAmountHKD, wTranType, wCompNo, wTotSetAmt, wCurDateTime, wCurrCode, wFxRate, wLastSettleDate, wRemark FROM arch.vwIOUTran AS vit
),
cteIOUReturn AS (
	select wRefNo, wAmount = SUM(wAmount), wAmountHKD = SUM(wAmountHKD) from 
	cteAllIOUTran
	where 
		wTranType LIKE '%R'
	GROUP BY 
		wRefNo
)

SELECT c.wCName, cs.wRefNo, cs.wCurDateTime, cs.wCurrCode, cs.wAmount, cs.wFxRate, cs.wAmountHKD, cs.wLastSettleDate, cs.wTotSetAmt, cr.wAmount, cr.wAmountHKD, cs.wRemark
/*
UPDATE
	cs
SET
	wTotSetAmt = cr.wAMount,
	wTotSetAmtHKD = cr.wAmountHKD,
	wStatus = CASE WHEN cs.wAMount = cr.wAmount THEN 'C' ELSE 'O' END
*/
FROM
cteAllIOUTran cs
LEFT JOIN
	cteIOUReturn cr ON cs.wRefNo = cr.wRefNo
LEFT JOIN
	dbo.mCompany c ON cs.wCompNo = c.wCompNo
WHERE
	cs.wTranType  LIKE '%O'
AND
	ISNULL(cs.wTotSetAmt, 0) != ISNULL(cr.wAmount, 0)


-- 月息單, LastSettleDate & Status
	-- Skip all trigger
	declare @sContext_info varbinary(128), @sNow datetime2
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info


--update cs
--	SET
--	wLastSettleDate = CAST(cr.wCurDateTime AS DATE),
--	wStatus = CASE WHEN cr.wCurDateTime IS NULL THEN 'O' ELSE 'C' END

;WITH cteAllCapitalTran AS (
    SELECT wRefNo, wAmount, wLastSettleDate, wStatus, wDate, wType, wTranType, wIsVoid FROM dbo.eCapitalTran AS ect
    UNION ALL
    SELECT wRefNo, wAmount, wLastSettleDate, wStatus, wDate, wType, wTranType, wIsVoid FROM arch.vwCapitalTran AS vct
)
select 
	cr.*, '<-CR || CS->', cs.wRefNo, cs.wAmount, cs.wLastSettleDate, cs.wStatus
from 
	cteAllCapitalTran cs 
left join
	(select wRefNo, wAmount = SUM(wAmount), wCurDateTime = MAX(wDate) from cteAllCapitalTran where wType = 'M' and wTranType = 'CR' and ISNULL(wIsVoid, 'N') = 'N' group by wRefNo) cr ON cs.wRefNo = cr.wRefNo
where 
	cs.wType = 'M' and cs.wTranType = 'CS' and ISNULL(cs.wIsVoid, 'N') = 'N'
and
	(
	cs.wAmount != ISNULL(cr.wAmount, 0) 
	OR 
	cs.wLastSettleDate != CAST(cr.wCurDateTime AS DATE)
	OR
	(cs.wLastSettleDate is not null and ISNULL(cr.wAmount, 0) = 0)
	or
	(cs.wLastSettleDate is null and ISNULL(cr.wAmount, 0) != 0)
	)
and
	not (cr.wRefNo is null and cs.wLastSettleDate is null)
	



END

GO
