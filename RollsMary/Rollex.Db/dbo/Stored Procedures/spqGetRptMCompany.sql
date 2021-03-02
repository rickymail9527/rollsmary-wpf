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