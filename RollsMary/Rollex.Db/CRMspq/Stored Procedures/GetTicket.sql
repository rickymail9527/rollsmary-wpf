
CREATE PROCEDURE [CRMspq].[GetTicket]
	-- exec CRMspq.GetTicket 0, 'SHIP', '','',''
	(
		@pRowID BIGINT = 0,
		@pType VARCHAR(15),
		@pTicketNo varchar(10)='',
		@pStatus varchar(1)='',	
		@pLineGrp nvarchar(10)=''		
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	SELECT
		e.RowID, 
		e.wBatchNo, 
		e.wType, 
		e.wCounterRID,
		c.wName  as wCounterName, 
		e.wIssueLocation, 
		issue.wTitle as wIssueLocationName,
		e.wExchangeBy, 
		exchg.wTitle as wExchangeName,
		e.wTickTypeRID, 
		ticktype.wTitle as wTickTypeName,
		e.wTickRouteRID, 
		isnull((pierfr.wTitle + (case when shiproute.wOption='S' then '->' else '<->' end) + pierto.wTitle ),'') as wTickRouteName,
		e.wCurrCode, 
		e.wPrice, 
		e.wTicketNo, 
		e.wExpireDate, 
		e.wStatus, 
		e.wSettleRID, 
		e.wCreateBy, 
		isnull(hdl.wUsrId,'') as wCreateUserID,
		isnull(hdl.wCName,'') as wCreateUserCName,	
		isnull(hdl.wName,'') as wCreateUserEName,	
		e.wCreateDt, 
		e.wLineGrp, 
		e.wUpdBy, 
		u.wCName as wUpdCName,
		u.wName  as wUpdEName,
		e.wUpdDt
	FROM 
		dbo.eCRMTicket e
	LEFT JOIN 
		dbo.mUsr u ON u.RowID=e.wUpdBy 
	LEFT JOIN 
		dbo.mUsr hdl ON hdl.RowID=e.wCreateBy 
	LEFT JOIN 
		dbo.mCRMCounter c ON c.RowID=e.wCounterRID
	LEFT JOIN 
		dbo.mCRMLookUp issue on issue.wCode=e.wIssueLocation  and issue.wType='ISSUELOCATION'
	LEFT JOIN 
		dbo.mCRMLookUp exchg on exchg.wCode=e.wExchangeBy and exchg.wType='TICK_EXCHG'
	LEFT JOIN 
		dbo.mCRMLookUp ticktype on ticktype.RowID=e.wTickTypeRID  and ticktype.wType='SHIP_TICKETTYPE'
	LEFT JOIN 
		dbo.mCRMTransport shiproute on shiproute.RowID=e.wTickRouteRID  and shiproute.wType='SHIP_ROUTE'
	LEFT JOIN 
		dbo.mCRMLookUp pierFr on pierFr.RowID=shiproute.wRefRID and pierFr.wType='PIER'
	LEFT JOIN 
		dbo.mCRMLookUp pierTo on pierTo.RowID=shiproute.wOptionRID and pierTo.wType='PIER'		
	WHERE 
		e.wType =@pType
		AND (e.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)		
		AND	(ISNULL(@pTicketNo,'')='' OR e.wTicketNo LIKE N'%' +@pTicketNo +N'%' )
		AND (ISNULL(@pLineGrp, '')='' or e.wLineGrp=@pLineGrp)		
		AND (ISNULL(@pStatus, '')='' or e.wStatus=@pStatus)		
	ORDER BY 
		e.wBatchNo desc, e.wTicketNo

END