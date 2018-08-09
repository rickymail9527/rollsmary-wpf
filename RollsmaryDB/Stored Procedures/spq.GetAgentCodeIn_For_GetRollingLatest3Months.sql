SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCodeIn_For_GetRollingLatest3Months]
	/*
	  版面：RollsMary.Web\Api_For_CRM\AgentNumbersInfo.aspx.cs
	  Remark:這個sp是為了GetRollingLastest3Months分Operate DB
	*/
	@pAgentCode AS NVARCHAR(50),
	@pIncludeChildAgents AS VARCHAR(1) = 'N'
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sTblAgentCodeIn TABLE
	(
		wAgentCodeIn varchar(14) NOT NULL 
	)

	INSERT INTO @sTblAgentCodeIn SELECT wAgentCodeIn FROM mAgent 
		WHERE (wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode) AND wStatus='A' AND wType = 'AGENT'

	IF (@pIncludeChildAgents = 'Y')
	BEGIN
	    INSERT INTO 
        	@sTblAgentCodeIn 
        SELECT 
        	wAgentCodeIn 
        FROM 
        	mAgentLevel al 
        WHERE 
        	al.wLvlAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM @sTblAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        AND
       		wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM @sTblAgentCodeIn)
    END

	SELECT wAgentCodeIn FROM @sTblAgentCodeIn

END
GO
