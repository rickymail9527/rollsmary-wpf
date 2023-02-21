SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingICR_ByRollTranNo]
/*
	Description:
	************
	[場面V3] 
	OP# 38982 -> 存單內容 TAB

	Remarks: 
	********
	RecStatus: 
	O - 未提取
	C - 已提取

	reference sp: RollsMary.[spq].[GetRollingCenterSourceHistoryICR_RollingCard]
	
	Example Execution:
	******************
	e.g.: ATA2007100003
	-- card KA
	exec [spq].[GetRollingICR_ByRollTranNo] '10000000011658', 1
	-- card KB
	exec [spq].[GetRollingICR_ByRollTranNo] '10000000011659', 1
	-- card K
	exec [spq].[GetRollingICR_ByRollTranNo] '10000000011660', 1

	ATA2007100007
	-- card N
	-- exec [spq].[GetRollingICR_ByRollTranNo] '10000000011664', 2

	*/
    @pRollTranNo VARCHAR(14),
	@pRollTranSection INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RefNo		VARCHAR(50), -- 單號
		CurrCode	VARCHAR(3), -- 貨幣
		CardCode	NVARCHAR(5), -- 轉碼卡
		Amount		NUMERIC(18,4), -- 金額 (萬)
		RecStatusDisplay	NVARCHAR(30) -- 狀態
	)

	SELECT * from @sResult  RETURN;

	*/
	
	DECLARE 
	@sRollTranNo VARCHAR(14) = @pRollTranNo,
	@sRollTranSection INT = @pRollTranSection
	

	-- 拎上次暫離張單 同今個SECTION  暫離時開既張單 

	SELECT
	rcd_i.wRefNo AS RefNo, 
	rcd_i.wCurrCode AS CurrCode,
	ert.wCardCode AS CardCode,
	rcd_i.wAmount AS Amount,
	CASE WHEN rcd_i.wStatus = 'O' THEN N'未提取'
		WHEN rcd_i.wStatus = 'C' THEN N'已提取'
		ELSE N''
	END AS RecStatusDisplay

	FROM RollsMary.dbo.eRollingCentreDtl rcd_i
	INNER JOIN RollsMary.dbo.eRollingCentreDtl rcd
		ON rcd_i.wGuid = rcd.wGuid
	INNER JOIN RollsMary.dbo.eRollTran AS ert
		ON rcd.wRefNo = ert.wTranNo
	INNER JOIN RollsMary.dbo.eRollTranDtlSection AS ertds
		ON ertds.wGuid = rcd.wGuid
	 WHERE 
	 rcd.wRefNo = @sRollTranNo
	 AND 
	 rcd_i.wType = 'ECHIP_I'
     AND 
	 rcd.wType IN ( 'R_CHIPI', 'R_SUSPEND' )
	 AND 
	 ertds.wSection IN( @sRollTranSection, @sRollTranSection + 1)
	
	
	

END
GO
