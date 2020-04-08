SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetFileServerInfo]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

SELECT wItemCode,wDesc,wValue,wType,wCompNo,wLocationGrp FROM dbo.mSysTable mst 
WHERE 
	(mst.wType = 'SYS') 
AND 
	mst.wItemCode LIKE '%FILESERVER%'
END


GO
