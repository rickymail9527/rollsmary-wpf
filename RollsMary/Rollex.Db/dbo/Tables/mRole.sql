CREATE TABLE [dbo].[mRole] (
    [RowID]            BIGINT        CONSTRAINT [DF__tmp_ms_xx__RowID__434D9A00] DEFAULT ((0)) NOT NULL,
    [wCompNo]          INT           NOT NULL,
    [wCageCodeIn]      VARCHAR (14)  NOT NULL,
    [wRoleCd]          VARCHAR (15)  NOT NULL,
    [wTitle]           NVARCHAR (50) NULL,
    [wLineGrp]         NVARCHAR (10) CONSTRAINT [DF__mRole__wLineGrp] DEFAULT ('') NULL,
    [wCrtBy]           BIGINT        NULL,
    [wCrtDt]           DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wUpdBy]           BIGINT        NULL,
    [wUpdDt]           DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCheckActionMode] CHAR (1)      NULL,
    CONSTRAINT [PK_mRole] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);















