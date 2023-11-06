SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashCustMthEndLabel]
(
	/*
		OP#44264, [客戶業務申請] 加入現金客可月結申請
		--加減可月結label, 批核後做
		exec [spa].[SetCashCustMthEndLabel] '1000048722', 'Y'
	*/
	@pAgentCodeIn			VARCHAR(14) = '',
	@pIsSetMthEnd			VARCHAR(1) = '',
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #sUpdateRollList(
		wTranNo			VARCHAR(14),
		wYearMth		VARCHAR(6)
	)

	DECLARE
		@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
		@sIsSetMthEnd			VARCHAR(1) = @pIsSetMthEnd,
		@sMaxMthEndYearMth		VARCHAR(6) = '',
		@sAgentIdentityXML		NVARCHAR(MAX) = '',
		@sBeginTranCount		INT = 0,
		@pRtnRowID				BIGINT;


	BEGIN TRY

		-- 先拎最新月結月份
		SELECT @sMaxMthEndYearMth = MAX(est.wYearMth)
		FROM dbo.eSettleTran est
		WHERE 
			est.wSettleLineGrp = '' 
			AND est.wStatus IN ('C', 'O')
	
		-- 拎一條龍可離場即出數
		;WITH cteInstantRollList AS (
			SELECT 
				DISTINCT 
				CAST(estids.wReferRID AS VARCHAR(14)) AS wInstantRollTranNo 
			FROM dbo.eSettleTranInstant esti
			INNER JOIN dbo.eSettleTranInstantDtlSum estids
				ON estids.wSettleTranNo = esti.wSettleTranNo
			WHERE 
				esti.wType = 'NORMAL'
				AND esti.wSettleType = 'RI'
				AND estids.wTranType = 'D'
				AND esti.wAgentCodeIn = @sAgentCodeIn
		),
		cteRollList AS (
			-- 拎轉碼卡最細月份去對
			SELECT 
				ert.wTranNo,
				MIN(ertd.wYear+ertd.wMonth) AS wRollYearMth
			FROM dbo.eRollTran ert
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			WHERE 
				ert.wIsCheckOutSettle = 'Y'
				AND ISNULL(ert.wSettleInstantTranNo, '') = ''
				AND ert.wAgentCodeIn = @sAgentCodeIn
			GROUP BY 
				ert.wTranNo
		)
		INSERT INTO #sUpdateRollList
		(
			wTranNo,
			wYearMth
		)
		SELECT 
			crl.wTranNo,
			crl.wRollYearMth
		FROM cteRollList crl
		LEFT JOIN cteInstantRollList cirl
			ON cirl.wInstantRollTranNo = crl.wTranNo
		WHERE 
			cirl.wInstantRollTranNo IS NULL
			AND crl.wRollYearMth > @sMaxMthEndYearMth


		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		-- 加可月結label, update相關轉碼卡wIsCheckOutSettle Y --> N
		IF @sIsSetMthEnd = 'Y'
		BEGIN
			UPDATE ert 
			SET
				wIsCheckOutSettle = 'N'
			FROM dbo.eRollTran ert WITH (NOLOCK)
			INNER JOIN #sUpdateRollList surl
				ON surl.wTranNo = ert.wTranNo
				

			-- update needGen			
			UPDATE esttr
			SET
				esttr.wNeedGen = 'Y'
			FROM dbo.eSettleTran_TryRun esttr
			INNER JOIN #sUpdateRollList surl
				ON surl.wYearMth = esttr.wYearMth
			WHERE 
				esttr.wAgentCodeIn = @sAgentCodeIn
		END

		-- check 有無可月結label, 做insert or update返wValue
		IF (SELECT COUNT(mai.RowID) FROM dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @sAgentCodeIn AND mai.wType = 'CASHCUST_MTH') = 0
		BEGIN
			-- insert
			IF @sIsSetMthEnd = 'Y'
			BEGIN
				SET @sAgentIdentityXML = (
					SELECT 
						0 AS RowID,
						@sAgentCodeIn AS wAgentCodeIn,
						0 AS wDeptRid,
						'CASHCUST_MTH' AS wType,
						'Y' AS wValue,
						dbo.fnUTC8Now() AS wCurDateTime,
						1000000000 AS wUpdBy,
						dbo.fnUTC8Now() AS wUpdDt,
						'' AS wRemark,
						NULL AS wAuthBy,
						'I' AS RecordState			
					FOR XML RAW('Record'), ROOT('DataSet')
				)
			END
		END 
		ELSE
		BEGIN
			-- update
			SET @sAgentIdentityXML = (
				SELECT 
					mai.RowID,
					mai.wAgentCodeIn,
					mai.wDeptRid,
					mai.wType,
					CASE WHEN @sIsSetMthEnd = 'Y' THEN 'Y' ELSE 'N' END AS wValue,
					mai.wCurDateTime,
					mai.wUpdBy,
					dbo.fnUTC8Now() AS wUpdDt,
					mai.wRemark,
					mai.wAuthBy,
					'U' AS RecordState
				FROM dbo.mAgentIdentity mai 
				WHERE 
					mai.wAgentCodeIn = @sAgentCodeIn 
					AND mai.wType = 'CASHCUST_MTH'
				FOR XML RAW('Record'), ROOT('DataSet')
			)
		END

		IF ISNULL(@sAgentIdentityXML, '') <> ''
		BEGIN
			EXEC spa.SetAgentIdentity @pXML = @sAgentIdentityXML,                 -- xml
										@pMainCompNo = 10,             -- int
										@pIsReturnRowID = 'N',         -- char(1)
										@pNonceToken = '',            -- varchar(64)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)

			IF @pErrCode <> 0 
				RAISERROR (@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			COMMIT
		END

	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH


	IF OBJECT_ID('tempdb..#sUpdateRollList') IS NOT NULL 
		DROP TABLE #sUpdateRollList
END
GO
