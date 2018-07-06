SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE  [uoa].[spqGetEliUoRollingSummary](
	@AgentCodeIn varchar(14)
	,@eliteCodeIn VARCHAR(14)
	,@YearMth varchar(6)
	)
AS
BEGIN
	SET NOCOUNT ON;
		--Rolling Summary
	--Get rolling amount (for all the customers under that agent (provided with agentcode only) 
	-- ended game only
	--OR that customer only (with agentcode and elitecode)) from the latest RealEndtime record,
	--1. agentcodein - > show all customer related to this agentcodein
	--2. agentcodeIn + eliteCodeIn -> find all related eliteCodeIn's transaction and transaction's agent is same as parameter agentCodeIn
	--3. eliteCodeIn  -> find all related eliteCodeIn's transaction

	DECLARE @hasbothcode VARCHAR(1)

	IF (	@agentCodeIn = ''
			AND @eliteCodeIn = ''
			)

		SET @hasbothcode = 'N';

	ELSE

		SET @hasbothcode = 'Y';

		SELECT Max(cust.wEliteCodeIn) AS eliteCodeIn
		,Max(winloss.wCustName) AS custCName
		,Sum(IsNull(winloss.wRollingAmt,0)) AS amount
	FROM mCustomer AS cust
	INNER JOIN eCustWinLossTran AS winloss ON cust.RowID = winloss.wCustomerRid
	INNER JOIN eRollTranDtl AS rd ON winloss.wRollTranNo = rd.wTranNo
	INNER JOIN eRollTran rt ON rt.wTranNo = rd.wTranNo
	--where cust.wAgentCodeIn ='1000024695'
	WHERE (
			@agentCodeIn = ''
			OR cust.wAgentCodeIn = @agentCodeIn
			)
		AND (
			@eliteCodeIn = ''
			OR cust.wEliteCodeIn = @eliteCodeIn
			)
		AND rd.wYear + rd.wMonth = @yearMth
		AND winloss.wStatus = 'C'
		AND wRealEndTime IS NOT NULL --make sure get only ended game
		AND cust.wAgentCodeIn = rd.wAgentCodeIn
		AND (
			@hasbothcode = 'Y'
			OR rd.wAgentCodeIn = @agentCodeIn
			)
		AND ISNULL(rt.wShowType,'') in ('','BX', 'E')
	GROUP BY wCustomerRid
				
	
				--testing data
				--EXEC uoa.spqGetEliUoRollingSummary '1000010180'
				--	,''
				--	,'201302'

					--	EXEC uoa.spqGetEliUoRollingSummary '1000013605'
					--,''
					--,'201301'
				END 
				
				




GO
