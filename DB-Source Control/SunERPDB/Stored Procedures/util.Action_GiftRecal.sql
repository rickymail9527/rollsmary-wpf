SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[Action_GiftRecal]
(
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	CREATE TABLE #tmpAgent (
		AgentCodeIn varchar(14) NOT NULL,
		RowNumber bigint NOT NULL
	)

	CREATE TABLE #tmpAgentAccountTypeTranV2 (
		RowID BIGINT NOT NULL,
		wDate DATE NOT NULL,
		wAgentCodeIn varchar(14) NOT NULL,
		wAccountTypeFm  [VARCHAR](10),
		wAccountTypeTo  [VARCHAR](10),
		wStatus [VARCHAR](10),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		RowNumber bigint NOT NULL
	)

	;WITH cteLineGrp AS (
	SELECT mclg.wLineGrp 
	FROM RollsMary.dbo.mCompanyLineGrp mclg
	WHERE mclg.wLineGrp <> ''
	AND mclg.wExpireYearMth = ''
	), cteAgent AS (
		SELECT ma.wAgentCodeIn FROM RollsMary.dbo.mAgent ma
		LEFT JOIN cteLineGrp c
			ON c.wLineGrp = ma.wLineGrp
		LEFT JOIN cteLineGrp cc
			ON cc.wLineGrp = ma.wShareGrp
		WHERE ma.wType = 'AGENT'
			AND ma.wStatus IN ('A' , 'I')
			AND c.wLineGrp IS NULL
			AND cc.wLineGrp IS NULL
	)
	INSERT INTO #tmpAgent
	(
		AgentCodeIn,
		RowNumber
	)
	SELECT wAgentCodeIn, ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)
	FROM (
		SELECT DISTINCT eaatt.wAgentCodeIn
		FROM RollsMary.dbo.eAgentAccountTypeTranV2 eaatt
		INNER JOIN cteAgent ca ON ca.wAgentCodeIn = eaatt.wAgentCodeIn
		--WHERE wAgentCodeIn = '3700023471'
	) tmp


	BEGIN TRY
		DECLARE @CurrentIndex bigint,
				@TotalCount BIGINT,
				@AcctTypeTranJSON NVARCHAR(MAX);

		SELECT @CurrentIndex = 1, @TotalCount = COUNT(1) FROM #tmpAgent
		
		--log
		--SELECT * FROM #tmpAgent

		WHILE @CurrentIndex <= @TotalCount
		BEGIN
			TRUNCATE TABLE #tmpAgentAccountTypeTranV2

			INSERT INTO #tmpAgentAccountTypeTranV2
			(
				RowID,
				wDate,
				wAgentCodeIn,
				wAccountTypeFm,
				wAccountTypeTo,
				wStatus,
				wUpdBy,
				wUpdDt,
				RowNumber
			)
			SELECT eaatt.RowID,
				eaatt.wDate,
				eaatt.wAgentCodeIn,
				eaatt.wAccountTypeFm,
				eaatt.wAccountTypeTo,
				eaatt.wStatus,
				eaatt.wUpdBy,
				eaatt.wUpdDt,
				ROW_NUMBER() OVER (ORDER BY eaatt.RowID)
			FROM RollsMary.DBO.eAgentAccountTypeTranV2 eaatt
			INNER JOIN #tmpAgent tmp ON tmp.AgentCodeIn = eaatt.wAgentCodeIn
			WHERE tmp.RowNumber = @CurrentIndex
			--log
			--SELECT * FROM #tmpAgentAccountTypeTranV2
	
			DECLARE @CurrentIndexTran bigint,
					@TotalCountTran BIGINT;

	
			SELECT @CurrentIndexTran = 1, @TotalCountTran = COUNT(1) FROM #tmpAgentAccountTypeTranV2

			WHILE @CurrentIndexTran <= @TotalCountTran
			BEGIN
				--calculate gift
				SET @AcctTypeTranJSON = (
					SELECT * FROM
					#tmpAgentAccountTypeTranV2 WHERE RowNumber = @CurrentIndexTran
					FOR JSON PATH
				)
				--log
				--SELECT @CurrentIndexTran, @AcctTypeTranJSON
				
				EXEC spa.Action_GiftAccountTypeUpgradeIssuance @pBaseJson = NULL,                 -- nvarchar(max)
															   @pAgentAccountTypeTranJson = @AcctTypeTranJSON, -- nvarchar(max)
															   @pReturnResultSet = 'N',           -- char(1)
															   @pErrCode = @pErrCode OUTPUT,     -- int
															   @pErrMsg = @pErrMsg OUTPUT        -- nvarchar(200)
			
				IF @pErrCode > 0
				BEGIN
					;THROW @pErrCode, @pErrMsg, 1;
				END

				SET @CurrentIndexTran = @CurrentIndexTran + 1
			END

			SET @CurrentIndex = @CurrentIndex + 1
		END

	END TRY
	BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;

        IF @pErrMsg = ''
        BEGIN
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
        END;

		DROP TABLE IF EXISTS #tmpAgent, #tmpAgentAccountTypeTranV2
	END CATCH
	DROP TABLE IF EXISTS #tmpAgent, #tmpAgentAccountTypeTranV2
END
GO
