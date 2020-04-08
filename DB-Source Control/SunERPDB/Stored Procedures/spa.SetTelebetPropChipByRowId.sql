SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SetTelebetPropChipByRowId]
(
 	 @pRowID			BIGINT
	,@pUuidChipB		VARCHAR(30)
	,@pUuidRolling		VARCHAR(30)
	,@pIsUuidChipB		VARCHAR(1)
	,@pIsUuidRolling	VARCHAR(1)
	,@pUpdBy			BIGINT
	,@pTestMode			INT = 0	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    ,@pErrCode			INT = 0 OUTPUT
    ,@pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN

	--//============================================
	--//
	--//============================================	
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    DECLARE	@sBeginTranCount		INT = 0;
	DECLARE	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now();
	DECLARE	@pMainCompNo			BIGINT =0;
		
	DECLARE	@pTempHaveUUID_ChipB			VARCHAR(30);
	DECLARE	@pTempHaveUUID_Rolling			VARCHAR(30);
	DECLARE	@pTempNNChipAmt  NUMERIC(18, 4);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	--//============================================
	--//
	--//============================================	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF(@pRowID > 0)
		BEGIN

			--====================================
			--Set main compNo
			--====================================
			IF EXISTS(SELECT  1
					FROM sunerp.dbo.TelebetPropsChipTran TABLE_A
					WHERE TABLE_A.RowID = @pRowID)
				BEGIN
					SELECT  
							@pMainCompNo = TABLE_A.[CompNo]
					FROM sunerp.dbo.TelebetPropsChipTran TABLE_A
					WHERE TABLE_A.RowID = @pRowID;
				END
			--====================================
			--checking chipB
			--====================================
			IF @pIsUuidChipB = 'Y'
			BEGIN
				IF EXISTS(SELECT 1
						FROM sunerp.dbo.TelebetPropsChipTran
						WHERE RowID = @pRowID
							AND UUID_ChipB = '')
				BEGIN
							UPDATE sunerp.dbo.TelebetPropsChipTran
							SET  UpdBy = @pUpdBy
								, UpdDT = @sUpdDt
								,UUID_ChipB = @pUuidChipB
							WHERE RowID = @pRowID;
				END
			END

			--====================================
			--checking rolling 
			--====================================
			IF @pIsUuidRolling = 'Y'
			BEGIN
				IF EXISTS(SELECT 1
						FROM sunerp.dbo.TelebetPropsChipTran
						WHERE RowID = @pRowID
							AND UUID_Rolling = '')
				BEGIN
							UPDATE sunerp.dbo.TelebetPropsChipTran
							SET  UpdBy = @pUpdBy
								, UpdDT = @sUpdDt
								, UUID_Rolling = @pUuidRolling
							WHERE RowID = @pRowID;
				END
			END

			--====================================
			--update TelebetPropsChipTran sysStatus (I,S,F)
			--====================================
			IF EXISTS(SELECT 1
						FROM sunerp.dbo.TelebetPropsChipTran
						WHERE RowID = @pRowID
							AND SysStatus='I'
						)
				BEGIN
					SELECT  
							@pTempHaveUUID_ChipB = TABLE_A.UUID_ChipB
							,@pTempHaveUUID_Rolling= TABLE_A.UUID_Rolling
							,@pTempNNChipAmt= TABLE_A.NNChipAmt
					FROM sunerp.dbo.TelebetPropsChipTran TABLE_A
					WHERE TABLE_A.RowID = @pRowID;


					IF @pTempHaveUUID_ChipB <> ''
						BEGIN
							IF @pTempNNChipAmt =0
								BEGIN
									UPDATE sunerp.dbo.TelebetPropsChipTran
									SET SysStatus='S' 
									, UpdBy = @pUpdBy
									, UpdDT = @sUpdDt
									WHERE RowID = @pRowID;
								END
							ELSE
								BEGIN
									IF @pTempHaveUUID_Rolling <> ''
										BEGIN
											UPDATE sunerp.dbo.TelebetPropsChipTran
											SET SysStatus='S' 
											, UpdBy = @pUpdBy
											, UpdDT = @sUpdDt
											WHERE RowID = @pRowID;
										END
								END
						END	

				END


		END

        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	--//============================================
	--//
	--//============================================	
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	
		   

END


GO
