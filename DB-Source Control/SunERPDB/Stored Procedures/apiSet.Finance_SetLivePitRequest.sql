SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetLivePitRequest]
(
		@pJson					NVARCHAR(MAX),
		@pErrCode				INT = 0 OUTPUT ,
		@pErrMsg				NVARCHAR(200) OUTPUT
	
	/*
		Finance App
		13.1 Set Live Pit Request  戶口交易-新增戶口交易服務

		EXEC [apiSet].[Finance_SetLivePitRequest] N'[{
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
	--SELECT * , '' as wAgentCode, '' as wCName FROM dbo.FinanceAppLivePitRequest falpr

	SELECT DISTINCT wRowID
	INTO
	    #sDataSet_FinanceAppLivePitRequest
	FROM OPENJSON(@pJson) 
	WITH (
			wRowID				BIGINT,
			wQRCodeID			NVARCHAR(20),
			wCompNo				INT,
			wCageCodeIn			VARCHAR(14),
			wAgentCodeIn		VARCHAR(14),
			wCustReferRID		BIGINT,
			wCustName			NVARCHAR(50),
			wCustTel			VARCHAR(20),
			wTranType			VARCHAR(20),
			wResponseRemark		NVARCHAR(2000),
			wAppointmentCode	VARCHAR(14),
			wTitle				NVARCHAR(50),
			wCurrCode			VARCHAR(3),
			wAmt				NUMERIC(18, 4),
			wUpdBy				BIGINT,
			wUpdDT				DATETIME2(7),
			wLoginAgentCodeIn	VARCHAR(14),
			wUUID				VARCHAR(30)
	)

	SET @pRowID = (SELECT TOP 1 ISNULL(sdsfalpr.wRowID,0) FROM #sDataSet_FinanceAppLivePitRequest sdsfalpr)


	SET @sActionType = (CASE WHEN @pRowID = 0 THEN 'SET_LIVE_RECORD' ELSE 'UPDATE_LIVE_RECORD'  END)

	--SELECT @sActionType

	EXEC SUNERP.spa.SetProcessFinanceAppLivePitRequest @pActionType = @sActionType,                -- char(30)
	                                                   @pJsonData = @pJson,                 -- nvarchar(max)
	                                                   @pErrCode = @pErrCode OUTPUT,    -- int
	                                                   @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
	                                                   @pReturnRID = @pReturnRID OUTPUT, -- bigint
													   @pReturnUUID = @pReturnUUID OUTPUT

													
	--return
	SELECT falpr.RowID,
           falpr.QRCodeID,
           falpr.CompNo,
           falpr.CageCodeIn,
           falpr.AgentCodeIn,
           falpr.CustReferRID,
           falpr.CustName,
           falpr.CustTel,
           falpr.TranType,
           falpr.ResponseRemark,
           falpr.AppointmentCode,
           falpr.Title,
           falpr.CurrCode,
           falpr.Amt,
           falpr.UpdBy,
           falpr.UpdDT,
           falpr.RecStatus,
           falpr.UUID,
           ma.wAgentCode,
           ma.wCName,
		   falpr.LoginAgentCodeIn
	FROM dbo.FinanceAppLivePitRequest falpr 
	LEFT JOIN RollsMary.dbo.mAgent ma ON falpr.AgentCodeIn = ma.wAgentCodeIn
	WHERE (falpr.RowID = @pReturnRID OR ISNULL(@pReturnRID,0) = 0)
	  AND (falpr.UUID = @pReturnUUID  OR ISNULL(@pReturnUUID,'') = '')
	 AND (ISNULL(@pReturnRID,0) <> 0  OR ISNULL(@pReturnUUID,'') <> '')

	IF object_id('tempdb..#sDataSet_FinanceAppLivePitRequest') IS NOT NULL
		DROP TABLE #sDataSet_FinanceAppLivePitRequest

END

GO
