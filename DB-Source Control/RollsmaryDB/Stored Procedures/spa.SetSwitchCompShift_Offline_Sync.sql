SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetSwitchCompShift_Offline_Sync]
    (
      @pParamUpdateXML XML ,
      @pMainCompNo INT ,
	  @pCompNo INT,
	  @pCageCodeIn VARCHAR(14),
	  @pCompShiftRID BIGINT,
	  @pOfflineDtlRID BIGINT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
   BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
        SET NOCOUNT ON;

		 --result set
		 --DECLARE @sReturnRowID TABLE (
		 --  RowID  BIGINT
		 --)     
		 --SELECT * FROM @sReturnRowID; RETURN
		 --end result 
	
        DECLARE @sBeginTranCount INT = 0 ,
            @sDocHandle INT,
			@sPrcRowID BIGINT,
			@sPeriodEndRid BIGINT,
			@sPeriodStartRid BIGINT,
			@sOfflineCompShiftRID BIGINT,
			@sPrcDate DATETIME ,
			@sPrcSwitchDate DATETIME ,
            @sPrcShift CHAR(1) ,
			@sPrcSwicthShift CHAR(1) ,
            @sPrcStartTime DATETIME ,
            @sPrcEndTime DATETIME;

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pParamUpdateXML;

        SELECT  *
        INTO    #sDataSet_ParamUpdate
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (	wTableName VARCHAR(50) ,
				RowID BIGINT ,
				wPrcDate DATETIME,
				wPrcSwitchDate DATETIME,
				wPrcShift CHAR(1),
				wPrcSwicthShift CHAR(1),
				wStartDateTime DATETIME,
				wEndDateTime DATETIME
		);

		SELECT	@sOfflineCompShiftRID = ds.RowID,
				@sPrcDate = ds.wPrcDate,
				@sPrcSwitchDate = ds.wPrcSwitchDate,
				@sPrcShift = ds.wPrcShift,
				@sPrcSwicthShift = ds.wPrcSwicthShift,
				@sPrcStartTime = ds.wStartDateTime,
				@sPrcEndTime = ds.wEndDateTime
        FROM	#sDataSet_ParamUpdate ds
		WHERE	ds.wTableName = 'eCompShift';

		-- Get previous shift
		SELECT	TOP 1 @sPrcRowID = ecs.RowID
		FROM	dbo.eCompShift ecs
		WHERE	ecs.wCompNo = @pCompNo 
		AND	ecs.wCageCodeIn = @pCageCodeIn
		AND ecs.wDate = @sPrcSwitchDate
		AND ecs.wShift = @sPrcSwicthShift;

		BEGIN TRY
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;				
				-- Start Update Offline Data
				;
				-- Update previous shift end datetime
				UPDATE ecs
				SET ecs.wEndDateTime = @sPrcEndTime
				FROM dbo.eCompShift ecs
				WHERE ecs.RowID = @sPrcRowID;

				-- Update current shift start datetime
				UPDATE ecs
				SET ecs.wStartDateTime = @sPrcStartTime
				FROM dbo.eCompShift ecs
				WHERE ecs.RowID = @pCompShiftRID;

				IF @sPrcShift = 1
				BEGIN
					SELECT TOP 1
                            @sPeriodStartRid = RowID
                    FROM    mSettlePeriod
                    WHERE   wPeriod = '00'
                            AND wCompNo = @pCompNo
							AND wCageCodeIn = @pCageCodeIn
                            AND wStartDate = @sPrcDate;

                    IF @sPeriodStartRid IS NOT NULL
                        AND @sPeriodStartRid != 0
                        BEGIN
							UPDATE msp
							SET msp.wStartDateTime =  @sPrcStartTime
							FROM dbo.mSettlePeriod msp
							WHERE RowID = @sPeriodStartRid;
						END;
				END

				IF @sPrcSwicthShift = 3
				BEGIN
                        SELECT TOP 1
                                @sPeriodEndRid = RowID
                        FROM    dbo.mSettlePeriod msp
                        WHERE   msp.wPeriod = '00'
                                AND msp.wCompNo = @pCompNo
								AND msp.wCageCodeIn = @pCageCodeIn
								AND msp.wEndDate = @sPrcSwitchDate;

						IF @sPeriodEndRid IS NOT NULL
							AND @sPeriodEndRid != 0
							BEGIN
								UPDATE	msp
								SET msp.wEndDateTime = @sPrcEndTime
								FROM dbo.mSettlePeriod msp
								WHERE msp.RowID = @sPeriodEndRid;
							END;
                END;
				-- End Update Offline Data
				;

				-- Start Update Mapping with Online RID 
				;
				WITH cteData (wTableName, wOnlineRID, wMappingStr) AS (
					-- Map eCompShift
					SELECT 'eCompShift' AS wTableName, @pCompShiftRID AS wOnlineRID, CAST(@sOfflineCompShiftRID AS VARCHAR(50)) AS wMappingStr
					
					UNION ALL

					-- Map copied eCompShift
					SELECT 'eCompShift' AS wTableName, RowID AS wOnlineRID, CAST(RowID AS VARCHAR(50)) + 'U' AS wMappingStr 
					FROM dbo.eCompShift ecs 
					WHERE RowID = @sPrcRowID

					UNION ALL

					-- Map new mSettlePeriod
					SELECT 'mSettlePeriod' AS wTableName, RowID AS wOnlineRID,  msp.wPeriodCodeIn AS wMappingStr
                    FROM dbo.mSettlePeriod msp
					WHERE msp.wCompNo = @pCompNo
					AND msp.wCageCodeIn = @pCageCodeIn

					UNION ALL

					-- Map copied mSettlePeriod
					SELECT 'mSettlePeriod' AS wTableName, RowID AS wOnlineRID, CAST(RowID AS VARCHAR(50)) + 'U' AS wMappingStr 
					FROM dbo.mSettlePeriod msp 
					WHERE RowID = @sPeriodStartRid 
					OR RowID = @sPeriodEndRid
				)
				UPDATE eotdm
				SET eotdm.wOnlineRID = cd.wOnlineRID
				FROM dbo.eOfflineTranDtlMapping eotdm
				INNER JOIN cteData AS cd ON cd.wTableName = eotdm.wTableName
				AND cd.wMappingStr = eotdm.wMappingStr
				WHERE eotdm.wHeadTranDtlRID = @pOfflineDtlRID;
				-- End Update Mapping with Offline RID

				IF @sBeginTranCount = 0 AND @@trancount > 0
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
					EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
						@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				END;
			ELSE
				THROW;             			
                      
		END CATCH;

		EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_ParamUpdate') IS NOT NULL
			DROP TABLE #sDataSet_ParamUpdate;
    END;

GO
