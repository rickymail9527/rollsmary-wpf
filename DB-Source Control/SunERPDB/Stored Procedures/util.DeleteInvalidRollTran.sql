SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[DeleteInvalidRollTran] (
/*
	版面:因為某些原因，譬如：E城由於數據問題，生成了一些無效的轉碼卡和轉碼卡的場面記錄，需要delete重新來過

	DECLARE @sErrCode INT,
			@sErrMsg NVARCHAR(200),
			@sXML XML

	SET @sXML = CONVERT(XML,N'<DataSet>
						<Record RollTranNo="30000000010030"/>
						</DataSet>')

	EXEC [util].[DeleteInvalidRollTran] @pXML = @sXML,      -- bigint
										@pTestMode = 0,               -- int
										@pErrCode = @sErrCode OUTPUT, -- int
										@pErrMsg = @sErrMsg OUTPUT    -- nvarchar(200)

	SELECT @sErrCode, @sErrMsg

*/
	@pXML			XML ,   
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sMainCompNo			INT= 95

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	CREATE TABLE #sDataSet_DeleteInvalidRollTran (
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RollTranNo VARCHAR(14)
    );

	CREATE TABLE #sDeleteInvalidRollTran_DeleteRollTranDtl(
		RollTranDtlRID BIGINT
	)

	CREATE TABLE #sDeleteInvalidRollTran_DeletePitTran(
		PitTranRID BIGINT
	)

	INSERT INTO #sDataSet_DeleteInvalidRollTran(RollTranNo)
	SELECT RollTranNo = T.tmp.value('@RollTranNo','VARCHAR(14)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		--找到需要delete的eRollTranDtl的RowID
		INSERT INTO #sDeleteInvalidRollTran_DeleteRollTranDtl(RollTranDtlRID)
		SELECT ertd.RowID
		FROM RollsMary.dbo.eRollTranDtl ertd WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDataSet_DeleteInvalidRollTran dsdir ON dsdir.RollTranNo = ertd.wTranNo


		--刪除eRollTranDtlRatio
		SELECT 'eRollTranDtlRatio' AS DeleteTable,ertdr.*
		FROM RollsMary.dbo.eRollTranDtlRatio ertdr WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDeleteInvalidRollTran_DeleteRollTranDtl drtd ON drtd.RollTranDtlRID = ertdr.wReferRID 

		DELETE ertdr
		FROM RollsMary.dbo.eRollTranDtlRatio ertdr
		INNER JOIN #sDeleteInvalidRollTran_DeleteRollTranDtl drtd ON drtd.RollTranDtlRID = ertdr.wReferRID 


		--刪除eRollTranDtl
		SELECT 'eRollTranDtl' AS DeleteTable,ertd.*
		FROM RollsMary.dbo.eRollTranDtl ertd WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDeleteInvalidRollTran_DeleteRollTranDtl drtd ON drtd.RollTranDtlRID = ertd.RowID

		DELETE ertd
		FROM RollsMary.dbo.eRollTranDtl ertd
		INNER JOIN #sDeleteInvalidRollTran_DeleteRollTranDtl drtd ON drtd.RollTranDtlRID = ertd.RowID

		--找到需要delete的PitTran的RowID
		INSERT INTO #sDeleteInvalidRollTran_DeletePitTran(PitTranRID)
		SELECT pt.RowID
		FROM dbo.PitTran pt WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDataSet_DeleteInvalidRollTran dsdir ON dsdir.RollTranNo = pt.RollTranNo
		
		--刪除PitTranCapital
		SELECT 'PitTranCapital' AS DeleteTable,ptc.*
		FROM dbo.PitTranCapital ptc WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDeleteInvalidRollTran_DeletePitTran dpt ON dpt.PitTranRID = ptc.PitTranRID

		DELETE ptc
		FROM dbo.PitTranCapital ptc
		INNER JOIN #sDeleteInvalidRollTran_DeletePitTran dpt ON dpt.PitTranRID = ptc.PitTranRID

		--刪除PitTranRoll
		SELECT 'PitTranRoll' AS DeleteTable,ptr.*
		FROM dbo.PitTranRoll ptr WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDeleteInvalidRollTran_DeletePitTran dpt ON dpt.PitTranRID = ptr.PitTranRID

		DELETE ptr
		FROM dbo.PitTranRoll ptr
		INNER JOIN #sDeleteInvalidRollTran_DeletePitTran dpt ON dpt.PitTranRID = ptr.PitTranRID

		--刪除PitTranCust
		SELECT 'PitTranCust' AS DeleteTable,ptc.*
		FROM dbo.PitTranCust ptc WITH(ROWLOCK,UPDLOCK)
		INNER JOIN  #sDeleteInvalidRollTran_DeletePitTran dpt ON  dpt.PitTranRID = ptc.PitTranRID

		DELETE ptc
		FROM dbo.PitTranCust ptc
		INNER JOIN  #sDeleteInvalidRollTran_DeletePitTran dpt ON  dpt.PitTranRID = ptc.PitTranRID

		--刪除PitTranSeat
		SELECT 'PitTranSeat' AS DeleteTable,pts.*
		FROM dbo.PitTranSeat pts WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDeleteInvalidRollTran_DeletePitTran dpt ON dpt.PitTranRID = pts.PitTranRID

		DELETE pts
		FROM dbo.PitTranSeat pts
		INNER JOIN #sDeleteInvalidRollTran_DeletePitTran dpt ON dpt.PitTranRID = pts.PitTranRID

		--刪除PitTran
		SELECT 'PitTran' AS DeleteTable,pt.*
		FROM dbo.PitTran pt WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDeleteInvalidRollTran_DeletePitTran dpt ON dpt.PitTranRID = pt.RowID

		DELETE pt
		FROM dbo.PitTran pt
		INNER JOIN #sDeleteInvalidRollTran_DeletePitTran dpt ON dpt.PitTranRID = pt.RowID

		--删除eRollTran
		SELECT 'eRollTran' AS DeleteTable,ert.*
		FROM RollsMary.dbo.eRollTran ert WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDataSet_DeleteInvalidRollTran dsdir ON dsdir.RollTranNo = ert.wTranNo

		DELETE ert
		FROM RollsMary.dbo.eRollTran ert WITH(ROWLOCK,UPDLOCK)
		INNER JOIN #sDataSet_DeleteInvalidRollTran dsdir ON dsdir.RollTranNo = ert.wTranNo
		

        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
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
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sDataSet_DeleteInvalidRollTran') IS NOT NULL
            DROP TABLE #sDataSet_DeleteInvalidRollTran;
	IF OBJECT_ID('tempdb..#sDeleteInvalidRollTran_DeleteRollTranDtl') IS NOT NULL
            DROP TABLE #sDeleteInvalidRollTran_DeleteRollTranDtl;
	IF OBJECT_ID('tempdb..#sDeleteInvalidRollTran_DeletePitTran') IS NOT NULL
            DROP TABLE #sDeleteInvalidRollTran_DeletePitTran;
END


GO
