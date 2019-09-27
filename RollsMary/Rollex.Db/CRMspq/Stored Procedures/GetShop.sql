
CREATE PROCEDURE [CRMspq].[GetShop]
	-- exec CRMspq.GetShop 0, 'RESTAURANT', '',''
	(
		@pRowID BIGINT = 0,
		@pType VARCHAR(15),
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
		m.wType, 
		m.wCName, 
		m.wEName, 
		m.wHotelRID, 
		isnull(h.wCName,'') as wHotelCName,
		isnull(h.wEName,'') as wHotelEName,
		m.wCountryCode, 
		c.wCName as wCountryCName,
		c.wEName as wCountryEName,
		m.wAddress, 
		m.wStyleRID, 
		m.wClass, 
		m.wOpenHour, 
		m.wMenu, 
		m.wSeat, 
		m.wIsCreditPay, 
		m.wIsBTM,
		m.wTel, 	
		m.wMinCharge, 
		m.wCreateBy,
		isnull(hdl.wUsrId,'') as wCreateUserID,	
		m.wRemark, 		
		m.wStatus, 
		m.wLineGrp, 
		m.wUpdBy, 
		u.wCName as wUpdCName,
		u.wName  as wUpdEName,
		m.wUpdDt		
	FROM 
		dbo.mCRMShop m
	LEFT JOIN 
		mUsr u ON u.RowID=m.wUpdBy 
	LEFT JOIN 
		mUsr hdl ON hdl.RowID=m.wCreateBy 
	LEFT JOIN 
		mCountry c ON c.wCountryCode=m.wCountryCode
	LEFT JOIN 
		dbo.mCRMHotel h ON h.RowID=m.wHotelRID
	WHERE m.wType =@pType
		AND (m.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)		
		AND	(ISNULL(@pName,'')=''
			 OR	m.wCName LIKE N'%' +@pName +N'%' 
			 OR m.wEName LIKE N'%' +@pName +N'%')
		AND (ISNULL(@pLineGrp, '')='' or m.wLineGrp=@pLineGrp)		
	ORDER BY 
		m.wCName

END