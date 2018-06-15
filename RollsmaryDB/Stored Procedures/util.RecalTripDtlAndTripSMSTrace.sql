SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalTripDtlAndTripSMSTrace](
	/*
		2018-03-31 R#46530 補全eTripDtl和eTripSMSTrace的資料，因為有些eAgentActivities的資料沒mapping到

		EXEC  [util].[RecalTripDtlAndTripSMSTrace] 99000000010141
	*/
	@pTripRid BIGINT
)
AS
BEGIN
	DECLARE @sBeginTranCount INT = 0,
		    @pMainCompNo INT = 10,
		    @pErrCode INT = 0 ,
		    @pErrMsg NVARCHAR(200),

			@sTripXMLStr         NVARCHAR(MAX),
			@sTripStartDateTime  DATETIME2(7),
			@sTripEndDateTime    DATETIME2(7),
			@sFlowGuid          UNIQUEIDENTIFIER = NEWID(),
			@sNewStatus          CHAR(1),
			@sIsNeedUpdateSMSTraceStatus CHAR(1) = 'Y';

	DECLARE @sUpdateTripDtl TABLE(
		wTripRid BIGINT,
		wParamTripRid  BIGINT, --用於傳入SetProcessTripActionFlow的wTripRid,因為如果停用Trip時,要傳null的wTripRid進去
		wTableName VARCHAR(30),
		wTableRid BIGINT,
		wAgentActivitiesRid BIGINT,
		RecordState CHAR(1),
		TripDtlRecordState CHAR(1)
	)

	DECLARE @sTripTable TABLE(
		RowID BIGINT, 
		wAgentCodeIn VARCHAR(14), 
		wTripTitle NVARCHAR(30), 
		wLocationGrp VARCHAR(15), 
		wStartDateTime DATETIME2(7), 
		wEndDateTime DATETIME2(7), 
		wRemark NVARCHAR(200), 
		wType VARCHAR(10), 
		wTripType VARCHAR(10), 
		wStatus CHAR(1), 
		wCreateDateTime DATETIME2(7), 
		wCreateBy BIGINT, 
		wUpdBy BIGINT, 
		wUpdDt DATETIME2(7)
	)

	SET @sBeginTranCount = @@trancount
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY

		INSERT INTO @sTripTable (RowID, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime, wRemark, wType, wTripType, wStatus, wCreateDateTime,
			                        wCreateBy, wUpdBy, wUpdDt)
		SELECT RowID, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime, wRemark, wType, wTripType, wStatus, wCreateDateTime,wCreateBy, wUpdBy, wUpdDt
		FROM dbo.eTrip
		WHERE RowID = @pTripRid

		--如果eTripSMSTrace裡面已經有wIsNew為Y的，就不需要再update wIsNew了，否則，需要Set為N，因為這個sp不需要發SMS
		IF EXISTS(SELECT 1 FROM dbo.eTripSMSTrace WHERE wTripRid = @pTripRid AND wIsNew = 'Y')
		BEGIN
			SET @sIsNeedUpdateSMSTraceStatus = 'N'
		END

		IF NOT EXISTS(SELECT 1 FROM @sTripTable)
		BEGIN
			RETURN;
		END
				   	                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		SELECT @sNewStatus = tt.wStatus
		FROM @sTripTable tt

		IF (@sNewStatus <> 'T')--停用後不用再找eAgentActivities
		BEGIN
			INSERT INTO @sUpdateTripDtl(wTripRid,wParamTripRid, wTableName, wTableRid,wAgentActivitiesRid,RecordState,TripDtlRecordState)
			SELECT tt.RowID, tt.RowID AS wParamTripRid,a.wTableName, a.wTableRid,a.RowID,'U','I'	
			FROM dbo.eAgentActivities AS a 
			INNER JOIN @sTripTable tt ON a.wAgentCodeIn = tt.wAgentCodeIn AND a.wLocationGrp = tt.wLocationGrp  
			LEFT JOIN dbo.eTripDtl AS dtl ON a.RowID = dtl.wAgentActivitiesRid AND dtl.wStatus = 'A'
			WHERE dtl.wAgentActivitiesRid IS NULL AND a.wStatus = 'A' AND (a.wStartDateTime > = tt.wStartDateTime AND a.wStartDateTime <= tt.wEndDateTime) AND(a.wEndDateTime IS NULL OR(a.wEndDateTime <= tt.wEndDateTime));
		END

		--不同LocationGrp時,將原先的Mapping delete
		INSERT INTO @sUpdateTripDtl(wTripRid,wParamTripRid, wTableName, wTableRid,wAgentActivitiesRid,RecordState,TripDtlRecordState)
		SELECT tt.RowID, tt.RowID AS wParamTripRid, dtl.wTableName, dtl.wTableRid,dtl.wAgentActivitiesRid,'U',	'D'
		FROM dbo.eTripDtl AS dtl 
		INNER JOIN @sTripTable tt ON dtl.wTripRid = tt.RowID 
		INNER JOIN dbo.eAgentActivities AS a ON dtl.wAgentActivitiesRid = a.RowID 
		WHERE dtl.wStatus = 'A' AND ISNULL(tt.wLocationGrp,'') <> ISNULL(a.wLocationGrp,'');

		--dbo.eTripDtl有Mapping eTrip的
		INSERT INTO @sUpdateTripDtl(wTripRid,wParamTripRid, wTableName, wTableRid,wAgentActivitiesRid,RecordState,TripDtlRecordState)
		SELECT tt.RowID, tt.RowID AS wParamTripRid, dtl.wTableName, dtl.wTableRid,dtl.wAgentActivitiesRid,'U','D'	
		FROM dbo.eTripDtl AS dtl
		INNER JOIN @sTripTable tt ON dtl.wTripRid = tt.RowID 
		INNER JOIN dbo.eAgentActivities AS a ON dtl.wAgentActivitiesRid = a.RowID 
		WHERE dtl.wStatus = 'A' AND ISNULL(tt.wLocationGrp,'') = ISNULL(a.wLocationGrp,'') AND
			 (tt.wStatus = 'T' OR tt.wStartDateTime > a.wStartDateTime OR tt.wEndDateTime < a.wStartDateTime OR (a.wEndDateTime IS NOT NULL AND  tt.wEndDateTime < a.wEndDateTime));

		SELECT @sTripXMLStr =
		(SELECT a.RowID, tt.wAgentCodeIn,td.wTableName,td.wTableRid,'MARY' AS wFromType,a.wStatus,a.wCreateDateTime,
				a.wStartDateTime,a.wEndDateTime, a.wLocationGrp, td.wTripRid AS wTripRid, tt.wUpdBy, tt.wUpdDt AS wUpdDt,a.wExpCategory, td.RecordState, 
				'TripUpdate_ReMappingTripDtl' AS wExtFlowAction, @sFlowGuid AS wFlowGuid, @sNewStatus AS wTripStatus --T時要重新Assign
		 FROM @sUpdateTripDtl td 
		 INNER JOIN	dbo.eAgentActivities AS a ON td.wAgentActivitiesRid = a.RowID 
		 INNER JOIN @sTripTable AS tt ON td.wTripRid = tt.RowID
		FOR XML RAW('Record'),ROOT('DataSet'));				     

		EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT

		IF ISNULL(@pErrMsg,'') <> ''
		BEGIN
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF(@sIsNeedUpdateSMSTraceStatus = 'Y')
		BEGIN
			--補全eTripSMSTrace資料后，不需要改變狀態，這個才不會發出SMS
			UPDATE dbo.eTripSMSTrace
			SET wIsNew = 'N'
			WHERE wTripRid = @pTripRid
		END

		IF @sBeginTranCount = 0
			AND @@trancount > 0
			BEGIN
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
	BEGIN
		RAISERROR(@pErrMsg,16,1);
	END          			
                              
END CATCH;
END
GO
