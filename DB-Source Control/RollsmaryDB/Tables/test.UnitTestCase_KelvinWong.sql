CREATE TABLE [test].[UnitTestCase_KelvinWong]
(
[mid] [int] NOT NULL,
[exception] [varchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[status] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [test].[UnitTestCase_KelvinWong] ADD CONSTRAINT [PK__UnitTest__DF5032EC6FAD0E16] PRIMARY KEY CLUSTERED  ([mid]) ON [PRIMARY]
GO
