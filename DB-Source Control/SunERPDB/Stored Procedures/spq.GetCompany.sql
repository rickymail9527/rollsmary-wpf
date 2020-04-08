SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompany]
(
	@pLocation varchar(15),
	@pPageSize INT = 999,
	@pPageNum INT = 1,
	@pCName nvarchar(30)=''
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET @pLocation = ISNULL(@pLocation, '');
	SET @pCName = ISNULL(@pCName, '');

	WITH tResult AS (
		SELECT  c.RowID, c.wCompNo, c.wCName, c.wEName, c.wShortName, c.wSortSeq, c.wCurrCode,c.wLocation AS wLocation, c.wStatus, c.wTerminateDate, c.wCageCount, c.wDrinkGrp, 
				c.wMapCompNo, c.wMain, c.wUpdBy, c.wUpdDt, c.wLastUpDt, c.wLastDownDt, c.wLastDownRowID, c.wUserGrp, c.wSmsStaff, c.wRoomId, c.wTel, c.wNotForRolling, 
				c.wHavePlaceStaff, c.wSmsStaffCage, c.wEmail, c.wCurrCodeAvailable, country.wCName AS wLocationCName, curr.wCName AS wCurrCodeCName, 
				p.wCName AS wUpdCName, p.wName AS wUpdEName, c.wHaveStaff, c.wRollingSeq, c.wLocationCode, c.wLocationGrp, c.wTimeZoneId, c.wEmailMemberDept
			FROM RollsMary.dbo.mCompany AS c LEFT OUTER JOIN
				 RollsMary.dbo.mCountry AS country ON c.wLocation = country.wCountryCode LEFT OUTER JOIN
				 RollsMary.dbo.mCurrency AS curr ON c.wCurrCode = curr.wCurrCode LEFT OUTER JOIN
				 RollsMary.dbo.mUsr AS p ON p.RowID = c.wUpdBy  LEFT OUTER JOIN 
				 RollsMary.dbo.mLookUp AS ml ON c.wLocation = ml.wCode
			WHERE (ISNULL(@pLocation,'') = '' OR c.wLocation = @pLocation) AND
			      (ISNULL(@pCName,'') = '' OR c.wCName LIKE '%'+@pCName+'%') AND
				  (ml.wType = 'COUNTRY') AND 
				  (ml.wActive = 'Y') 
	),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY tResult.wCompNo
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END
GO
