SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetPitRequest]
(
		@pJson					NVARCHAR(MAX),
		@pErrCode				INT = 0 OUTPUT ,
		@pErrMsg				NVARCHAR(200) OUTPUT
	
	/*
		Finance App
		

		EXEC [apiSet].[Finance_SetPitRequest] N'[{"wRowID":0,"wQRCodeID":"K9O6U19860","wRequestType":"LIVE","wCreateAgentCodeIn":"10000000101","wCreateDialCode":"123456","wCreateTel":"8888","wAgentCodeIn":"1000031235","wAgentName":"戶口姓名eee A","wCompNo":10,"wCageCodeIn":"10000000101","wCustReferRID":1000049257,"wCustName":"戶口姓名eee A","wCustTel":"26118000","wTranType":"PAYCOMM","wSeqNo":0,"wTableTranRID":0,"wShowType":"A","wResponseRemark":"TEST 3","wAppointmentCode":"J2Y9Y2","wAppointmentDT":"0001-01-01T00:00:00","wRequestID":0,"wAuthAgentCodeIn":"1000031235","wIVRType":"MARY","wIVRPwd":"","wUUID":"","wTicketNumber":"","wTitle":"TEST AA","wCurrCode":"CNY","wAmt":12.0,"wUpdBy":1000000000,"wLoginAppAgentCodeIn":1000031235}]
		', 0, 'err'

		EXEC [apiSet].[Finance_SetPitRequest] N'[{
														"wRowID" : 12,
														"wCompNo" : 10,
														"wCageCodeIn" : "1000000001",
														"wAgentCodeIn" : "1000031235",
														"wCustReferRID" : 1000049257,
														"wCustName" : "戶口姓名 A1",
														"wCustTel" : "26118000",
														"wTranType" : "PAYCOMM",
														"wResponseRemark" : "TEST 3",
														"wAppointmentCode" : "R2Y7H7",
														"wTitle" : "TEST AA",
														"wCurrCode" : "CNY",
														"wAmt" : "12",
														"wUpdBy" : 1000000000,
														"wLoginAgentCodeIn" :"1000000002"
													},{
														"wRowID" : 13,
														"wCompNo" : 10,
														"wCageCodeIn" : "1000000001",
														"wAgentCodeIn" : "1000031235",
														"wCustReferRID" : 1000049257,
														"wCustName" : "戶口姓名 A2",
														"wCustTel" : "26118000",
														"wTranType" : "PAYCOMM",
														"wResponseRemark" : "TEST 3",
														"wAppointmentCode" : "R2Y7H7",
														"wTitle" : "TEST AA",
														"wCurrCode" : "CNY",
														"wAmt" : "12",
														"wUpdBy" : 1000000000,
														"wLoginAgentCodeIn" :"1000000002"
													}]', 0, 'err'

			EXEC [apiSet].[Finance_SetLivePitRequest] N'[{"wRowID":0,"wAgentCodeIn":"1000031235","wCompNo":10,"wCageCodeIn":"1000000001","wCustReferRID":1000049257,"wCustName":"戶口姓名 A","wCustTel":"26118000","wTranType":"PAYCOMM","wResponseRemark":"TEST 3","wTitle":"TEST AA","wCurrCode":"CNY","wAmt":12.0,"wUpdBy":1000000000}]', 0, 'err'
			
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @pRowID					BIGINT = 0,
			@pTotalUnread			BIGINT,
			@pUnreadRowID			BIGINT;

	DECLARE @pReturnRID				BIGINT,
			@pReturnUUID			VARCHAR(34);

	DECLARE @sActionType  NVARCHAR(50);

	/* DBML*/
		--SELECT	falpr.RowID,
		--falpr.QRCodeID,
		--falpr.RequestType,
		--falpr.CreateAgentCodeIn,
		--falpr.CreateDialCode,
		--falpr.CreateTel,
		--falpr.Title,
		--falpr.CompNo,
		--falpr.CageCodeIn,
		--falpr.CrtTimestamp,
		--falpr.AgentCodeIn,
		--falpr.AgentName,
		--'' AS AgentCode,
		--'' AS AgentCode_Display,
		--falpr.CustType,
		--falpr.CustReferRID,
		--falpr.CustName,
		--falpr.CustTel,
		--falpr.LoginAppAgentCodeIn,
		--falpr.TranType,
		--falpr.SeqNo,
		--falpr.TableTranRID,
		--falpr.ShowType,
		--falpr.CurrCode,
		--falpr.Amt,
		--falpr.ResponseRemark,
		--falpr.AppointmentCode,
		--falpr.AppointmentDT,
		--falpr.RequestID,
		--falpr.AuthAgentCodeIn,
		--falpr.IVRType,
		--falpr.IVRPwd,
		--falpr.UUID,
		--falpr.TicketNumber,
		--falpr.RecStatus,
		--falpr.UpdBy,
		--falpr.UpdDT,
		--ptra.RowID AS PitTranApiRid 
		--FROM dbo.FinanceAppsPitRequest falpr 
		--LEFT JOIN SUNERP.dbo.PitTranRequest_Api ptra ON falpr.RowID = ptra.ImportRID
		--RETURN
	/* DBML*/


	SELECT DISTINCT wRowID
	INTO
	    #sDataSet_FinanceAppLivePitRequest
	FROM OPENJSON(@pJson) 
	WITH (
				wRowID				BIGINT,
				wQRCodeID			NVARCHAR(20),
				wRequestType		NVARCHAR(20),
				wCreateAgentCodeIn	VARCHAR(14),
				wCreateDialCode		VARCHAR(5),
				wCreateTel			VARCHAR(20),
				wTitle				NVARCHAR(50),
				wCompNo				INT,
				wCageCodeIn			VARCHAR(14),
				--wCrtTimestamp		DATETIME2(7),
				wAgentCodeIn		VARCHAR(14),
				wAgentName			NVARCHAR(100),
				--wCustType			VARCHAR(10),
				wCustReferRID		BIGINT,
				wCustName			NVARCHAR(50),
				wCustTel			VARCHAR(20),
				wLoginAppAgentCodeIn VARCHAR(14),
				wTranType			VARCHAR(20),
				wSeqNo				INT,
				wTableTranRID		BIGINT,
				wShowType			VARCHAR(5),
				wCurrCode			VARCHAR(3),
				wAmt				NUMERIC(18, 4),
				wResponseRemark		NVARCHAR(2000),
				wAppointmentCode	VARCHAR(14),
				wAppointmentDT		DATETIME2(7),
				wRequestID			BIGINT,
				wAuthAgentCodeIn	VARCHAR(14),
				wIVRType			VARCHAR(10),
				wIVRPwd				VARCHAR(64),
				wUUID				VARCHAR(30),
				wImportUUID			VARCHAR(30),
				wTicketNumber		VARCHAR(10),
				wRecStatus			CHAR(1),
				wUpdBy				BIGINT
	)

	SET @pRowID = (SELECT TOP 1 ISNULL(sdsfalpr.wRowID,0) FROM #sDataSet_FinanceAppLivePitRequest sdsfalpr)


	SET @sActionType = (CASE WHEN @pRowID = 0 THEN 'SET_PIT_RECORD' ELSE 'UPDATE_PIT_RECORD'  END)

	--SELECT @sActionType


	EXEC SUNERP.spa.SetProcessFinanceAppsPitRequest @pActionType = @sActionType,                 -- char(30)
	                                                @pJsonData =  @pJson,                  -- nvarchar(max)
	                                                @pErrCode = @pErrCode OUTPUT,      -- int
	                                                @pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
	                                                @pReturnRID = @pReturnRID OUTPUT,  -- bigint
	                                                @pReturnUUID = @pReturnUUID OUTPUT -- varchar(30)
	
													
	--return
	SELECT	falpr.RowID,
            falpr.QRCodeID,
            falpr.RequestType,
            falpr.CreateAgentCodeIn,
            falpr.CreateDialCode,
            falpr.CreateTel,
            falpr.Title,
            falpr.CompNo,
            falpr.CageCodeIn,
            falpr.CrtTimestamp,
            falpr.AgentCodeIn,
			ma.wAgentCode AS AgentCode,
			ma.wAgentCode_Display AS AgentCode_Display,
            falpr.AgentName,
            falpr.CustType,
            falpr.CustReferRID,
            falpr.CustName,
            falpr.CustTel,
            falpr.LoginAppAgentCodeIn,
            falpr.TranType,
            falpr.SeqNo,
            falpr.TableTranRID,
            falpr.ShowType,
            falpr.CurrCode,
            falpr.Amt,
            falpr.ResponseRemark,
            falpr.AppointmentCode,
            falpr.AppointmentDT,
            falpr.RequestID,
            falpr.AuthAgentCodeIn,
            falpr.IVRType,
            falpr.IVRPwd,
            falpr.UUID,
            falpr.TicketNumber,
            falpr.RecStatus,
            falpr.UpdBy,
            falpr.UpdDT,
			ISNULL (ptra.RowID,0) AS 'PitTranApiRid' 
	FROM dbo.FinanceAppsPitRequest falpr 
	LEFT JOIN SUNERP.dbo.PitTranRequest_Api ptra ON falpr.RowID = ptra.ImportRID
	LEFT JOIN RollsMary.dbo.mAgent ma ON falpr.AgentCodeIn = ma.wAgentCodeIn
	
	WHERE (falpr.RowID = @pReturnRID OR ISNULL(@pReturnRID,0) = 0)
	  AND (falpr.UUID = @pReturnUUID  OR ISNULL(@pReturnUUID,'') = '')
	 AND (ISNULL(@pReturnRID,0) <> 0  OR ISNULL(@pReturnUUID,'') <> '')

	IF object_id('tempdb..#sDataSet_FinanceAppLivePitRequest') IS NOT NULL
		DROP TABLE #sDataSet_FinanceAppLivePitRequest

END

GO
