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
		
		ShowType				VARCHAR(5),
		RollType				VARCHAR(20),
		CurrCode				VARCHAR(3),
		Amt						NUMERIC(18,4),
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
		ptrd.ShowType,
		ptrd.RollType,
		ptrd.CurrCode,
		ptrd.Amt,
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
	WHERE 
		ptr.UUID = @sUUID
		AND ptrd.RollType NOT IN ('BPLAY')
	ORDER BY 
		ptr.SeqNo

END






GO
