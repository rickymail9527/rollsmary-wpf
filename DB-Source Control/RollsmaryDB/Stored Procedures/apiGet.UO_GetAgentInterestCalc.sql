SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[UO_GetAgentInterestCalc]
(	
	/*
	Uo Apps 2015, 
	4.3  Get Agent Credit Interest Calc  
	貸款批額-計算利息小工具
	*/

	-- exec apiGet.UO_GetAgentInterestCalc '1000010180', '2014-05-28', '2014-07-07', 'HKD', 10000000
	-- exec apiGet.UO_GetAgentInterestCalc '1000010180', '2014-05-28', '2014-07-08', 'HKD', 10000000
	
	@pAgentCodeIn	VARCHAR(14),	-- AgentCodeIn		
	@pFromDate		DATE,			-- 借入日期
	@pToDate		DATE,			-- 歸還日期
	@pCurrCode		VARCHAR(3),		-- 貨幣碼
	@pIOUAmt		NUMERIC(18,4)	-- 借貸金額
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sInterest NUMERIC(18,4) = 0
	DECLARE @sLocationGrp VARCHAR(15) = 'mac01', 
			@sLocation VARCHAR(15) = 'macau'

	DECLARE @sCreditDay int, @sPenaltyRate NUMERIC(18,4), @sExpiredDay int
	--------------------------------------------------------------------------------------	
	--SELECT TOP 1 @sCreditDay = wCreditDay, @sPenaltyRate = wPercent FROM eCreditTran 
	--	WHERE wAgentCodeIn=@pAgentCodeIn AND wStatus='O' ORDER BY RowID DESC
	--------------------------------------------------------------------------------------	
	DECLARE @sCurrCode NVARCHAR(5)
	SELECT TOP 1 @sCurrCode = wCurrCode  FROM dbo.mCompany WHERE wLocation = @sLocation
    -- Find Individual Setting for Agent First
	Select @sCreditDay = s.wCreditDay, @sPenaltyRate = s.wPenaltyRate 
		From dbo.eIOUPenaltySet s 
			 INNER JOIN dbo.mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = @sLocationGrp
		Where s.wType='I' And s.wAgentCodeIn=@pAgentCodeIn
	-- Find Default Setting For Share
	IF (@sCreditDay is null or @sPenaltyRate is null)	
		Select @sCreditDay = s.wCreditDay_Share, @sPenaltyRate = s.wPenaltyRate_Share 
			From dbo.eIOUPenaltySet s 
				 INNER JOIN dbo.mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = @sLocationGrp
			Where s.wType='D' And s.wAgentCodeIn_Share=@pAgentCodeIn
	-- Find Default Setting For Share Group
	IF (@sCreditDay is null or @sPenaltyRate is null)	
		Select Top 1 @sCreditDay = s.wCreditDay, @sPenaltyRate = s.wPenaltyRate From eIOUPenaltySet s
			inner Join 
				(Select wLvlAgentCodeIn From dbo.mAgentLevel v Where wAgentCodeIn=@pAgentCodeIn And wIsShareGrp='Y' 
					And wShareLevel=(Select wShareLevel From dbo.mAgent Where wAgentCodeIn=@pAgentCodeIn) And wExpireYearMth='') v
			on v.wLvlAgentCodeIn=s.wAgentCodeIn_Group
			INNER JOIN dbo.mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = @sLocationGrp
			Where wType='D'


	
	SET @sExpiredDay = (datediff(day, CONVERT(date, @pFromDate), @pToDate )+1-@sCreditDay)
	--SELECT @sCreditDay, @sPenaltyRate, @sExpiredDay
	IF @sExpiredDay <= 0
	BEGIN
		SET @sInterest = 0
	END
	ELSE
	BEGIN
		--SELECT @sInterest = (@pIOUAmt * power((1 + @sPenaltyRate/100),@sExpiredDay)) - @pIOUAmt			-- 複式計算
		SELECT @sInterest = @pIOUAmt *  ( @sPenaltyRate/100) * @sExpiredDay			
	END

	SELECT round(@sInterest,0) AS wInterest
	return


END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentInterestCalc] TO [ITUserSU]
GO
