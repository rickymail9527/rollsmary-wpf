SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetScheduleGiftSummaryStatus]
AS
    BEGIN
        DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

        UPDATE gs SET gs.SummaryStatus = 'PENDING_ACTIVE'
        FROM dbo.GiftSummary gs
        WHERE gs.RecStatus = 'A'
        AND gs.SummaryStatus = 'ACTIVE'
        AND gs.EffectiveDT > @sNow

        UPDATE gs SET gs.SummaryStatus = 'ACTIVE'
        FROM dbo.GiftSummary gs
        WHERE gs.RecStatus = 'A'
        AND gs.SummaryStatus = 'PENDING_ACTIVE'
        AND gs.EffectiveDT <= @sNow


        UPDATE gs SET gs.SummaryStatus = 'EXPIRED'
        FROM dbo.GiftSummary gs
        WHERE gs.RecStatus = 'A'
        AND gs.SummaryStatus = 'ACTIVE'
        AND gs.ExpiryDT <= @sNow
    END;
GO
