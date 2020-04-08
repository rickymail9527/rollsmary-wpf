CREATE TABLE [dbo].[eReplication_Test]
(
[RowID] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE TRIGGER [dbo].[treReplication_Test]
   ON  [dbo].[eReplication_Test]
   AFTER INSERT,DELETE,UPDATE
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for trigger here

	INSERT INTO [dbo].[treReplication_Test]
	SELECT RowID + 1 FROM inserted;

END
GO
ALTER TABLE [dbo].[eReplication_Test] ADD CONSTRAINT [PK_eReplication_Test] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [IX_eReplication_Test1] ON [dbo].[eReplication_Test] ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
