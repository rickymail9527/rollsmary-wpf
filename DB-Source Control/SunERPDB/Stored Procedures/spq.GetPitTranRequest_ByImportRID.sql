SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitTranRequest_ByImportRID] (
	/*
	版面：iPad查數易APPS預約DTL

	EXEC [spq].[GetPitTranRequest_ByImportRID] 1000000003
	*/
	@pImportRID			BIGINT = 0
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE 
	@sImportRID	BIGINT	= @pImportRID,
	@sUUID		VARCHAR(30) = '',
	@sNow		DATETIME2(7) = dbo.fnUTC8Now()
	    
	
	/*
		DECLARE @sResult TABLE (
		 RowID  bigint
		,ImportRID  bigint
		,CompCName	NVARCHAR(30),
		,TicketNumber  varchar(10)
		,AgentCodeInDisplay  nvarchar(30)
		,CustName  nvarchar(50)
		,TranTypeTitle  nvarchar(50)
		,RecStatusTitle  nvarchar(50)
		,ResponseRemark  nvarchar(2000)
		,IVRPwd  varchar(500)
		,SeqNo  int		
		,AppointmentDT  datetime2(7)
		,RequestID  bigint
        ,RoomCName nvarchar(50) 
		,AppointmentCode  varchar(14)
		,Title  nvarchar(50)
		,AppointmentContent  nvarchar(500)
		,CurrCode  varchar(3)
		,Amt  numeric(18, 4)
		.AccountType VARCHAR(10)
		,AgentCodeIn VARCHAR(14)
		,RecStatus CHAR(1)
		,AgentCName NVARCHAR(50)
		,LoginAppAgentCodeInDisplay nvarchar(30)
		,UpdBy  bigint
		,UpdDT  datetime2(7)
	)
	--*/

	SELECT @sUUID = UUID FROM dbo.PitTranRequest_Api WHERE ImportRID = @sImportRID
	--;WITH cteLastUpdDT AS (
	--SELECT UUID, MAX(UpdDT) AS LastUpdDT FROM dbo.PitTranRequest_Api 
	--WHERE UUID  = @sUUID	
	--GROUP BY UUID
	--)
	;WITH ctePitTranRequest_Api AS (
	SELECT ptr.RowID ,
		   ptr.ImportRID ,
		   mc.wCName AS CompCName,
           ptr.TicketNumber ,
           ma.wAgentCode_Display AS AgentCodeDisplay,
           CustName ,
		   CASE WHEN ptr.RecStatus = 'A' AND DATEADD(HOUR, 1,ptr.AppointmentDT ) < @sNow THEN 'O' ELSE ptr.RecStatus END AS RecStatus,
           lui.Title AS TranTypeTitle ,
           ResponseRemark ,
           IVRPwd ,
           ptr.SeqNo ,
           AppointmentDT ,
           RequestID ,
		   ISNULL(mt.wRoomCName, '') + CASE WHEN ISNULL(mt.wTableCName, '') = '' THEN '' ELSE ' - ' + mt.wTableCName END AS RoomCName ,
           AppointmentCode ,
           ptr.Title ,
           AppointmentContent ,
           CurrCode ,
           Amt ,
		   ma.wAccountType AS AccountType,
		   ptr.AgentCodeIn,
		   ma.wCName AS AgentCName,
		   ISNULL(ma2.wAgentCode_Display + ' ', '') + ISNULL(ma2.wCName, '') AS LoginAppAgentCodeInDisplay,
           ptr.UpdBy ,
           ptr.UpdDT FROM dbo.PitTranRequest_Api ptr
		   INNER JOIN RollsMary.dbo.mAgent ma
		   ON ptr.AgentCodeIn = ma.wAgentCodeIn
		   INNER JOIN dbo.LookUpItem lui 
		   ON lui.RecType = 'CAGE_QUEUE_REQ' AND lui.RecCode = ptr.TranType		  
		   INNER JOIN RollsMary.dbo.mCompany mc 
		   ON mc.wCompNo = ptr.CompNo 
		   LEFT JOIN RollsMary.dbo.eTableTran ett
		   ON ett.RowID = ptr.TableTranRID 
		   LEFT JOIN RollsMary.dbo.mTable mt
		   ON ett.wTableCodeIn = mt.wTableCodeIn
		   LEFT JOIN RollsMary.dbo.magent ma2
		   ON ptr.loginAppAgentCodeIn = ma2.wAgentCodeIn
		   WHERE ptr.UUID = @sUUID
		)
		
		SELECT 	
		ptr.RowID,
        ptr.ImportRID,
        ptr.CompCName,
        ptr.TicketNumber,
        ptr.AgentCodeDisplay,
        ptr.CustName,
		ptr.TranTypeTitle,
        lui2.Title AS RecStatusTitle,      
        ptr.ResponseRemark,
        ptr.IVRPwd,
        ptr.SeqNo,
        ptr.AppointmentDT,
        ptr.RequestID,
        ptr.RoomCName,
        ptr.AppointmentCode,
        ptr.Title,
        ptr.AppointmentContent,
        ptr.CurrCode,
        ptr.Amt,
		ptr.AccountType,
		ptr.AgentCodeIn,
		ptr.RecStatus,
		ptr.AgentCName,
		ptr.LoginAppAgentCodeInDisplay,
        ptr.UpdBy,
        ptr.UpdDT 
		FROM ctePitTranRequest_Api ptr
		INNER JOIN dbo.LookUpItem lui2 
		ON lui2.RecType = 'CAGE_QUEUE_STATUS' AND lui2.RecCode = ptr.RecStatus


	IF OBJECT_ID('tempdb..#sPitTranRequest_Api') IS NOT NULL 
		DROP TABLE #sPitTranRequest_Api
		
		
	
END

GO
