
CREATE PROCEDURE [CRMspq].[GetTransport_ByShipTickPrice]
	-- CRM > 票務管理 -> 船票航線票價管理
	-- exec CRMspq.GetTransport_ByShipTickPrice 0, '',''
	(		
		@pRowID BIGINT = 0,
		@pName NVARCHAR(50)='',		
		@pLineGrp nvarchar(10)=''		
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;		
	;with cteList as (
		SELECT
			p.RowID,
			p.wType, 
			cast(isnull(pierFrm.wTitle,'') + (case when m.wOption='S' then '->' else '<->' end) + isnull(pierTo.wTitle,'') as nvarchar(120)) as wRouteName,
			p.wRefRID,
			m.wRefRID as wDepartRID,
			pierFrm.wTitle as wDepartName,
			p.wOptionRID,
			m.wOptionRID as wArriveRID,
			pierTo.wTitle as wArriveName,
			m.wOption,						
			tp.wTitle as wTickTypeName,
			p.wCurrCode,
			p.wValue,
			p.wStatus, 
			p.wLineGrp,
			p.wUpdBy, 
			p.wUpdDt, 
			u.wCName AS wUpdName		
		FROM 
			dbo.mCRMTransport p with (nolock)
		inner join 
			dbo.mCRMTransport m with (nolock) on m.RowID=p.wRefRID
		inner join
			dbo.mCRMLookUp pierFrm with (nolock) on pierFrm.RowID =m.wRefRID 
		inner join
			dbo.mCRMLookUp pierTo with (nolock) on pierTo.RowID =m.wOptionRID
		inner join
			dbo.mCRMLookUp tp with (nolock) on tp.RowID =p.wOptionRID
		LEFT JOIN 
			dbo.mUsr u ON u.RowID=m.wUpdBy 
		WHERE 
			p.wType='SHIP_TICKPRICE'		
			AND (ISNULL(@pLineGrp, '')='' or m.wLineGrp=@pLineGrp)		
	)
	Select * 
	from 
		cteList lst
	where	(lst.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)
			AND	(ISNULL(@pName,'')=''
				 OR	lst.wDepartName LIKE N'%' +@pName +N'%'
				 OR	lst.wArriveName LIKE N'%' +@pName +N'%'
				)

END