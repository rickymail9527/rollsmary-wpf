CREATE TABLE [dbo].[zImportAuth] (
    [wAgentCodeIn]   NVARCHAR (18)  NOT NULL,
    [wAgentCode]     NVARCHAR (20)  NOT NULL,
    [wCName]         NVARCHAR (30)  NULL,
    [wEName]         NVARCHAR (40)  NULL,
    [wTel]           NVARCHAR (150) NULL,
    [wAuComm]        NVARCHAR (1)   NULL,
    [wAuRoom]        NVARCHAR (1)   NULL,
    [wAuTicket]      NVARCHAR (1)   NULL,
    [wAuStore]       NVARCHAR (1)   NULL,
    [wAuIOU]         NVARCHAR (1)   NULL,
    [wAuOther]       NVARCHAR (1)   NULL,
    [wAuOtherRemark] NVARCHAR (100) NULL,
    [wRemark]        NVARCHAR (500) NULL,
    [wExist]         NVARCHAR (1)   NULL,
    [wRowID]         INT            IDENTITY (1, 1) NOT NULL,
    CONSTRAINT [PK_zImportAuth] PRIMARY KEY CLUSTERED ([wRowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);





