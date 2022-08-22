SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranSectionTemp]
(
	/*
	版面:	營運管理Dtl--> 修改佔成
	Remark:  用於SaveData		@SaveData   function
	*/
	@pXML		    XML,
	@pXMLOperateTranCompLst	XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRefNo         VARCHAR(20) OUTPUT, --為了同步數據到RollsMary 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eOperateTranSectionTemp', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
		        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eOperateTranSectionTemp
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		 RowID bigint , wOperateTranDtlRID bigint , wCompNo int ,wOperateTranCompChgLst VARCHAR(300),wCurrentSectionNo int , 
		 wCurrentSectionRolling NUMERIC(18,4) , wCurrentSectionWinLoss NUMERIC(18,4) , wNextCapitalTemp NUMERIC(18,4) , wNextCapitalTempRemark NVARCHAR(2000) ,
		 wCurrentSectionRemark NVARCHAR(2000), wNextRemark NVARCHAR(2000), wIntroduceRemark NVARCHAR(2000), wOpenAmountStr NVARCHAR(1000),
		  wNextOnTableCapitalAmt NUMERIC(18,4) , wGunterPassword VARCHAR(30) , wDefaultMainCompNo int , wSettleShift CHAR(1),wStatusPlace VARCHAR(5), wUpdBy bigint 
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN
			
			DELETE temp
			FROM dbo.eOperateTranSectionTemp AS temp 
			INNER JOIN  #sDataSet AS ds ON temp.wOperateTranDtlRID = ds.wOperateTranDtlRID  AND temp.wCurrentSectionNo = ds.wCurrentSectionNo
			AND temp.wStatusPlace = '1';

			INSERT INTO dbo.eOperateTranSectionTemp
			        ( wOperateTranDtlRID ,
			          wCompNo ,					 
					  wOperateTranCompChgLst,
			          wCurrentSectionNo ,
			          wCurrentSectionRolling ,
			          wCurrentSectionWinLoss ,
			          wNextCapitalTemp ,
			          wNextCapitalTempRemark ,
			          wNextOnTableCapitalAmt ,
					  wCurrentSectionRemark,
					  wNextRemark,
					  wIntroduceRemark,
					  wOpenAmountStr,
			          wGunterPassword ,
			          wDefaultMainCompNo ,
			          wSettleShift ,
					  wStatusPlace,
			          wUpdBy,
					  wUpdDt
			        )
			OUTPUT Inserted.RowID INTO @sReturnRowID(RowID)
			SELECT wOperateTranDtlRID ,
			          wCompNo ,
					  wOperateTranCompChgLst,
			          wCurrentSectionNo ,
			          wCurrentSectionRolling ,
			          wCurrentSectionWinLoss ,
			          wNextCapitalTemp ,
			          wNextCapitalTempRemark ,
			          wNextOnTableCapitalAmt ,
					  wCurrentSectionRemark,
					  wNextRemark,
					  wIntroduceRemark,
					  wOpenAmountStr,--開工金額 R#31279 2017-05-08
			          wGunterPassword ,
			          wDefaultMainCompNo ,
			          wSettleShift ,
					  wStatusPlace,
			          wUpdBy,
					  GETDATE()
				FROM #sDataSet;

			UPDATE dbo.eOperateTranSectionTemp SET wXMLOperateTranCompLst = @pXMLOperateTranCompLst  WHERE RowID IN (SELECT RowID FROM @sReturnRowID);
			
			UPDATE dbo.eOperateTranDtl SET wStatusOperate = 7,wStatusPlace = 1 WHERE RowID = (SELECT wOperateTranDtlRID FROM #sDataSet)


	    END
	    ELSE IF @pActionType = 'U' BEGIN

			UPDATE ots
			SET ots.wOperateTranDtlRID = ds.wOperateTranDtlRID ,
				ots.wCompNo = ds.wCompNo ,
				ots.wOperateTranCompChgLst = ds.wOperateTranCompChgLst ,
				ots.wCurrentSectionNo = ds.wCurrentSectionNo ,
				ots.wCurrentSectionRolling = ds.wCurrentSectionRolling ,
				ots.wCurrentSectionWinLoss = ds.wCurrentSectionWinLoss ,
				ots.wNextCapitalTemp = ds.wNextCapitalTemp ,
				ots.wNextCapitalTempRemark = ds.wNextCapitalTempRemark ,
				ots.wNextOnTableCapitalAmt = ds.wNextOnTableCapitalAmt ,
				ots.wCurrentSectionRemark= ds.wCurrentSectionRemark,
				ots.wNextRemark = ds.wNextRemark,
				ots.wIntroduceRemark = ds.wIntroduceRemark,
				ots.wOpenAmountStr = ds.wOpenAmountStr, --開工金額 R#31279 2017-05-08
				ots.wGunterPassword = ds.wGunterPassword ,
				ots.wDefaultMainCompNo = ds.wDefaultMainCompNo ,
				ots.wSettleShift = ds.wSettleShift ,
				ots.wStatusPlace = ds.wStatusPlace,
				ots.wUpdBy = ds.wUpdBy ,
				ots.wUpdDt = GETDATE()
			FROM dbo.eOperateTranSectionTemp AS ots
			INNER JOIN #sDataSet AS ds ON ds.RowID = ots.RowID

			UPDATE eOperateTranSectionTemp SET wXMLOperateTranCompLst = @pXMLOperateTranCompLst WHERE RowID IN (SELECT RowID FROM @sReturnRowID);

	    END
	    ELSE IF @pActionType = 'D' BEGIN

		--      SET @pErrCode = 1;
			RAISERROR ('Deleted eOperateTranSectionTemp is not allowed', 16, 1);
			--DELETE dbo.eOperateTranSectionTemp WHERE RowID IN (SELECT RowID FROM #sDataSet);

	    END
	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet

		SELECT @pRefNo = ot.wRefNo
		FROM dbo.eOperateTran ot
		INNER JOIN dbo.eOperateTranDtl otd ON otd.wOperateTranRID = ot.RowID
		INNER JOIN #sDataSet ds ON ds.wOperateTranDtlRID = otd.RowID
		
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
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
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END








GO
