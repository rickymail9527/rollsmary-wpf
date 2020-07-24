SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Marcus
-- Procedure Name: [spq].[GetRptAccountingIncomeDividendRollingHKD]
------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptAccountingIncomeDividendRollingHKD]
(
    @pYearMth VARCHAR(6),
    @pLocationGrp VARCHAR(30)
)
/*
		版面: 業績分紅表

		exec spq.GetRptAccountingIncomeDividendRollingHKD '201801','mac01'

	*/
AS
SET NOCOUNT ON;

BEGIN

    -- DECLARE @pLocationGrp VARCHAR(30) = 'mac01';
    --DECLARE @pYearMth VARCHAR(6) = '201801';
    DECLARE @sFromYearMth VARCHAR(6) = CONVERT(VARCHAR(6), CAST(LEFT(@pYearMth, 4) AS INT) - 1) + RIGHT(@pYearMth, 2);
    SELECT bal.wCompNo,
           bal.wYearMth,
           SUM(bal.wRollingAPlayHKD) AS wRollingAPlayHKD,
           SUM(bal.wRollingBPlayHKD) AS wRollingBPlayHKD
    FROM RollsMary.dbo.mAgentBalRollingMonth bal
        INNER JOIN RollsMary.dbo.mCompany mc
            ON bal.wCompNo = mc.wCompNo
    WHERE bal.wYearMth >= @sFromYearMth
          AND bal.wYearMth <= @pYearMth
          AND mc.wLocationGrp = @pLocationGrp
    GROUP BY bal.wCompNo,
             bal.wYearMth
    ORDER BY bal.wCompNo,
             bal.wYearMth;


END;
GO
