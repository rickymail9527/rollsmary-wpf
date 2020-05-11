CREATE PROCEDURE [spq].[GetCRMHotel]
	-- exec spq.GetCRMHotel 0, '', ''
	(
		@pRowID bigint = 0,
		@pSearchKey nvarchar(20)='',
		@pName nvarchar(30)=''		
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
		c.wCName as wCountryName,
		(case when m.wIsExternal ='Y' then N'是' else N'否' end) as wIsExternalHotel,
		m.wParentHotelRID, 
		isnull(h.wCName,'') as wParentCName,
		m.wEName, 
		m.wJapanName, 
		m.wKoreaName, 
		m.wThaiName, 
		m.wSearchKey,
		m.wAddress,
		m.wRemark, 
		m.wSortSeqNo, 
		m.wCurrCode,
		m.wStatus, m.wUpdBy, m.wUpdDt, 
		u.wCName as wUpdName,
		cast((case when m.wStatus='A' then N'使用中' else N'已停用' end)  as nvarchar(10)) as wStatusDesc
	FROM 
		dbo.mCRMHotel m
	LEFT JOIN 
		mUsr u on u.RowID=m.wUpdBy 
	LEFT JOIN 
		mCountry c on c.wCountryCode=m.wCountryCode
	LEFT JOIN 
		dbo.mCRMHotel h on h.RowID=m.wParentHotelRID
	WHERE 
		(m.RowID=@pRowID or isnull(@pRowID, 0)=0)
		and	(m.wSearchKey like N'%'+ @pSearchKey +N'%'or isnull(@pSearchKey,'')='')
		and	(isnull(@pName,'')=''
			 or	m.wCName like N'%' +@pName +N'%' 
			 or m.wEName like N'%' +@pName +N'%' 
			 or m.wJapanName like N'%' +@pName +N'%' 
			 or m.wKoreaName like N'%' +@pName +N'%' 
			 or m.wThaiName like N'%' +@pName +N'%' )		
	ORDER BY 
		m.wSortSeqNo 

END