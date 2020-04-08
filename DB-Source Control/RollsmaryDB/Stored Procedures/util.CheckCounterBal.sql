SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [util].[CheckCounterBal]

	@sCompNo INT = 51,
	@sCageCodeIn VARCHAR(14) = '5100000001',
	@sCurrCode VARCHAR(3) = 'CNY',
	@sCutoffDate DateTime2 = '2019-03-23 01:05'
AS
BEGIN
	DECLARE 
		@sStoreCashChip			NUMERIC(18,4) = 0
		,@sMthInterestAmt		NUMERIC(18,4) = 0
		,@sCapitalAmt			NUMERIC(18,4) = 0
		,@sForeignCapitalAmt	NUMERIC(18,4) = 0
		,@sGroupMarkerAmt		NUMERIC(18,4) = 0
		,@sFreezeAmt			NUMERIC(18,4) = 0
		,@sHoldChipAmt			NUMERIC(18,4) = 0
		,@sStoreChip			NUMERIC(18,4) = 0
		,@sCustChip				NUMERIC(18,4) = 0



	--SELECT CASE 
	--WHEN wType = 'M' THEN N'月息'
	--WHEN wType = 'C' THEN N'海外股本'
	--WHEN wType = 'S' THEN N'股本'
	--WHEN wType = 'F' THEN N'凍M'
	--WHEN wType = 'H' THEN N'凍卡'
	--WHEN wType = 'G' THEN N'團M'
	--END ,wType,SUM(wAmount * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END ) 
	--FROM dbo.eCapitalTran WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime < @sCutoffDate 
	--GROUP BY wType

	SELECT 
	@sMthInterestAmt		= SUM(wAmount * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END * case when wType = 'M' then 1 else 0 end )
	,@sCapitalAmt			= SUM(wAmount * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END * case when wType = 'S' then 1 else 0 end )
	,@sForeignCapitalAmt	= SUM(wAmount * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END * case when wType = 'C' then 1 else 0 end )
	,@sGroupMarkerAmt		= SUM(wAmount * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END * case when wType = 'G' then 1 else 0 end )
	,@sFreezeAmt			= SUM(wAmount * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END * case when wType = 'F' then 1 else 0 end )
	,@sHoldChipAmt			= SUM(wAmount * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END * case when wType = 'H' then 1 else 0 end )
	FROM dbo.eCapitalTran WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime < @sCutoffDate 


	--SELECT CASE 
	--WHEN wType = 'B' THEN N'存卡'
	--WHEN wType = 'I' THEN N'存單'
	--END
	--,SUM(wCashChip * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END ) 
	--FROM dbo.eChipTran WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime < @sCutoffDate 
	--GROUP BY wType

	SELECT 
	@sStoreCashChip	= SUM(wCashChip * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END * case when wType = 'B' then 1 else 0 end)
	,@sStoreChip	= SUM(wCashChip * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END * case when wType = 'I' then 1 else 0 end) 
	FROM dbo.eChipTran WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn AND wCurrCode = @sCurrCode AND wCurDateTime < @sCutoffDate 


	SELECT @sCustChip = SUM(wCashChip * CASE WHEN wTranType = 'cs' THEN 1 ELSE -1 END ) 
	FROM dbo.eCustomerChipTran ecct WHERE ecct.wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn AND ecct.wCurrCode =@sCurrCode　AND wCurDateTime < @sCutoffDate

	SELECT 
	'Raw'					AS 'source'
	,@sCutoffDate			AS 'Cutoff'
	,@sStoreCashChip		AS N'存卡'	
	,@sStoreChip			AS N'存單'
	,@sMthInterestAmt		AS N'月息'
	,@sCapitalAmt			AS N'股本'
	,@sForeignCapitalAmt	AS N'海外股本'
	,@sGroupMarkerAmt		AS N'團M'
	,@sFreezeAmt			AS N'凍M'
	,@sHoldChipAmt			AS N'凍卡'
	,@sCustChip				AS N'客人存卡'
	,(@sMthInterestAmt + @sStoreChip) / 10000 AS wTotalCashDeposite
	,(@sStoreCashChip + @sCapitalAmt + @sFreezeAmt + @sForeignCapitalAmt + @sGroupMarkerAmt + @sCustChip) / 10000 AS wTotalCashDeposite
	UNION ALL 
	SELECT 
	'mAgentBal'				 AS 'source'
	,GETDATE()				 AS 'Cutoff'
	,SUM(wStoreCashChip)	 AS N'存卡'	
	,SUM(wStoreChip)		 AS N'存單'	
	,SUM(wMthInterestAmt)	 AS N'月息'
	,SUM(wCapitalAmt)		 AS N'股本'
	,SUM(wForeignCapitalAmt) AS N'海外股本'
	,SUM(wGroupMarkerAmt)	 AS N'團M'
	,SUM(wFreezeAmt)		 AS N'凍M'
	,SUM(wHoldChipAmt)		 AS N'凍卡'
	,@sCustChip				 AS N'客人存卡'
	,(SUM(wMthInterestAmt + wStoreChip)) / 10000 AS wTotalCashDeposite
	,(SUM(wStoreCashChip + wCapitalAmt + wFreezeAmt + wYellowAmt + wForeignCapitalAmt + wGroupMarkerAmt) + @sCustChip) / 10000 AS wTotalCashDeposite
	FROM dbo.mAgentBal WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn AND wCurrCode = @sCurrCode AND wLineGrp = ''



	EXEC spq.GetCompSummaryTotal @pCompNo = @sCompNo,      -- int
								 @pCageCodeIn = @sCageCodeIn, -- varchar(14)
								 @pLineGrp = N'',   -- nvarchar(10)
								 @pType = 'A'        -- varchar(1)
END
GO
