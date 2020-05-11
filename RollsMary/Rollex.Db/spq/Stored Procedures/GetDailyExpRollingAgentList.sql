
CREATE PROCEDURE [spq].[GetDailyExpRollingAgentList]
	@pDate DATETIME,
	@pAgentCodeIn varchar(14),
	@pSettleYearMth varchar(6)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE @AgentLst TABLE  
	(wAgentCodeIn varchar(14))

	if (ISNULL(@pAgentCodeIn, '') = '') begin
		-- Get Agent List without 外線
		insert into @AgentLst ( wAgentCodeIn )
		SELECT 
			ma.wAgentCodeIn 	
		FROM dbo.mAgent ma
		LEFT JOIN dbo.mCompanyLineGrp mclg 
			ON mclg.wLineGrp = ma.wLineGrp 
			AND mclg.wExpireYearMth = ''
		WHERE 
			mclg.RowID IS NULL
			AND ma.wType = 'AGENT'
			AND ma.wAgentLevel >= 3
			AND ma.wStatus = 'A'

		-- Get Today agent List
		SELECT 
			rtd.wAgentCodeIn
		FROM eRollTranDtl rtd
		INNER JOIN mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		inner join @AgentLst ml
			on ml.wAgentCodeIn = rtd.wAgentCodeIn
		WHERE 
			CONVERT(DATE, wDate) = CONVERT(DATE, @pDate)
	
		UNION
	
		SELECT 
			e.wAgentCodeIn
		FROM eExpTran e
		INNER JOIN mCompany mc
			ON e.wCompNo = mc.wCompNo
		inner join @AgentLst ml
			on ml.wAgentCodeIn = e.wAgentCodeIn
		WHERE 
			CONVERT(DATE, wDate) = CONVERT(DATE, @pDate)
	
	end 
	else
	begin		
		SELECT @pAgentCodeIn as wAgentCodeIn
	end

END