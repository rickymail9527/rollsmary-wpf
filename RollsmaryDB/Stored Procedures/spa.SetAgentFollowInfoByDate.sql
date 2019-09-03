SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


/**** mAgentFollow ****/
CREATE PROCEDURE [spa].[SetAgentFollowInfoByDate] (
	/*
		版面: MD週期跟進管理
	*/
	@pXML XML,
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN

	SET NOCOUNT ON;
	  DECLARE
	   @sHdrTableName	VARCHAR(50) = 'mAgentFollow', -- For RowID
	   @sDtlTableName	VARCHAR(50) = 'mAgentFollowDtl',	  
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sHdrRowID		BIGINT	  = 0,
	   @sDtlRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now(),
	   @stmpCount INT = 0,
	   @sTmpDtlRowID BIGINT = 0 ,
	   @pIsSyncToSUNPBX BIT =0,
	   @pAgentCodeIn VARCHAR(14);
    DECLARE @sReturnRowID TABLE (RowID BIGINT);

	DECLARE @sAgentCodeInSyncToSUNPBX TABLE(
		wAgentCodeIn VARCHAR(14)
	)

   /*
	SELECT RowID 
	FROM @sReturnRowID
	return*/

	    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    BEGIN TRY
	
	   SELECT
		  wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
		  *
	   INTO #sDataSet_SetStaffFollow
	   FROM
		  OPENXML(@sDocHandle, 'DataSet/Record', 1)
		  WITH ( RowID BIGINT,
				 wAgentFollowRid BIGINT,
				 wAgentCodeIn VARCHAR(14),
				 wDeptRid BIGINT,
				 wTeamRid BIGINT,
				 wUsrRid BIGINT,
				 wStatus CHAR(1),
				 wUpdBy BIGINT,
				 wUpdDt DATETIME2(7),
				 wYearMth VARCHAR(6),
				 wIsMainInCharge CHAR(1),
				 wIsComm CHAR(1),
				 wIsNewComm CHAR(1),
				 RecordState CHAR
			  );

	   UPDATE tmp
	   SET wAgentFollowRid = maf.wOrgRID
	   FROM #sDataSet_SetStaffFollow tmp	  
	   INNER JOIN dbo.mAgentFollow maf ON maf.wAgentCodeIn = tmp.wAgentCodeIn
								   AND maf.wDeptRid = tmp.wDeptRid
								   AND maf.wTeamRid = tmp.wTeamRid
								   AND maf.wStatus = 'A'
								   AND maf.wYearMth = Tmp.wYearMth
								   WHERE  ISNULL(tmp.wAgentFollowRid, 0) = 0;
									
									
	   --UPDATE tmp
	   --SET RowID = mafd.RowID
	   --FROM #sDataSet_SetStaffFollow tmp
	   --INNER JOIN dbo.mAgentFollowDtl mafd ON tmp.wAgentFollowRid = mafd.wAgentFollowRid
				--					  AND mafd.wUsrRid = tmp.wUsrRid
				--					  AND mafd.wStatus = 'A'
				--					  AND mafd.wYearMth = '';




       SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetStaffFollow))
	   BEGIN
	   
	   
	  	  IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN

		  	IF ISNULL((SELECT wAgentFollowRid FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart), 0) = 0
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sHdrTableName, @sHdrRowID OUTPUT;


				INSERT INTO dbo.mAgentFollow (   RowID,
										   wCurDateTime,
										   wAgentCodeIn,
										   wDeptRid,
										   wTeamRid,
										   wStatus,
										   wUpdBy,
										   wUpdDt,
										   wYearMth,
										   wOrgRID
									    )
				SELECT
				    @sHdrRowID,
				    @sUpdDt,
				    tmp.wAgentCodeIn,
				    tmp.wDeptRid,
				    tmp.wTeamRid,
				    'A',
				    @pUpdBy,
				    @sUpdDt,
				    tmp.wYearMth,
				    @sHdrRowID
				FROM #sDataSet_SetStaffFollow tmp
				WHERE wRowNum = @sLoopStart
					 AND ISNULL(wAgentFollowRid, 0) = 0;

				UPDATE tmp
				SET wAgentFollowRid = @sHdrRowID
				FROM #sDataSet_SetStaffFollow tmp
				WHERE wRowNum = @sLoopStart
					 AND ISNULL(wAgentFollowRid, 0) = 0;
			 END;

		 SET @pIsSyncToSUNPBX=1;
		 INSERT INTO @sAgentCodeInSyncToSUNPBX
	     SELECT tmp.wAgentCodeIn FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum = @sLoopStart;


		 EXEC spa.GetRowID @pMainCompNo, @sDtlTableName, @sDtlRowID OUTPUT;
     	 INSERT INTO dbo.mAgentFollowDtl (	  RowID,
										  wAgentFollowRid,
										  wUsrRid,
										  wStatus,
										  wUpdBy,
										  wUpdDt,
										  wYearMth,
										  wOrgRID,
										  wIsMainInCharge,
										  wCurDateTime,
										  wIsComm
									   )
			  SELECT
				@sDtlRowID,
				tmp.wAgentFollowRid,
				tmp.wUsrRid,
				tmp.wStatus,
				@pUpdBy,
				@sUpdDt,
				tmp.wYearMth,
				@sDtlRowID,
				'N',
				GETDATE(),
				tmp.wIsComm
			 FROM #sDataSet_SetStaffFollow tmp
			 WHERE wRowNum = @sLoopStart
				  AND ISNULL(RowID, 0) = 0;


			 IF((SELECT tmp.wIsComm FROM #sDataSet_SetStaffFollow tmp  WHERE wRowNum = @sLoopStart) = 'Y')
			 BEGIN
				 WITH cteSummary AS (
				 SELECT tmp.RowID,tmp.wAgentFollowRid,tmp.wAgentCodeIn,tmp.wYearMth,tmp.wDeptRid FROM #sDataSet_SetStaffFollow tmp  WHERE wRowNum = @sLoopStart
				 )					
				UPDATE afd SET afd.wIsComm='N'
				FROM cteSummary 
				INNER JOIN dbo.mAgentFollow af ON af.wAgentCodeIn = cteSummary.wAgentCodeIn AND af.wDeptRid=cteSummary.wDeptRid AND af.wYearMth=cteSummary.wYearMth
				INNER JOIN dbo.mAgentFollowDtl afd ON af.wOrgRID=afd.wAgentFollowRid AND afd.wIsComm='Y'
				WHERE afd.RowID!=cteSummary.RowID AND  af.wAgentCodeIn=cteSummary.wAgentCodeIn AND afd.wYearMth=cteSummary.wYearMth
		     END; 

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN
		  			UPDATE mafDtl
				    SET						
						wStatus = tmp.wStatus,
						wUpdBy = @pUpdBy,
						wUpdDt = @sUpdDt,					
						wIsComm = tmp.wIsComm
					 FROM  #sDataSet_SetStaffFollow tmp
					 INNER JOIN dbo.mAgentFollowDtl mafDtl ON mafDtl.RowID = tmp.RowID 
					 WHERE tmp.wRowNum = @sLoopStart;

			 IF((SELECT tmp.wIsComm FROM #sDataSet_SetStaffFollow tmp  WHERE wRowNum = @sLoopStart) = 'Y')
			 BEGIN
				 WITH cteSummary AS (
				 SELECT tmp.RowID,tmp.wAgentFollowRid,tmp.wAgentCodeIn,tmp.wYearMth,tmp.wDeptRid FROM #sDataSet_SetStaffFollow tmp  WHERE wRowNum = @sLoopStart
				 )					
				UPDATE afd SET afd.wIsComm='N'
				FROM cteSummary 
				INNER JOIN dbo.mAgentFollow af ON af.wAgentCodeIn = cteSummary.wAgentCodeIn AND af.wDeptRid=cteSummary.wDeptRid AND af.wYearMth=cteSummary.wYearMth
				INNER JOIN dbo.mAgentFollowDtl afd ON af.wOrgRID=afd.wAgentFollowRid AND afd.wIsComm='Y'
				WHERE afd.RowID!=cteSummary.RowID AND  af.wAgentCodeIn=cteSummary.wAgentCodeIn AND afd.wYearMth=cteSummary.wYearMth
		     END;  

		  END;
		--  ELSE IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'D'
		--	  BEGIN				
	    --    END;
	  SET @sLoopStart = @sLoopStart + 1;

	  END;
	  
	     IF @pIsSyncToSUNPBX =1
		BEGIN							
				DECLARE MY_CURSOR CURSOR 
				LOCAL STATIC READ_ONLY FORWARD_ONLY
				FOR 
				SELECT DISTINCT wAgentCodeIn 
				FROM @sAgentCodeInSyncToSUNPBX

				OPEN MY_CURSOR
				FETCH NEXT FROM MY_CURSOR INTO @pAgentCodeIn
				WHILE @@FETCH_STATUS = 0
				BEGIN 					
					EXEC [spa].[SetSyncApiToSUNPBX] @pAgentCodeIn
					FETCH NEXT FROM MY_CURSOR INTO @pAgentCodeIn
				END
				CLOSE MY_CURSOR
				DEALLOCATE MY_CURSOR			
		END



	    SELECT tmp.RowID AS RowID FROM #sDataSet_SetStaffFollow tmp;
	   	
	   	
	 END TRY
	 BEGIN CATCH
	 DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);
		  	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;

	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;
	   	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;


END

GO
