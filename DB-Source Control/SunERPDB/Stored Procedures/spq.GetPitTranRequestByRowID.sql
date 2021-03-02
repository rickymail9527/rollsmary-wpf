SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranRequestByRowID]

	@pRequestRID		BIGINT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sRequestRID BIGINT = @pRequestRID

	/*
	DECLARE @sResult TABLE (
		CompNo					INT, -- added on 20/04/2020
		CageCodeIn				varchar(14), -- added on 20/04/2020
		TicketNumber			VARCHAR(10), 
		TickType                VARCHAR(5), -- added on 14/11/2019
		ReferTable				VARCHAR(30), 
		ReferRID				BIGINT,
		AgentCodeIn				VARCHAR(14), 		
		AgentDisplay			NVARCHAR(200),
		CustType				VARCHAR(10),
		CustReferRID			BIGINT,
		CustName				NVARCHAR(50),
		CustDisplay				NVARCHAR(200),
		CustTel					NVARCHAR(100),
		TranType				VARCHAR(20),
		SeqNo					INT,
		RecStatus				CHAR(1),
		IsIVR					char(1), -- added on 20/04/2020
		IVRPwd					varchar(500), -- added on 20/04/2020
		ImportRID				BIGINT, -- added on 20/04/2020
		FollowBy				BIGINT, -- added on 20/04/2020
		AuthAgentCodeIn			varchar(14), -- added on 20/04/2020
		IVRType					varchar(20), -- added on 20/04/2020
		TableTranRID			bigint, -- added on 20/04/2020
		AppointmentCode			varchar(14), -- added on 20/04/2020

		
		ShowType				VARCHAR(5), -- dbo.PitTranRequestDtl
		RollType				VARCHAR(20), -- dbo.PitTranRequestDtl
		CurrCode				VARCHAR(3), -- dbo.PitTranRequestDtl
		Amt						NUMERIC(18,4), -- dbo.PitTranRequestDtl
		ToAgentCodeIn			VARCHAR(14), -- dbo.PitTranRequestDtl -- added on 14/05/2020
		RequestRemark			NVARCHAR(2000),
		ResponseRemark			NVARCHAR(2000),
		UUID					VARCHAR(30),
		SettleUUID				VARCHAR(30),
		DtlSettleUUID			VARCHAR(30),
		PitTranRequestRID		BIGINT,
		PitTranRequestDtlRID	BIGINT
	)
	--*/

	DECLARE
		@sUUID			VARCHAR(30),
		@sCustType		VARCHAR(10),
		@sCustDisplay	NVARCHAR(100) = '',
		@sCName			NVARCHAR(50) = '',
		@sCustReferRID	BIGINT

	SELECT 
		@sUUID = ptr.UUID, 
		@sCustType = ptr.CustType,
		@sCustReferRID = ptr.CustReferRID
	FROM dbo.PitTranRequest ptr
	WHERE ptr.RowID = @sRequestRID

	IF (@sCustType IN ('OWNER', 'AUTH', 'BOSS')) BEGIN
		SELECT 
			@sCustDisplay = ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE '(' + ma.wNickName + ')' END,
			@sCName = ma.wCName
		FROM RollsMary.dbo.mAgent ma
		WHERE ma.RowID = @sCustReferRID
	END

	IF (@sCustType = 'CUST') BEGIN
		SELECT 
			@sCustDisplay = c.CustName + CASE WHEN ISNULL(c.NickName, '') = '' THEN '' ELSE '(' + c.NickName + ')' END,
			@sCName = c.CustName		
		FROM dbo.Customer c
		WHERE c.RowID = @sCustReferRID
	END
	
	SELECT 
		ptr.CompNo, -- added on 20/04/2020
		ptr.CageCodeIn, -- added on 20/04/2020
        ptr.TicketNumber,   
		ptr.TickType, 
		ptr.ReferTable,
		ptr.ReferRID,    
        ptr.AgentCodeIn,
		ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE '(' + ma.wNickName + ')' END AS AgentDisplay,
        ptr.CustType,
		ptr.CustReferRID,
		CASE WHEN ptr.CustType <> 'OTHER' THEN @sCName ELSE ptr.CustName END AS CustName,
        CASE WHEN ptr.CustType <> 'OTHER' THEN @sCustDisplay ELSE ptr.CustName END AS CustDisplay,
		ptr.CustTel,
        ptr.TranType,
        ptr.SeqNo,
		ptr.RecStatus,
		ptr.IsIVR, -- added on 20/04/2020
		ptr.IVRPwd, -- added on 20/04/2020
		ptr.ImportRID, -- added on 20/04/2020
		ptr.FollowBy, -- added on 20/04/2020
		ptr.AuthAgentCodeIn, -- added on 20/04/2020
		ptr.IVRType, -- added on 20/04/2020
		ptr.TableTranRID, -- added on 20/04/2020
		ptr.AppointmentCode, -- added on 20/04/2020


		ptrd.ShowType,
		ptrd.RollType,
		ptrd.CurrCode,
		ptrd.Amt,
		ptrd.ToAgentCodeIn, -- added on 14/05/2020
		ISNULL(ma2.wAgentCode_Display + ' | ' + ma2.wCName + CASE WHEN ISNULL(ma2.wNickName, '') = '' THEN '' ELSE '(' + ma2.wNickName + ')' END, '') AS ToAgentDisplay,
		ptr.RequestRemark,
        ptr.ResponseRemark,
        ptr.UUID,
		ptr.SettleUUID,
		ptrd.SettleUUID AS DtlSettleUUID,
		ptr.RowID AS PitTranRequestRID,
		ptrd.RowID AS PitTranRequestDtlRID
	FROM dbo.PitTranRequest ptr
	INNER JOIN dbo.PitTranRequestDtl ptrd
		ON ptrd.PitTranRequestRID = ptr.RowID
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ptr.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent ma2
		ON ma2.wAgentCodeIn = ptrd.ToAgentCodeIn
	WHERE 
		ptr.UUID = @sUUID
		--AND ptrd.RollType NOT IN ('BPLAY', 'TRANSFER')
		AND ptrd.RollType IN ('', 'IOU', 'CHIPI', 'CASH', 'CHIPB', 'CHIPC', 'CHIPNN')
	ORDER BY 
		ptr.SeqNo

END
GO
