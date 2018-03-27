CREATE TABLE [dbo].[eOperateTranComp] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranRID] BIGINT          NOT NULL,
    [wOperateCompRID] BIGINT          NOT NULL,
    [wRatio]          NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wUpdBy]          BIGINT          DEFAULT ((0)) NULL,
    [wUpdDt]          DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCommRate]       NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wComm__76F9BD3D] DEFAULT ((0)) NOT NULL,
    [wFromApp]        BIT             CONSTRAINT [DF__eOperateT__wFrom__6471C405] DEFAULT ((0)) NOT NULL,
    [wAgentCodeInBid] VARCHAR (14)    NULL,
    [wLock]           CHAR (1)        CONSTRAINT [DF_eOperateTranComp_wLock] DEFAULT ('N') NOT NULL,
    CONSTRAINT [eOperateTranComp_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO
