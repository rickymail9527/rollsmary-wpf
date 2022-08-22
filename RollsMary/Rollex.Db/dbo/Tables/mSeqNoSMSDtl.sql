CREATE TABLE [dbo].[mSeqNoSMSDtl] (
    [RowID]   BIGINT         IDENTITY (1, 1) NOT NULL,
    [wRoomId] INT            DEFAULT ((0)) NOT NULL,
    [wTel]    NVARCHAR (100) CONSTRAINT [DF__mSeqNoSMSD__wTel__6E814571] DEFAULT ('') NOT NULL,
    [wYear]   VARCHAR (4)    NOT NULL,
    [wMonth]  VARCHAR (2)    NOT NULL,
    [wSeqNo]  INT            DEFAULT ((1)) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);


















GO



GO
CREATE NONCLUSTERED INDEX [missing_index_89_88_mSeqNoSMSDtl]
    ON [dbo].[mSeqNoSMSDtl]([wRoomId] ASC, [wTel] ASC, [wYear] ASC, [wMonth] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
