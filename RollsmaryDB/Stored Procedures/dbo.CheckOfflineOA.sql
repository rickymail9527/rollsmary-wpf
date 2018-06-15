SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[CheckOfflineOA]
    (
      @pLastOfflineDateTime DATETIME2 ,
      @pCompNo INT ,
      @pMainCompNo INT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sOfflineOAData TABLE
            (
              wOARefNo VARCHAR(15) ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wTranType VARCHAR(5) ,
              wIOUType VARCHAR(10) ,
              wRefNo VARCHAR(15) ,
              wCurrCode VARCHAR(3) ,
              wAmount NUMERIC(18, 4) ,
              wPenaltyRtnAmount NUMERIC(18, 4) ,
              wReturnType VARCHAR(10) ,
              wRollSource VARCHAR(15)
            );

        DECLARE @sIOUTranOAData TABLE
            (
              wOARefNo VARCHAR(15) ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wTranType VARCHAR(5) ,
              wIOUType VARCHAR(10) ,
              wRefNo VARCHAR(15) ,
              wCurrCode VARCHAR(3) ,
              wAmount NUMERIC(18, 4) ,
              wPenaltyRtnAmount NUMERIC(18, 4) ,
              wReturnType VARCHAR(10) ,
              wRollSource VARCHAR(15)
            );

        DECLARE @sIsError CHAR(1) = 'N',
			 @sOARefNo VARCHAR(15),
			 @sRefNo VARCHAR(15);

        SET @pErrMsg = ISNULL(@pErrMsg, '');

        INSERT  INTO @sOfflineOAData
                SELECT  oa.wOARefNo ,
                        oa.wCompNo ,
                        oa.wCageCodeIn ,
                        oa.wTranType ,
                        oa.wIOUType ,
                        oa.wRefNo ,
                        oa.wCurrCode ,
                        oa.wAmount ,
                        oa.wPenaltyRtnAmount ,
                        oa.wReturnType ,
                        oa.wRollSource
                FROM    dbo.eOfflineOA oa
                WHERE   oa.wCurDateTime >= @pLastOfflineDateTime
                        AND oa.wCompNo = @pCompNo;

        INSERT  INTO @sIOUTranOAData
                SELECT  oa.wOARefNo ,
                        iou.wCompNo ,
                        iou.wCageCodeIn ,
                        iou.wTranType ,
                        iou.wIOUType ,
                        iou.wRefNo ,
                        iou.wCurrCode ,
                        iou.wAmount ,
                        iou.wPenaltyRtnAmount ,
                        iou.wReturnType ,
                        iou.wRollSource
                FROM    dbo.eIOUTran iou
                        INNER JOIN dbo.eIOUTranOA oa ON ( oa.wIOURID = iou.RowID )
                WHERE   oa.wCurDateTime >= @pLastOfflineDateTime
                        AND oa.wCompNo = @pCompNo;
	   
        BEGIN TRY

            WITH    cteOfflineCnt
                      AS ( SELECT   COUNT(1) AS wRecordCount
                           FROM     @sOfflineOAData
                         ),
                    cteIOUTranOA
                      AS ( SELECT   COUNT(1) AS wRecordCount
                           FROM     @sIOUTranOAData
                         )
                SELECT  @sIsError = 'Y'
                FROM    cteOfflineCnt coc ,
                        cteIOUTranOA cio
                WHERE   coc.wRecordCount != cio.wRecordCount;

            IF ( @sIsError = 'Y' )
                BEGIN
                    RAISERROR('Numbers of OA record do not match.', 16, 1);
                END;

            SELECT TOP 1
                    @sIsError = 'Y'
            FROM    @sOfflineOAData oa
                    FULL OUTER JOIN @sIOUTranOAData iou ON ( oa.wOARefNo = iou.wOARefNo
                                                             AND oa.wRefNo = iou.wRefNo
                                                           )
            WHERE   ( oa.wOARefNo IS NULL
                      AND oa.wRefNo IS NULL
                    )
                    OR ( iou.wOARefNo IS NULL
                         AND iou.wRefNo IS NULL
                       );

            IF ( @sIsError = 'Y' )
                BEGIN
                    RAISERROR('Missing OA record is found.', 16, 1);
                END;

            SELECT TOP 1
                    @sIsError = 'Y',
				@sRefNo = iou.wRefNo,
				@sOARefNo = iou.wOARefNo
            FROM    @sOfflineOAData oa
                    INNER JOIN @sIOUTranOAData iou ON ( oa.wOARefNo = iou.wOARefNo
                                                        AND oa.wRefNo = iou.wRefNo
                                                      )
            WHERE   ISNULL(oa.wTranType, '') != ISNULL(iou.wTranType, '')
                    OR ISNULL(oa.wIOUType, '') != ISNULL(iou.wIOUType, '')
                    OR ISNULL(oa.wCurrCode, '') != ISNULL(iou.wCurrCode, '')
                    OR ISNULL(oa.wAmount, 0) != ISNULL(iou.wAmount, 0)
                    OR ISNULL(oa.wPenaltyRtnAmount, 0) != ISNULL(iou.wPenaltyRtnAmount, 0)
                    OR ISNULL(oa.wReturnType, '') != ISNULL(iou.wReturnType, '')
                    OR ISNULL(oa.wRollSource, '') != ISNULL(iou.wRollSource, '');

            IF ( @sIsError = 'Y' )
                BEGIN
				DECLARE @sErrMsg varchar(100) = 'OA Ref No : ' + @sOARefNo + ', RefNo : ' + @sRefNo + ', Data is incorrect.';
                    RAISERROR(@sErrMsg, 16, 1);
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
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@sErrorNum, 0) = 0
                BEGIN
                    SET @sErrorNum = 70001;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;           			
                              
        END CATCH;

    END;
GO
