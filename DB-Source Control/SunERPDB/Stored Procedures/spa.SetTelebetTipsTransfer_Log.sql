SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE  [spa].[SetTelebetTipsTransfer_Log]    (
      @pJson NVARCHAR(MAX)       	
	  , @pActionType CHAR(1) -- Insert/Update/Delete
	  , @pMainCompNo INT
	  , @pNonceToken VARCHAR(64) = NULL
      , @pErrCode INT = 0 OUTPUT 
      , @pErrMsg NVARCHAR(200) OUTPUT
	  , @pReturnRID BIGINT =0 OUTPUT
    )
AS
BEGIN
	--//============================================
	--//
	--//============================================
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	CREATE TABLE #sDataSet_TelebetTipsTransferLog 
		(			
			wRowNum				BIGINT
			,RowID				BIGINT
			,eChipTran_wGuid	varchar(30)
			,action_PitYear		varchar(4)
			,action_PitMonth	varchar(2)
			,action_CurrCode	varchar(3)
			,action_Ratio		numeric(18, 4)
			,CrtTimestamp		datetime2(7)
			,RecordState		VARCHAR(1)
		)
				
        DECLARE @sThisTableName VARCHAR(50) = 'TelebetTipsTransfer_Log' ;
        DECLARE @sBeginTranCount	INT = 0 ;
		DECLARE @sRecCount			INT = 0;
		DECLARE @sCurrIndex			INT = 1;
				 
		DECLARE @sRowID				BIGINT = 0;


        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
              

        INSERT INTO 
			#sDataSet_TelebetTipsTransferLog
        SELECT 
			 wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) 
			, *
        FROM OPENJSON(@pJson)		
			WITH (
				 RowID BIGINT
				 , eChipTran_wGuid varchar(30)
				 , action_PitYear varchar(4)
				 , action_PitMonth varchar(2)
				 , action_CurrCode varchar(3)
				 , action_Ratio numeric(18, 4)
				 , CrtTimestamp datetime2(7)
				 , RecordState VARCHAR(1)
			 );      
			 
			             
	--//============================================
	--//get Row ID
	--//============================================
		SELECT TOP 1
			@sRowID = RowID
		FROM
			#sDataSet_TelebetTipsTransferLog AS sue;
						
	--//============================================
        BEGIN TRY	        
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			------------------------------------------------------------------------------------------------
			IF @pActionType = 'I'
				BEGIN
					--IF (SELECT	COUNT(m.RowID)
					--	FROM	RollsMary.dbo.mUsr m
					--			INNER JOIN #sDataSet_SetTelebetPropsChipTran sue ON m.wUsrId = sue.wUsrId
					--	WHERE	m.wStatus = 'ACTIVE') > 0
					--	BEGIN
					--			SET @pErrCode = 500;
					--			RAISERROR (N'檔案已存在', 16, 1);
					--	END;


					
					IF EXISTS ( SELECT  1
								FROM    #sDataSet_TelebetTipsTransferLog
								WHERE   RecordState = 'I' )
							BEGIN
									-- Set RowID by Sequence
									UPDATE #sDataSet_TelebetTipsTransferLog
									SET RowID = 0 
									WHERE RecordState = 'I';
																		 
									SELECT @sRecCount = COUNT(*) 
									FROM #sDataSet_TelebetTipsTransferLog

									WHILE @sCurrIndex <= @sRecCount 
										BEGIN
											 IF EXISTS ( SELECT 1 
														 FROM #sDataSet_TelebetTipsTransferLog
														 WHERE RecordState = 'I' 
															AND wRowNum = @sCurrIndex)
												BEGIN
														EXEC SUNERP.spa.GetRowID 
																@pMainCompNo
																, @sThisTableName
																, @sRowID OUTPUT

														UPDATE 
															#sDataSet_TelebetTipsTransferLog
														SET RowID = @sRowID 
														WHERE wRowNum = @sCurrIndex
												END
											SET @sCurrIndex = @sCurrIndex + 1;
										END	

									INSERT  INTO [SUNERP].[dbo].[TelebetTipsTransfer_Log]
									(			
										RowID
										,eChipTran_wGuid
										,action_PitYear
										,action_PitMonth
										,action_CurrCode
										,action_Ratio
										,CrtTimestamp
									 )
									 SELECT 
										tableA.RowID
										,tableA.eChipTran_wGuid
										,tableA.action_PitYear
										,tableA.action_PitMonth
										,tableA.action_CurrCode
										,tableA.action_Ratio
										,tableA.CrtTimestamp
									FROM #sDataSet_TelebetTipsTransferLog  as tableA
									WHERE	RecordState = 'I';
			
						END;
				END			
			--------------------------------------------------------------------------------------------------
			--ELSE IF @pActionType = 'U'
			--	BEGIN
						
			--        IF EXISTS ( SELECT  1
			--                    FROM    #sDataSet_SetTelebetPropsChipTran
			--					WHERE RecordState = 'U' )
			--            BEGIN
			--                UPDATE tpct_t 
			--					SET 
			--					--RowID
			--					--, CompNo
			--					--, CageCodeIn
			--					--, CrtTimestamp
			--					--, YearMth
			--					--, ECityPlayType
			--					--, CurrCode
			--					--, ChipCode
			--					--, CashChipAmt
			--					--, NNChipAmt
			--					 SysStatus = 'S'
			--					--, ResponseStatus
			--					--, RefRID
			--					, UpdBy =tmp.wUpdBy
			--					, UpdDT = dbo.fnUTC8Now()
			--					, tpct_t.UUID_ChipB = 'TEST'
			--				FROM [dbo].[TelebetPropsChipTran] tpct_t 
			--				INNER JOIN #sDataSet_SetTelebetPropsChipTran tmp ON tpct_t.RowID = tmp.RowID					
			--                WHERE tmp.RecordState = 'U';
			--            END;
			--	END

			--------------------------------------------------------------------------------------------------
			--ELSE IF @pActionType = 'D'
			--	BEGIN
			 --       IF EXISTS ( SELECT  1
			 --                   FROM #sDataSet_SetTelebetPropsChipTran
							--	WHERE RecordState = 'D' )
			 --           BEGIN			
			 --               --;THROW 70002, 'Deleted operation is not allowed', 1;
							--UPDATE  tpct_t
			 --               SET     SysStatus = 'T' ,
			 --                       UpdDT = @sNow
			 --               FROM    [dbo].[TelebetPropsChipTran] tpct_t
			 --                       INNER JOIN #sDataSet_SetTelebetPropsChipTran tmp ON tpct_t.RowID = tmp.RowID
			 --               WHERE   tmp.RecordState = 'D';
			 --           END;      
			--	END
			--------------------------------------------------------------------------------------------------
						 
			-- Return RowID affected
			SELECT TOP 1
				@pReturnRID = sue.RowID
			FROM
				#sDataSet_TelebetTipsTransferLog sue

    		SELECT
				RowID = sue.RowID
			FROM
				#sDataSet_TelebetTipsTransferLog sue

			IF @sBeginTranCount = 0 AND @@trancount > 0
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
						IF @xstate <> 0
							ROLLBACK;		
					END;
 			               
        END CATCH;
        
        IF OBJECT_ID('tempdb..#sDataSet_TelebetTipsTransferLog') IS NOT NULL
			BEGIN    
				DROP TABLE #sDataSet_TelebetTipsTransferLog;
			END;
 
END;
GO
