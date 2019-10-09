CREATE PROCEDURE [spq].[GetCRMPickUpPlace]
	-- exec spq.GetCRMPickUpPlace 0, '', ''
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
	    m.RowID, m.wName, m.wSearchKey, m.wSortSeqNo, 
		m.wShipTicket, m.wAirTicket, m.wFlightBoarding, 
		m.wEntranceTicket, m.wStatus, m.wUpdBy, m.wUpdDt, 
		u.wCName as wUpdName,
		cast((case when m.wStatus='A' then N'使用中' else N'已停用' end)  as nvarchar(10)) as wStatusDesc
	FROM 
		dbo.mCRMPickUpPlace m
	LEFT JOIN 
		mUsr u on u.RowID=m.wUpdBy 
	WHERE 
		(m.RowID=@pRowID or isnull(@pRowID, 0)=0)
		and	(m.wSearchKey like N'%'+ @pSearchKey +N'%'or isnull(@pSearchKey,'')='')
		and	(m.wName like N'%' +@pName +N'%' or isnull(@pName,'')='')
	ORDER BY 
		m.wSortSeqNo 

END