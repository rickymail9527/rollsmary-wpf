SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetReferrerSettleItemSet]
(
/*
   Table: ReferrerSettleItemSet (Insert/Update/Delete)

   -- Insert
	EXEC SUNERP.spa.SetReferrerSettleItemSet @pActionType = 'I',                 -- char(1)
											 @pJsonData = N'[{
															"RecType":"D",
															"AgentCodeIn":"1000000",
															"YearMth":"202012",
															"Location":"macau",
															"CurrCode":"HKD",
															"RollTypeCode":"C",
															"CommRate":"1",
															"PointRate":"1",
															"RecStatus":"A",
															"UpdBy":"1000000000"
														}]',                  -- nvarchar(max)
											@pErrCode = @pErrCode OUTPUT,      -- int
											@pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
											@pReturnRID = @pReturnRID OUTPUT
	--Update
	EXEC SUNERP.spa.SetReferrerSettleItemSet @pActionType = 'U',                 -- char(1)
										@pJsonData = N'[{
														"RowID":"11",
														"RecType":"D",
														"AgentCodeIn":"1000001",
														"YearMth":"202103",
														"Location":"taiwan",
														"CurrCode":"USD",
														"RollTypeCode":"CI",
														"CommRate":"2",
														"PointRate":"2",
														"UpdBy":"1000000000"
													}]',                  -- nvarchar(max)
	@pErrCode = @pErrCode OUTPUT,      -- int
	@pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
	@pReturnRID = @pReturnRID OUTPUT

	--Delete
	EXEC SUNERP.spa.SetReferrerSettleItemSet @pActionType = 'D',                 -- char(1)
											 @pJsonData = N'[{
														"RowID":"11"
													}]',                  -- nvarchar(max)
											 @pErrCode = @pErrCode OUTPUT,      -- int
										     @pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
											  @pReturnRID = @pReturnRID OUTPUT

	                         
*/
	@pActionType			CHAR(1), -- I/U/D
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT ,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT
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
			*
		INTO
			#sDataSet_SetReferrerSettleItemSet
		FROM OPENJSON(@pJsonData) 
		WITH (
				[RowID] bigint, 
				[RecType] varchar(1), 
				[AgentCodeIn] varchar(14), 
				[YearMth] varchar(6), 
				[Location] varchar(50), 
				[CurrCode] varchar(3), 
				[RollTypeCode] varchar(5), 
				[CommRate] decimal(18,4), 
				[PointRate] decimal(18,4), 
				[UpdBy] bigint
		)

		/* ReferrerSettleItemSet - (Insert) */ 
		IF @pActionType = 'I' 
		BEGIN
			
			INSERT SUNERP.dbo.ReferrerSettleItemSet
			(
				RecType,
				AgentCodeIn,
				YearMth,
				Location,
				CurrCode,
				RollTypeCode,
				CommRate,
				PointRate,
				RecStatus,
				UpdBy,
				UpdDt
			)	
			SELECT 	
				srsis.RecType,
				srsis.AgentCodeIn,
				srsis.YearMth,
				srsis.Location,
				srsis.CurrCode,
				srsis.RollTypeCode,
				srsis.CommRate,
				srsis.PointRate,
				'A',
				srsis.UpdBy,
				dbo.fnUTC8Now()
			FROM #sDataSet_SetReferrerSettleItemSet srsis
			
		END
		/* ReferrerSettleItemSet - (Update) */ 
		ELSE IF  @pActionType = 'U' 
		BEGIN

			UPDATE SUNERP.dbo.ReferrerSettleItemSet
			SET 
				RecType = ISNULL(srsis.RecType, rsis.RecType),
				AgentCodeIn = ISNULL(srsis.AgentCodeIn, rsis.AgentCodeIn),
				YearMth = ISNULL(srsis.YearMth, rsis.YearMth),
				Location = ISNULL(srsis.Location, rsis.Location),
				CurrCode = ISNULL(srsis.CurrCode, rsis.CurrCode),
				RollTypeCode = ISNULL(srsis.RollTypeCode, rsis.RollTypeCode),
				CommRate = ISNULL(srsis.CommRate, rsis.CommRate),
				PointRate = ISNULL(srsis.PointRate, rsis.PointRate),
				UpdBy =  ISNULL(srsis.UpdBy, 100000001),
				UpdDt = dbo.fnUTC8Now()
			FROM #sDataSet_SetReferrerSettleItemSet srsis
			INNER JOIN SUNERP.dbo.ReferrerSettleItemSet rsis ON srsis.RowID = rsis.RowID


		END
		/* ReferrerSettleItemSet - (Delete) */ 
		ELSE IF  @pActionType = 'D' 
		BEGIN
			
			UPDATE SUNERP.dbo.ReferrerSettleItemSet 
			SET RecStatus= 'T'
			FROM #sDataSet_SetReferrerSettleItemSet srsis
			INNER JOIN SUNERP.dbo.ReferrerSettleItemSet rsis ON srsis.RowID = rsis.RowID

		END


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
                    EXEC SUNERP.spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH

	IF object_id('tempdb..#sDataSet_SetReferrerSettleItemSet') IS NOT NULL
	DROP TABLE #sDataSet_SetReferrerSettleItemSet

END
--SELECT @pErrMsg


GO
