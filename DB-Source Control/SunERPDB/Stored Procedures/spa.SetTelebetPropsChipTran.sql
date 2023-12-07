SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
--SET @pErrCode = 500;
CREATE PROCEDURE [spa].[SetTelebetPropsChipTran]    (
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
	
		CREATE TABLE #sDataSet_SetTelebetPropsChipTran 
		(	
			wRowNum BIGINT
			, RowID BIGINT
			, CompNo INT
			, CageCodeIn VARCHAR(14)
			, CrtTimestamp DATETIME2(7)
			, YearMth VARCHAR(6)
			, ECityPlayType VARCHAR(10)
			, CurrCode VARCHAR(3)
			, ChipCode VARCHAR(10)
			, CashChipAmt NUMERIC(18, 4)
			, NNChipAmt NUMERIC(18, 4)
			, SysStatus CHAR(1)
			, ResponseStatus CHAR(1)
			, RefRID BIGINT
			, UpdBy BIGINT
			, UpdDT DATETIME2(7)
			, RecordState VARCHAR(1)
			, ReservedBy BIGINT		
		)
	
        
        DECLARE 
			@sThisTableName VARCHAR(50) = 'TelebetPropsChipTran' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex			INT = 1,
			@sRowID				BIGINT = 0;
			--@sNow				DATETIME2 = dbo.fnUTC8Now();


	--	SELECT @sRowID	RowID  		
	--	RETURN

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
             
        INSERT INTO 
			#sDataSet_SetTelebetPropsChipTran
        SELECT 
			 wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) 
			, *
        FROM OPENJSON(@pJson)		
			WITH (
				 RowID BIGINT
				 , CompNo INT
				 , CageCodeIn VARCHAR(14)
				 , CrtTimestamp DATETIME2(7)
				 , YearMth VARCHAR(6)
				 , ECityPlayType VARCHAR(10)
				 , CurrCode VARCHAR(3)
				 , ChipCode VARCHAR(10)
				 , CashChipAmt NUMERIC(18, 4)
				 , NNChipAmt NUMERIC(18, 4)
				 , SysStatus CHAR(1)
				 , ResponseStatus CHAR(1)
				 , RefRID BIGINT
				 , UpdBy BIGINT
				 , UpdDT DATETIME2(7)
				 , RecordState VARCHAR(1)
				 , ReservedBy BIGINT
			 );        
   	 
	--//============================================
	--//get Row ID
	--//============================================
		SELECT TOP 1
			@sRowID = RowID
		FROM
			#sDataSet_SetTelebetPropsChipTran AS sue;
						
	--//============================================
	--//SysStatus I = 要求
				--S = 成功
				--F = 拒絕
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
									FROM    #sDataSet_SetTelebetPropsChipTran
									WHERE   RecordState = 'I' )
								BEGIN
										-- Set RowID by Sequence
										UPDATE #sDataSet_SetTelebetPropsChipTran
										SET RowID = 0 
										WHERE RecordState = 'I';

										SELECT @sRecCount = COUNT(*) 
										FROM #sDataSet_SetTelebetPropsChipTran

										WHILE @sCurrIndex <= @sRecCount 
											BEGIN
												 IF EXISTS ( SELECT 1 
															 FROM #sDataSet_SetTelebetPropsChipTran
															 WHERE RecordState = 'I' 
																AND wRowNum = @sCurrIndex)
													BEGIN
															EXEC SUNERP.spa.GetRowID 
																	@pMainCompNo
																	, @sThisTableName
																	, @sRowID OUTPUT

															UPDATE 
																#sDataSet_SetTelebetPropsChipTran
															SET RowID = @sRowID 
															WHERE wRowNum = @sCurrIndex
													END
												SET @sCurrIndex = @sCurrIndex + 1;
											END	
															
										INSERT  INTO [dbo].[TelebetPropsChipTran]
										( RowID
													, CompNo
													, CageCodeIn
													, CrtTimestamp
													, YearMth
													, ECityPlayType
													, CurrCode
													, ChipCode
													, CashChipAmt
													, NNChipAmt
													, SysStatus
													, ResponseStatus
													, RefRID
													, UpdBy
													, UpdDT
													, ReservedBy
										 )
										 SELECT RowID
													, CompNo
													, CageCodeIn
													, CrtTimestamp
													, YearMth
													, ECityPlayType
													, CurrCode
													, ChipCode
													, CashChipAmt
													, NNChipAmt
													, SysStatus
													, ResponseStatus
													, RefRID
													, UpdBy
													, UpdDT
													,ISNULL(ReservedBy,0)
										FROM #sDataSet_SetTelebetPropsChipTran
										WHERE	RecordState = 'I';
						END;
				END			
			--------------------------------------------------------------------------------------------------
			ELSE IF @pActionType = 'U'
				BEGIN
						
			       IF EXISTS ( SELECT  1
			                    FROM    #sDataSet_SetTelebetPropsChipTran
								WHERE RecordState = 'U' )
			            BEGIN
			                UPDATE tpct_t 
								SET 
								--RowID
								--, CompNo
								--, CageCodeIn
								--, CrtTimestamp
								--, YearMth
								--, ECityPlayType
								--, CurrCode
								--, ChipCode
								--, CashChipAmt
								--, NNChipAmt
								-- SysStatus = 'S'
								--, ResponseStatus
								--, RefRID
								  UpdBy =tmp.UpdBy
								, UpdDT = dbo.fnUTC8Now()
								, ReservedBy = tmp.ReservedBy
							FROM [dbo].[TelebetPropsChipTran] tpct_t 
							INNER JOIN #sDataSet_SetTelebetPropsChipTran tmp ON tpct_t.RowID = tmp.RowID					
			                WHERE tmp.RecordState = 'U';
			            END;
				END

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
				#sDataSet_SetTelebetPropsChipTran sue

    		SELECT
				RowID = sue.RowID
			FROM
				#sDataSet_SetTelebetPropsChipTran sue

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
        
        IF OBJECT_ID('tempdb..#sDataSet_SetTelebetPropsChipTran') IS NOT NULL
			BEGIN    
				DROP TABLE #sDataSet_SetTelebetPropsChipTran;
			END;
 
END;
GO
