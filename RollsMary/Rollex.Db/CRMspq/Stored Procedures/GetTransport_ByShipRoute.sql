
CREATE PROCEDURE [CRMspq].[GetTransport_ByShipRoute]
	--  CRM > 票務管理 -> 船票航線管理
	-- exec CRMspq.GetTransport_ByShipRoute 0, '',''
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
			m.RowID,
			m.wType, 
			cast(isnull(pierFrm.wTitle,'') + (case when m.wOption='S' then '->' else '<->' end) + isnull(pierTo.wTitle,'') as nvarchar(120)) as wRouteName,
			m.wRefRID,
			pierFrm.wTitle as wDepartName,
			m.wOptionRID,
			pierTo.wTitle as wArriveName,
			m.wOption,			
			m.wStatus,
			m.wLineGrp, 
			m.wUpdBy, 
			m.wUpdDt, 
			u.wCName AS wUpdName		
		FROM 
			dbo.mCRMTransport m with (nolock)
		inner join
			dbo.mCRMLookUp pierFrm with (nolock) on pierFrm.RowID =m.wRefRID 
		inner join
			dbo.mCRMLookUp pierTo with (nolock) on pierTo.RowID =m.wOptionRID
		LEFT JOIN 
			dbo.mUsr u ON u.RowID=m.wUpdBy 
		WHERE 
			m.wType='SHIP_ROUTE'		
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