SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentIOUDetail]
	
		@pAgentCodeIn VARCHAR(14),
		@pCurrCode VARCHAR(3),
		@pIsOverdue VARCHAR(1),
		@pShowType VARCHAR(1) -- p個人 or s線

	/*
		EXEC [apiGet].[RS_APP_GetAgentIOUDetail] N'33000000010575', 'HKD', '', 'P'
		EXEC [apiGet].[RS_APP_GetAgentIOUDetail] N'33000000010575', 'HKD', '', 'S'		
		EXEC [apiGet].[RS_APP_GetAgentIOUDetail] N'55000000010085', 'HKD', '', 'S'
	*/
AS
BEGIN
	
	SET NOCOUNT ON;
	--------------------------------------------------------------------------------
	DECLARE 
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
		@sCurrCode VARCHAR(3) = @pCurrCode,
		@sIsOverdue VARCHAR(1) = @pIsOverdue, -- Y or N
		@sShowType VARCHAR(1) = @pShowType,   -- p個人 or s下線
		@sYearMth VARCHAR(6) =  CONVERT(VARCHAR(6), GETDATE(), 112)
					--LEFT((SELECT dbo.fnUTC8Now()), 4) + SUBSTRING(CONVERT(varchar(25), (SELECT dbo.fnUTC8Now()), 120), 6 , 2)
	----------------------------------------------------------------------------------
	/*取所有下線*/
	SELECT al.wAgentCodeIn
	INTO #tmpAgentlst
	FROM RollsMary.dbo.fnGetLevelListWithFilter
		(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al
	WHERE (@sShowType = 'P' AND al.wAgentCodeIn = @sAgentCodeIn	) --個人
				OR 
			(@sShowType = 'S' AND al.wAgentCodeIn <> @sAgentCodeIn) --下線
	
	-------------------------------------------------------------------------------------------------
	;WITH cteIOU AS(
		SELECT 		
			mai.wRefNo,	
			mai.wOverdue,		
			mai.wCurrCode, 
			eit.wIOUType,
			eit.wBorrower,
			eit.wDate,
			CAST(mai.wOutstanding AS NUMERIC(22,0)) AS wOutstanding,
			ISNULL(eit.wRemark, N'') AS wRemark	
		FROM RollsMary.dbo.mAgentIOU mai
		INNER JOIN #tmpAgentlst tmpal
			ON tmpal.wAgentCodeIn = mai.wAgentCodeIn
		INNER JOIN RollsMary.dbo.eIOUTran  eit
			ON mai.wRefNo = eit.wRefNo
		WHERE 
			(@sIsOverdue ='' OR  mai.wOverdue = @sIsOverdue)
			AND
			(@sCurrCode = '' OR mai.wCurrCode = @sCurrCode)
			AND			
			eit.wTranType IN ('SO','IO','CIO')
	), cteiouPenalty AS (
		SELECT 
			eip.wRefNo,			
			SUM(ISNULL(CAST((eip.wInAmt - eip.wTotSettleAmt) AS NUMERIC(22,0)), 0)) AS wPenalty
		FROM RollsMary.dbo.eIOUPenalty eip
		INNER JOIN #tmpAgentlst tmpal
			ON tmpal.wAgentCodeIn = eip.wAgentCodeIn
		WHERE ISNULL(eip.wActionType, '') = '' AND
				eip.wStatus = 'O' AND
				eip.wDisable_Permanent != 1 AND
				eip.wDisable_Current != 1
		GROUP BY eip.wRefNo
	)	
	-------------------------------------------------------------------------------------------------
	/*Return Data*/
	SELECT 
		iou.wRefNo, 
		iou.wOverdue,
		iou.wCurrCode,
		iou.wIOUType,
		iou.wBorrower,
		iou.wDate,
		iou.wOutstanding,
		ISNULL(ioup.wPenalty, 0) AS wPenalty,
		iou.wRemark AS wRemark
	FROM cteIOU iou
	LEFT JOIN cteiouPenalty ioup
			ON ioup.wRefNo = iou.wRefNo
	ORDER BY iou.wDate DESC
	
	-------------------------------------------------------------------------------------------------
	--DROP TABLE
	DROP TABLE IF EXISTS #tmpAgentlst
   
END
GO
