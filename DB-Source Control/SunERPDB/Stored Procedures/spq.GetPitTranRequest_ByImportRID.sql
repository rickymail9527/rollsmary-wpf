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
		 RowID							bigint
		,ImportRID						bigint
		,CompNo							INT  -- added on 28/04/2020
		,CageCodeIn						VARCHAR(14) -- added on 28/04/2020
		,CompCName						NVARCHAR(30),
		,TicketNumber					varchar(10)
		,AgentCodeInDisplay				nvarchar(30)
		,CustType						VARCHAR(10) -- added on 28/04/2020
		,CustReferRID					BIGINT -- added on 28/04/2020
		,CustName						nvarchar(50)
		,CustTel						VARCHAR(20) -- added on 28/04/2020
		,TranType						VARCHAR(20)  -- added on 28/04/2020
		,TranTypeTitle					nvarchar(50)
		,RecStatusTitle					nvarchar(50)
		,ResponseRemark					nvarchar(2000)
		,UUID							VARCHAR(30)   -- added on 28/04/2020
		,IVRPwd							varchar(500)
		,SeqNo							int		
		,AuthAgentCodeIn				varchar(14) -- added on 28/04/2020
		,IVRType						VARCHAR(10)  -- added on 28/04/2020
		,AppointmentDT					datetime2(7)
		,RequestID						bigint
		,TableTranRID					BIGINT -- added on 28/04/2020
        ,RoomCName						nvarchar(50) 
		,AppointmentCode				varchar(14)
		,Title							nvarchar(50)
		,AppointmentContent				nvarchar(500)
		,ShowType						varchar(5) -- added on 28/04/2020
		,CurrCode						varchar(3)
		,Amt							numeric(18, 4)
		,AccountType					VARCHAR(10)
		,AgentCodeIn					VARCHAR(14)
		,RecStatus						CHAR(1)
		,AgentCName						NVARCHAR(50)
		,CancelReason					NVARCHAR(2000)   -- added on 28/04/2020
		,LoginAppAgentCodeIn			VARCHAR(14)   -- added on 28/04/2020
		,LoginAppAgentCodeInDisplay		nvarchar(30)
		,UpdBy							bigint
		,UpdDT							datetime2(7)
		,HaveIVR						CHAR(1)
		,HaveIVR_Auth					CHAR(1)
	)
	--*/

	SELECT @sUUID = UUID FROM dbo.PitTranRequest_Api WHERE ImportRID = @sImportRID

	;WITH ctePitTranRequest_Api AS (
	SELECT ptr.RowID ,
		   ptr.ImportRID ,
		   ptr.CompNo,   -- added on 28/04/2020
		   ptr.CageCodeIn,   -- added on 28/04/2020
		   mc.wCName AS CompCName,
           ptr.TicketNumber ,
           CASE WHEN ma.wAgentCodeIn IS NOT NULL THEN ma.wAgentCode_Display ELSE N'戶口不符,請聯絡對方確認' END AS AgentCodeDisplay, -- OP# 38269 沒有戶口及戶口名 加入提示字句
		   ptr.CustType, -- added on 28/04/2020
		   ptr.CustReferRID, -- added on 28/04/2020
           ptr.CustName,
		   ptr.CustTel, -- added on 28/04/2020
		   ptr.TranType, -- added on 28/04/2020
		   lui.Title AS TranTypeTitle ,
		   CASE WHEN ptr.RecStatus = 'A' AND DATEADD(HOUR, 1,ptr.AppointmentDT ) < @sNow THEN 'O' ELSE ptr.RecStatus END AS RecStatus,
           ptr.ResponseRemark,
		   ptr.UUID,  -- added on 28/04/2020
           ptr.IVRPwd ,
           ptr.SeqNo ,
		   ptr.AuthAgentCodeIn,  -- added on 28/04/2020
		   ptr.IVRType,
           ptr.AppointmentDT ,
           ptr.RequestID ,
		   ptr.TableTranRID, -- added on 28/04/2020
		   ISNULL(mt.wRoomCName, '') + CASE WHEN ISNULL(mt.wTableCName, '') = '' THEN '' ELSE ' - ' + mt.wTableCName END AS RoomCName ,
           ptr.AppointmentCode ,
           ptr.Title ,
           ptr.AppointmentContent ,
		   ptr.ShowType, -- added on 28/04/2020
           ptr.CurrCode ,
           ptr.Amt ,
		   CASE WHEN ma.wAgentCodeIn IS NOT NULL THEN ma.wAccountType ELSE '' END AS AccountType,
		   ptr.AgentCodeIn,
		   CASE WHEN ma.wAgentCodeIn IS NOT NULL THEN ma.wCName ELSE N'戶口姓名不符,請聯絡對方確認' END AS AgentCName,  -- OP# 38269 沒有戶口及戶口名 加入提示字句
		   ptr.CancelReason, -- added on 28/04/2020
		   ptr.LoginAppAgentCodeIn, -- added on 28/04/2020
		   ISNULL(ma2.wAgentCode_Display + ' ', '') + ISNULL(ma2.wCName, '') AS LoginAppAgentCodeInDisplay,
           ptr.UpdBy ,
           ptr.UpdDT,
		   CASE WHEN ISNULL(ma.wIVRPwd, '') = '' THEN 'N' ELSE 'Y' END AS HaveIVR,
		   CASE WHEN ISNULL(ma3.wIVRPwd, '')  = '' OR ptr.CustType = 'OTHER' THEN 'N' ELSE 'Y' END AS HaveIVR_Auth		  
		   FROM dbo.PitTranRequest_Api ptr
		   LEFT JOIN RollsMary.dbo.mAgent ma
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
		   LEFT JOIN RollsMary.dbo.magent ma3
		   ON ptr.CustReferRID = ma3.RowID
		   WHERE ptr.UUID = @sUUID
		)
		
		SELECT 	
		ptr.RowID,
        ptr.ImportRID,
		ptr.CompNo,   -- added on 28/04/2020
		ptr.CageCodeIn,   -- added on 28/04/2020
        ptr.CompCName,
        ptr.TicketNumber,
        ptr.AgentCodeDisplay,
		ptr.CustType, -- added on 28/04/2020
		ptr.CustReferRID, -- added on 28/04/2020
        ptr.CustName,
		ptr.CustTel,  -- added on 28/04/2020
		ptr.TranType,  -- added on 28/04/2020
		ptr.TranTypeTitle,
        lui2.Title AS RecStatusTitle,      
        ptr.ResponseRemark,
        ptr.UUID,  -- added on 28/04/2020
		ptr.IVRPwd,
        ptr.SeqNo,
		ptr.AuthAgentCodeIn, -- added on 28/04/2020
		ptr.IVRType, -- added on 28/04/2020
        ptr.AppointmentDT,
        ptr.RequestID,
		ptr.TableTranRID, -- added on 28/04/2020
        ptr.RoomCName,
        ptr.AppointmentCode,
        ptr.Title,
        ptr.AppointmentContent,
		ptr.ShowType,  -- added on 28/04/2020
        ptr.CurrCode,
        ptr.Amt,
		ptr.AccountType,
		ptr.AgentCodeIn,
		ptr.RecStatus,
		ptr.AgentCName,
		ptr.CancelReason, -- added on 28/04/2020
		ptr.LoginAppAgentCodeIn, -- added on 28/04/2020
		ptr.LoginAppAgentCodeInDisplay,  
        ptr.UpdBy,
        ptr.UpdDT,
		ptr.HaveIVR,
		ptr.HaveIVR_Auth
		FROM ctePitTranRequest_Api ptr
		INNER JOIN dbo.LookUpItem lui2 
		ON lui2.RecType = 'CAGE_QUEUE_STATUS' AND lui2.RecCode = ptr.RecStatus


	IF OBJECT_ID('tempdb..#sPitTranRequest_Api') IS NOT NULL 
		DROP TABLE #sPitTranRequest_Api
		
		
	
END

GO
