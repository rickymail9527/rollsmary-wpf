CREATE TABLE [dbo].[eTranLog] (
    [RowID]         BIGINT         NOT NULL,
    [wCurDateTime]  DATETIME2 (7)  NULL,
    [wCompNo]       INT            NOT NULL,
    [wCageCodeIn]   VARCHAR (14)   NOT NULL,
    [wAgentCodeIn]  VARCHAR (14)   NULL,
    [wRecRid]       BIGINT         CONSTRAINT [DF__tmp_ms_xx__wRecR__1022FBB5] DEFAULT ((0)) NULL,
    [wDataCode]     VARCHAR (50)   NOT NULL,
    [wLogDesc]      NVARCHAR (MAX) NULL,
    [wOperation]    SMALLINT       NOT NULL,
    [wStatus]       VARCHAR (10)   CONSTRAINT [DF__tmp_ms_xx__wStat__11171FEE] DEFAULT ('') NULL,
    [wRemark]       NVARCHAR (30)  CONSTRAINT [DF__tmp_ms_xx__wRema__120B4427] DEFAULT ('') NULL,
    [wUpdBy]        BIGINT         NULL,
    [wUpdDt]        DATETIME2 (7)  CONSTRAINT [DF__eTranLog__wUpdDt__7A3223E8] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAuthBy]       BIGINT         NULL,
    [wIsSetLineGrp] BIT            NULL,
    [wLineGrp]      NVARCHAR (10)  NULL,
    CONSTRAINT [PK_eTranLog] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




