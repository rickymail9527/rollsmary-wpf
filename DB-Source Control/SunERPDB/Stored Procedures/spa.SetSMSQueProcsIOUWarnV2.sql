SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		Austin.Wu
-- Description:	OP#530 欠M信息 for db job
-- =============================================
CREATE PROCEDURE [spa].[SetSMSQueProcsIOUWarnV2] 
	
	@pNow DATETIME2,
	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
	
	-- EXEC [SUNERP].[spa].[SetSMSQueProcsIOUWarnV2] '2023-10-25', 0, N''
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
		@sNow DATETIME2 = @pNow,
		@sUpdDT DATETIME = SUNERP.dbo.fnUTC8Now(),
		@sCreditDay INT = 3,
		@sIOUWarnV2XML_SMSQue XML = NULL,
		@sIOUWarnJsonRequest NVARCHAR(MAX),
		@sSMSType varchar(50) = 'IOUWARN_V2'

	DECLARE
		--到期時間 今天後推三天
		@sAfterThreeDays VARCHAR(10) = CONVERT(VARCHAR(10), (DATEADD(DAY, @sCreditDay,  CONVERT(DATETIME, @sNow, 120))), 120)
	


	CREATE TABLE #tmpagent (
		ID INT IDENTITY(1,1),
		AgentCodeIn VARCHAR(14),
		CompNo INT,
		CageCodeIn VARCHAR(14)
	);

	--取出三天後到期IOU相關資料
	INSERT INTO #tmpagent
	(
		AgentCodeIn,
		CompNo,
		CageCodeIn
	)
	(
		SELECT	mai.wAgentCodeIn, 
				mai.wCompNo, 
				mai.wCageCodeIn
		FROM RollsMary.dbo.mAgentIOU AS mai
		WHERE CONVERT(VARCHAR(10),DATEADD(DAY, mai.wCreditDay,mai.wCurDateTime), 120) = @sAfterThreeDays
	);

	--SELECT * FROM #tmpagent

	------------------------------------------------------------------------------------------------------
	-- 確認有無資料
	IF ((SELECT COUNT(*) FROM #tmpagent) <> 0)
	BEGIN
		-- 依序取出資料
		DECLARE 
			@sCounter INT = 1,
			@sMaxID INT,
			@sMainCompNo INT,
			@sMainCageCodeIn VARCHAR(14)

		-- 設定最大值
		SELECT @sMaxID = MAX(ID) FROM #tmpagent;

		WHILE @sCounter <= @sMaxID
		BEGIN
			-- 取出MainCompNo, MainCageCodeIn 未來合併會有分EH or SE
			SELECT	@sMainCompNo = tmpam.CompNo, 
					@sMainCageCodeIn = tmpam.CageCodeIn
			FROM #tmpagent AS tmpam
			WHERE tmpam.ID = @sCounter



			-- 處理JSONRequest
			SET @sIOUWarnJsonRequest = (
				SELECT  
					@sSMSType                                      AS pSMSType,
					tmpam.AgentCodeIn                                       AS pAgentCodeIn,				
					tmpam.CompNo                                          AS pCompNo,
					tmpam.CageCodeIn                                      AS pCageCodeIn,
					@sUpdDT													AS pUpdDT
					FROM #tmpagent AS tmpam
					WHERE tmpam.ID = @sCounter
					FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
			);
			--SELECT @sIOUWarnJsonRequest;

			-- 處理XML
			SET @sIOUWarnV2XML_SMSQue = (
				SELECT --TOP 1
					0                    AS RowID,
					@sMainCompNo       AS CompNo,
					@sSMSType AS SMSType,
					''              AS ReferRID,
					''               AS UUID,
					@sIOUWarnJsonRequest  AS JsonRequest,
					''                   AS JsonContent,
					'O'                  AS RecStatus,
					@sUpdDT          AS CrtDT,
					1000000000		AS CrtBy,
					@sUpdDT           AS UpdDT,
					1000000000		 AS UpdBy,
					N''                   AS Response,
					5                    AS Priority,
					@sUpdDT           AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			
			);

			-- Set to SMSQueProcs
			EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sIOUWarnV2XML_SMSQue,
										@pActionType = 'I',
										@pMainCompNo = @sMainCompNo,
										@pTestMode = 0,
										@pIsReturnRID = 'N',
										@pNonceToken = '',
										@pErrCode = @pErrCode OUTPUT,
										@pErrMsg = @pErrMsg OUTPUT;   

    
			-- Update Counter
			SET @sCounter = @sCounter + 1
		END --WHILE BEGIN


	
	END --IF BEGIN
	

	

	
	--DROP TABLE
	DROP TABLE IF EXISTS #tmpagent
END
GO
