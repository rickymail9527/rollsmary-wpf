SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****87- eShifUser ****/
	 CREATE PROCEDURE [spa].[SetShiftUserLst]
	(
	/*
			版面:		Other-> MD當值員工管理
			
	*/
	    @pXML		    XML,
		@pRatio			VARCHAR(10),
		--@pDateCount     INT,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eShiftUser', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sRatio1				DECIMAL(18,2),
			@sRatio2				DECIMAL(18,2),
			@sOrgRatio1					INT,
			@sOrgRatio2					INT,
			@sCount					INT,
			@sCode1					INT,
			@sCode2					INT,
			@sCode1RID				BIGINT,
			@sCode2RID				BIGINT,
			@sRowNum INT 
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID FROM eShiftUser return
	    
		DECLARE @sUserDate AS TABLE (
			wRowNum		INT,
			wDate		DATE,
			wShift		CHAR(1),
			wStartDt	DATETIME2
		)   
		   
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eShiftUser
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wLineGrp nvarchar(10),wDutyCompNo int,wDutyCageCodeIn varchar(14),
	                    wDate date,wShift char(1),wUserRID bigint,wUpdBy bigint,wUpdDt datetime2(7), wDeptCode varchar(30),
						wStartDt datetime2(7), wEndDt datetime2(7), wGuid varchar(30),wType VARCHAR(15),wOperateLocationGrp BIGINT,
						wAction VARCHAR(1), wShiftUsrId varchar(30),  RecordState CHAR(1)
	    )
	   
	   DECLARE @RowNum BIGINT;
		
		SELECT TOP 1 @RowNum = wRowNum FROM #sDataSet Where wShiftUsrId not in (Select wUsrId from mUsr Where wStatus = 'ACTIVE')
		--Check not exist UsrId
		--IF (
		--				  SELECT COUNT(1)
		--				  FROM #sDataSet s
		--				  Where wShiftUsrId not in (Select wUsrId from mUsr Where wStatus = 'ACTIVE')
		--				  ) > 0
						IF @RowNum IS NOT NULL
						BEGIN
						 
						 SET @pErrCode = 1
						 SET @pErrMsg = N'有不存在的員工編號,請檢查行' + CONVERT(varchar(10), @RowNum)

						 RAISERROR (
						   @pErrMsg,
						   16,
						   1
						   );

						   Drop Table #sDataSet;
						   return ;
		END;
		
		--Check is existing data

		SELECT TOP 1 @RowNum = wRowNum FROM #sDataSet s
						  INNER JOIN eShiftUser su
						   ON su.wDutyCageCodeIn = s.wDutyCageCodeIn
							AND su.wDate = s.wDate
							AND su.wShift = s.wShift
							--AND su.wUserRID = s.wUserRID
							AND su.wStartDt = s.wStartDt
							AND su.wEndDt = s.wEndDt
						  INNER JOIN mUsr u
						  ON u.wUsrId = s.wShiftUsrId
		--IF (
		--				  SELECT COUNT(*)
		--				  FROM #sDataSet s
		--				  INNER JOIN eShiftUser su
		--				   ON su.wDutyCageCodeIn = s.wDutyCageCodeIn
		--					AND su.wDate = s.wDate
		--					AND su.wShift = s.wShift
		--					--AND su.wUserRID = s.wUserRID
		--					AND su.wStartDt = s.wStartDt
		--					AND su.wEndDt = s.wEndDt
		--				  INNER JOIN mUsr u
		--				  ON u.wUsrId = s.wShiftUsrId

		--					--Where s.wRecordState ='I'
		--				  ) > 0 AND @pActionType = 'I'
						IF @RowNum IS NOT NULL AND @pActionType = 'I'
						BEGIN
						

						 SET @pErrCode = 1
						 SET @pErrMsg = N'紀錄重覆,請檢查行'+ CONVERT(varchar(10), @RowNum)

						 RAISERROR (
						   @pErrMsg,
						   16,
						   1
						   );

						   Drop Table #sDataSet;
						   return ;
		END;

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
		Declare @sLoopStart	INT = 1;

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				SET @sLoopStart = 1

			
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet))
			BEGIN	 

				IF (SELECT RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart) = 'I' AND @pActionType = 'I' BEGIN
					INSERT INTO 
						[dbo].[eShiftUser](wCompNo,wCageCodeIn,wLineGrp,wDutyCompNo, wDutyCageCodeIn, wDeptCode,
							wDate,wShift,wUserRID, wStartDt, wEndDt, wUpdBy,wUpdDt, wGuid,wType,wOperateLocationGrp)
					SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('eShiftUser','','N','N','N','') to get below string
						ds.wCompNo, ds.wCageCodeIn, ds.wLineGrp, u.wCompNo,wDutyCageCodeIn, u.wDept,
							ds.wDate, ds.wShift, u.RowID, ds.wStartDt, ds.wEndDt,
							ds.wUpdBy, ds.wUpdDt, ds.wGuid, ds.wType, ds.wOperateLocationGrp
					FROM
						#sDataSet ds
						INNER JOIN mUsr u
						ON u.wUsrId = ds.wShiftUsrId
						INNER JOIN mCage cg
						ON cg.wCageCodeIn = ds.wDutyCageCodeIn
					WHERE wRowNum = @sLoopStart
				
				END
				ELSE IF(SELECT RecordState FROM #sDataSet where wRowNum = @sLoopStart) = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
					UPDATE 
						ct
					SET
	            		-- Can use dbo.fnGetAllFieldNameInTable('eShiftUser','','N','N','Y','tmp') to get below string
							wCompNo = tmp.wCompNo, wDeptCode = tmp.wDeptCode, wCageCodeIn = tmp.wCageCodeIn,wLineGrp = tmp.wLineGrp,
							wDutyCompNo = tmp.wDutyCompNo,
							wDutyCageCodeIn = tmp.wDutyCageCodeIn,
							wDate = tmp.wDate,
							wShift = tmp.wShift,wUserRID = tmp.wUserRID,
							wStartDt = tmp.wStartDt, 
							wEndDt = tmp.wEndDt,
							wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wType = tmp.wType,wOperateLocationGrp =tmp.wOperateLocationGrp
					FROM
	            		[dbo].[eShiftUser] ct 
					INNER JOIN
	            		#sDataSet tmp ON ct.RowID = tmp.RowID 
					Where tmp.wRowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM #sDataSet where wRowNum = @sLoopStart) = 'D' BEGIN
	        		--DELETE [dbo].[eShiftUser] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        		-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
					--SET @pErrCode = 1;
					DELETE FROM eShiftUser 
					WHERE RowID IN (SELECT RowID FROM #sDataSet Where wRowNum = @sLoopStart)
					--RAISERROR ('Deleted operation is not allowed', 16, 1);
				END
				Set @sLoopStart = @sLoopStart + 1
			END
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet
	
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
