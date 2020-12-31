CREATE TABLE [dbo].[mAgentPhotoCopyCheck] (
    [wAgentCodeIn] VARCHAR (14) NOT NULL,
    [wCopyed]      CHAR (1)     NULL,
    CONSTRAINT [mAgentPhotoCopyCheck_pk] PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC)
);






GO
