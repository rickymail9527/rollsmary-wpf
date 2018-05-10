-- spqGetMUsrById 1000000261
CREATE PROCEDURE [dbo].[spqGetMUsrById]
(
	@pRowId		as bigint
)
AS
BEGIN
	SET @pRowId = ISNULL(@pRowId ,0)
	SELECT * FROM mUsr
	WHERE  @pRowId = RowID
END