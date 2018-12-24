SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptVmCountryModel '',''
CREATE PROCEDURE [dbo].[spqGetRptVmCountryModel]
(
	@pLocationGrp		as varchar(15),
	@pLocation			as varchar(50)
)
AS
BEGIN
	SET @pLocationGrp = ISNULL(@pLocationGrp,'')
	SET @pLocation = ISNULL(@pLocation,'')
	SELECT top 1 * FROM vwCountry
	WHERE (@pLocationGrp = wLocationGrp OR @pLocationGrp = '')
	AND (@pLocation = wLocation OR @pLocation = '')
END


GO
