CREATE TABLE [dbo].[mCustomerPhotoCopyCheck]
(
[wCustomerRowID] [bigint] NOT NULL,
[wCopyed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mCustomerPhotoCopyCheck] ADD CONSTRAINT [mCustomerPhotoCopyCheck_pk] PRIMARY KEY CLUSTERED  ([wCustomerRowID]) ON [PRIMARY]
GO
