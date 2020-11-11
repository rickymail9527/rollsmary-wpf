SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNTrip_GetAuthPermission]
(	
	--EXEC [apiGet].[SunTrip_GetAuthPermission] '1000047571', '1000010180','',''

	--EXEC [apiGet].[SunTrip_GetAuthPermission] '1600030254', '1600010534','86','13920097070'

	@pAgentCodeIn		VARCHAR(14),
	@pUpLvAgentCodeIn	VARCHAR(14),
	@pDialCode			VARCHAR(5),
	@pTel				VARCHAR(20)
)
AS
BEGIN
	Declare @IsReturnN bit = 0; --false
	IF (SELECT COUNT(*) FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wUpLvlAgentCodeIn = @pUpLvAgentCodeIn) = 0
		Set @IsReturnN = 1; --true

	IF (isnull(@pDialCode,'') != '' and isnull(@pTel,'') != '')
	begin
		if (SELECT COUNT(*) FROM dbo.eUsrSMSTel where wDialCode = @pDialCode and wTel = @pTel AND wStatus <> 'T') = 0
			Set @IsReturnN = 1; --true
	end
		

	
	IF (@IsReturnN = 1)
	BEGIN
		
		SELECT 
			c.wType, c.wValue
		FROM
			(
				SELECT 'AU_COMM', 'N' UNION ALL
				SELECT 'AU_EXP', 'N' UNION ALL				
				SELECT 'AU_IOU', 'N' UNION ALL
				SELECT 'AU_ROOM', 'N' UNION ALL
				SELECT 'AU_STORE', 'N' UNION ALL
				SELECT 'AU_TICKET', 'N' UNION ALL				
				SELECT 'AU_SHOPPING', 'N' UNION ALL
				SELECT 'AU_OTHER', 'N'
			) c (wType, wValue)
	END
	ELSE
	BEGIN
		SELECT 
			c.wType, c.wValue
		FROM
			mAgent ma
			CROSS APPLY
				(
				  SELECT 'AU_COMM', CASE WHEN ma.wStatus = 'T' THEN 'N' ELSE ISNULL(ma.wAuComm, 'N') END UNION ALL
				  SELECT 'AU_EXP', CASE WHEN ma.wStatus = 'T' THEN 'N' ELSE ISNULL(ma.wAuExp, 'N') END UNION ALL
				  SELECT 'AU_IOU', CASE WHEN ma.wStatus = 'T' THEN 'N' ELSE ISNULL(ma.wAuIOU, 'N') END UNION ALL	  
				  SELECT 'AU_ROOM', CASE WHEN ma.wStatus = 'T' THEN 'N' ELSE ISNULL(ma.wAuRoom, 'N') END UNION ALL
				  SELECT 'AU_STORE', CASE WHEN ma.wStatus = 'T' THEN 'N' ELSE ISNULL(ma.wAuStore, 'N') END UNION ALL
				  SELECT 'AU_TICKET', CASE WHEN ma.wStatus = 'T' THEN 'N' ELSE ISNULL(ma.wAuTicket, 'N') END UNION ALL
				  SELECT 'AU_SHOPPING', CASE WHEN ma.wStatus = 'T' THEN 'N' ELSE ISNULL(ma.wAuShopping, 'N') END UNION ALL
				  SELECT 'AU_OTHER', CASE WHEN ma.wStatus = 'T' THEN 'N' ELSE ISNULL(ma.wAuOther, 'N') END
				) c (wType, wValue)
		WHERE 
			ma.wAgentCodeIn = @pAgentCodeIn AND ma.wUpLvlAgentCodeIn = @pUpLvAgentCodeIn
	END
END



GO
