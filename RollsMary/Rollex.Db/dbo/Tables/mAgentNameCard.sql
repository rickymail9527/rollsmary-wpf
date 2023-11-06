CREATE TABLE [dbo].[mAgentNameCard] (
    [RowID]        BIGINT         NOT NULL,
    [wAgentCodeIn] VARCHAR (14)   NOT NULL,
    [wCountry]     VARCHAR (30)   NOT NULL,
    [wCompanyName] NVARCHAR (50)  CONSTRAINT [DF_mAgentNameCard_wCompanyName] DEFAULT ('') NOT NULL,
    [wTitle]       NVARCHAR (50)  CONSTRAINT [DF_mAgentNameCard_wTitle] DEFAULT ('') NOT NULL,
    [wAddress]     NVARCHAR (200) CONSTRAINT [DF_mAgentNameCard_wAddress] DEFAULT ('') NOT NULL,
    [wPhone]       VARCHAR (50)   CONSTRAINT [DF_mAgentNameCard_wPhone] DEFAULT ('') NOT NULL,
    [wEmail]       VARCHAR (200)  CONSTRAINT [DF_mAgentNameCard_wEmail] DEFAULT ('') NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  CONSTRAINT [DF_mAgentNameCard_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM要求, BD部門需要存儲戶口的名片, 不同地區的 Title 係咩', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentNameCard';

