SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_CheckAccessRightByUser] (
	/*
		SUN MD 1.3 GetAgentMDInfo

		EXEC [apiGet].[SUNMD_GetAgentMDInfo] '1000013712'
	*/
	@pUsrID AS VARCHAR(30),
	@pAgentListXML AS XML,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	DECLARE @sDocHandle INT
	DECLARE @pIsMDStaff VARCHAR(1) = 'N'
	DECLARE @sRtnList AS TABLE(
		wAgentCodeIn VARCHAR(14),
		wHasAccessRight VARCHAR(1) -- Y / N
	)
	/*
	SELECT wAgentCodeIn,
           wHasAccessRight 
	FROM @sRtnList
	RETURN;
	--*/
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML

	SELECT *
	INTO #sDataSet_AgentList
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			wAgentCodeIn VARCHAR(14)
	)

	---------------------------------------------------------------------------
	SELECT @pIsMDStaff = CASE WHEN (mu.wDept = 'DEVELOP') THEN 'Y' ELSE 'N' END
	FROM dbo.mUsr mu
	WHERE mu.wUsrId = @pUsrID
	AND mu.wStatus = 'ACTIVE'
	
	IF (
		SELECT COUNT(1)
		FROM dbo.mUsr mu
		WHERE mu.wUsrId = @pUsrID
			AND mu.wStatus = 'ACTIVE'
	) = 0
	BEGIN 
		SET @pErrCode = 1
		SET @pErrMsg = N'用戶不存在'
		RETURN;
	END

	INSERT INTO @sRtnList
	(
	    wAgentCodeIn,
	    wHasAccessRight
	)
	SELECT sdsal.wAgentCodeIn, 
		CASE 
			WHEN (@pIsMDStaff = 'Y' AND ma.wLineGrp = 'V') THEN 'N' 
			WHEN (ma.wAgentCodeIn IS NULL) THEN 'N' 
			WHEN (ma.wType = 'AUTH') THEN 'N' 
		ELSE 'Y' 
		END		 
	FROM #sDataSet_AgentList sdsal
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = sdsal.wAgentCodeIn
		
	SELECT wAgentCodeIn,
           wHasAccessRight 
	FROM @sRtnList

	EXEC sp_xml_removedocument @sDocHandle
END
GO
