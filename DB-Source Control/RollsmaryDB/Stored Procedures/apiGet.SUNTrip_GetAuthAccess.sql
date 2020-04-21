SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNTrip_GetAuthAccess]
(	
  --頁面: OP#19654 [ApiSunTrip] 1.4GetAuthAccess (New)
	/*
	declare @sExpireDate DATETIME2 ,@pMsg NVARCHAR(100),@pErrorCode int
	EXEC [apiGet].[SUNTrip_GetAuthAccess] '1000049462', '1000010180','86','908765432', @sExpireDate output ,@pMsg output,@pErrorCode output
	select @sExpireDate AS wExpireDate,@pMsg,@pErrorCode 
	*/

	@pAgentCodeIn		VARCHAR(14)='',
	@pUpLvAgentCodeIn	VARCHAR(14)='',
	@pDialCode			VARCHAR(5)='',
	@pTel				VARCHAR(20)='',
	@pExpireDate        DATETIME2   OUTPUT,
	@pMsg               NVARCHAR(100) OUTPUT,
	@pErrorCode         INT    OUTPUT
)
AS
BEGIN
   SET NOCOUNT ON;

     -- XML
  DECLARE @sRtnLst as TABLE
	(
		wType		VARCHAR(14) NOT NULL,	
		wValue		NVARCHAR(20) NOT NULL
	);
	--SELECT * FROM @sRtnLst
	--RETURN;
	SET @pErrorCode = 0;
	SET @pMsg = '';
	IF (SELECT COUNT(1) FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wUpLvlAgentCodeIn = @pUpLvAgentCodeIn) = 0
	BEGIN
		SET @pErrorCode = 10001;
		SET @pMsg = N'授權人不存在';
	END
	ELSE IF  (SELECT COUNT(1) FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wUpLvlAgentCodeIn = @pUpLvAgentCodeIn AND ma.wStatus = 'A') = 0
	BEGIN
		SET @pErrorCode = 10002;
		SET @pMsg = N'授權人已經停用';
	END

	SELECT ma.wAgentCodeIn,ma.wExpireDatetime 
	INTO #sAgent 
	FROM  dbo.mAgent ma
	LEFT JOIN [dbo].[eUsrSMSTel] tel ON ma.wAgentCodeIn = tel.wAgentCodeIn AND tel.wStatus <> 'T'
	WHERE  ma.wStatus ='A' 
			AND ma.wAgentCodeIn = @pAgentCodeIn
			AND ma.wUpLvlAgentCodeIn = @pUpLvAgentCodeIn
			AND tel.wDialCode = @pDialCode
			AND tel.wTel = @pTel
			AND	tel.wSMSGrp  = 'TEL_GRP_TEL'; --要CHECK 只有電話的, 不是SMS的電話
   	IF @pErrorCode = 0 AND  (SELECT COUNT(1) FROM #sAgent) = 0
	BEGIN
		SET @pErrorCode = 10003;
		SET @pMsg = N'授權人電話不存在';
	END	
	IF @pErrorCode <> 0
	BEGIN
		SET @pExpireDate = DATEADD(DAY,-1,DATEADD(HOUR,8,GETUTCDATE()));
		SELECT *  FROM @sRtnLst;
	END
	ELSE
	BEGIN
	   SELECT @pExpireDate = wExpireDatetime 
	   FROM  #sAgent ;

	   SELECT 
			c.wType,wValue = ISNULL(mag.wValue,'N')
		FROM
			#sAgent ma 
			CROSS JOIN
				(
					SELECT wCode AS wType FROM [dbo].[mLookUp] WHERE wType = 'AG_AUTH_ACCESS'
				) c (wType)
			LEFT JOIN 
			[dbo].[mAgentAuthAccess] mag ON ma.wAgentCodeIn = mag.wAgentCodeIn AND c.wType = mag.wAuTypeCode 
	END

	IF OBJECT_ID('tempdb..#sAgent') IS NOT NULL
		DROP TABLE #sAgent
END

GO
