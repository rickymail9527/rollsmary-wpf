
CREATE PROCEDURE [CRMspq].[GetHotel]
	-- exec spq.GetCRMHotel 0, '', ''
	(
		@pRowID BIGINT = 0,
		@pSearchKey NVARCHAR(20)='',
		@pName NVARCHAR(30)='',
		@pLineGrp nvarchar(10)=''		
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	SELECT
	    m.RowID, 
		m.wCName,
		m.wIsExternal,
		m.wCountryCode,
		c.wCName AS wCountryName,
		(CASE WHEN m.wIsExternal ='Y' THEN N'是' ELSE N'否' END) AS wIsExternalHotel,
		m.wParentHotelRID, 
		ISNULL(h.wCName,'') AS wParentCName,
		m.wEName, 
		m.wJapanName, 
		m.wKoreaName, 
		m.wThaiName, 
		m.wSearchKey,
		m.wAddress,
		m.wRemark, 
		m.wSortSeqNo, 
		m.wCurrCode,
		m.wStatus, 
		m.wUpdBy, 
		m.wUpdDt, 
		u.wCName AS wUpdName		
	FROM 
		dbo.mCRMHotel m
	LEFT JOIN 
		mUsr u ON u.RowID=m.wUpdBy 
	LEFT JOIN 
		mCountry c ON c.wCountryCode=m.wCountryCode
	LEFT JOIN 
		dbo.mCRMHotel h ON h.RowID=m.wParentHotelRID
	WHERE 
		(m.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)
		AND	(m.wSearchKey LIKE N'%'+ @pSearchKey +N'%'OR ISNULL(@pSearchKey,'')='')
		AND	(ISNULL(@pName,'')=''
			 OR	m.wCName LIKE N'%' +@pName +N'%' 
			 OR m.wEName LIKE N'%' +@pName +N'%' 
			 OR m.wJapanName LIKE N'%' +@pName +N'%' 
			 OR m.wKoreaName LIKE N'%' +@pName +N'%' 
			 OR m.wThaiName LIKE N'%' +@pName +N'%' )
		AND (ISNULL(@pLineGrp, '')='' or m.wLineGrp=@pLineGrp)		
	ORDER BY 
		m.wSortSeqNo 

END