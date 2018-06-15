CREATE TABLE [dbo].[mRoveCountryMapping] (
    [wCountryCode] CHAR (3)       NOT NULL,
    [wPDFCode]     VARCHAR (10)   NOT NULL,
    [wName]        NVARCHAR (100) NOT NULL,
    [wSeqNo]       INT            CONSTRAINT [DF_mCountryMapping_wSeqNo] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [mCountryMapping_pk] PRIMARY KEY CLUSTERED ([wCountryCode] ASC)
);

