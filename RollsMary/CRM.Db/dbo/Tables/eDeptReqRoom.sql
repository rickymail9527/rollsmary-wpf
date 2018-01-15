CREATE TABLE [dbo].[eDeptReqRoom] (
    [RowID]              BIGINT          NOT NULL,
    [wRequestNo]         VARCHAR (30)    NOT NULL,
    [wRequestDepartment] VARCHAR (30)    NOT NULL,
    [wAgentCodeIn]       VARCHAR (14)    NOT NULL,
    [wHotelRid]          BIGINT          NOT NULL,
    [wRoomRid]           BIGINT          NOT NULL,
    [wBigBedCount]       INT             NULL,
    [wTwinBedCount]      INT             NULL,
    [wSetRoomCount]      INT             NULL,
    [wDayOfStay]         INT             NOT NULL,
    [wStartDate]         DATE            NOT NULL,
    [wEndDate]           DATE            NOT NULL,
    [wRemark]            NVARCHAR (4000) NULL,
    [wStaffFollowedRid]  BIGINT          NOT NULL,
    [wDeptFollowedCode]  VARCHAR (20)    NOT NULL,
    [wStatus]            VARCHAR (20)    NOT NULL,
    [wRespFlag]          CHAR (1)        DEFAULT ('Y') NOT NULL,
    [wCrtDt]             DATETIME2 (7)   NOT NULL,
    [wCrtBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   NOT NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);





