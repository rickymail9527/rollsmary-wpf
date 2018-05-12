CREATE TABLE [dbo].[eAllotmentHotelDaily] (
    [RowId]              BIGINT          NOT NULL,
    [wRoomRid]           BIGINT          NOT NULL,
    [wAllotmentGroupRid] BIGINT          NOT NULL,
    [wDate]              DATE            NOT NULL,
    [wAllotmentQty]      INT             NOT NULL,
    [wExtraQty]          INT             NOT NULL,
    [wBookedQty]         INT             NOT NULL,
    [wCurrCode]          VARCHAR (6)     NOT NULL,
    [wRoomPrice]         NUMERIC (18, 4) NOT NULL,
    [wBreakfastPrice]    NUMERIC (18, 4) NOT NULL,
    [wRoomCost]          NUMERIC (18, 4) NOT NULL,
    [wIsCustomized]      CHAR (1)        CONSTRAINT [DF_eRoomAllotmentDailyRecord_IsCustomized] DEFAULT ('N') NOT NULL,
    [wStatus]            CHAR (1)        CONSTRAINT [DF_eRoomAllotmentDailyRecord_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]             DATETIME2 (7)   NOT NULL,
    [wCrtBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   NOT NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    CONSTRAINT [PK_eRoomAllotmentDailyRecord] PRIMARY KEY CLUSTERED ([RowId] ASC)
);






GO



GO



GO



GO



GO



GO



GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_eAllotmentHotelDaily_01]
    ON [dbo].[eAllotmentHotelDaily]([wRoomRid] ASC, [wAllotmentGroupRid] ASC, [wDate] ASC)
    INCLUDE([RowId], [wBookedQty], [wExtraQty]);

