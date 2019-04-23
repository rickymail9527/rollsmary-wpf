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
        
	SELECT  
    	@sCntIOUBonusI = COUNT(*) 
    FROM 
	    eIOUBonus ioub WITH (NOLOCK)
	LEFT JOIN
		erolltrandtl rtd WITH (NOLOCK) ON ioub.wRollTranNo = rtd.wtranno AND rtd.wremark = 'adjust to c'
	WHERE
		ioub.wStatus = 'I'
	AND
		rtd.rowid is null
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
Select m.wAgentCode, rd.wCompNo, rd.wTranNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, 
  rd.RowID, rd.wRolling, rr.wRollRatio, 
  rd.wSetType, rd.wRemark, rd.wUpdDt, rd.wRollDateTime
 from eRollTranDtl rd Left Join 
 (Select wReferRID , SUM(rr.wRollRatio) as wRollRatio from eRollTranDtlRatio rr Left join eRollTranDtl t 
  on t.RowID = rr.wReferRID Group by wReferRID) as rr
  on rd.RowID = rr.wReferRID
  Left Join eRollTran rt on rt.wTranNo=rd.wTranNo
  inner join mAgent m on m.wAgentCodeIn=rt.wAgentCodeIn
 Where rd.wRolling <> rr.wRollRatio 
 Order by m.wAgentCode, rd.wDate
 
-- Check Any eIOUTran, CS wTotSetAmt not match CR
;WITH cteIOUReturn AS (
	select wRefNo, wAmount = SUM(wAmount), wAmountHKD = SUM(wAmountHKD) from 
	eIOUTran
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
eIOUTran cs
LEFT JOIN
	cteIOUReturn cr ON cs.wRefNo = cr.wRefNo
LEFT JOIN
	mCompany c ON cs.wCompNo = c.wCompNo
WHERE
	wTranType  LIKE '%O'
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


select 
	cr.*, '<-CR || CS->', cs.wrefno, cs.wAmount, cs.wLastSettleDate, cs.wStatus
from 
	eCapitalTran cs 
left join
	(select wRefNo, wAmount = SUM(wAmount), wCurDateTime = MAX(wDate) from eCapitalTran where wType = 'M' and wTranType = 'CR' and ISNULL(wIsVoid, 'N') = 'N' group by wRefNo) cr ON cs.wRefNo = cr.wRefNo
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