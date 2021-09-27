SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_Permit]
	@pAgentCodeIn	VARCHAR(14),
	@pUsrRid		BIGINT
-- Test Call
-- NORMAL
-- EXEC [spq].[GetAgentSummary_Permit] '1000010180', 1000000124
-- DEVELOP & V Line
-- EXEC [spq].[GetAgentSummary_Permit] '1000019788', 1000001596
-- NOT EXISTS
-- EXEC [spq].[GetAgentSummary_Permit] '12345', 1000001596
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@vCode	INT = 0,
		@vMsg	NVARCHAR(1000) = 'SUCCESS',

		@vUsrDept	VARCHAR(15),
		@vUsrLineGrp	NVARCHAR(20);
		
	SELECT
		@vUsrDept = wDept,
		@vUsrLineGrp = wLineGrp
	FROM
		dbo.mUsr
	WHERE
		RowID = @pUsrRid

	-- 特別檢查, 巿場部不能使用查數易查 V 線 ----------------------------------------------
	IF @vUsrDept = 'DEVELOP' AND @vUsrLineGrp = '' BEGIN
		IF EXISTS(SELECT 1 FROM dbo.mAgent a WHERE wAgentCodeIn = @pAgentCodeIn AND wLineGrp = 'V') BEGIN
			SET @vCode = 60001;
			SET @vMsg = N'沒有權限, 如有疑問, 請找資訊科技部協助'
		END
	END
	------------------------------------------------------------------------------------
	IF @vCode = 0 AND NOT EXISTS(SELECT 1 FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn) BEGIN
			SET @vCode = 60000;
			SET @vMsg = N'戶口不存在';
	END
	
	IF @vCode = 0 AND @vUsrLineGrp != '' AND EXISTS(SELECT 1 FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wLineGrp != @vUsrLineGrp) BEGIN
			SET @vCode = 60000;
			SET @vMsg = N'非法查詢';
	END
	

	SELECT
		wCode = @vCode,
		wMsg = @vMsg
END

GO
