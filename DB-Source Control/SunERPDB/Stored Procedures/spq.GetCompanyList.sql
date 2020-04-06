SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCompanyList]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT,
		CompNo			INT,
		CName			NVARCHAR(30),
		EName			VARCHAR(40),
		CageCodeIn		VARCHAR(14),
		CageCName		NVARCHAR(30),
		ShortName		NVARCHAR(10),
		SortSeq		INT,
		CurrCode		VARCHAR(3),
		Location		VARCHAR(50),
		LocationName	NVARCHAR(50),
		LocationGrp	VARCHAR(15)
	)
	--*/

	SELECT 
		c.RowID,
		c.wCompNo AS CompNo,
		c.wCName AS CName,
		c.wEName AS EName,
		mc.wCageCodeIn AS CageCodeIn,
		mc.wCName AS CageCName,		
		c.wShortName AS ShortName,
		c.wSortSeq AS SortSeq,
		c.wCurrCode AS CurrCode,
		c.wLocation AS Location,
		mlu.wTitle AS LocationName,
		c.wLocationGrp AS LocationGrp
	FROM RollsMary.dbo.mCompany AS c
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCompNo = c.wCompNo
		--ON mc.RowID = c.RowID
	LEFT JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wType = 'COUNTRY'
		AND c.wLocation = mlu.wCode
	WHERE c.wStatus = 'A'
		AND mc.wStatus = 'A'
	ORDER BY wSortSeq;
END



GO
