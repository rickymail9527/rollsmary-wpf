CREATE TABLE [dbo].[eOperateTranStaff] (
    [RowID]              BIGINT         NOT NULL,
    [wOperateTranDtlRID] BIGINT         NOT NULL,
    [wFollowBy]          BIGINT         NOT NULL,
    [wStartDt]           DATETIME2 (7)  CONSTRAINT [DF__eOperateT__wStar__1387E197] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wEndDt]             DATETIME2 (7)  NULL,
    [wStatus]            CHAR (1)       CONSTRAINT [DF__eOperateT__wStat__147C05D0] DEFAULT ('0') NOT NULL,
    [wUpdDt]             DATETIME2 (7)  CONSTRAINT [DF__eOperateT__wUpdD__15702A09] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAuthBy]            BIGINT         NULL,
    [wRemark]            NVARCHAR (500) NULL,
    [wType]              VARCHAR (15)   CONSTRAINT [DF__eOperateT__wType__131DCD43] DEFAULT ('OPERATE') NOT NULL,
    CONSTRAINT [PK__eOperate__FFEE7451B3701252] PRIMARY KEY CLUSTERED ([RowID] ASC)
);



