SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetIOUPenalty_ByRowID]
/*
	2021-1-29
	/* OP#42554, 調整V線利息 */
	-- Ref: GetIOUPenalty_ByRowID
	-------

	DECLARE @pErrCode INT = 0, @pErrMsg	VARCHAR(200), @pRtnRemark NVARCHAR(MAX);
	Exec [util].[SetIOUPenalty_ByRowID] 10000000082819, @pErrCode, @pErrMsg, @pRtnRemark
	SELECT '[SetIOUPenalty_ByRowID]' ,@pErrCode, @pErrMsg, @pRtnRemark	 

	-------
	SELECT RowID, * FROM eIOUPenalty WHERE wRefNo = 'A152225'
	-----


*/
	@pPenaltyRID	BIGINT,
	@pErrCode		INT = 0	OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT,
	@pRtnRemark		NVARCHAR(MAX) OUTPUT
AS
BEGIN

	DECLARE @sXMLStr		NVARCHAR(MAX),
			@sCompNo		BIGINT ,
			@sCageCodeIn	BIGINT,
			@sUpdBy			BIGINT;

	--------------------------------------------

	/* Setting */

	SET @sCompNo = 95;

	SET @sUpdBy = 1000000124;

	SET @sCageCodeIn = (SELECT Top 1 ecs.wCageCodeIn  FROM dbo.eCompShift ecs WHERE ecs.wCompNo = @sCompNo AND ecs.wComplete = 0 )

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
		/* Action: 罰息調整管理-還息操作 (免息)  */
		--Set SetPenaltyCentre (XML Record)
		SET @sXMLStr = '';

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
				'0' AS wDisable_Permanent,
				'0' AS wDisable_Current,
				'0' AS wInAmt,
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
				(ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) AS wPen_OutstandAmt,
				'IOU' AS wMType,
				'' AS wSettleType
			FROM RollsMary.dbo.eIOUPenalty eip
			LEFT JOIN RollsMary.dbo.eCompShift ecs ON  ecs.wCompNo = @sCompNo AND ecs.wComplete = 0 
			INNER JOIN RollsMary.dbo.mSettlePeriod msp  ON msp.wCompNo = @sCompNo  AND ecs.wCageCodeIn = msp.wCageCodeIn AND ecs.wCompNo = msp.wCompNo AND msp.wStartDate <= ecs.wDate AND msp.wEndDate >= ecs.wDate 
			LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = eip.wAgentCodeIn
			WHERE eip.RowID = @pPenaltyRID
		FOR XML RAW('Record'), ROOT('DataSet') )      

		EXEC [RollsMary].[spa].[SetPenaltyCentre] @pXML = @sXMLStr,                    -- xml
		                                          @pXMLDtl = N'<DataSet><Record RowID="0" wPenaltyRID="0" wRecordState="0" /></DataSet>',                 -- xml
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
		
		PRINT(CONCAT('DEBUG: 罰息調整管理-還息操作 (免息)', @pErrCode, @pErrMsg, @pRtnRemark, CONVERT(VARCHAR(100),dbo.fnUTC8Now())))
		
		/* Action: 罰息調整管理-還息操作 (免息) END */

		/* Action: 罰息調整管理-不跳息操作 */
		SET @sXMLStr = '';

		--UPDATE eIOUPenalty
		--SET wDisable_Permanent = '1',
		--	wUpdBy = @sUpdBy, 
		--	wUpdDt	= dbo.fnUTC8Now()
		--WHERE RowID = @pPenaltyRID

		SET @sXMLStr = (
			SELECT
				eip.RowID AS RowID,
				mc.wLocation AS wCompLocation,
				mc.wLocationGrp AS wCompLocationGrp,
				eip.wCompNo AS wCompNo,
				eip.wCageCodeIn AS wCageCodeIn,
				eip.wDate AS wDate,
				eip.wShift AS wShift,
				dbo.fnUTC8Now() AS wCurDateTime,
				eip.wPeriodCodeIn,
				eip.wTranNo AS wTranNo,
				eip.wAgentCodeIn AS wAgentCodeIn,
				eip.wIOURid AS wIOURid,
				eip.wRefNo AS wRefNo,
				eip.wCreateDate AS wCreateDate,
				eip.wAmount AS wAmount,
				eip.wAmountHKD AS wAmountHKD,
				eip.wPenaltyStartDate AS wPenaltyStartDate,
				eip.wBFRemain AS wBFRemain,
				eip.wBFRemainHKD AS wBFRemainHKD,
				mc.wCurrCode AS wCompCurrCode,
				eip.wCurrCode AS wCurrCode,
				eip.wFxRate AS wFxRate,
				eip.wRtnAmt AS wRtnAmt,
				eip.wRtnAmtHKD AS wRtnAmtHKD,
				eip.wPenaltyDays AS wPenaltyDays,
				eip.wPenaltyRate AS wPenaltyRate, 
				eip.wCurPenalty AS wCurPenalty,
				eip.wCurPenaltyHKD AS wCurPenaltyHKD,
				'1' AS wDisable_Permanent,
				eip.wDisable_Current AS wDisable_Current,
				eip.wInAmt  AS wInAmt,
				eip.wInAmtHKD AS wInAmtHKD,
				eip.wOutAmt AS wOutAmt,
				eip.wOutAmtHKD AS wOutAmtHKD,
				eip.wSettleTranNo AS wSettleTranNo,
				eip.wTotSettleAmt AS wTotSettleAmt,
				eip.wItemType AS wItemType,
				eip.wRemark AS wRemark,
				@sUpdBy AS wUpdBy,
				dbo.fnUTC8Now() AS wUpdDt,
				eip.wStatus AS wStatus,
				eip.wActionType AS wActionType,
				eip.wSystem AS wSystem,
				(ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) AS  wOutstandAmt,
				(ISNULL(eip.wCurPenaltyHKD,0) - ISNULL(eip.wTotSettleAmtHKD,0)) AS wOutstandAmtHKD,
				mc.wCName AS wCompCName,
				mc.wEName AS wCompEName,
				mc.wSortSeq AS wCompSeq,
				ISNULL(mu.wCName,'') AS wUpdCName,
				ISNULL(mu.wName,'') AS wUpdEName,
				ma.wAgentCode AS wAgentCode,
				ma.wCName AS wAgentCName,
				ma.wEName AS wAgentEName,
				ma.wLineGrp AS wLineGrp,
				ma.wAgentCode_Display AS wAgentCode_Display,
				eip.wYearMth AS wYearMth,
				'0' AS wUpdExpItem,
				eip.wMType AS wMType,
				eip.wSettleType AS wSettleType
			FROM RollsMary.dbo.eIOUPenalty eip
			LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = eip.wAgentCodeIn
			LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = eip.wCompNo AND mc.wStatus = 'A'
			LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = @sUpdBy AND mu.wStatus = 'ACTIVE'
			WHERE eip.RowID = @pPenaltyRID
		FOR XML RAW('Record'), ROOT('DataSet') )      

		EXEC [RollsMary].[spa].[SetPenaltyCentre] @pXML = @sXMLStr,                    -- xml
		                                          @pXMLDtl = N'<DataSet />',                 -- xml
		                                          @pActionType = 'U',               -- char(1)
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

		PRINT(CONCAT('DEBUG: 罰息調整管理 - 不跳息操作', @pErrCode, @pErrMsg, @pRtnRemark, CONVERT(VARCHAR(100),dbo.fnUTC8Now())))
		/* Action: 罰息調整管理-不跳息操作 END */
	END
END

GO
