SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCompany_UserControl]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT c.RowID,
		c.wCompNo,
		c.wCName,
		c.wEName,
		c.wShortName,
		c.wSortSeq,
		c.wCurrCode,
		c.wLocation,
		c.wStatus,
		c.wMain,
		c.wCurrCodeAvailable,
		mc.wCageCodeIn,
		mc.wCName AS wCageCName,
		c.wRoomId,
		c.wLocationGrp
	FROM dbo.mCompany AS c
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = c.wCompNo
	WHERE c.wStatus = 'A'
		AND mc.wStatus = 'A'
	ORDER BY wSortSeq;
END

GO
