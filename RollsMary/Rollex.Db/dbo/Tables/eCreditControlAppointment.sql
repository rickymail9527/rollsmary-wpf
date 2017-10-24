CREATE TABLE [dbo].[eCreditControlAppointment] (
    [RowID]               BIGINT          NOT NULL,
    [wSeq]                VARCHAR (26)    NOT NULL,
    [wDate]               DATETIME2 (7)   NOT NULL,
    [wAgentCodeIn]        VARCHAR (14)    NOT NULL,
    [wType]               VARCHAR (10)    NOT NULL,
    [wAmount]             NUMERIC (18, 4) NOT NULL,
    [wAppointmentContent] NVARCHAR (2000) NOT NULL,
    [wUpdBy]              BIGINT          NOT NULL,
    [wUpdDt]              DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eCreditControlAppointment] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);




GO
CREATE NONCLUSTERED INDEX [PI_eCreditAppointment01]
    ON [dbo].[eCreditControlAppointment]([wSeq] ASC, [wAgentCodeIn] ASC)
    ON [PRIMARY];

