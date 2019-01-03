CREATE TABLE [dbo].[mRouteTicket] (
    [RowID]       BIGINT        NOT NULL,
    [wRouteRid]   BIGINT        NOT NULL,
    [wTicketType] VARCHAR (10)  NOT NULL,
    [wStatus]     CHAR (1)      CONSTRAINT [DF_mRouteTicketType_wStatus] DEFAULT ('A') NOT NULL,
    [wSeqNo]      INT           CONSTRAINT [DF_mRouteTicketType_wSeqNo] DEFAULT ((1)) NOT NULL,
    [wCrtDt]      DATETIME2 (7) NOT NULL,
    [wCrtBy]      BIGINT        NOT NULL,
    [wUpdDt]      DATETIME2 (7) NOT NULL,
    [wUpdBy]      BIGINT        NOT NULL,
    CONSTRAINT [PK_mRouteTicket] PRIMARY KEY CLUSTERED ([RowID] ASC),
    CONSTRAINT [FK_mRouteTicket_mRoute] FOREIGN KEY ([wRouteRid]) REFERENCES [dbo].[mRoute] ([RowID])
);

