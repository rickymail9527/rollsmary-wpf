SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptMCompany 10
CREATE PROCEDURE [dbo].[spqGetRptMCompany]
(
	@pCompNo		as int
)
AS
BEGIN
	SET @pCompNo = ISNULL(@pCompNo,0)
	SELECT * FROM mCompany
	WHERE (@pCompNo = 0 OR @pCompNo = wCompNo)
END

GO
