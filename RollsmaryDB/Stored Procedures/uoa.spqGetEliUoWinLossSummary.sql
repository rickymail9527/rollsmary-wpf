SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [uoa].[spqGetEliUoWinLossSummary] (
	@pAgentCodeIn varchar(14)
	,@pEliteCodeIn VARCHAR(14)
	,@pYearMth varchar(6)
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

	IF (@pAgentCodeIn = '' AND @pEliteCodeIn = '')
		SET @hasbothcode = 'N';
	ELSE
		SET @hasbothcode = 'Y';

	SELECT cust.wEliteCodeIn AS eliteCodeIn
		,winloss.wCustName AS custCName
		,Sum(winloss.wWinloss) AS amount
	FROM mCustomer AS cust
	INNER JOIN eCustWinLossTran AS winloss ON cust.RowID = winloss.wCustomerRid
	INNER JOIN eRollTranDtl AS rd ON winloss.wRollTranNo = rd.wTranNo
	INNER JOIN eRollTran rt ON rt.wTranNo = rd.wTranNo
	--where cust.wAgentCodeIn ='1000024695'
	WHERE (@pAgentCodeIn = '' OR cust.wAgentCodeIn = @pAgentCodeIn) 
		AND (@pEliteCodeIn = '' OR cust.wEliteCodeIn = @pEliteCodeIn) 
		AND rd.wYear + rd.wMonth = @pYearMth 
		AND winloss.wStatus = 'C' 
		AND wRealEndTime IS NOT NULL --make sure get only ended game
		AND cust.wAgentCodeIn = rd.wAgentCodeIn 
		AND (@hasbothcode = 'Y' OR rd.wAgentCodeIn = @pAgentCodeIn)
		AND ISNULL(rt.wShowType,'') in ('','BX', 'E')
	GROUP BY cust.wEliteCodeIn
		,winloss.wCustName
		--testing data
		--EXEC uoa.spqGetEliUoWinLossSummary '1000013605'
		--	,'123456'
		--	,'201301'
END




GO
