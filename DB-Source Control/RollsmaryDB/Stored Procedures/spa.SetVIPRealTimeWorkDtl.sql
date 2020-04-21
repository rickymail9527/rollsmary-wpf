SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetVIPRealTimeWorkDtl] (
		@pXML		    XML,
		@pActionType	CHAR(1), -- I/U/D
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN
/*
	select * from eVIPRollTranInTouch
*/
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eVIPRealTimeWorkDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRowID					BIGINT = 0,
			@sSeq					INT = 0,
			@sRowCount				INT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now(),
			@wLocationType VARCHAR(50),
			@wToLocationType VARCHAR(50)
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--RETURN SELECT * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetVIPRealTimeWorkDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				 RowID BIGINT,
                 wVIPRealTimeWorkRid BIGINT,
				 wType varchar(50),
                 wWorkType varchar(50),
                 wRemark nvarchar(200),
                 wCompNo int,
                 wLocationType varchar(50),
                 wLocationCompNo int,
                 wLocationName nvarchar(50),
                 wToLocationType varchar(50),
                 wToLocationCompNo int,
                 wToLocationName nvarchar(50),
                 wAgentCodeIn varchar(14),
				 wRecordDatetime Datetime2
	    )
		    
	    BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetVIPRealTimeWorkDtl))
				BEGIN
					--wlocation type = compno auto fill wlocationname
					SELECT TOP 1 @wLocationType = wLocationType FROM #sDataSet_SetVIPRealTimeWorkDtl WHERE wRowNum = @sLoopStart;
					SELECT TOP 1 @wToLocationType = wToLocationType FROM #sDataSet_SetVIPRealTimeWorkDtl WHERE wRowNum = @sLoopStart;
					IF(@wLocationType = 'COMPNO')
					BEGIN 
						UPDATE ds
						SET ds.wLocationName = c.wCName
                        FROM #sDataSet_SetVIPRealTimeWorkDtl ds INNER JOIN dbo.mCompany c ON ds.wLocationCompNo = c.wCompNo
						WHERE  wRowNum = @sLoopStart;
					END;
					IF(@wToLocationType = 'COMPNO')
					BEGIN 
						UPDATE ds
						SET ds.wToLocationName = c.wCName
                        FROM #sDataSet_SetVIPRealTimeWorkDtl ds INNER JOIN dbo.mCompany c ON ds.wToLocationCompNo = c.wCompNo
						WHERE  wRowNum = @sLoopStart;
					END;

					IF (@pActionType = 'U')
					BEGIN
						DELETE FROM  [dbo].[eVIPRealTimeWorkDtl] 
						WHERE wVIPRealTimeWorkRid = 
						(SELECT TOP 1 wVIPRealTimeWorkRid FROM #sDataSet_SetVIPRealTimeWorkDtl WHERE wRowNum = @sLoopStart)
					END
                    

					IF (@pActionType = 'I' OR @pActionType = 'U')
					BEGIN
							EXEC spa.GetRowId null, @sThisTableName, @sRowID OUTPUT
							UPDATE #sDataSet_SetVIPRealTimeWorkDtl SET RowID = @sRowID WHERE wRowNum = @sLoopStart

							INSERT INTO [dbo].[eVIPRealTimeWorkDtl](
									RowID ,
                                   wVIPRealTimeWorkRid ,
								   wType,
                                   wWorkType ,
                                   wRemark ,
                                   wCompNo ,
                                   wLocationType ,
                                   wLocationCompNo ,
                                   wLocationName ,
                                   wToLocationType ,
                                   wToLocationCompNo ,
                                   wToLocationName ,
                                   wAgentCodeIn,
								   wRecordDatetime
							)
							SELECT 
							   RowID ,
							   wVIPRealTimeWorkRid ,
							   ISNULL(wType,'') ,
							   ISNULL(wWorkType,'') ,
							   ISNULL(wRemark,'') ,
							   ISNULL(wCompNo,0) ,
							   ISNULL(wLocationType,'') ,
							   ISNULL(wLocationCompNo,'') ,
							   ISNULL(wLocationName,'') ,
							   ISNULL(wToLocationType,'') ,
							   ISNULL(wToLocationCompNo,0) ,
							   ISNULL(wToLocationName,'') ,
							   ISNULL(wAgentCodeIn,''),
							   wRecordDatetime
							FROM #sDataSet_SetVIPRealTimeWorkDtl 
							WHERE wRowNum = @sLoopStart
                       END
					--ELSE IF(@pActionType = 'U')
					--Begin
					----	DELETE FROM  [dbo].[eVIPRealTimeWorkDtl] WHERE wVIPRealTimeWorkRid = (SELECT TOP 1 wVIPRealTimeWorkRid FROM #sDataSet_SetVIPRealTimeWorkDtl WHERE wRowNum = @sLoopStart)
					--	UPDATE vd  SET vd.wType = d.wType, vd.wWorkType = d.wWorkType, vd.wRemark = d.wRemark, vd.wCompNo = d.wCompNo,
					--		vd.wLocationType = d.wLocationType, vd.wLocationCompNo = d.wLocationCompNo, vd.wLocationName = d.wLocationName, vd.wToLocationType = d.wToLocationType,
					--		vd.wToLocationCompNo = d.wToLocationCompNo, vd.wToLocationName = d.wToLocationName, vd.wAgentCodeIn = d.wAgentCodeIn,
					--		vd.wRecordDatetime = d.wRecordDatetime
					--	FROM #sDataSet_SetVIPRealTimeWorkDtl d
					--	INNER JOIN [dbo].[eVIPRealTimeWorkDtl] vd
					--	ON d.RowId = vd.RowID
						
					--END
					ELSE IF (@pActionType = 'D') BEGIN
						RAISERROR ('Deleted operation is not allowed', 16, 1);	
					END
					Set @sLoopStart = @sLoopStart + 1
				END
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetVIPRealTimeWorkDtl

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END

			RETURN 0
			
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
	  		EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet_SetVIPRealTimeWorkDtl') IS NOT NULL
			DROP TABLE #sDataSet_SetVIPRealTimeWorkDtl
END

GO
