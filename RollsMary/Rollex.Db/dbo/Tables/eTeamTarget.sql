CREATE TABLE [dbo].[eTeamTarget] (
    [RowID]        BIGINT          NOT NULL,
    [wCurDateTime] DATETIME2 (7)   NOT NULL,
    [wDeptRid]     BIGINT          NOT NULL,
    [wTeamRid]     BIGINT          NOT NULL,
    [wYearMth]     VARCHAR (6)     NOT NULL,
    [wType]        VARCHAR (30)    NOT NULL,
    [wTarget]      DECIMAL (18, 4) NOT NULL,
    [wStatus]      CHAR (1)        CONSTRAINT [DF_eTeamTarget_wStatus] DEFAULT ('A') NOT NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eTeamTarget] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);







