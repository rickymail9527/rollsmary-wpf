SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Marcus
-- Procedure Name: [spq].[GetRptAccountingCompSalaryRollingAHKD]
------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptAccountingCompSalaryRollingAHKD]
(
    @pYearMth VARCHAR(6),
    @pLocationGrp VARCHAR(30)
)
/*
		版面: 會計各館薪金

		exec spq.GetRptAccountingCompSalaryRollingAHKD '201801','mac01'

	*/
AS
SET NOCOUNT ON;

BEGIN

    --DECLARE @pLocationGrp VARCHAR(30) = 'mac01';
    --DECLARE @pYearMth VARCHAR(6) = '201801';

    SELECT bal.wCompNo,
           bal.wYearMth,
           SUM(bal.wRollingAPlayHKD) AS wRollingAPlayHKD,( SELECT SUM(am.wAmt) 
               
        FROM RollsMary.dbo.eAccountingMisc am
            INNER JOIN RollsMary.dbo.mAccountingMiscItem ami
                ON am.wAccountingMiscItemRid = ami.RowID
        WHERE (ami.wType = 'STAFFWAGE' and ami.wGroup='STAFF_SALARY')
              AND am.wYearMth = @pYearMth
              AND
              (
                  am.wCompNo = 1051
                  OR am.wCompNo = 1052
                  OR am.wCompNo = 1053
              )
              AND am.wStatus = 'A'
              --AND ami.wLocationGrp = 'mac01'
			  AND ami.wLocationGrp = @pLocationGrp
              AND
              (
                  ami.wExpiryYearMth = ''
                  OR ami.wExpiryYearMth >= @pYearMth
              ))AS wTotalDevWage
    FROM RollsMary.dbo.mAgentBalRollingMonth bal
        INNER JOIN RollsMary.dbo.mCompany mc
            ON bal.wCompNo = mc.wCompNo
    WHERE bal.wYearMth = @pYearMth
          AND mc.wLocationGrp = @pLocationGrp
    GROUP BY bal.wCompNo,
             bal.wYearMth
    ORDER BY bal.wCompNo,
             bal.wYearMth;


END;
GO
