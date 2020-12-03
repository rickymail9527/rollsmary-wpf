SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_CheckTelBindingStatus]
(
/*
	Remark: 1.7.Check Tel Binding Status  查詢戶口電話連結狀態

	EXEC [apiGet].[Finance_CheckTelBindingStatus] '1000010053', '852' , '29293399' , 0 , 'e'

*/
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode			VARCHAR(5),
	@pTel				VARCHAR(20),

    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pErrCode = 0
	SET @pErrMsg = ''

	/* -- DBML -- */
	--SELECT ma.wAgentCode,
	--		ma.wAgentCodeIn,
	--		ma.wCName,
	--		ma.wAgentCode_Display
	--FROM Rollsmary.dbo.mAgent ma 
	--RETURN 
	/* -- DBML -- */


	BEGIN

		IF  ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' 		
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END
		ELSE IF (SELECT COUNT(*) FROM Rollsmary.dbo.mAgent m WHERE m.wAgentCodeIn = @pAgentCodeIn) < 1
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
			RAISERROR(@pErrMsg,16,1);
		END	
		ELSE IF (SELECT COUNT(*) FROM [Rollsmary].[dbo].[eUsrSMSTel] eUST 
					WHERE eUST.wAgentCodeIn = @pAgentCodeIn AND eUST.wDialCode = @pDialCode AND eUST.wTel = @pTel AND
					eUST.wStatus = 'A' AND eUST.wSMSGrp = 'TEL_GRP_APP') < 1
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_RECORD_NOT_MATCH';
			RAISERROR(@pErrMsg,16,1);
		END	
		ELSE
		BEGIN
			SELECT ma.wAgentCode,
                   ma.wAgentCodeIn,
                   ma.wCName,
				   ma.wAgentCode_Display
			FROM Rollsmary.dbo.mAgent ma 
			WHERE ma.wAgentCodeIn = @pAgentCodeIn
		END


	END

	
END
GO
