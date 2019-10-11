CREATE TABLE [dbo].[zIOUPenaltySet] (
    [wDisable_Permanent] NVARCHAR (2)  CONSTRAINT [DF__zIOUPenal__wDisa__098BD816] DEFAULT ('') NULL,
    [wDisable_Current]   NVARCHAR (2)  CONSTRAINT [DF__zIOUPenal__wDisa__0A7FFC4F] DEFAULT ('') NULL,
    [wAgentCodeNew]      NVARCHAR (20) CONSTRAINT [DF__zIOUPenal__wAgen__0B742088] DEFAULT ('') NULL,
    [wAgentCode]         NVARCHAR (20) CONSTRAINT [DF__zIOUPenal__wAgen__0C6844C1] DEFAULT ('') NULL,
    [wReferNo]           NVARCHAR (20) CONSTRAINT [DF__zIOUPenal__wRefe__0D5C68FA] DEFAULT ('') NULL,
    [wChgRate]           FLOAT (53)    NULL,
    [wChgDays]           INT           NULL,
    [wRowID]             INT           IDENTITY (1, 1) NOT NULL,
    [wIOURid]            BIGINT        NULL,
    [wAgentCodeInNew]    NVARCHAR (20) NULL,
    [wAgentCodeIn]       NVARCHAR (20) NULL,
    [wStatus]            NVARCHAR (50) NULL,
    CONSTRAINT [PK_zIOUPenaltySet2] PRIMARY KEY CLUSTERED ([wRowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);





