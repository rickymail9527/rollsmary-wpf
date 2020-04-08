SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetRolling_Offline_Sync]
    (
      @pParamUpdateXML XML ,
      @pCompNo INT ,
      @pRollTranDtlRID BIGINT ,
      @pRollTranRID BIGINT ,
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
            @sDocHandle INT ,
            @sDocHandleRollTranDtl INT;

        DECLARE @wDailyBal NUMERIC(22, 4) ,
            @wCageDailyBal NUMERIC(22, 4) ,
            @wCardCode NVARCHAR(5) ,
            @wDate DATETIME ,
            @wAgentCodeIn VARCHAR(14) ,
            @wCompNo INT ,
            @wCurrCode VARCHAR(3) ,
            @wChipType VARCHAR(3) ,
            @wRolling NUMERIC(22, 4);

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pParamUpdateXML;

        SELECT  *
        INTO    #sDataSet_ParamUpdate
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (	wTableName VARCHAR(50) ,
				wNewTran INT ,
				wDate DATETIME ,
				wInDateTime DATETIME ,
				wShift CHAR(1) ,
				wPeriodCodeIn VARCHAR(30) ,
				wUpdDt DATETIME ,
				wRollDateTime DATETIME ,
				wAgentCodeIn VARCHAR(14) ,
				wCompNo INT ,
				wCardCode NVARCHAR(5) ,
				wCurrCode VARCHAR(3) ,
				wRolling NUMERIC(22, 4) ,
				wChipType VARCHAR(1),
				wGuid VARCHAR(30)
		);

        SET @pRollTranRID = ISNULL(@pRollTranRID, 0);
        SET @pRollTranDtlRID = ISNULL(@pRollTranDtlRID, 0);

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
            IF ( @pRollTranDtlRID > 0
                 AND @pRollTranDtlRID > 0
               )
                BEGIN
					
					-- Start Update Offline Data
					;

					--Update eRollTran
                    UPDATE  ert
                    SET     ert.wDate = CASE WHEN dpu.wNewTran = 1
                                             THEN dpu.wDate
                                             ELSE ert.wDate
                                        END ,
                            ert.wInDateTime = CASE WHEN dpu.wNewTran = 1
                                                   THEN dpu.wInDateTime
                                                   ELSE ert.wInDateTime
                                              END ,
                            ert.wShift = CASE WHEN dpu.wNewTran = 1
                                              THEN dpu.wShift
                                              ELSE ert.wShift
                                         END ,
                            ert.wPeriodCodeIn = CASE WHEN dpu.wNewTran = 1
                                                     THEN dpu.wPeriodCodeIn
                                                     ELSE ert.wPeriodCodeIn
                                                END ,
                            ert.wUpdDt = dpu.wUpdDt
                    FROM    dbo.eRollTran ert
                            INNER JOIN #sDataSet_ParamUpdate dpu ON dpu.wTableName = 'eRollTran'
                    WHERE   ert.RowID = @pRollTranRID;

                    SELECT  @wDate = dpu.wDate ,
                            @wAgentCodeIn = dpu.wAgentCodeIn ,
                            @wCompNo = dpu.wCompNo ,
                            @wCardCode = dpu.wCardCode ,
                            @wCurrCode = dpu.wCurrCode ,
                            @wChipType = dpu.wChipType ,
                            @wRolling = dpu.wRolling
                    FROM    #sDataSet_ParamUpdate dpu
                    WHERE   dpu.wTableName = 'eRollTranDtl';

					-- calc data for eRollTranDtl
                    SET @wDailyBal = ISNULL(( SELECT    SUM(d.wRolling)
                                              FROM      eRollTran m
                                                        INNER JOIN eRollTranDtl d ON m.wTranNo = d.wTranNo
                                              WHERE     m.wAgentCodeIn = @wAgentCodeIn
                                                        AND m.wCardCode = @wCardCode
                                                        AND m.wCurrCode = @wCurrCode
                                                        AND d.wDate = @wDate
							--如果不等於B數 SELECT '' 加 BX = 偷食
                                                        AND ( ( @wChipType = 'A'
                                                              AND ISNULL(m.wShowType,
                                                              '') IN ( '',
                                                              'BX', 'E' )
                                                              )
                                                              OR ( @wChipType = 'B'
                                                              AND ISNULL(m.wShowType,
                                                              '') IN ( 'B',
                                                              'BG', 'BE' )
                                                              )
                                                            )
                                            ), 0) + @wRolling;

                    SET @wCageDailyBal = ISNULL(( SELECT    SUM(d.wRolling)
                                                  FROM      eRollTran m
                                                            INNER JOIN eRollTranDtl d ON m.wTranNo = d.wTranNo
                                                  WHERE     m.wAgentCodeIn = @wAgentCodeIn
                                                            AND m.wCompNo = @wCompNo 
							--AND d.wCageCodeIn = @wCageCodeIn
                                                            AND m.wCardCode = @wCardCode
                                                            AND m.wCurrCode = @wCurrCode
                                                            AND d.wDate = @wDate
                                                            AND ( ( @wChipType = 'A'
                                                              AND ISNULL(m.wShowType,
                                                              '') IN ( '',
                                                              'BX', 'E' )
                                                              )
                                                              OR ( @wChipType = 'B'
                                                              AND ISNULL(m.wShowType,
                                                              '') IN ( 'B',
                                                              'BG', 'BE' )
                                                              )
                                                              )
                                                ), 0) + @wRolling;

					--Update eRollTranDtl
                    UPDATE  ertd
                    SET     ertd.wDate = dpu.wDate ,
                            ertd.wShift = dpu.wShift ,
                            ertd.wRollDateTime = dpu.wRollDateTime ,
                            ertd.wDailyBal = @wDailyBal ,
                            ertd.wCageDailyBal = @wCageDailyBal
                    FROM    dbo.eRollTranDtl ertd
                            INNER JOIN #sDataSet_ParamUpdate dpu ON dpu.wTableName = 'eRollTranDtl'
                    WHERE   ertd.RowID = @pRollTranDtlRID;

					-- End Update Offline Data
					;

					-- Start Update Mapping with Online RID 
					;
					
					WITH cteData (wTableName, wOnlineRID, wMappingStr) AS (
						-- Map eRollTran
						SELECT 'eRollTran' AS wTableName, ert.RowID AS wOnlineRID, ertd.wGuid AS wMappingStr
						FROM dbo.eRollTran AS ert
						INNER JOIN dbo.eRollTranDtl AS ertd ON ertd.wTranNo = ert.wTranNo
						AND ertd.RowID = @pRollTranDtlRID
						WHERE ert.RowID = @pRollTranRID

						UNION ALL

						-- Map eRollTranDtl
						SELECT 'eRollTranDtl' AS wTableName, ertd.RowID AS wOnlineRID, ertd.wGuid AS wMappingStr
                        FROM dbo.eRollTranDtl AS ertd
						WHERE ertd.RowID = @pRollTranDtlRID

						UNION ALL
                        
						-- Map eRollTranDtlRatio
						SELECT 'eRollTranDtlRatio' AS wTableName, ertdr.RowID AS wOnlineRID, ertd.wGuid + ertdr.wRollTypeCode
						FROM dbo.eRollTranDtlRatio AS ertdr
						INNER JOIN dbo.eRollTranDtl AS ertd ON ertd.RowID = ertdr.wReferRID 
						AND ertd.RowID = @pRollTranDtlRID

						UNION ALL

						-- Map eRollTranDtlSourceRatio
						SELECT 'eRollTranDtlSourceRatio' AS wTableName, ertdsr.RowID AS wOnlineRID, ertd.wGuid + ertdsr.wSourceTypeCode
						FROM dbo.eRollTranDtlSourceRatio AS ertdsr
						INNER JOIN dbo.eRollTranDtl AS ertd ON ertd.RowID = ertdsr.wReferRID
						AND ertd.RowID = @pRollTranDtlRID
					)
					UPDATE eotdm
					SET eotdm.wOnlineRID = cd.wOnlineRID
					FROM dbo.eOfflineTranDtlMapping AS eotdm
					INNER JOIN cteData AS cd ON cd.wTableName = eotdm.wTableName
					AND cd.wMappingStr = eotdm.wMappingStr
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
                    EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProcedureName,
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
