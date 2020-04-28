SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerMappingLst](
/*
	版面： 營運管理-> 營運管理DTL->上載並識別圖片->相似客人
	Remark: [spq].[GetCustomerMappingLst] 2

*/

	@pCustRID BIGINT 
)
AS
BEGIN	
	SET NOCOUNT ON;
	DECLARE @sDocHandle INT;	 
	DECLARE	@sCount	 INT ,
			@sIndex  INT = 0,
			@sPreCur	INT,
			@sMaxCur	INT


	DECLARE @sCustomerMapping AS TABLE(
		RowID	BIGINT	,
		wCustomerRID	BIGINT	,
		wMappingCustRID	BIGINT	,
		wIsCustBlackList VARCHAR(1),
		wIsMapCustBlackList VARCHAR(1),
		wUpdBy	BIGINT	,
		wUpdDt	DATETIME2,
		wLevel	INT
	)


	INSERT INTO @sCustomerMapping
	        ( 
			  RowID ,
	          wCustomerRID ,
	          wMappingCustRID ,
			  wIsCustBlackList,
			  wIsMapCustBlackList,
	          wUpdBy ,
	          wUpdDt,
			  wLevel
	        )
	SELECT cm.RowID,cm.wCustomerRID,cm.wMappingCustRID,ISNULL(mc.wIsBlackList,'N'),ISNULL(mpc.wIsBlackList,'N'),cm.wUpdBy,cm.wUpdDt,0
	FROM dbo.mCustomerMapping AS cm 
	LEFT JOIN dbo.mCustomer AS mc ON cm.wCustomerRID = mc.RowID
	LEFT JOIN dbo.mCustomer AS mpc ON cm.wMappingCustRID = mpc.RowID
	WHERE cm.wCustomerRID=  @pCustRID 
	

	SELECT  @sCount = COUNT(0) FROM mCustomerMapping;

	WHILE @@ROWCOUNT > 0 AND  @sIndex <= @sCount
		BEGIN
		   SET @sIndex = @sIndex + 1;
			

			IF EXISTS(SELECT RowID FROM @sCustomerMapping WHERE wIsCustBlackList = 'Y' OR wIsMapCustBlackList = 'Y') BEGIN				
				BREAK;
			END
			
			IF (@sPreCur = @sMaxCur) BEGIN
				BREAK;
			END

			SELECT @sPreCur = MAX(wLevel) FROM @sCustomerMapping

			;WITH cteCurDown AS ( 
				SELECT cm.RowID,cm.wCustomerRID,cm.wMappingCustRID,ISNULL(mc.wIsBlackList,'N') AS wIsCustBlackList,ISNULL(mpc.wIsBlackList,'N') AS wIsMapCustBlackList,cm.wUpdBy,cm.wUpdDt,@sIndex AS wLevel
					FROM @sCustomerMapping AS r
					INNER JOIN dbo.mCustomerMapping cm   ON cm.wCustomerRID = r.wMappingCustRID AND cm.wMappingCustRID  <> cm.wCustomerRID
					LEFT JOIN dbo.mCustomer AS mc ON cm.wCustomerRID = mc.RowID
					LEFT JOIN dbo.mCustomer AS mpc ON cm.wMappingCustRID = mpc.RowID
					WHERE r.wLevel = @sIndex -1
					GROUP BY cm.RowID,cm.wCustomerRID,cm.wMappingCustRID,ISNULL(mc.wIsBlackList,'N'),ISNULL(mpc.wIsBlackList,'N'),cm.wUpdBy,cm.wUpdDt
			),
			cteCurUp AS (
				SELECT cm.RowID,cm.wCustomerRID,cm.wMappingCustRID,ISNULL(mc.wIsBlackList,'N') AS wIsCustBlackList,ISNULL(mpc.wIsBlackList,'N') AS wIsMapCustBlackList,cm.wUpdBy,cm.wUpdDt,@sIndex AS wLevel
					FROM @sCustomerMapping AS r
					INNER JOIN dbo.mCustomerMapping cm   ON r.wCustomerRID = cm.wMappingCustRID AND cm.wMappingCustRID  <> cm.wCustomerRID
					LEFT JOIN dbo.mCustomer AS mc ON cm.wCustomerRID = mc.RowID
					LEFT JOIN dbo.mCustomer AS mpc ON cm.wMappingCustRID = mpc.RowID
					WHERE r.wLevel = @sIndex -1
					GROUP BY cm.RowID,cm.wCustomerRID,cm.wMappingCustRID,ISNULL(mc.wIsBlackList,'N'),ISNULL(mpc.wIsBlackList,'N'),cm.wUpdBy,cm.wUpdDt
			)
			INSERT INTO @sCustomerMapping(
				RowID ,
				wCustomerRID ,
				wMappingCustRID ,
				wIsCustBlackList,
				wIsMapCustBlackList,
				wUpdBy ,
				wUpdDt,
				wLevel)				
			SELECT RowID ,
				wCustomerRID ,
				wMappingCustRID ,
				wIsCustBlackList,
				wIsMapCustBlackList,
				wUpdBy ,
				wUpdDt,
				wLevel
			FROM cteCurUp
			WHERE RowID NOT IN (SELECT RowID FROM @sCustomerMapping)
			UNION ALL
			SELECT RowID ,
				wCustomerRID ,
				wMappingCustRID ,
				wIsCustBlackList,
				wIsMapCustBlackList,
				wUpdBy ,
				wUpdDt,
				wLevel
			FROM cteCurDown	 
			WHERE RowID NOT IN (SELECT RowID FROM @sCustomerMapping)

			SELECT @sMaxCur = MAX(wLevel) FROM @sCustomerMapping


				
		END


	;WITH cteCust AS (
		SELECT TOP 1 cm.RowID,cm.wCustomerRID,cm.wMappingCustRID,cm.wUpdBy,cm.wUpdDt,cm.wLevel
		FROM @sCustomerMapping AS cm 
		WHERE cm.wLevel = 0
	),cteMpCust AS (
		SELECT TOP 1 cm.RowID,cm.wCustomerRID,cm.wIsCustBlackList,cm.wMappingCustRID,cm.wIsMapCustBlackList,cm.wUpdBy,cm.wUpdDt,cm.wLevel
		FROM @sCustomerMapping AS cm 	
		WHERE cm.wLevel > 0 AND (cm.wIsCustBlackList = 'Y' OR cm.wIsMapCustBlackList = 'Y')
	),cteAll AS (
		SELECT cm.RowID,cm.wCustomerRID,cm.wMappingCustRID,cm.wUpdBy,cm.wUpdDt,cm.wLevel
		FROM cteCust AS cm
		UNION ALL
        SELECT cm.RowID,cm.wCustomerRID,cm.wMappingCustRID,cm.wUpdBy,cm.wUpdDt,cm.wLevel
		FROM cteMpCust AS cm	
	)	    
	SELECT cm.RowID,cm.wCustomerRID,cust.wCustCName,cust.wNickName,ISNULL(cust.wIsBlackList,'N') AS wIsBlackList,cust.wBlackListRemark,cust.wAgentCodeIn,
		   CAST(NULL AS NVARCHAR(30)) AS wAgentCName,CAST(NULL AS NVARCHAR(30)) AS wAgentCode_Display,CAST(NULL AS NVARCHAR(20)) AS wAgentCode,
		   cm.wMappingCustRID,mapCust.wCustCName AS wMappingCustCName,mapCust.wNickName AS wMappingNickName ,ISNULL(mapCust.wIsBlackList,'N') AS wMappingIsBlackList,mapCust.wBlackListRemark AS wMappingBlackListRemark,
		   mapCust.wAgentCodeIn AS wMappingAgentCodeIn,
		   CAST(NULL AS NVARCHAR(30)) AS wMappingAgentCName,CAST(NULL AS NVARCHAR(30)) AS wMappingAgentCode_Display,CAST(NULL AS NVARCHAR(20)) AS wMappingAgentCode,
		   cm.wUpdBy,cm.wUpdDt,cm.wLevel

	FROM cteAll AS cm 
	LEFT JOIN dbo.mCustomer AS cust ON cm.wCustomerRID = cust.RowID
	LEFT JOIN dbo.mCustomer AS mapCust ON cm.wMappingCustRID = mapCust.RowID 
	WHERE cm.wLevel = 0 OR ISNULL(cust.wIsBlackList,'N') = 'Y' OR ISNULL(mapCust.wIsBlackList,'N') = 'Y'
		
END





GO
