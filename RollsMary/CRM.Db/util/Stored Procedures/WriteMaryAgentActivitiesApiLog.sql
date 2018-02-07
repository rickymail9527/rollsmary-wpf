CREATE PROCEDURE [util].[WriteMaryAgentActivitiesApiLog](
/*
	用於寫到RollsMary_Sync.dbo.ApiLog
	select top 10 *  from eBooking ORDER BY wCrtDt desc
	EXEC [util].[WriteMaryAgentActivitiesApiLog] 10000000008855,'HOTEL','A'
	SELECT TOP 10 * FROM [RollsMary_Sync].[dbo].[eApiLog] ORDER BY [wCurDateTime] desc
*/
	--@pTableName VARCHAR(30),
    @pBookingRid  BIGINT,
	@pBookingType VARCHAR(30) --@pBookingType='eGift'時,從wTableName = 'eGift'取值, @pBookingType='eContactTranParticipant'時,從eContactTranParticipant取值
)AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0;
    SET @sBeginTranCount = @@trancount;

	BEGIN TRY
		IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		DECLARE @sDataStr NVARCHAR(MAX),
			@sSysDateTime DATETIME = SYSDATETIME(),
			@sBookingStatus VARCHAR(10),
			@sAgentCodeIn	VARCHAR(10),
			@sRowID AS			BIGINT;
		SET @sDataStr = CONCAT('{"pBookingRid":"', @pBookingRid,
														'","pBookingType":"', @pBookingType,
														'","pBookingStatus":"', @sBookingStatus,
													'""}');

		IF(@pBookingType='eGift')
		BEGIN
			SELECT @sAgentCodeIn = eb.wReqAgentCodeIn 
					FROM [CRM].[dbo].[eGift] AS eb 
					WHERE eb.RowID = @pBookingRid;			
		END
		ELSE IF( @pBookingType='eContactTranParticipant')
		BEGIN
			SELECT @sAgentCodeIn = ctp.wAgentCodeIn
				FROM [CRM].[dbo].[eContactTranParticipant] AS ctp
				WHERE ctp.RowID = @pBookingRid;
		END
		ELSE
		BEGIN
			SELECT @sAgentCodeIn = eb.wReqAgentCodeIn 
					FROM [CRM].[dbo].[eBooking] AS eb 
					WHERE eb.RowID = @pBookingRid;
		END

		--OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉  2018-01-29
		--IF ([RollsMary].[dbo].[fnIsMDAgent](@sAgentCodeIn) = 1)
		--BEGIN
		EXEC [RollsMary].spa.GetRowID 10, 'eApiLog', @sRowID OUTPUT
		INSERT INTO [RollsMary_Sync].[dbo].[eApiLog](
						[RowID]
						,[wCurDateTime]
						,[wApiName]
						,[wQueryStr]
						,[wPostData]
						,[wTranType]
						,[wSrc]
						,[wResponse]
						,[wFailCnt]
						,[wReferRID]
						,[wStatus]
						,[wUpdDt]
						,[wActionDt]
						,[wType]
						,[wQueueType]
						,[wPriority])
				VALUES(@sRowID,
						@sSysDateTime,
						'CRM_TO_MARY_AGENT_ACTIVITE',
						@pBookingType,
						@sDataStr,
							'O',
							'CRM',
							'',
							0,
							@pBookingRid,
							'O',
							NULL,
							NULL,
							'',
							'CRM_TRIP',
							'5'
						);
		--END
		--ELSE
		--BEGIN
		--	PRINT('[fnIsMDAgent]=false')
		--END

		IF @sBeginTranCount = 0  AND @@trancount > 0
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
				@sErrMessageLog NVARCHAR(4000),
				@pErrCode INT = 0,
				@pErrMsg NVARCHAR(200);
	        
		SELECT  @sErrorNum = ERROR_NUMBER() ,
				@sCatchErrorMessage = ERROR_MESSAGE() ,
				@xstate = XACT_STATE() ,
				@sProcedureName = OBJECT_NAME(@@PROCID);
			
		IF ISNULL(@pErrCode, 0) = 0
			BEGIN
				SET @pErrCode = 999;
			END;
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
		IF @sBeginTranCount = 0
			AND ( @xstate = 1
					OR @xstate = -1
				)
			BEGIN
			-- transaction created within this sp
				ROLLBACK;
			END;
	        
		-- Write Log
		EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END CATCH;
END