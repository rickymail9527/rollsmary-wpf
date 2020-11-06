SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[SUN_GetAgentCardBal]
(	
	/*
		API>UO	1.4   Get Agent Card Balance (戶口結餘)		
				-- Global Chip Balance
	*/
	/*
		exec apiGet.SUN_GetAgentCardBal '1000010180', '201612'
		exec apiGet.SUN_GetAgentCardBal '1000010180', ''	
	*/
	
		

	@pAgentCodeIn	VARCHAR(14),			-- AgentCodeIn		
	@pYearMth	varchar(6)=''				-- 應該只睇 Current Period

)
AS
BEGIN
	SET NOCOUNT ON
	--dbml
	
		--DECLARE @sRtnList AS TABLE
		--(
		--	wAmount numeric(18,4) not null default(0),
		--	wCurrCode VARCHAR(3)
		--)

		--Select * from @sRtnList 
		--return 
	
	
	IF ISNULL(@pYearMth,'')='' BEGIN
		SELECT wCurrCode, SUM(wStoreCashChip) AS wAmount	
		FROM mAgentBal 
		WHERE wAgentCodeIn=@pAgentCodeIn AND wLineGrp = ''
		GROUP by wCurrCode
	END
	/*
	ELSE BEGIN
		SELECT 	
			sum(wCashChip *(case when e.wTranType='CS' then 1  else -1 end)) as wAmount,
			wCurrCode
		FROM
			dbo.eChipTran e with (nolock)
		INNER JOIN 
			dbo.mSettlePeriod m on m.wPeriodCodeIn =e.wPeriodCodeIn
		WHERE
			wAgentCodeIn=@pAgentCodeIn
			and e.wType in ('B')
			and m.wYear+m.wMonth <=@pYearMth
		GROUP BY wCurrCode
	END
	*/
		
	RETURN
END


GO
