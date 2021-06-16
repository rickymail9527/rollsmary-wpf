CREATE TABLE [dbo].[eCRMTicket] (
    [RowID]          BIGINT          NOT NULL,
    [wBatchNo]       VARCHAR (25)    NOT NULL,
    [wType]          VARCHAR (10)    NOT NULL,
    [wCounterRID]    BIGINT          NOT NULL,
    [wIssueLocation] VARCHAR (5)     NOT NULL,
    [wExchangeBy]    VARCHAR (10)    NOT NULL,
    [wTickTypeRID]   BIGINT          NOT NULL,
    [wTickRouteRID]  BIGINT          NOT NULL,
    [wCurrCode]      VARCHAR (3)     NOT NULL,
    [wPrice]         NUMERIC (18, 4) NOT NULL,
    [wTicketNo]      VARCHAR (10)    NOT NULL,
    [wExpireDate]    DATETIME2 (7)   NOT NULL,
    [wStatus]        CHAR (1)        NOT NULL,
    [wSettleRID]     BIGINT          NOT NULL,
    [wCreateBy]      BIGINT          NOT NULL,
    [wCreateDt]      DATETIME2 (7)   NOT NULL,
    [wLineGrp]       NVARCHAR (10)   NOT NULL,
    [wUpdBy]         BIGINT          NOT NULL,
    [wUpdDt]         DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eCRMTicket] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'If Not Settled =-1 else', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wSettleRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A=Active, T=Terminate,  S=Settled (wTicketNo +wStatus is unique)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'船票編號 (A00001-Z99999)可重複便用, 故要Gen前Check有冇停晒才Gen新: wTicketNo +wStatus is unique ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wTicketNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'單價', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wPrice';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Currency Code', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wCurrCode';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'航線 (Link to mCRMTransport.RowID where  wType=''SHIP_ROUTE'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wTickRouteRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'票類 (link to mCRMLookup.wType=''SHIP_TICKETTYPE'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wTickTypeRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'兌換來源(Preset in mCRMLookup.wType=''TICK_EXCHG''): 兌換劵[COUPON]/葡京飛紙[LISBOATICK]', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wExchangeBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'出票地點(Preset in mCRMLookup): 本館/香港服務部/澳門碼頭服務部 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wIssueLocation';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'出票場館', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wCounterRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'SHIP=船票, .....', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Generate Ticket''s Batch No.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMTicket', @level2type = N'COLUMN', @level2name = N'wBatchNo';

