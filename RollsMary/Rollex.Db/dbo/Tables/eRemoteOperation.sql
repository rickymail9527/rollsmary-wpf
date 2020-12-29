CREATE TABLE [dbo].[eRemoteOperation] (
    [RowID]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wRequestID]    BIGINT          NOT NULL,
    [wType]         VARCHAR (10)    NOT NULL,
    [wAgentCodeIn]  VARCHAR (14)    NOT NULL,
    [wCompNo]       INT             NOT NULL,
    [wData]         NVARCHAR (2000) NOT NULL,
    [wStatus]       CHAR (1)        NOT NULL,
    [wRequestUpdBy] BIGINT          NULL,
    [wRequestDt]    DATETIME2 (7)   NOT NULL,
    [wUpdBy]        BIGINT          NULL,
    [wUpdDt]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wRefRID]       BIGINT          NULL,
    CONSTRAINT [PK_eRemoteOperation] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO



GO
CREATE NONCLUSTERED INDEX [PI_eRemoteOperation02]
    ON [dbo].[eRemoteOperation]([wStatus] ASC)
    INCLUDE([wType], [wCompNo]);


GO
CREATE NONCLUSTERED INDEX [PI_eRemoteOperation01]
    ON [dbo].[eRemoteOperation]([wCompNo] ASC, [wStatus] ASC, [wType] ASC);

