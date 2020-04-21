SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummaryCredit_OverdueCnt]
(
	/*
		版面：查數易-->信貸額概況-->借貸過期次數
		Remark:獲取一個戶口在一年內每個月借貸過期的次數

		EXEC [spq].[GetAgentSummaryCredit_OverdueCnt] '1000010180','2015'
	*/
	@pAgentCodeIn	VARCHAR(14),
	@pYear VARCHAR(4)
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sAgentFilter TABLE (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
    )   

	INSERT @sAgentFilter (wAgentCodeIn)
	SELECT wAgentCodeIn 
	FROM mAgentLevel al 
	WHERE al.wLvlAgentCodeIn = @pAgentCodeIn AND al.wExpireYearMth = '' 
	GROUP BY wAgentCodeIn

	SELECT 
		RIGHT('00'+CONVERT(VARCHAR(2),DATEPART(mm,miou.wCheckOutDateTime)),2) AS wMonth,wOverdueCount = COUNT(1)
	FROM 
		mAgentIOU miou
	INNER JOIN
		@sAgentFilter fil ON miou.wAgentCodeIn = fil.wAgentCodeIn
	WHERE 
		(miou.wCheckOutDateTime IS NOT NULL) AND
		(DATEPART(yyyy,miou.wCheckOutDateTime) = @pYear) AND 
		miou.wOverdue = 'Y'
	GROUP BY 
		DATEPART(mm,miou.wCheckOutDateTime)    
END
GO
