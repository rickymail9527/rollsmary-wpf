SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT wItemCode,wDesc,wValue,wType,wCompNo,wLocationGrp 
		FROM dbo.mSysTable AS mst 
		WHERE (mst.wType = 'SYS' OR mst.wType = 'SYS_SMS' OR mst.wType = 'COMP_CTRL') 
			  AND mst.wItemCode NOT LIKE '%FILESERVER%';
END

GO
