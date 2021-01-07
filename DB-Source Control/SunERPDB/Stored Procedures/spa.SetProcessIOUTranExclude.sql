SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessIOUTranExclude]

	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN	
	SET NOCOUNT ON;


	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', --  added on 30/01/2020
			@sThisTableName		VARCHAR(50) = 'IOUTranExclude', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)
			

	CREATE TABLE #DataSet_SetIOUTranExclude(
			RowNum INT,
			[RowID] [bigint] NOT NULL,
			[AgentCodeIn] [varchar] (14)  NOT NULL,
			[RefNo] [varchar] (15)  NOT NULL,
			[RefRid] [bigint] NOT NULL,
			[Amount] [numeric] (18, 4) NOT NULL,
			[Remark] [nvarchar] (200)  NOT NULL,
			[RecStatus] [char] (1)  NOT NULL,
			[CrtTimestamp] [datetime2] NOT NULL,
			[UpdBy] [bigint] NOT NULL,
			[UpdDT] [datetime2] NOT NULL,
			RecordState VARCHAR(1) NOT NULL
	)

	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64)
	)

	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken
	)
	SELECT 
	TestMode,
	NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);	   

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN

			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b

		END

		INSERT INTO #DataSet_SetIOUTranExclude
		(
		    RowNum,
		    RowID,
		    AgentCodeIn,
		    RefNo,
		    RefRid,
		    Amount,
		    Remark,
		    RecStatus,
		    CrtTimestamp,
		    UpdBy,
		    UpdDT,
			RecordState
		)
        SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
               RowID,
               AgentCodeIn,
               RefNo,
               RefRid,
               Amount,
               Remark,
               RecStatus,
               CrtTimestamp,
               UpdBy,
               UpdDT,
               RecordState
        FROM OPENJSON(@pJson) WITH (
			[RowID] [BIGINT] '$.RowID',
			[AgentCodeIn] [varchar] (14) '$.AgentCodeIn',
			[RefNo] [varchar] (15) '$.RefNo',
			[RefRid] [bigint] '$.RefRid',
			[Amount] [numeric] (18, 4) '$.Amount',
			[Remark] [nvarchar] (200) '$.Remark',
			[RecStatus] [char] (1) '$.RecStatus',
			[CrtTimestamp] [datetime2]'$.CrtTimestamp',
			[UpdBy] [bigint] '$.UpdBy',
			[UpdDT] [datetime2] '$.UpdDT',
			RecordState VARCHAR(1)'$.RecordState'
		)





		
	;WITH cteAllIOUTran AS (
				  SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
					wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wBPlayRefNo, wCreditDay, wRateType, wFxRate, wIsVoid, wStatus ,
					eit.wSourceCurrCode, eit.wSourceFxRate			
					FROM RollsMary.dbo.eIOUTran AS eit
				  UNION ALL
				  SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
					wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wBPlayRefNo, wCreditDay, wRateType, wFxRate, wIsVoid, wStatus ,
					vit.wSourceCurrCode, vit.wSourceFxRate
					FROM RollsMary.arch.vwIOUTran AS vit
			),cteAllSpecialIOUTran AS (
				SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
				wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wType, wCreditDay, wRateType, wFxRate, wIsVoid, wStatus,
				esit.wSourceCurrCode,esit.wSourceFxRate
				FROM RollsMary.dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
				wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wType, wCreditDay, wRateType, wFxRate, wIsVoid, wStatus ,
				vsit.wSourceCurrCode, vsit.wSourceFxRate
				FROM RollsMary.arch.vwSpecialIOUTran AS vsit
			), cteIOUTran AS (
				SELECT   wRefNo,wCurrCode,wAmount,iou.wTotSetAmt,wTranType,wStatus,wIsVoid 
				FROM cteAllIOUTran iou
				LEFT JOIN	cteIOUPenalty ioup ON iou.RowID = ioup.wIOURid
				WHERE RIGHT(iou.wTranType, 1) = 'O' 
						AND	ISNULL(iou.wIsVoid,'N') = 'N'    
						AND (iou.wStatus = 'O' OR ISNULL(ioup.wCurPenalty, 0) > 0)  
				UNION all
				SELECT TOP 100  wRefNo,wCurrCode,wAmount,siou.wTotSetAmt,wTranType,wStatus,wIsVoid 
				FROM cteAllSpecialIOUTran siou
				 LEFT JOIN		cteSIOUPenalty sioup ON siou.RowID = sioup.wIOURid
				 WHERE  siou.wType In ('F','Y')
						AND siou.wTranType IN ('SO','IO','CIO')	
						AND (siou.wStatus = 'O' OR ISNULL(sioup.wCurPenalty, 0) > 0)   
			)
			SELECT COUNT(1) FROM #DataSet_SetIOUTranExclude dsIOUte		
			INNER JOIN cteIOUTran cteiou ON cteiou.wRefNo=dsIOUte.RefNo AND (cteiou.wAmount - cteiou.wTotSetAmt) > 0 




	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #DataSet_SetIOUTranExclude))
			BEGIN
				IF (SELECT RecordState FROM #DataSet_SetIOUTranExclude WHERE RowNum = @sLoopStart) = 'I' BEGIN

				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #DataSet_SetIOUTranExclude SET RowID=@sRowID WHERE RowNum = @sLoopStart 
								
					INSERT INTO dbo.IOUTranExclude
					(
					    RowID,
					    AgentCodeIn,
					    RefNo,
					    RefRid,
					    Amount,
					    Remark,
					    RecStatus,
					    CrtTimestamp,
					    UpdBy,
					    UpdDT
					)				
					SELECT RowID,
                           AgentCodeIn,
                           RefNo,
                           RefRid,
                           Amount,
                           Remark,
                           RecStatus,
                           CrtTimestamp,
                           UpdBy,
                           UpdDT		
					FROM #DataSet_SetIOUTranExclude
					WHERE 
						RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetIOUTranExclude where RowNum = @sLoopStart) = 'U' BEGIN
							
							
							UPDATE 
								ite
							SET 	
							ite.RefNo=tmp.RefNo,
							ite.RefRid=tmp.RefRid,
							ite.Amount=tmp.Amount,
							ite.Remark=tmp.Remark,
							ite.RecStatus=tmp.RecStatus,
							ite.UpdBy=tmp.UpdBy,
							ite.UpdDT=tmp.UpdDT
							FROM dbo.IOUTranExclude ite
							INNER JOIN #DataSet_SetIOUTranExclude tmp 
								ON tmp.RowID = ite.RowID
							WHERE tmp.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetIOUTranExclude where RowNum = @sLoopStart) = 'D' BEGIN
				

					UPDATE 
						ite
					SET 
                       RecStatus='T' ,
							UpdDT=tmp.UpdDT,
							UpdBy=tmp.UpdBy		
					FROM dbo.IOUTranExclude ite
					INNER JOIN #DataSet_SetIOUTranExclude tmp 
						ON tmp.RowID = ite.RowID
					WHERE tmp.RowNum = @sLoopStart 


				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;


			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #DataSet_SetIOUTranExclude		
		END
		

   
	END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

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
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#DataSet_SetPreferenceScene') IS NOT NULL
        DROP TABLE #DataSet_SetPreferenceScene;
END
GO
