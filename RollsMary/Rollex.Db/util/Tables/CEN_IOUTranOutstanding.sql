CREATE TABLE [util].[CEN_IOUTranOutstanding] (
    [wRowNum]             INT             IDENTITY (1, 1) NOT NULL,
    [RowID]               BIGINT          NULL,
    [wCompNo]             INT             NOT NULL,
    [wAgentCodeIn]        VARCHAR (14)    NOT NULL,
    [wCurDateTime]        DATETIME2 (7)   NULL,
    [wOverdueDate]        DATE            NULL,
    [wRefNo]              NVARCHAR (20)   NULL,
    [wCurrCode]           VARCHAR (5)     NULL,
    [wAmount]             NUMERIC (18, 4) CONSTRAINT [DF__CEN_IOUTr__wAmou__4524CC8C] DEFAULT ((0)) NOT NULL,
    [wOutstanding]        NUMERIC (18, 4) NULL,
    [wTranType]           VARCHAR (5)     NULL,
    [wCategory]           VARCHAR (10)    NULL,
    [wCustomerRID]        BIGINT          NULL,
    [wIsNeverSettle]      CHAR (1)        CONSTRAINT [DF__CEN_IOUTr__wIsNe__4618F0C5] DEFAULT ('N') NULL,
    [wIsSingleFullSettle] CHAR (1)        CONSTRAINT [DF__CEN_IOUTr__wIsSi__470D14FE] DEFAULT ('N') NULL,
    CONSTRAINT [PK__CEN_IOUT__6493CE69CD151D8C] PRIMARY KEY CLUSTERED ([wRowNum] ASC)
);
























GO



GO
CREATE NONCLUSTERED INDEX [PI_sIOUTran02]
    ON [util].[CEN_IOUTranOutstanding]([wOutstanding] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_sIOUTran01]
    ON [util].[CEN_IOUTranOutstanding]([wRefNo] ASC);

