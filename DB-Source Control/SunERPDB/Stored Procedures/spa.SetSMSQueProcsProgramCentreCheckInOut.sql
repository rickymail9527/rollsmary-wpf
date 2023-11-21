SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcsProgramCentreCheckInOut]
(   @pProgramCentreRID BIGINT,
    @pErrCode     INT           = 0 OUTPUT,
    @pErrMsg      NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE @sBeginTranCount    INT          = 0,
            @sJsonSMSQueRequest NVARCHAR(MAX),
            @sXML_SMSQue        XML,
            @sNow               DATETIME2    = dbo.fnUTC8Now();

    BEGIN TRY

		--只係出..
		--入場 同 交易
		--Quick IOU		- 易加彩
		--SECRETPLAY	- 私密玩
		--SHARERPLAN	- 分享人計劃
		IF NOT EXISTS(SELECT 1 FROM dbo.ProgramCentre pc 
		INNER JOIN dbo.Program p
		ON pc.ProgramRID = p.RowID
		WHERE pc.RowID = @pProgramCentreRID 
		AND pc.RecStatus IN ('A','C')
		AND p.CapitalType IN ('QUICK_IOU','SECRETPLAY','SHARERPLAN')
		)
		BEGIN
			RETURN
		END

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

			;WITH cteProgram AS (
				SELECT pc.RowID AS ProgramCentreRID,
					   pc.AgentCodeIn,
					   p.ProgramName,
					   pc.RefNo,
					   pc.CustName,
					   pc.NickName AS CustNickName,
					   pc.CurrCode,
					   p.CapitalType,
					   pc.CapitalAmt AS Capital,
					   pc.StartDate,
					   pc.EndDate,
					   pc.RecStatus	   	   
				FROM dbo.ProgramCentre pc
					INNER JOIN dbo.Program p
						ON pc.ProgramRID = p.RowID
				WHERE pc.RowID = @pProgramCentreRID
			), cteRolling AS (
				SELECT pcd.ProgramCentreRID,
					   SUM(ertd.wRolling) AS Rolling
				FROM dbo.ProgramCentreDtl AS pcd
					INNER JOIN Rollsmary.dbo.eRollTran ert
						ON pcd.RefRID = ert.RowID
					INNER JOIN Rollsmary.dbo.eRollTranDtl ertd
						ON ert.wTranNo = ertd.wTranNo
				WHERE pcd.RecType = 'ROLLING'
					  AND pcd.ProgramCentreRID = @pProgramCentreRID
				GROUP BY pcd.ProgramCentreRID
			), cteCapitalAmt AS (
				SELECT pcd.ProgramCentreRID,
						   pt.RecStatus,
						   SUM(   CASE
									  WHEN ptc.RecType = 'CAPITAL' THEN
										  ptc.Amt
									  ELSE
										  0
								  END
							  ) AS CapitalAmt,
						   SUM(   CASE
									  WHEN ptc.RecType = 'LEAVE' THEN
										  ptc.Amt
									  ELSE
										  0
								  END
							  ) AS LeaveAmt
					FROM dbo.PitTranCapital ptc
						INNER JOIN dbo.PitTran pt
							ON pt.RowID = ptc.PitTranRID
						INNER JOIN dbo.ProgramCentreDtl pcd
							ON pcd.RefRID = pt.RowID
							   AND pcd.RecType = 'PIT'
					WHERE pcd.ProgramCentreRID = @pProgramCentreRID
						  AND pt.RecStatus IN ( 'A', 'T' )
						  AND ptc.RecStatus = 'A'
					GROUP BY pcd.ProgramCentreRID,
							 pt.RecStatus)
			, cteWinLoss AS (
				SELECT cca.ProgramCentreRID,
					   SUM(   CASE
								  WHEN cca.RecStatus = 'T' THEN
									  cca.LeaveAmt - cca.CapitalAmt
								  ELSE
									  0
							  END
						  ) AS WinLoss
				FROM cteCapitalAmt cca
				GROUP BY cca.ProgramCentreRID
			), cteCommission AS (
				SELECT pcs.ProgramCentreRID,SUM(pcsd.CommAmt) AS CommAmt 
				FROM dbo.ProgramCentreSettle pcs
				INNER JOIN dbo.ProgramCentreSettleDtl pcsd
				ON pcs.RowID = pcsd.ProgramCentreSettleRID
				WHERE pcs.ProgramCentreRID = @pProgramCentreRID
				GROUP BY pcs.ProgramCentreRID
			)


			SELECT cp.ProgramCentreRID,
				   cp.AgentCodeIn,
				   cp.ProgramName,
				   cp.RefNo,
				   cp.CustName,
				   cp.CustNickName,
				   cp.CurrCode,
				   cp.CapitalType,
				   cp.Capital,
				   cp.StartDate,
				   cp.EndDate,
				   cp.RecStatus,
				   ISNULL(cr.Rolling,0) AS Rolling,
				   ISNULL(cw.WinLoss,0) AS WinLoss,
				   ISNULL(cc.CommAmt,0) AS Commission
			INTO #Result
			FROM cteProgram cp
			LEFT JOIN cteRolling cr
			ON cp.ProgramCentreRID = cr.ProgramCentreRID
			LEFT JOIN cteWinLoss cw
			ON cp.ProgramCentreRID = cw.ProgramCentreRID
			LEFT JOIN cteCommission cc
			ON cp.ProgramCentreRID = cc.ProgramCentreRID

			
			SET @sJsonSMSQueRequest =
			(
				SELECT 'PROGRAM_CENTRE_CHECKINOUT'    AS pSMSType,
						r.ProgramCentreRID AS pProgramCentreRID,
                        r.AgentCodeIn AS pAgentCodeIn,
                        r.ProgramName AS pProgramName,
                        r.RefNo AS pRefNo,
                        r.CustName AS pCustName,
                        r.CustNickName AS pCustNickName,
                        r.CurrCode AS pCurrCode,
						r.CapitalType AS pCapitalType,
                        r.Capital AS pCapital,
                        r.StartDate AS pStartDate,
                        r.EndDate AS pEndDate,
                        r.RecStatus AS pRecStatus,
                        r.Rolling AS pRolling,
                        r.WinLoss AS pWinLoss,
                        r.Commission AS pCommission
						FROM #Result r
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
			);

			SET @sXML_SMSQue =
			(
				SELECT 0                              AS RowID,
						99                            AS CompNo,
						'PROGRAM_CENTRE_CHECKINOUT'   AS SMSType,
						CAST(@pProgramCentreRID AS BIGINT) AS ReferRID,
						''                            AS UUID,
						@sJsonSMSQueRequest           AS JsonRequest,
						''                            AS JsonContent,
						'O'                           AS RecStatus,
						@sNow                         AS CrtDT,
						1000000000                    AS CrtBy,
						@sNow                         AS UpdDT,
						1000000000                    AS UpdBy,
						''                            AS Response,
						5                             AS Priority,
						@sNow                         AS ActionDT,
						0							  AS FailCount
				FOR XML RAW('Record'), ROOT('DataSet')
			);

			EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
									@pActionType = 'I',
									@pMainCompNo = 99,
									@pTestMode = 0,
									@pIsReturnRID = 'N',
									@pNonceToken = '',
									@pErrCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT;

			IF (@pErrCode > 0)
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

    END TRY
    BEGIN CATCH

        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000),
                @sErrorMessage      NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
            SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog 99,
                                   99,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @sErrorMessage,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;


	IF OBJECT_ID('tempdb..#Result') IS NOT NULL
        DROP TABLE #Result;	



END;

GO
