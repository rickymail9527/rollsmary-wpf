SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetWinLoss_PLACE_Offline_Sync]
	(
      @pParamUpdateXML XML ,
      @pCompNo INT ,
	  @pCustWinLossRID BIGINT ,
	  @pOfflineDtlRID BIGINT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	--result set
	--DECLARE @sReturnRowID TABLE (
	--RowID  BIGINT
	--)     
	--SELECT * FROM @sReturnRowID; RETURN
	--end result 

	DECLARE @sBeginTranCount INT = 0 ,
		@sDocHandle INT,
		@sRollTranRID BIGINT,
		@sRollTranRecCount INT;

	SET @sBeginTranCount = @@trancount;
	SELECT  @pErrCode = 0 ,
			@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pParamUpdateXML;

    SELECT  *
    INTO    #sDataSet_ParamUpdate
    FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (	wTableName VARCHAR(50) ,
			RowID BIGINT,
			wDate DATE
		 );

	SELECT @sRollTranRecCount = COUNT(*) FROM #sDataSet_ParamUpdate WHERE wTableName = 'eRollTran';

	IF @sRollTranRecCount > 0
	BEGIN
		SELECT TOP 1 @sRollTranRID = ert.RowID
		FROM RollsMary.dbo.eCustWinLossTran ecwlt
		INNER JOIN RollsMary.dbo.eRollTran ert ON ert.RowID = ecwlt.wRollTranNo
		WHERE ecwlt.RowID = @pCustWinLossRID
	END;

    BEGIN TRY
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

			-- Start Update Offline Data
			;			
			-- Only RollTran is inserted during SetWinLoss_PLACE
			-- Using wRollTranNo in new eCustWinLossTran to update eRollTran			
			IF (@sRollTranRecCount > 0)
			BEGIN
				UPDATE ert
				SET ert.wDate = sdspu.wDate
				FROM RollsMary.dbo.eRollTran ert
				INNER JOIN #sDataSet_ParamUpdate sdspu ON sdspu.wTableName = 'eRollTran'
				WHERE ert.RowID = @sRollTranRID;
			END;
			--eCustWinLoss Datas do not have any column to update because all the source is from client	
			-- End Update Offline Data
			;

			-- Start Update Mapping with Online RID 
			-- Only wTranNo will be used to map for eRollTran in SetWinLoss_PLACE 
			;
				WITH cteData (wTableName, wOnlineRID, wMappingStr) AS (
					-- Map eRollTran
					SELECT 'eRollTran' AS wTableName, @sRollTranRID AS wOnlineRID, CAST(sdspu.RowID AS VARCHAR(50)) AS wMappingStr
					FROM #sDataSet_ParamUpdate sdspu
					WHERE sdspu.wTableName = 'eRollTran'
					AND @sRollTranRecCount > 0

					UNION ALL

					-- Map eCustWinLossTran
					SELECT 'eCustWinLossTran' AS wTableName, RowID AS wOnlineRID, wGuid AS wMappingStr
					FROM RollsMary.dbo.eCustWinLossTran ecwlt
					WHERE ecwlt.RowID = @pCustWinLossRID

					UNION ALL

					-- Map eCustWinLossDtl
					SELECT 'eCustWinLossDtl' AS wTableName, ecwld.RowID AS wOnlineRID, ecwlt.wGuid + '_' + ecwlt.wTableCodeIn + '_' + CAST(ecwld.wSeatID AS VARCHAR(50)) AS wMappingStr
					FROM RollsMary.dbo.eCustWinLossTran ecwlt
					INNER JOIN RollsMary.dbo.eCustWinLossDtl ecwld ON ecwld.wCustWinLossTranRID = ecwlt.RowID
					WHERE ecwlt.RowID = @pCustWinLossRID

					UNION ALL

					-- Map eCustWinLossDtl_Draft
					SELECT 'eCustWinLossDtl_Draft' AS wTableName, ecwldd.RowID AS wOnlineRID, ecwlt.wGuid AS wMappingStr
					FROM RollsMary.dbo.eCustWinLossTran ecwlt
					INNER JOIN RollsMary.dbo.eCustWinLossDtl_Draft ecwldd ON ecwldd.wCustWinLossTranRID = ecwlt.RowID
					WHERE ecwlt.RowID = @pCustWinLossRID
				)
				UPDATE eotdm
				SET eotdm.wOnlineRID = cd.wOnlineRID
				FROM RollsMary.dbo.eOfflineTranDtlMapping eotdm
				INNER JOIN  cteData cd ON cd.wTableName = eotdm.wTableName AND cd.wMappingStr = eotdm.wMappingStr
				WHERE eotdm.wHeadTranDtlRID = @pOfflineDtlRID;
			-- End Update Mapping with Offline RID
			;

        IF @sBeginTranCount = 0
            AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK;
                ELSE
                    COMMIT;
            END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET @sErrorNum = ERROR_NUMBER();
        SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate != 0
                    ROLLBACK;

                -- Write Log
                EXEC RollsMary.spa.WriteErrorLog @pCompNo, @pCompNo, @sProcedureName,
                    @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW;             			
                      
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_ParamUpdate') IS NOT NULL
        DROP TABLE #sDataSet_ParamUpdate;
END
GO
