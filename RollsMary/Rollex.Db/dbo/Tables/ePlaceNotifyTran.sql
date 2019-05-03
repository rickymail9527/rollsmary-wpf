CREATE TABLE [dbo].[ePlaceNotifyTran] (
    [RowID]        BIGINT          NOT NULL,
    [wRollTranRID] BIGINT          DEFAULT ((0)) NOT NULL,
    [wCompNo]      INT             DEFAULT ((0)) NOT NULL,
    [wType]        CHAR (1)        DEFAULT ('N') NULL,
    [wAgentCodeIn] VARCHAR (14)    DEFAULT ('') NOT NULL,
    [wDescrption]  NVARCHAR (100)  DEFAULT ('') NOT NULL,
    [wAmount]      NUMERIC (22, 4) DEFAULT ((0)) NOT NULL,
    [wCurDateTime] DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCreateBy]    BIGINT          DEFAULT ('') NOT NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wConfirmBy]   BIGINT          NULL,
    [wConfirmDt]   DATETIME2 (7)   NULL,
    CONSTRAINT [PK_ePlaceNotifyTran] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY]
) ON [PRIMARY];






GO
CREATE NONCLUSTERED INDEX [PI_PlaceNotifyTran01]
    ON [dbo].[ePlaceNotifyTran]([wRollTranRID] ASC)
    ON [PRIMARY];

