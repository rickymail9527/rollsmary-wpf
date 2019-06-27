CREATE PROCEDURE [spq].[GetChipTranWithSameRefNo]
	@pRowID Bigint,
	@pRefNo AS varchar(15)
AS
    SET NOCOUNT ON;
	SET @pRefNo=ISNULL(@pRefNo,'');
	SELECT COUNT(*) AS wRecordCount
	FROM eChipTran
	WHERE RowID=@pRowID AND
	      (@pRefNo='' OR wRefNo=@pRefNo)

RETURN 0
