CREATE TABLE [dbo].[eDeptRespRoom] (
    [RowID]           BIGINT          NOT NULL,
    [wHotelRid]       BIGINT          NOT NULL,
    [wRoomRid]        BIGINT          NOT NULL,
    [wBigBedCount]    INT             DEFAULT ((0)) NOT NULL,
    [wTwinBedCount]   INT             DEFAULT ((0)) NOT NULL,
    [wSetRoomCount]   INT             DEFAULT ((0)) NOT NULL,
    [wDayOfStay]      INT             NOT NULL,
    [wStartDate]      DATE            NOT NULL,
    [wEndDate]        DATE            NOT NULL,
    [wStatus]         VARCHAR (20)    NOT NULL,
    [wRepStatus]      VARCHAR (20)    NOT NULL,
    [wRemark]         NVARCHAR (4000) NULL,
    [wCrtDt]          DATETIME2 (7)   NOT NULL,
    [wCrtBy]          BIGINT          NOT NULL,
    [wUpdDt]          DATETIME2 (7)   NOT NULL,
    [wUpdBy]          BIGINT          NOT NULL,
    [wDeptReqRoomRid] BIGINT          DEFAULT ((0)) NOT NULL,
    [wIsApproved]     CHAR (1)        DEFAULT ('N') NOT NULL,
    [wTotalAmount]    NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'金額', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eDeptRespRoom', @level2type = N'COLUMN', @level2name = N'wTotalAmount';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'已批核', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eDeptRespRoom', @level2type = N'COLUMN', @level2name = N'wIsApproved';

