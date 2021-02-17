SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnIsOverseaLocation] (
	/*
		Declare @sRtn nvarchar(1); SET @sRtn=dbo.fnIsOverseaLocation(10, ''); Select @sRtn
		Declare @sRtn nvarchar(1); SET @sRtn=dbo.fnIsOverseaLocation(null, 'mac01'); Select @sRtn
		Declare @sRtn nvarchar(1); SET @sRtn=dbo.fnIsOverseaLocation(null, 'aust01'); Select @sRtn
		Declare @sRtn nvarchar(1); SET @sRtn=dbo.fnIsOverseaLocation(null, ''); Select @sRtn
	*/
	@pLocationCompNo int,
	@pLocationGrp varchar(15) = ''
)
RETURNS varchar(2)
AS
BEGIN
	DECLARE @sIsOverseaLocation nvarchar(1)	
	IF (@pLocationCompNo is not null) BEGIN
		Set @sIsOverseaLocation = isnull((Select (CASE WHEN wLocation='macau' THEN 'N' ELSE 'Y' END) 
											From mCompany Where wCompNo=@pLocationCompNo),'N')
	END
	ELSE BEGIN
		Set @sIsOverseaLocation = isnull((Select top 1 (CASE WHEN wLocation='macau' THEN 'N' ELSE 'Y' END) 
											From mCompany Where wLocationGrp=@pLocationGrp),'N')
	END
    ---
	SET @sIsOverseaLocation = isnull(@sIsOverseaLocation, 'N');
	RETURN @sIsOverseaLocation;
END


GO
GRANT EXECUTE ON  [dbo].[fnIsOverseaLocation] TO [acssupport]
GO
GRANT VIEW DEFINITION ON  [dbo].[fnIsOverseaLocation] TO [acssupport]
GO
