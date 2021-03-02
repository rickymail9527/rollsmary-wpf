SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetIOUPenalty_ByRowID]
/*
	2021-1-29
	OP#42554, 調整V線利息
	-- Ref: GetIOUPenalty_ByRowID

	-------
	DECLARE @pErrCode INT = 0, @pErrMsg	VARCHAR(200), @pRtnRemark NVARCHAR(MAX);
	Exec [util].[SetIOUPenalty_ByRowID] 10000000082819, @pErrCode, @pErrMsg, @pRtnRemark
	SELECT '[SetIOUPenalty_ByRowID]' ,@pErrCode, @pErrMsg, @pRtnRemark	 
	-------
	SELECT RowID, * FROM eIOUPenalty WHERE wRefNo = 'A152225'
	-----


*/
	@pPenaltyRID			BIGINT,
	@pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,
	@pRtnRemark				NVARCHAR(MAX) OUTPUT
AS
BEGIN

	DECLARE @sXMLStr	NVARCHAR(MAX),
			@sXMLStrDtl	NVARCHAR(MAX),
			@sCompNo	BIGINT ,
			@sCageCodeIn BIGINT,
			@sUpdBy BIGINT;

	--------------------------------------------

	/* Setting */

	SET @sCompNo = 95;

	SET @sUpdBy = 1000000124;

	/*Setting END */

	--------------------------------------------
	--Checking
	IF (SELECT COUNT(*) FROM eIOUPenalty eip WHERE eip.RowID = @pPenaltyRID) <> 1
	BEGIN 
		SET @pErrCode = 1;
		SET @pErrMsg = 'PenaltyRID Not Found'
	END
	ELSE
	BEGIN

		/* Action: 罰息調整管理: 還息操作 (免息)  */
		--Set SetPenaltyCentre (XML Record)
		SET @sXMLStr = ''

		SET @sXMLStr = (
			SELECT
				0 AS RowID,
				@sCompNo AS wCompNo,
				ecs.wCageCodeIn AS wCageCodeIn,
				ecs.wDate AS wDate,
				ecs.wShift AS wShift,
				dbo.fnUTC8Now() AS wCurDateTime,
				msp.wPeriodCodeIn,
				'' AS wTranNo,
				eip.wAgentCodeIn AS wAgentCodeIn,
				'' AS wRefNo,
				'0' AS wBFRemain,
				eip.wCurrCode AS wCurrCode,
				eip.wFxRate AS wFxRate,
				'0'  AS wDisable_Permanent,
				'0'  AS wDisable_Current,
				'0'  AS wInAmt,
				eip.wInAmt AS wOutAmt,
				eip.wInAmtHKD AS wOutAmtHKD,
				'' AS wSettleTranNo,
				'0' AS wTotSettleAmt,
				'EXEMPT' AS wItemType,
				'' AS wRemark,
				@sUpdBy AS wUpdBy,
				 dbo.fnUTC8Now() AS wUpdDt,
				'O' AS wStatus,
				'ADJ' AS wActionType,
				@pPenaltyRID AS wPenaltyRID,
				'' AS wSystem,
				 ma.wAgentCode AS wAgentCode,
				ma.wCName AS wAgentCName,
				msp.wYear + msp.wMonth AS wYearMth,
				 '0' AS wUpdExpItem,
				eip.wYearMth AS wPen_YearMth,
				eip.wRefNo AS wPen_RefNo,
				eip.wPenaltyDays AS wPen_PenaltyDay,
				eip.wPenaltyRate AS wPen_PenaltyRate, 
				eip.wCurPenalty AS wPen_CurPenalty,
				(eip.wCurPenalty - eip.wTotSettleAmt) AS wPen_OutstandAmt,
				 'IOU' AS wMType,
				 '' AS wSettleType
			FROM eIOUPenalty eip
			LEFT JOIN dbo.eCompShift ecs ON  ecs.wCompNo = @sCompNo AND ecs.wComplete = 0 
			inner JOIN dbo.mSettlePeriod msp  ON msp.wCompNo = @sCompNo  AND ecs.wCageCodeIn = msp.wCageCodeIn AND ecs.wCompNo = msp.wCompNo AND msp.wStartDate <= ecs.wDate AND msp.wEndDate >= ecs.wDate 
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eip.wAgentCodeIn
			WHERE eip.RowID = @pPenaltyRID
		FOR XML RAW('Record'), ROOT('DataSet') )      

		--Set SetPenaltyCentre (XMLDtl Record)
		SET @sXMLStrDtl = N'<DataSet>
							  <Record RowID="0" wPenaltyRID="0" wRecordState="0" />
							</DataSet>'


		SET @sCageCodeIn = (SELECT Top 1 ecs.wCageCodeIn  FROM dbo.eCompShift ecs WHERE ecs.wCompNo = @sCompNo AND ecs.wComplete = 0 )

		--RUN SetPenaltyCentre
		EXEC [RollsMary].[spa].[SetPenaltyCentre] @pXML = @sXMLStr,                    -- xml
		                                          @pXMLDtl = @sXMLStrDtl,                 -- xml
		                                          @pActionType = 'I',               -- char(1)
		                                          @pMainCompNo = @sCompNo,                -- int
		                                          @pMainCageCodeIn = @sCageCodeIn,           -- varchar(14)
		                                          @pMainCounter = '1',              -- varchar(2)
		                                          @pRtnTable = 'Y',                 -- char(1)
		                                          @pUpdBy = @sUpdBy,                     -- bigint
		                                          @pAuthBy = @sUpdBy,                    -- bigint
		                                          @pUpdDt = null,  -- datetime2(7)
		                                          @pGuid = null,                     -- varchar(30)
		                                          @pIsCageProcess = 'N',            -- varchar(1)
		                                          @pErrCode = @pErrCode OUTPUT,    -- int
		                                          @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
		                                          @pRtnRemark = @pRtnRemark OUTPUT -- nvarchar(max)
		
		--SELECT 'DEBUG: SetPenaltyCentre' ,@pErrCode, @pErrMsg, @pRtnRemark
		
		
		/* Action: 罰息調整管理: 還息操作 (免息) END */

		/* Action: 罰息調整管理 - 不跳息操作 */

		UPDATE eIOUPenalty
		SET wDisable_Permanent = '1',
				wUpdBy = @sUpdBy, 
				wUpdDt	= dbo.fnUTC8Now()
		WHERE RowID = @pPenaltyRID

		/* Action: 罰息調整管理 - 不跳息操作 END */
	END
END

GO
