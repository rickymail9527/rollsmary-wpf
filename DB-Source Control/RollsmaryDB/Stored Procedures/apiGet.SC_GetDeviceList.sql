SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SC_GetDeviceList]
(
	@pCageCodeIn AS varchar(14),
	@pUsageType	AS varchar(50),
	@pStatus char(1) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pUsageType = ISNULL(@pUsageType,'');

	SELECT DISTINCT d.RowID, d.wDeviceID, d.wCompNo, d.wCageCodeIn, ca.wCName AS wCageName, d.wUsageType, ISNULL(l.wTitle,'') AS wUsageCName, d.wDeviceType, d.wRemarks, 
					d.wCurDateTime, d.wUpdDt, d.wUpdBy, mu.wCName AS wUpdByCName , d.wStatus
	FROM mDevice d
	LEFT JOIN mCage ca ON d.wCageCodeIn = ca.wCageCodeIn
	LEFT JOIN mLookUp l ON d.wUsageType = l.wCode AND l.wType like 'DEVICE_%'--mLookUp會存在wCode一樣的記錄，所以需要判斷wType
	LEFT JOIN mUsr mu ON d.wUpdby = mu.RowID
		WHERE   (@pCageCodeIn = '' OR ca.wCageCodeIn = @pCageCodeIn) AND
				(@pUsageType = '' OR d.wUsageType = @pUsageType) AND
				(@pStatus IS null OR d.wStatus = @pStatus)
	RETURN 0
END
GO
