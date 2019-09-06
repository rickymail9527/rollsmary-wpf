CREATE TABLE [dbo].[mCountry] (
    [wCountryCode] CHAR (3)       NOT NULL,
    [wCName]       NVARCHAR (100) NULL,
    [wEName]       VARCHAR (100)  NULL,
    [wDialCode]    INT            NULL,
    [wSeqNo]       INT            CONSTRAINT [DF_mCountry_wSeqNo] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [mCountry_pk] PRIMARY KEY CLUSTERED ([wCountryCode] ASC) WITH (DATA_COMPRESSION = PAGE)
);







