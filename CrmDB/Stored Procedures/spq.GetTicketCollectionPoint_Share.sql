SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTicketCollectionPoint_Share]
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT RowID,
               wCode,
               wName,
               wIsFerryTic,
               wIsAirTic,
               wIsCheckInService,
               wIsShowTic,
               wIsVisa,
               wAddress,
               wSeqNo,
               wStatus
        FROM dbo.mTicketCollectionPoint WITH(NOLOCK)
    END
GO
