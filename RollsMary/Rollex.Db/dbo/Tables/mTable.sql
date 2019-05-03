CREATE TABLE [dbo].[mTable] (
    [RowID]        BIGINT         NOT NULL,
    [wCompNo]      INT            NOT NULL,
    [wCageCodeIn]  VARCHAR (14)   CONSTRAINT [DF_mTable_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wTableCodeIn] VARCHAR (14)   NOT NULL,
    [wRoomCName]   NVARCHAR (50)  CONSTRAINT [DF__mTable__wRoomCNa__4E5603AF] DEFAULT ('') NULL,
    [wRoomEName]   NVARCHAR (50)  CONSTRAINT [DF__mTable__wRoomENa__4F4A27E8] DEFAULT ('') NULL,
    [wTableCName]  NVARCHAR (30)  NOT NULL,
    [wTableEName]  NVARCHAR (40)  NULL,
    [wRemark]      NVARCHAR (200) NULL,
    [wStatus]      CHAR (1)       CONSTRAINT [DF_mTable_wStatus] DEFAULT ('O') NULL,
    [wUpdBy]       BIGINT         NULL,
    [wUpdDt]       DATETIME2 (7)  CONSTRAINT [DF__mTable__wUpdDt__0B1D841F] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wGameRid]     BIGINT         CONSTRAINT [DF__mTable__wGameRid__0EC659D6] DEFAULT ((1)) NOT NULL,
    CONSTRAINT [PK_mTable] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);











