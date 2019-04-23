CREATE PROCEDURE [spq].[GetRptMCompany]
(
	@pCompNo		as int
)
AS
BEGIN
	SET @pCompNo = ISNULL(@pCompNo,0)
	SELECT * FROM mCompany
	WHERE (@pCompNo = 0 OR @pCompNo = wCompNo)
END
