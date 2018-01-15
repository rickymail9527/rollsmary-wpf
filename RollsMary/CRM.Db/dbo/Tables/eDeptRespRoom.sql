CREATE TABLE [dbo].[eDeptRespRoom] (
    [RowID]           BIGINT          NOT NULL,
    [wHotelRid]       BIGINT          NOT NULL,
    [wRoomRid]        BIGINT          NOT NULL,
    [wBigBedCount]    INT             NULL,
    [wTwinBedCount]   INT             NULL,
    [wSetRoomCount]   INT             NULL,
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
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);





