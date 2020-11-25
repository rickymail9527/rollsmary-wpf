SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessFinanceAppsPitRequest]
(
/*
	EXEC SUNERP.spa.[SetProcessFinanceAppsPitRequest] @pActionType = 'SET_PIT_RECORD',                 -- char(1)
														@pJsonData = N'[{
																		"wRowID": 0,
																		"wQRCodeID":"AAAAA",
																		"wRequestType":"234234",
																		"wCreateAgentCodeIn":"10000000015857",
																		"wCreateDialCode":"234234",
																		"wCreateTel":"234234",
																		"wTitle":"234234",
																		"wCompNo":"16",
																		"wCageCodeIn":"234234",
																		"wCrtTimestamp":"",
																		"wAgentCodeIn":"10000000015857",
																		"wAgentName":"234234",
																		"wCustType":"234234",
																		"wCustReferRID":"234234",
																		"wCustName":"234234",
																		"wCustTel":"234234",
																		"wLoginAppAgentCodeIn":"234234",
																		"wTranType":"CASHCHECKIN",
																		"wSeqNo":"234234",
																		"wTableTranRID":"234234",
																		"wShowType":"234234",
																		"wCurrCode":"234234",
																		"wAmt":"234234",
																		"wResponseRemark":"234234",
																		"wAppointmentCode":"234234",
																		"wAppointmentDT":"",
																		"wRequestID":"234234",
																		"wAuthAgentCodeIn":"234234",
																		"wIVRType":"234234",
																		"wIVRPwd":"234234",
																		"wUUID":"234234",
																		"wTicketNumber":"234234",
																		"wRecStatus":"234234",
																		"wUpdBy":"234234"
																	}, {
																		"wRowID": 0,
																		"wQRCodeID":"BBBBB",
																		"wRequestType":"435345",
																		"wCreateAgentCodeIn":"10000000015857",
																		"wCreateDialCode":"435345",
																		"wCreateTel":"435345",
																		"wTitle":"435345",
																		"wCompNo":"16",
																		"wCageCodeIn":"435345",
																		"wCrtTimestamp":"",
																		"wAgentCodeIn":"10000000015857",
																		"wAgentName":"435345",
																		"wCustType":"234234",
																		"wCustReferRID":"435345",
																		"wCustName":"435345",
																		"wCustTel":"435345",
																		"wLoginAppAgentCodeIn":"435345",
																		"wTranType":"CASHCHECKIN",
																		"wSeqNo":"435345",
																		"wTableTranRID":"435345",
																		"wShowType":"435345",
																		"wCurrCode":"435345",
																		"wAmt":"435345",
																		"wResponseRemark":"435345",
																		"wAppointmentCode":"435345",
																		"wAppointmentDT":"",
																		"wRequestID":"435345",
																		"wAuthAgentCodeIn":"435345",
																		"wIVRType":"435345",
																		"wIVRPwd":"435345",
																		"wUUID":"435345",
																		"wTicketNumber":"435345",
																		"wRecStatus":"435345",
																		"wUpdBy":"435345"
																	}]',                  -- nvarchar(max)
														@pErrCode = 0,      -- int
														@pErrMsg = '0',        -- nvarchar(200)
														@pReturnRID = 0,
														@pReturnUUID = '1' -- varchar(30)

*/
	@pActionType			CHAR(30), --
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT,
	@pReturnUUID			VARCHAR(30) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;


	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;


	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY wUUID), 
			*
		INTO
			#sDataSet_SetProcessFinanceAppsPitRequest
		FROM OPENJSON(@pJsonData) 
		WITH (
				wRowID				BIGINT,
				wQRCodeID			NVARCHAR(20),
				wRequestType		NVARCHAR(20),
				wCreateAgentCodeIn	VARCHAR(14),
				wCreateDialCode		VARCHAR(5),
				wCreateTel			VARCHAR(20),
				wTitle				NVARCHAR(50),
				wCompNo				INT,
				wCageCodeIn			VARCHAR(14),
				--wCrtTimestamp		DATETIME2(7),
				wAgentCodeIn		VARCHAR(14),
				wAgentName			NVARCHAR(100),
				--wCustType			VARCHAR(10),
				wCustReferRID		BIGINT,
				wCustName			NVARCHAR(50),
				wCustTel			VARCHAR(20),
				wLoginAppAgentCodeIn VARCHAR(14),
				wTranType			VARCHAR(20),
				wSeqNo				INT,
				wTableTranRID		BIGINT,
				wShowType			VARCHAR(5),
				wCurrCode			VARCHAR(3),
				wAmt				NUMERIC(18, 4),
				wResponseRemark		NVARCHAR(2000),
				wAppointmentCode	VARCHAR(14),
				wAppointmentDT		DATETIME2(7),
				wRequestID			BIGINT,
				wAuthAgentCodeIn	VARCHAR(14),
				wIVRType			VARCHAR(10),
				wIVRPwd				VARCHAR(64),
				wUUID				VARCHAR(30),
				wImportUUID			VARCHAR(30),
				wTicketNumber		VARCHAR(10),
				wRecStatus			CHAR(1),
				wUpdBy				BIGINT
		)


		---------------------------------------
		/* Checking */
		DECLARE @sNumOfInsert INT = 0, @sNumOfUpdate INT = 0, @sNumOfAgentCodein INT = 0, @sNumOfCompNo INT = 0;

		-- Insert or Update in a single query  
		SET @sNumOfInsert = (SELECT COUNT(wRowID) FROM #sDataSet_SetProcessFinanceAppsPitRequest WHERE wRowID = 0)
		SET @sNumOfUpdate = (SELECT COUNT(wRowID) FROM #sDataSet_SetProcessFinanceAppsPitRequest WHERE wRowID <> 0)

		IF(@sNumOfInsert > 0 AND @sNumOfUpdate> 0)
		BEGIN
				SET @pErrCode = 7018;
				SET @pErrMsg = 'ERR_INVALID_INPUT';
				RAISERROR(@pErrMsg,16,1);
		END	

		-- Check AgentCodeIn  
		SET @sNumOfAgentCodein = (SELECT COUNT(*) FROM #sDataSet_SetProcessFinanceAppsPitRequest vr 
									WHERE ISNULL(vr.wAgentCodeIn , '0') <> '0' AND vr.wAgentCodeIn <> '')
		IF(@sNumOfAgentCodein > 0)
		BEGIN
			IF(SELECT COUNT(*) FROM RollsMary.dbo.mAgent ma INNER JOIN #sDataSet_SetProcessFinanceAppsPitRequest vr ON vr.wAgentCodeIn = ma.wAgentCodeIn) < @sNumOfAgentCodein
			BEGIN
				SET @pErrCode = 4004;
				SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
				RAISERROR(@pErrMsg,16,1);
			END
		END

		---- Check CustReferRID
		SET @sNumOfAgentCodein = (SELECT COUNT(*) FROM #sDataSet_SetProcessFinanceAppsPitRequest vr 
									WHERE ISNULL(vr.wCustReferRID , '0') <> '0' AND vr.wCustReferRID <> '')
		IF(@sNumOfAgentCodein > 0)
		BEGIN
			IF(SELECT COUNT(*) FROM RollsMary.dbo.mAgent ma INNER JOIN #sDataSet_SetProcessFinanceAppsPitRequest vr ON vr.wCustReferRID = ma.wAgentCodeIn) < @sNumOfAgentCodein
			BEGIN
				SET @pErrCode = 4003;
				SET @pErrMsg = 'ERR_CUST_NOT_FOUND';
				RAISERROR(@pErrMsg,16,1);
			END
		END


		-- Check CompNo
		SET @sNumOfCompNo = (SELECT COUNT(*) FROM #sDataSet_SetProcessFinanceAppsPitRequest vr 
									WHERE ISNULL(vr.wCompNo , 0) <> 0 AND vr.wCompNo <> '')

		IF(@sNumOfCompNo > 0)
		BEGIN
		
			IF(SELECT COUNT(vr.wCompNo) FROM #sDataSet_SetProcessFinanceAppsPitRequest vr INNER JOIN RollsMary.dbo.mCompany mc ON vr.wCompNo = mc.wCompNo) < @sNumOfCompNo
			BEGIN
				SET @pErrCode = 9042;
				SET @pErrMsg = 'ERR_COMPNO_NOT_EXISTS';
				RAISERROR(@pErrMsg,16,1);
			END

		END

		-- Check CageCodeIn
		SET @sNumOfCompNo = (SELECT COUNT(*) FROM #sDataSet_SetProcessFinanceAppsPitRequest vr 
											WHERE ISNULL(vr.wCageCodeIn , '0') <> '0' AND vr.wCageCodeIn <> '')

		IF(@sNumOfCompNo > 0)
		BEGIN
			IF(SELECT COUNT(vr.wCageCodeIn) FROM #sDataSet_SetProcessFinanceAppsPitRequest vr INNER JOIN RollsMary.dbo.mCage mc ON vr.wCageCodeIn = mc.wCageCodeIn) < @sNumOfCompNo
			BEGIN
				SET @pErrCode = 4005;
				SET @pErrMsg = 'ERR_CAGE_NOT_FOUND';
				RAISERROR(@pErrMsg,16,1);
			END
		END


		-- Check Tran Type
		IF(SELECT COUNT(*) FROM  #sDataSet_SetProcessFinanceAppsPitRequest vr 
							WHERE vr.wTranType <> 'PAYCOMM'		AND	 vr.wTranType <> 'DEPOSIT'		 AND
								  vr.wTranType <> 'CASHCHECKIN'	AND	 vr.wTranType <> 'MARKERCHECKIN' AND
								  vr.wTranType <> 'WITHDRAWAL') > 0
		BEGIN
				SET @pErrCode = 7018;
				SET @pErrMsg = 'ERR_INVALID_INPUT';
				RAISERROR(@pErrMsg,16,1);
		END	

		------------------------------------------------------------------------------------------------------

		/* SetFinanceAppLivePitRequest - (SET_PIT_RECORD) */ 

		IF @pActionType = 'SET_PIT_RECORD' 
		BEGIN

			-- Check Limit
			IF(@sNumOfInsert + @sNumOfUpdate) > 5
			BEGIN
				SET @pErrCode = 9041;
				SET @pErrMsg = 'ERR_OVER_LIMIT_RECORDS';
				RAISERROR(@pErrMsg,16,1);
			END

			
			EXEC SUNERP.spa.SetFinanceAppsPitRequest @pActionType = 'I',                 -- char(1)
			                                         @pJsonData = @pJsonData,                  -- nvarchar(max)
			                                         @pErrCode = @pErrCode OUTPUT,      -- int
			                                         @pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
													 @pReturnRID = @pReturnRID OUTPUT, -- bigint
			                                         @pReturnUUID = @pReturnUUID OUTPUT -- varchar(30)
		END

		------------------------------------------------------------------------------------------------------

		/* SetFinanceAppLivePitRequest - (CANCEL_PIT_RECORD) */ 

		IF @pActionType = 'CANCEL_PIT_RECORD' 
		BEGIN
			IF(SELECT Count(wUUID) FROM #sDataSet_SetProcessFinanceAppsPitRequest) <= 0
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END	
			ELSE IF (SELECT COUNT(wUUID)
						FROM  SUNERP.dbo.FinanceAppsPitRequest falpr
						INNER JOIN #sDataSet_SetProcessFinanceAppsPitRequest  falprp ON falprp.wUUID = falpr.UUID) <= 0
			BEGIN
				SET @pErrCode = 1006;
				SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
				RAISERROR(@pErrMsg,16,1);
			END	


			EXEC SUNERP.spa.SetFinanceAppsPitRequest @pActionType = 'D',                 -- char(1)
			                                         @pJsonData = @pJsonData,                  -- nvarchar(max)
			                                         @pErrCode = @pErrCode OUTPUT,      -- int
			                                         @pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
													 @pReturnRID = @pReturnRID OUTPUT, -- bigint
			                                         @pReturnUUID = @pReturnUUID OUTPUT -- varchar(30)
		END

		------------------------------------------------------------------------------------------------------

		/* SetFinanceAppLivePitRequest - (UPDATE_PIT_RECORD) */ 

		IF @pActionType = 'UPDATE_PIT_RECORD' 
		BEGIN
			
			IF(SELECT Count(wRowID) FROM #sDataSet_SetProcessFinanceAppsPitRequest) <= 0
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END	
			ELSE IF (SELECT COUNT(wRowID)
						FROM  SUNERP.dbo.FinanceAppsPitRequest falpr
						INNER JOIN #sDataSet_SetProcessFinanceAppsPitRequest  falprp ON falprp.wRowID = falpr.RowID) <= 0
			BEGIN
				SET @pErrCode = 1006;
				SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
				RAISERROR(@pErrMsg,16,1);
			END	

			
			EXEC SUNERP.spa.SetFinanceAppsPitRequest @pActionType = 'U',                 -- char(1)
			                                         @pJsonData = @pJsonData,                  -- nvarchar(max)
			                                         @pErrCode = @pErrCode OUTPUT,      -- int
			                                         @pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
													 @pReturnRID = @pReturnRID OUTPUT, -- bigint
			                                         @pReturnUUID = @pReturnUUID OUTPUT -- varchar(30)
		END


		------------------------------------------------------------------------------------------------------
		
    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH;

	IF object_id('tempdb..#sDataSet_SetProcessFinanceAppsPitRequest') IS NOT NULL
	DROP TABLE #sDataSet_SetProcessFinanceAppsPitRequest

END

--SELECT '[SetProcessFinanceAppsPitRequest]' , @pErrMsg, @pReturnRID


GO
