SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCompanyList_Pit]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT,
		wCompNo			INT,
		wCName			NVARCHAR(30),
		wEName			VARCHAR(40),
		wCageCodeIn		VARCHAR(14),
		wCageCName		NVARCHAR(30),
		wShortName		NVARCHAR(10),
		wSortSeq		INT,
		wCurrCode		VARCHAR(3),
		wLocation		VARCHAR(50),
		wLocationName	NVARCHAR(50),
		wLocationGrp	VARCHAR(15)
	)
	--*/

	SELECT 
		c.RowID,
		c.wCompNo,
		c.wCName,
		c.wEName,
		mc.wCageCodeIn,
		mc.wCName AS wCageCName,		
		c.wShortName,
		c.wSortSeq,
		c.wCurrCode,
		c.wLocation,
		mlu.wTitle AS wLocationName,
		c.wLocationGrp
	FROM dbo.mCompany AS c
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = c.wCompNo
	LEFT JOIN dbo.mLookUp mlu
		ON mlu.wType = 'COUNTRY'
		AND c.wLocation = mlu.wCode
	WHERE c.wStatus = 'A'
		AND mc.wStatus = 'A'
	ORDER BY wSortSeq;
END

GO
