
CREATE PROCEDURE [spq].[GetSettleTranDtlFxRate]
(
	/*
		exec spq.GetSettleTranDtlFxRate '1000010180', 'aust01', '31_201405_M', 'Y'
		exec spq.GetSettleTranDtlFxRate '1000010212', 'aust01', '31_201405_M', 'N'
		exec spq.GetSettleTranDtlFxRate '1000013304', 'aust01', '31_201405_M', 'Y'	
	*/
	@pAgentCodeIn varchar(14),
	@pLocationGrp varchar(15) = '',
	@pSettleTranNo varchar(14),
	@pTryRunMode  VARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
)
AS
BEGIN
	Create table #sSettleTranFxRate
    (	
		wSettleTranNo varchar(14),
		wLocationGrp varchar(15),
		wTableType varchar(10),
		wYearMth varchar(6),
		wFrCurrCode varchar(3),
		wToCurrCode varchar(3),
		wFxRate numeric(12,6)
    );
	/*
	-- dbml
	declare @sRtnList table
	(
		wSeqNo			bigint not null,
		wLocationGrp	varchar(15),
		wTableType		varchar(10),
		wYearMth		varchar(6),
		wFrCurrCode		varchar(3),
		wToCurrCode		varchar(3),
		wFxRate			numeric(12,6),
		wFrCurrCName	nvarchar(20),
		wToCurrCName	nvarchar(20)
	)
	select * from @sRtnList 
	return
	*/
    --------------------------------------------------------------------------------------	
	IF (@pTryRunMode ='Y') BEGIN
		INSERT INTO #sSettleTranFxRate
				(wSettleTranNo, wLocationGrp, wTableType, wYearMth, wFrCurrCode, wToCurrCode, wFxRate)
			SELECT wSettleTranNo, wLocationGrp, wTableType, wYearMth, wCurrCode as wFrCurrCode, wCurrCodeLocal as wToCurrCode, 
					(CASE WHEN wFxRateDivideCurrToLocal = 1 THEN wFxRateCurrToLocal ELSE convert(numeric(8,4), (1/wFxRateDivideCurrToLocal)) END) as wFxRate
				from eSettleTranDtl_TryRun sd
				Where wCurrCode != wCurrCodeLocal And wTableType='' And sd.wLocationGrp = @pLocationGrp And sd.wSettleTranNo = @pSettleTranNo 
						And (@pAgentCodeIn = '' Or sd.wAgentCodeIn = @pAgentCodeIn)
				Group by wSettleTranNo, wLocationGrp, wTableType, wYearMth, wCurrCode, wCurrCodeLocal, 
						(CASE WHEN wFxRateDivideCurrToLocal = 1 THEN wFxRateCurrToLocal ELSE convert(numeric(8,4), (1/wFxRateDivideCurrToLocal)) END)
			UNION all
			SELECT sd.wSettleTranNo, s.wLocationGrp, '', s.wYearMth, sd.wCurrCode, sd.wSettleCurrCode, convert(numeric(8,4), (1/wFxRate)) as wFxRate 
					From eSettleTranDtlSum_TryRun sd
					inner join eSettleTran_TryRun s on s.wAgentCodeIn=sd.wAgentCodeIn And s.wSettleTranNo=sd.wSettleTranNo
				where sd.wTranType ='H_Org'
					And sd.wCurrCode != sd.wSettleCurrCode
					And s.wLocationGrp = @pLocationGrp And sd.wSettleTranNo = @pSettleTranNo 
					And (@pAgentCodeIn = '' Or sd.wAgentCodeIn = @pAgentCodeIn)
	END
	ELSE BEGIN
		INSERT INTO #sSettleTranFxRate
				(wSettleTranNo, wLocationGrp, wTableType, wYearMth, wFrCurrCode, wToCurrCode, wFxRate)
			SELECT wSettleTranNo, wLocationGrp, wTableType, wYearMth, wCurrCode as wFrCurrCode, wCurrCodeLocal as wToCurrCode, 
					(CASE WHEN wFxRateDivideCurrToLocal = 1 THEN wFxRateCurrToLocal ELSE convert(numeric(8,4), (1/wFxRateDivideCurrToLocal)) END) as wFxRate
				from eSettleTranDtl sd
				Where wCurrCode != wCurrCodeLocal And wTableType='' And sd.wLocationGrp = @pLocationGrp And sd.wSettleTranNo = @pSettleTranNo 
						And (@pAgentCodeIn = '' Or sd.wAgentCodeIn = @pAgentCodeIn)
				Group by wSettleTranNo, wLocationGrp, wTableType, wYearMth, wCurrCode, wCurrCodeLocal, 
						(CASE WHEN wFxRateDivideCurrToLocal = 1 THEN wFxRateCurrToLocal ELSE convert(numeric(8,4), (1/wFxRateDivideCurrToLocal)) END)
			UNION all
			SELECT sd.wSettleTranNo, s.wLocationGrp, '', s.wYearMth, sd.wCurrCode, sd.wSettleCurrCode, convert(numeric(8,4), (1/wFxRate)) as wFxRate 
					From eSettleTranDtlSum sd
					inner join eSettleTran s on s.wAgentCodeIn=sd.wAgentCodeIn And s.wSettleTranNo=sd.wSettleTranNo
				where sd.wTranType ='H_Org'
					And sd.wCurrCode != sd.wSettleCurrCode
					And s.wLocationGrp = @pLocationGrp And sd.wSettleTranNo = @pSettleTranNo 
					And (@pAgentCodeIn = '' Or sd.wAgentCodeIn = @pAgentCodeIn)
	END
	-------
	Select 
	   isnull((ROW_NUMBER() OVER (ORDER BY wSettleTranNo)),0) as wSeqNo,
       wSettleTranNo, wLocationGrp, wTableType, wYearMth, wFrCurrCode, wToCurrCode, wFxRate, 
	   c1.wCName as wFrCurrCName, c2.wCName as wToCurrCName
	From
		#sSettleTranFxRate st
	Left Join mCurrency c1 on c1.wCurrCode=st.wFrCurrCode
	Left Join mCurrency c2 on c2.wCurrCode=st.wToCurrCode

END