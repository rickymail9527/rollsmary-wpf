SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE  [uoa].[spqGetEliUoRollingList](
	@AgentCodeIn varchar(14)
	,@eliteCodeIn VARCHAR(20)
	,@YearMth varchar(6)
	,@compNo varchar(10)
	)
AS
BEGIN
	SET NOCOUNT ON;
		--Winloss List Summary
	--Get win loss amount (for all the customers under that agent (provided with agentcode only) 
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
	

	With cte as (
	SELECT 		
	winloss.wRealStartTime As inDateTime
		,winloss.wRealEndTime As outDateTime
		,(select top 1 wCardNo from mAgentCard where wAgentCodeIn = @agentCodeIn) As cardCode
		,rd.wCompNo As compNo		
		,com.wCName As compCName
		,cust.wAgentCodeIn As agentCodeIn
		,cust.wEliteCodeIn As eliteCodeIn
		,winloss.wRollingAmt As rolling		
		,winloss.wWinloss AS winLossAmount
		,winloss.wRollTranNo As tranNo
		,rd.wYear+rd.wMonth As yearMth

		--only take 1 record from each endtime group
		, ROW_NUMBER() Over(
						PARTITION BY winloss.wRealEndTime 
						ORDER BY winloss.wRealEndTime DESC
						) AS rn
	FROM mCustomer AS cust
	INNER JOIN eCustWinLossTran AS winloss ON cust.RowID = winloss.wCustomerRid
	INNER JOIN eRollTranDtl AS rd ON winloss.wRollTranNo = rd.wTranNo
	inner join mCompany as com on rd.wCompNo = com.wCompNo 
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
		and rd.wCompNo = @compNo
		AND ISNULL(rt.wShowType,'') in ('','BX','E')
			--order by winloss.wRealEndTime desc
	)

	select * from cte
	where rn= 1
	order by outDateTime desc
	
				--testing data
--				EXEC uoa.spqGetEliUoRollingList '1000013605'
--					,'123456'
--					,'201206'
--					,'10'


--EXEC uoa.spqGetEliUoWinlossSummary '1000013605'
--					,'123456'
--					,'201206'
				

--EXEC uoa.spqGetEliUoRollingSummary '1000013605'
--					,'123456'
--					,'201206'



--EXEC uoa.spqGetEliUoRollingList '1000013605'
--					,'123456'
--					,'201301'
--					,'40'
				

--EXEC uoa.spqGetEliUoRollingSummary '1000013605'
--					,'123456'
--					,'201301'


				END 
				
				




GO
