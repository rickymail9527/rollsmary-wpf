SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Marcus
-- Procedure Name: [spq].[GetRptAccountingCompRollingAHKD]
------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptAccountingCompRollingAHKD]
    (
    @pYearMth VARCHAR(6),
    @pLocationGrp VARCHAR(30)
)
/*
		

		exec spq.GetRptAccountingCompRollingAHKD '201801','mac01'

	*/
AS
SET NOCOUNT ON;

BEGIN

    --DECLARE @pLocationGrp VARCHAR(30) = 'mac01';
    --DECLARE @pYearMth VARCHAR(6) = '201801';

    SELECT bal.wCompNo, mc.wCName, mc.wShortName,
        bal.wYearMth,
        SUM(bal.wRollingAPlayHKD) AS wRollingAPlayHKD , mc.wSortSeq
    FROM RollsMary.dbo.mAgentBalRollingMonth bal
        INNER JOIN RollsMary.dbo.mCompany mc
        ON bal.wCompNo = mc.wCompNo
    WHERE bal.wYearMth = @pYearMth
        AND mc.wLocationGrp = @pLocationGrp
    GROUP BY bal.wCompNo,
             bal.wYearMth,mc.wSortSeq,mc.wCName,mc.wShortName
    ORDER BY  bal.wCompNo,
             bal.wYearMth,mc.wSortSeq,mc.wCName,mc.wShortName;




END;
GO
