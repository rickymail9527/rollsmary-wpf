SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenaltyList]
/*罰息調整整理 -> 罰息資料(借貸)*/
	@pMType					VARCHAR(5),
	@pCompLocation			VARCHAR(50),
	@pCompLocationGrp		VARCHAR(15),
    @pCurrCode				VARCHAR(3),
	@pCompNo				INT,
	@pCageCodeIn			VARCHAR(14),
	@pActionType			VARCHAR(5),
	@pLineGrp				NVARCHAR(10),
	@pRefNo					VARCHAR(15),
	@pAgentCodeIn			VARCHAR(14),
	@pYearMth				VARCHAR(6),
	@pIsShowCurrentMth		BIT,
	@pShowType				VARCHAR(2),   --A,S,O(所有，已歸還，尚欠費)

	@pPageSize				INT = 20,
	@pPageNum				INT = 1,
	@pMsg					VARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pMsg = 'OK';
	WITH cteComp 
	AS (
		SELECT mc.wCompNo,
			mca.wCageCodeIn,
			mc.wLocation,
			mc.wLocationGrp,
			mc.wCName AS wCompCName,
			mca.wCName AS wCageCName
		FROM mCompany mc(NOLOCK)
		INNER JOIN dbo.mCage mca (NOLOCK)
		ON mc.wCompNo = mca.wCompNo
		WHERE mc.wStatus = 'A'
			AND mca.wStatus = 'A'
			AND (
				ISNULL(@pCompLocationGrp, '') = ''
				OR mc.wLocationGrp = @pCompLocationGrp
				)
			AND (
				@pCompNo = 0
				OR mc.wCompNo = @pCompNo
				)
			AND (
				@pCageCodeIn = '0' 
				OR ISNULL(@pCageCodeIn,'') = ''
				OR mca.wCageCodeIn = @pCageCodeIn
				)
			AND (
				mc.wLocation = @pCompLocation
				OR ISNULL(@pCompLocation, '') = ''
				)
	),
	cteAllIOUPenalty AS 
     (
	   SELECT RowID, wDisable_Permanent, wDisable_Current, wPeriodCodeIn, wCurDateTime, wPenaltyStartDate, wCurrCode,
	   wRefNo, wBFRemain, wRtnAmt, wPenaltyDays, wPenaltyRate, wInAmt, wCurPenalty, wTotSettleAmt, wActionType,
	   wRemark, wAgentCodeIn, wRtnDate, wUpdBy, wCompNo, wCageCodeIn, wDate, wStatus, wShift, wSettleType, wMType 
	   FROM dbo.eIOUPenalty AS eip (NOLOCK)
	   UNION ALL
	   SELECT RowID, wDisable_Permanent, wDisable_Current, wPeriodCodeIn, wCurDateTime, wPenaltyStartDate, wCurrCode,
	   wRefNo, wBFRemain, wRtnAmt, wPenaltyDays, wPenaltyRate, wInAmt, wCurPenalty, wTotSettleAmt, wActionType,
	   wRemark, wAgentCodeIn, wRtnDate, wUpdBy, wCompNo, wCageCodeIn, wDate, wStatus, wShift, wSettleType, wMType  
	   FROM arch.vwIOUPenalty AS vip (NOLOCK)
     ),
	cteAgent
	AS (
		SELECT wAgentCodeIn,
			wAgentCode,
			wAgentCode_Old,
			wAgentCode_Src,
			wAgentCode_Display,
			wCName AS wAgentCName,
			wEName,
			wUpLvlAgentCodeIn,
			wAllLevelAgentCodeIn,
			wLineGrp,
			wViewGrp,
			wTel
		FROM mAgent(NOLOCK)
		WHERE (
				@pLineGrp = ''
				OR wLineGrp = @pLineGrp
				OR wViewGrp = @pLineGrp
				)
			AND (
				@pAgentCodeIn = ''
				OR wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				UPPER(wType)='AGENT'
				)		
		),
	cteIOUPenalty AS (
		SELECT b.RowID, 
			(CASE WHEN b.wDisable_Permanent =1 THEN '*' ELSE null END) as wDisable_PermanentSign,
			(CASE WHEN b.wDisable_Current =1 THEN '*' ELSE null END) as wDisable_CurrentSign,
			c.wCompCName as wCompCName, 
			c.wCageCName AS wCageCName,
			SUBSTRING(b.wPeriodCodeIn, 4, 6) as wYearMth,
			b.wCurDateTime,
			b.wRefNo,
			b.wPenaltyStartDate,
			b.wCurrCode,
			b.wBFRemain,	
			b.wRtnAmt,
			b.wRtnDate,
			b.wPenaltyDays,
			b.wPenaltyRate,
			b.wInAmt,
			(b.wCurPenalty - b.wTotSettleAmt) as wOutstandAmt,
			b.wRemark, 
			b.wAgentCodeIn,
			
			b.wUpdBy,
		    b.wCompNo, 
			b.wCageCodeIn, 
			b.wDate, 
			b.wStatus,
			b.wShift,
			0 as wUpdExpItem,			
			b.wSettleType
			FROM cteAllIOUPenalty b INNER JOIN
				 cteComp c ON b.wCompNo = c.wCompNo AND b.wCageCodeIn = c.wCageCodeIn
			WHERE (ISNULL(@pCurrCode,'') = '' OR b.wCurrCode = @pCurrCode)
					AND b.wActionType = @pActionType 
					AND (ISNULL(@pRefNo,'')  = '' OR b.wRefNo = @pRefNo ) 
					AND ((@pIsShowCurrentMth = 1 AND SUBSTRING(b.wPeriodCodeIn, 4, 6) = @pYearMth) OR (@pIsShowCurrentMth = 0 AND SUBSTRING(b.wPeriodCodeIn, 4, 6) <= @pYearMth)) 
					AND (@pShowType = 'A' OR (@pShowType = 'S' AND (b.wCurPenalty - b.wTotSettleAmt) = 0) OR (@pShowType = 'O' AND (b.wCurPenalty - b.wTotSettleAmt) <> 0 AND wDisable_Current <> 1 AND wDisable_Permanent <> 1)) 
					AND (CASE WHEN isnull(b.wMType,'') = '' THEN 'IOU' ELSE b.wMType END) = @pMType 

	),
	cteData AS(
		SELECT iou.*, 
				u.wCName as wUpdCName, 
				a.wAgentCode_Display,
				a.wAgentCName
			FROM cteIOUPenalty iou INNER JOIN
				cteAgent AS a WITH(NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
				[dbo].[mUsr] AS u WITH(NOLOCK) ON iou.wUpdBy = u.RowID


	), cteCnt AS (
		SELECT COUNT(cd.RowID) AS wRecordCount 
			FROM cteData AS cd
	)
	SELECT cd.*, wRecordCount
		FROM cteData AS cd, cteCnt AS cc
		  ORDER BY cd.wCurDateTime DESC, wShift DESC
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY
		  OPTION (RECOMPILE);
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH

GO
