SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	if (ISNULL(@pAgentCodeIn, '') = '') BEGIN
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

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONVERT(DATE, @pDate))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheRollTran VARCHAR(1),
				@sUseArcheExpTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONVERT(DATE, @pDate);
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime, -- varchar(20)
							@pUseArch = @sUseArcheRollTran OUTPUT;


		SET @sTable = 'eExpTran'
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime, -- varchar(20)
							@pUseArch = @sUseArcheExpTran OUTPUT;

		-- Get Today agent List
		;WITH cteAllRollTranDtl AS
		(
			Select wAgentCodeIn, wCompNo, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select wAgentCodeIn, wCompNo, wDate from dbo.eRollTranDtl WITH (nolock)
		),
		cteAllExpTran AS (
			 SELECT eet.wAgentCodeIn, eet.wCompNo, eet.wDate FROM dbo.eExpTran AS eet
			 UNION ALL
			 SELECT vet.wAgentCodeIn, vet.wCompNo, vet.wDate FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
		)
		SELECT 
			rtd.wAgentCodeIn
		FROM cteAllRollTranDtl rtd
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		inner join @AgentLst ml
			on ml.wAgentCodeIn = rtd.wAgentCodeIn
		WHERE 
			CONVERT(DATE, rtd.wDate) = CONVERT(DATE, @pDate)
	
		UNION
	
		SELECT 
			e.wAgentCodeIn
		FROM cteAllExpTran e
		INNER JOIN dbo.mCompany mc
			ON e.wCompNo = mc.wCompNo
		inner join @AgentLst ml
			on ml.wAgentCodeIn = e.wAgentCodeIn
		WHERE 
			CONVERT(DATE, e.wDate) = CONVERT(DATE, @pDate)
	
	end 
	else
	begin		
		SELECT @pAgentCodeIn as wAgentCodeIn
	end

END



GO
