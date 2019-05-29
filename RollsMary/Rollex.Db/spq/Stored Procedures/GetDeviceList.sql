CREATE PROCEDURE [spq].[GetDeviceList]
(
	@pCompNo	AS int,
	@pUsageType	AS varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pUsageType = ISNULL(@pUsageType,'');

	SELECT DISTINCT d.RowID, d.wDeviceID, d.wCompNo, c.wCName AS wCompName, d.wUsageType, l.wTitle AS wUsageCName, d.wDeviceType, d.wRemarks
	FROM mDevice d
	LEFT JOIN mCompany c ON d.wCompNo = c.wCompNo
	LEFT JOIN mLookUp l ON d.wUsageType = l.wCode
		WHERE (@pCompNo = 0 OR c.wCompNo = @pCompNo) AND
				(@pUsageType = '' OR d.wUsageType = @pUsageType) AND
				(ISNULL(d.wUsageType,'') = '' OR l.wType like 'DEVICE_%') --mLookUp會存在wCode一樣的記錄，所以需要判斷wType
	RETURN 0
END