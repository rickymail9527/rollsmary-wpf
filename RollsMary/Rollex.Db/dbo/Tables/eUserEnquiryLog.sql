CREATE TABLE [dbo].[eUserEnquiryLog] (
    [RowID]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wRecordType]   VARCHAR (50)    NULL,
    [wComputerName] NVARCHAR (30)   NULL,
    [wAgentCodeIn]  VARCHAR (14)    NULL,
    [wPage]         VARCHAR (50)    NULL,
    [wPageName]     NVARCHAR (50)   NULL,
    [wAction]       VARCHAR (50)    NULL,
    [wImgType]      NVARCHAR (50)   NULL,
    [wCompNo]       INT             NULL,
    [wUserRID]      BIGINT          NULL,
    [wDateTime]     DATETIME2 (7)   NULL,
    [wMacAddress]   VARCHAR (100)   NULL,
    [wActionDesc]   NVARCHAR (1000) NULL,
    CONSTRAINT [PK_eUserEnquiryLog] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO
CREATE NONCLUSTERED INDEX [PI_eUserEnquiryLog01]
    ON [dbo].[eUserEnquiryLog]([wAgentCodeIn] ASC, [wUserRID] ASC, [wDateTime] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eUserEnquiryLog02]
    ON [dbo].[eUserEnquiryLog]([wDateTime] DESC);

