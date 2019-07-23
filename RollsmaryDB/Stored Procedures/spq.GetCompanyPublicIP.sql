SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompanyPublicIP] (
	@pRowID BIGINT = null,
	@pCompNo BIGINT = null,
	@pSitePublicIP VARCHAR(50) = null,
	@pStatus CHAR(1) = 'A'
	)
AS
BEGIN
	--exec spq.GetCompanyPublicIP null,null,null,'A'
	
	--[RowID] bigint, 
	--[wCompNo] bigint, 
	--[wCompanyName] nvarchar(30), 
	--[wSitePublicIP] varchar(50), 
	--[wStatus] char(1), 
	--[wUpdBy] bigint, 
	--[wUsername] nvarchar(30), 
	--[wUpdDt] datetime2(7), 
	--[wCurDateTime] datetime2(7)

	SET NOCOUNT ON;

	SELECT 
		cip.[RowID]
      ,cip.[wCompNo]
	  ,c.wCName AS wCompanyName
      ,cip.[wSitePublicIP]
      ,cip.[wStatus]
      ,cip.[wUpdBy]
	  ,u.wCName AS wUsername
      ,cip.[wUpdDt]
      ,cip.[wCurDateTime]
  FROM 
	dbo.mCompanyPublicIP cip left JOIN dbo.mCompany c ON cip.wCompNo = c.wCompNo
	left JOIN dbo.mUsr u ON cip.wUpdBy = u.RowID
  WHERE
	(ISNULL(@pRowID,'') = '' OR cip.RowID = @pRowID) AND
    (ISNULL(@pCompNo,'') = '' OR cip.wCompNo = @pCompNo) AND
	(ISNULL(@pSitePublicIP,'') = '' OR cip.wSitePublicIP = @pSitePublicIP) AND
	(ISNULL(@pStatus,'') = '' OR @pStatus = 'Z' OR cip.wStatus = @pStatus)
    
END
GO
