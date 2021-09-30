SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreExchangeLog_ByRollTranNo]
/*
	Description:
	************
	[場面V3]
	OP# 38982 -> 交易內容

	Remarks: 
	********
	TranType:
	CR: 提取
	CS: 存入


	Example Execution:
	******************
	e.g.: ATA2007100007
	-- card N
	exec [spq].[GetRollingCentreExchangeLog_ByRollTranNo] '10000000011664', 1
	exec [spq].[GetRollingCentreExchangeLog_ByRollTranNo] '10000000011664', 2
	exec [spq].[GetRollingCentreExchangeLog_ByRollTranNo] '10000000011664', 3
	-- card NA
	exec [spq].[GetRollingCentreExchangeLog_ByRollTranNo] '10000000011666', 1
	exec [spq].[GetRollingCentreExchangeLog_ByRollTranNo] '10000000011666', 2


	ATA2007130001
	-- card N
	exec [spq].[GetRollingCentreExchangeLog_ByRollTranNo]  '10000000011671' , 1
	
	-- NAA
	exec [spq].[GetRollingCentreExchangeLog_ByRollTranNo]  '10000000011672' , 1
	exec [spq].[GetRollingCentreExchangeLog_ByRollTranNo]  '10000000011672' , 2

	
	
	*/
     @pRollTranNo VARCHAR(14),
	 @pRollTranSection INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		TranTypeDisplay	NVARCHAR(30), -- 交易類型
		CashChip	NUMERIC(18,4), -- 現碼 
		CurrCode	VARCHAR(3), -- 貨幣
		Remark		NVARCHAR(1000) -- 備註
	)

	SELECT * from @sResult  RETURN;
	*/
	
	DECLARE 
	@sRollTranNo VARCHAR(14) = @pRollTranNo,
	@sRollTranSection INT = @pRollTranSection,
	@sDateTimeStart DATETIME2(7),
	@sDateTimeEnd DATETIME2(7)


	
	SELECT 
	@sDateTimeStart = ertds.wCurDateTime
	FROM RollsMary.dbo.eRollTranDtlSection AS ertds
	WHERE
    ertds.wTranNo = @sRollTranNo
	AND
    ertds.wSection = @sRollTranSection

	
	SELECT 
	@sDateTimeEnd = ertds.wCurDateTime
	FROM RollsMary.dbo.eRollTranDtlSection AS ertds
	WHERE
    ertds.wTranNo = @sRollTranNo
	AND
    ertds.wSection = @sRollTranSection + 1
	

	SELECT 
	CASE WHEN ercel.wTranType = 'CR' THEN N'提取'
		 WHEN ercel.wTranType = 'CS' THEN N'存入'
		 ELSE ''
	END AS TranTypeDisplay,
	ercel.wCashChip AS CashChip,
	ercel.wCurrCode AS CurrCode,
	ercel.wRemark AS Remark

	FROM RollsMary.dbo.eRollingCentreExchangeLog AS ercel
	INNER JOIN RollsMary.dbo.eRollingCentreDtl AS ercd
		ON ercel.wGuidGen = ercd.wGuid
	WHERE
	ercd.wCurDateTime >= @sDateTimeStart 
	AND
	(@sDateTimeEnd IS NULL OR ercd.wCurDateTime <= @sDateTimeEnd)
	AND
	ercd.wType = 'TABLECHECKOUT'
	AND
    ercd.wRefNo = @sRollTranNo
    
	


END
GO
