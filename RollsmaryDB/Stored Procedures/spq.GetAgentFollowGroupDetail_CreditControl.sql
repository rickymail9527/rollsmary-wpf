SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spq].[GetAgentFollowGroupDetail_CreditControl]
	@pAgentCodeIn VARCHAR(14)
AS
BEGIN
	DECLARE @temp TABLE
	(
		wKey	   VARCHAR(10),
		wStaffName NVARCHAR(20),
		wStaffTel  NVARCHAR(30)
	)

	--Main
	INSERT INTO @temp
	SELECT 'MAIN', wMainResponseStaff,wMainResponseTel FROM mAgentAssistance WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wMainResponseStaff,'')!=''

	--BD group
	INSERT INTO @temp
	SELECT 'BDGROUP', wPriResponseStaff, wPriResponseTel FROM mAgentAssistance WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wBdGroup,'')!='' AND ISNULL(wPriResponseStaff,'')!=''
	--BD group
	INSERT INTO @temp
	SELECT 'BDGROUP', wSecResponseStaff, wSecResponseTel FROM mAgentAssistance WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wBdGroup,'')!='' AND ISNULL(wSecResponseStaff,'')!=''
	--BD group
	INSERT INTO @temp
	SELECT 'BDGROUP', wSenseResponseStaff, wSecResponseTel FROM mAgentAssistance WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wBdGroup,'')!='' AND ISNULL(wSenseResponseStaff,'')!=''

	--Market
	INSERT INTO @temp
	SELECT 'MARKET', wMarketResponseStaff,wMarketResponseTel FROM mAgentAssistance WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wMarketResponseStaff,'')!=''

	--Oversea
	INSERT INTO @temp
	SELECT 'OVERSEA', wOverseaResponseStaff,wOverseaResponseTel FROM mAgentAssistance WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wOverseaResponseStaff,'')!=''

	SELECT wKey,wStaffName,wStaffTel FROM @temp
END
GO
