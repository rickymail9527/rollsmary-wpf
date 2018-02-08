CREATE TABLE [dbo].[eOperateTranDtlCapital] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranRID]    BIGINT          NOT NULL,
    [wOperateTranDtlRID] BIGINT          NOT NULL,
    [wSeqNo]             INT             NOT NULL,
    [wSectionNo]         INT             NULL,
    [wStep]              INT             NOT NULL,
    [wCompNo]            INT             NOT NULL,
    [wCurDateTime]       DATETIME2 (7)   NOT NULL,
    [wIsFromRollex]      BIT             CONSTRAINT [DF__eOperateT__wIsFr__34B3CB38] DEFAULT ((0)) NOT NULL,
    [wType]              VARCHAR (15)    NOT NULL,
    [wOpAmount]          NUMERIC (18, 4) NOT NULL,
    [wCurCapital]        NUMERIC (18, 4) NOT NULL,
    [wRemark]            NVARCHAR (1000) NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK__eOperate__FFEE7451BEA6ACD6] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

