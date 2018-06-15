CREATE TABLE [dbo].[eChat] (
    [RowID]           BIGINT          NOT NULL,
    [wDeptReqRoomRid] BIGINT          NOT NULL,
    [wMessage]        NVARCHAR (4000) NOT NULL,
    [wCrtDt]          DATETIME2 (7)   NOT NULL,
    [wCrtBy]          BIGINT          NOT NULL,
    [wCrtByDept]      VARCHAR (20)    NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);

