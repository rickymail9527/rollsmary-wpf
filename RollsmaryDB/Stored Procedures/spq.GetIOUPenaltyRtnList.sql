SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenaltyRtnList]
/*罰息調整整理 -> 罰款歸還(借貸)*/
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
		FROM dbo.mCompany mc(NOLOCK)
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
				ISNULL(@pCageCodeIn,'') = ''
				OR mca.wCageCodeIn = @pCageCodeIn
				)
			AND (
				mc.wLocation = @pCompLocation
				OR ISNULL(@pCompLocation, '') = ''
				)
	),
	cteAgent
	AS (
		SELECT wAgentCodeIn,
			wAgentCode,
			wAgentCode_Display,
			wCName AS wAgentCName,
			wEName,
			wLineGrp,
			wViewGrp			
		FROM dbo.mAgent(NOLOCK)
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
     cteAllIOUPenalty AS 
     (
	   SELECT RowID, wPeriodCodeIn, wCurDateTime, wCurrCode, wRtnDate, wOutAmt, wRemark, wAgentCodeIn, wPenaltyRID, wUpdBy,
	   wCompNo, wCageCodeIn, wDate, wStatus, wShift, wSettleType, wActionType, wRefNo, wCurPenalty, wTotSettleAmt, wMType,
	   wDisable_Current, wDisable_Permanent 
	   FROM dbo.eIOUPenalty AS eip (NOLOCK)
	   UNION ALL
	   SELECT RowID, wPeriodCodeIn, wCurDateTime, wCurrCode, wRtnDate, wOutAmt, wRemark, wAgentCodeIn, wPenaltyRID, wUpdBy,
	   wCompNo, wCageCodeIn, wDate, wStatus, wShift, wSettleType, wActionType, wRefNo, wCurPenalty, wTotSettleAmt, wMType,
	   wDisable_Current, wDisable_Permanent  
	   FROM arch.vwIOUPenalty AS vip (NOLOCK)
     ),
	cteIOUPenalty AS (
		SELECT b.RowID, 
			c.wCompCName as wCompCName, 
			c.wCageCName AS wCageCName,
			SUBSTRING(b.wPeriodCodeIn, 4, 6) as wYearMth,
			b.wCurDateTime,
			b.wCurrCode,
			b.wRtnDate,
			b.wOutAmt,
			b.wRemark, 
			b.wAgentCodeIn,
			b.wPenaltyRID,
			b.wUpdBy,
		    b.wCompNo, 
			b.wCageCodeIn, 
			b.wDate, 
			b.wStatus,
			b.wShift,
			0 as wUpdExpItem,			
			b.wSettleType
			FROM cteAllIOUPenalty b WITH(NOLOCK) INNER JOIN
				 cteComp c ON b.wCompNo = c.wCompNo
				 AND b.wCageCodeIn = c.wCageCodeIn
			WHERE (ISNULL(@pCurrCode,'') = '' OR b.wCurrCode = @pCurrCode)
					AND b.wActionType = @pActionType 
					AND (ISNULL(@pRefNo,'')  = '' OR b.wRefNo = @pRefNo ) 
					AND ((@pIsShowCurrentMth = 1 AND SUBSTRING(b.wPeriodCodeIn, 4, 6) = @pYearMth) OR (@pIsShowCurrentMth = 0 AND SUBSTRING(b.wPeriodCodeIn, 4, 6) <= @pYearMth)) 
					AND (@pShowType = 'A' OR (@pShowType = 'S' AND (b.wCurPenalty - b.wTotSettleAmt) = 0) OR (@pShowType = 'O' AND (b.wCurPenalty - b.wTotSettleAmt) <> 0 AND b.wDisable_Current <> 1 AND b.wDisable_Permanent <> 1)) 
					AND (CASE WHEN isnull(b.wMType,'') = '' THEN 'IOU' ELSE b.wMType END)  = @pMType 

	),
	cteData AS(
		SELECT iou.RowID,			   
			   iou.wCompCName,
			   iou.wCageCName,
			   iou.wYearMth,
			   iou.wCurDateTime,
			   a.wAgentCode_Display,
			   iou.wAgentCodeIn,
			   iou.wShift,
			   a.wAgentCName,
			   iou.wCurrCode,
			   iou.wOutAmt,			   
			   bf.wRefNo as wPen_RefNo,
			   iou.wRemark,	
			   u.wCName as wUpdCName
			FROM cteIOUPenalty AS iou  Left Join 
				cteAllIOUPenalty AS bf WITH(NOLOCK) ON bf.RowID = iou.wPenaltyRID INNER JOIN
				cteAgent AS a WITH(NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
				dbo.mUsr AS u WITH(NOLOCK) ON iou.wUpdBy = u.RowID


	), cteCnt AS (
		SELECT COUNT(cd.RowID) AS wRecordCount 
			FROM cteData AS cd
	)
	SELECT cd.*, cc.wRecordCount
		FROM cteData AS cd, cteCnt AS cc
		  ORDER BY cd.wCurDateTime DESC, cd.wShift DESC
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
