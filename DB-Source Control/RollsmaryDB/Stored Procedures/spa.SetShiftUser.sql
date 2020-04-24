SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****87- eShifUser ****/
	 CREATE PROCEDURE [spa].[SetShiftUser]
	(
	/*
			版面:		系統-> 當值員工管理; 營運->營運當值員工管理
			Remark:
			 exec [spa].[SetShiftUser] N'<DataSet>
									<Record RowID="0" wCageCodeIn="1000000001" wCompNo="10" wDate="2017-06-01 00:00:00.000000" wLineGrp="" wDutyCompNo="10" wShift="1" wUpdBy="1000000124" wUpdDt="2017-06-01 17:18:37.149526" wUserRID="1000002003" wDeptCode="IT" wStartDt="2017-06-01 08:00:00.000000" wEndDt="2017-06-01 16:00:00.000000" wGuid="20170601171837149_1000_SHU" wType="OPERATE" wOperateLocationGrp="32141"/>
									<Record RowID="0" wCageCodeIn="1000000001" wCompNo="10" wDate="2017-06-01 00:00:00.000000" wLineGrp="" wDutyCompNo="10" wShift="1" wUpdBy="1000000124" wUpdDt="2017-06-01 17:18:37.149526" wUserRID="1000000251" wDeptCode="IT" wStartDt="2017-06-01 08:00:00.000000" wEndDt="2017-06-01 16:00:00.000000" wGuid="20170601171837149_1000_SHU" wType="OPERATE" wOperateLocationGrp="32141"/>
									<Record RowID="0" wCageCodeIn="1000000001" wCompNo="10" wDate="2017-06-01 00:00:00.000000" wLineGrp="" wDutyCompNo="10" wShift="1" wUpdBy="1000000124" wUpdDt="2017-06-01 17:18:37.149526" wUserRID="10000000019729" wDeptCode="IT" wStartDt="2017-06-01 08:00:00.000000" wEndDt="2017-06-01 16:00:00.000000" wGuid="20170601171837149_1000_SHU" wType="OPERATE" wOperateLocationGrp="32141"/>
									<Record RowID="0" wCageCodeIn="1000000001" wCompNo="10" wDate="2017-06-02 00:00:00.000000" wLineGrp="" wDutyCompNo="10" wShift="1" wUpdBy="1000000124" wUpdDt="2017-06-01 17:18:37.149526" wUserRID="1000002003" wDeptCode="IT" wStartDt="2017-06-02 08:00:00.000000" wEndDt="2017-06-02 16:00:00.000000" wGuid="20170601171837149_1000_SHU" wType="OPERATE" wOperateLocationGrp="32141"/>
									<Record RowID="0" wCageCodeIn="1000000001" wCompNo="10" wDate="2017-06-02 00:00:00.000000" wLineGrp="" wDutyCompNo="10" wShift="1" wUpdBy="1000000124" wUpdDt="2017-06-01 17:18:37.149526" wUserRID="1000000251" wDeptCode="IT" wStartDt="2017-06-02 08:00:00.000000" wEndDt="2017-06-02 16:00:00.000000" wGuid="20170601171837149_1000_SHU" wType="OPERATE" wOperateLocationGrp="32141"/>
									<Record RowID="0" wCageCodeIn="1000000001" wCompNo="10" wDate="2017-06-02 00:00:00.000000" wLineGrp="" wDutyCompNo="10" wShift="1" wUpdBy="1000000124" wUpdDt="2017-06-01 17:18:37.149526" wUserRID="10000000019729" wDeptCode="IT" wStartDt="2017-06-02 08:00:00.000000" wEndDt="2017-06-02 16:00:00.000000" wGuid="20170601171837149_1000_SHU" wType="OPERATE" wOperateLocationGrp="32141"/></DataSet>',
									'1:1',1,'I',10,null
	*/
	    @pXML		    XML,
		@pRatio			VARCHAR(10),
		@pDateCount     INT,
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
						wAction VARCHAR(1)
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
					---- Set RowID by Sequence
					--UPDATE #sDataSet SET RowID = 0;
					--SELECT @sRecCount = COUNT(*) FROM #sDataSet
					--WHILE @sRuningIndex <= @sRecCount BEGIN
					--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					--	UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
		   --             SET @sRuningIndex = @sRuningIndex + 1;
					--END    		        
				
					-- MAIN Logic here, example here is inserting dataset to eShiftUser
					
					UPDATE #sDataSet SET wAction = 'I';

					IF (SELECT TOP 1 wType FROM #sDataSet ) = 'OPERATE' AND (SELECT COUNT(wOperateLocationGrp) FROM #sDataSet 
						WHERE wOperateLocationGrp IN (
							SELECT RowID FROM dbo.mLookUp WHERE wType='OPERATELOCATION' AND  wCode IN ('1','2'))) > 0  BEGIN

						;WITH cteDS AS (
							SELECT 
								 wDate, wShift,wStartDt					
							FROM #sDataSet GROUP BY wDate, wShift,wStartDt	
						)
						INSERT INTO @sUserDate
						        ( wRowNum, wDate, wShift, wStartDt )					
						SELECT wRowNum = ROW_NUMBER()OVER(ORDER BY cteDS.wDate),* FROM cteDS
										
						DECLARE @sUerCount INT, @sUerRecord INT =1,@sUerDate DATE,@sUerShift CHAR(1),@sUerStartDt DATETIME2
						SELECT @sUerCount = COUNT(0) FROM @sUserDate
						
						WHILE(@sUerRecord <= @sUerCount) BEGIN
							------------- BEGIN ----------------------------------
							SELECT @sUerDate = wDate,@sUerShift = wShift,@sUerStartDt = wStartDt FROM @sUserDate WHERE wRowNum = @sUerRecord;

							;WITH cteAllUser AS (
								SELECT DISTINCT su.RowID FROM dbo.eShiftUser AS su
								INNER JOIN #sDataSet AS d ON su.wStartDt = d.wStartDt AND su.wDate = d.wDate AND su.wType = d.wType AND SU.wShift = D.wShift
								WHERE d.wDate = @sUerDate AND d.wShift = @sUerShift AND d.wStartDt = @sUerStartDt
								UNION
								SELECT d.wRowNum FROM #sDataSet AS d WHERE d.wDate = @sUerDate AND d.wShift = @sUerShift AND d.wStartDt = @sUerStartDt
							)
							SELECT @sCount = COUNT(0) FROM cteAllUser;
			
							SELECT @sCode1RID =  RowID FROM dbo.mLookUp WHERE wType='OPERATELOCATION' AND  wCode ='1';
							SELECT @sCode2RID =  RowID FROM dbo.mLookUp WHERE wType='OPERATELOCATION' AND  wCode = '2';

							--SELECT @sCount = COUNT(0) FROM #sDataSet
							SELECT @sRatio1 = item FROM [dbo].[fnSplit](@pRatio,':') WHERE RowId = 1;
							SELECT @sRatio2 = item FROM [dbo].[fnSplit](@pRatio,':') WHERE RowId = 2;
		
					
							;WITH cteOrgCode1 AS (
								SELECT DISTINCT su.RowID FROM dbo.eShiftUser AS su
								INNER JOIN #sDataSet AS d ON su.wStartDt = d.wStartDt AND su.wDate = d.wDate AND su.wType = d.wType AND SU.wShift = D.wShift
								WHERE su.wOperateLocationGrp = @sCode1RID  AND d.wDate = @sUerDate AND d.wShift = @sUerShift AND d.wStartDt = @sUerStartDt
							)
							SELECT @sOrgRatio1 = COUNT(0)FROM cteOrgCode1
					
							;WITH cteOrgCode2 AS (
								SELECT DISTINCT su.RowID FROM dbo.eShiftUser AS su
								INNER JOIN #sDataSet AS d ON su.wStartDt = d.wStartDt AND su.wDate = d.wDate AND su.wType = d.wType AND SU.wShift = D.wShift
								WHERE su.wOperateLocationGrp = @sCode2RID AND d.wDate = @sUerDate AND d.wShift = @sUerShift AND d.wStartDt = @sUerStartDt
							)
							SELECT @sOrgRatio2 = COUNT(0)FROM cteOrgCode2
					
							SET @sRatio1 = @sRatio1 + @sOrgRatio1;
							SET @sRatio2 = @sRatio2 +@sOrgRatio2;
							SET @sCode1 = @sCount * (@sRatio1 /(@sRatio1 + @sRatio2));
							SET @sCode2 = @sCount - @sCode1
						

							SELECT @sRowNum = MAX(wRowNum) + 1  FROM #sDataSet AS d 							
							declare @cuRowID BIGINT,@cuOperateLocationGrp BIGINT,@cuType VARCHAR(15),@cuShift CHAR(1),@cuStartDt DATETIME2,@cuDate DATE
							DECLARE cuShiftUser CURSOR local static read_only		
							FOR 
		
								SELECT DISTINCT su.RowID, su.wOperateLocationGrp,su.wType,su.wShift,su.wStartDt,su.wDate						
									FROM dbo.eShiftUser AS su
									INNER JOIN #sDataSet AS d ON su.wStartDt = d.wStartDt AND su.wType = d.wType AND SU.wShift = D.wShift
								WHERE su.wOperateLocationGrp IN ( @sCode1RID ,@sCode2RID) AND d.wShift = @sUerShift AND d.wStartDt = @sUerStartDt
								GROUP BY su.RowID, su.wOperateLocationGrp,su.wType,su.wShift,su.wStartDt,su.wDate;

							OPEN cuShiftUser
							FETCH NEXT FROM cuShiftUser INTO @cuRowID,@cuOperateLocationGrp,@cuType,@cuShift,@cuStartDt,@cuDate
							WHILE (@@FETCH_STATUS = 0)
							BEGIN		
									INSERT INTO #sDataSet
										( 
											wRowNum ,
											RowID ,							
											wOperateLocationGrp ,
											wType,
											wShift,
											wStartDt,
											wDate,
											wAction
										)
									SELECT @sRowNum,@cuRowID,@cuOperateLocationGrp,@cuType,@cuShift,@cuStartDt,@cuDate,'U'
					
									SET @sRowNum = @sRowNum + 1;

								FETCH NEXT FROM cuShiftUser INTO @cuRowID,@cuOperateLocationGrp,@cuType,@cuShift,@cuStartDt,@cuDate
							END
							CLOSE cuShiftUser
							DEALLOCATE cuShiftUser

							UPDATE #sDataSet SET wOperateLocationGrp =0 WHERE  wShift = @sUerShift AND wStartDt = @sUerStartDt

							DECLARE @sSql VARCHAR(1000);
							SET @sSql = CONCAT('UPDATE #sDataSet SET wOperateLocationGrp =', @sCode1RID,' WHERE wRowNum IN (','SELECT TOP ',CAST(@sCode1 AS INT) ,' wRowNum FROM #sDataSet where  wDate =''', @sUerDate ,''' AND wShift =''', @sUerShift,''' AND wStartDt =''', @sUerStartDt ,''' ORDER BY NEWID() ',')');					
							EXEC(@sSql)
								
							UPDATE #sDataSet SET wOperateLocationGrp = @sCode2RID WHERE wOperateLocationGrp = 0 AND  wDate = @sUerDate AND wShift = @sUerShift AND wStartDt = @sUerStartDt;	

							--------------------END----------------------------------
							SET @sUerRecord = @sUerRecord + 1;
						END

							UPDATE su SET su.wOperateLocationGrp = d.wOperateLocationGrp					
								FROM dbo.eShiftUser AS su
								INNER JOIN #sDataSet AS d ON su.RowID = d.RowID
							WHERE  d.wAction = 'U' 

					END


				INSERT INTO 
					[dbo].[eShiftUser](wCompNo,wCageCodeIn,wLineGrp,wDutyCompNo, wDutyCageCodeIn, wDeptCode,
						wDate,wShift,wUserRID, wStartDt, wEndDt, wUpdBy,wUpdDt, wGuid,wType,wOperateLocationGrp)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eShiftUser','','N','N','N','') to get below string
					wCompNo,wCageCodeIn,wLineGrp,wDutyCompNo,wDutyCageCodeIn, wDeptCode,
						wDate,wShift,wUserRID,wStartDt,wEndDt,
						 --wStartDt,wEndDt,
						wUpdBy,wUpdDt,wGuid,wType,wOperateLocationGrp
				FROM
					#sDataSet
				WHERE wAction = 'I'
				
	        END
	        ELSE IF @pActionType = 'U' BEGIN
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
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eShiftUser] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				DELETE FROM eShiftUser
	            WHERE RowID IN (SELECT RowID FROM #sDataSet)
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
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
