SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUNMD_SetAgentDatingProcess] (
    /*
		EXEC [apiSet].[SUNMD_SetAgentDatingProcess]
	*/
    @pXML AS  XML,
	@pPXML AS XML,
	@pUXML AS XML,
	@pTXML AS XML,
	@pRtnRid as bigint output,
    @pErrCode INT		   = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT OFF;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE
	   @pTUXML		 XML,
	   @sDocHandle	  INT,
	   @sUDocHandle			INT,
	   @sPDocHandle			INT,
	   @sTDocHandle			INT,
	   @sTUDocHandle		INT,
	   @sBeginTranCount INT   = 0,
	   @sRecCount	  INT	  = 0,
	   @sRuningIndex INT	  = 1,
	   @sSubRuningIndex INT   = 1,
	   @sSubRecCount INT	  = 0,
	   @sRowID	  BIGINT	  = 0,
	   @sTRowID	  BIGINT	  = 0,
	   @sActionType	CHAR(1),
	   @sNow		  DATETIME2 = dbo.fnUTC8Now(),
	   @sUpdBy   BIGINT = 0, --2018-03-31 Terry說直接改成Header的wUpdBy,api不會傳wCrtBy入來，如果是Insert，就直接用wUpdBy,後面不會再改wCrtBy
	   @sUpdDt   DATETIME2 = dbo.fnUTC8Now()

	DECLARE @sRtn TABLE (RowID BIGINT);

	DECLARE @stRtn TABLE (RowID BIGINT);

	--For VS DBML/EDMX
    --SELECT TOP 1 RowID FROM @sRtn; RETURN;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	-- Agent Dating
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SUNMD_SetAgentDating
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT, 
			wCompNo INT, 
			wContactTypeName NVARCHAR(100), 
			wRefNo VARCHAR(30), 
			wLocation NVARCHAR(50), 
			wCategoryCd VARCHAR(30), 
            wSubCategoryCd VARCHAR(30), 
			wDeptCd VARCHAR(30), 
			wExpAmount NUMERIC(18,4), 
			wExpAmountCurrCode VARCHAR(3), 
			wDateFrom DATETIME2, 
			wDateTo DATETIME2, 
			wContactStatus VARCHAR(20), 
			wRemark NVARCHAR(500), 
			wStatus CHAR(1), 
			wCrtDt DATETIME2, 
			wCrtBy BIGINT, 
			wUpdDt DATETIME2, 
			wUpdBy BIGINT,
            wReason NVARCHAR(200),
            wPurpose VARCHAR(30),
            wAdviceRid BIGINT,
            wPeriod VARCHAR(30),
            wApprover BIGINT,
            wRegion VARCHAR(30),
            wAssistantDt DATETIME2,
            wApproverDt DATETIME2
		   );
	--
	-- Agent Dating User
	EXEC sp_xml_preparedocument @sUDocHandle OUTPUT, @pUXML

	SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetContactTranUsr
    FROM
	   OPENXML(@sUDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT, 
			wContactTranRid BIGINT, 
			wUsrRid BIGINT, 
			wDeptCd VARCHAR(30), 
			wStatus CHAR(1), 
			wCrtDt DATETIME2, 
			wCrtBy BIGINT, 
			wUpdDt DATETIME2, 
			wUpdBy BIGINT
		   );
	--
	-- Agent Dating Participant
	EXEC sp_xml_preparedocument @sPDocHandle OUTPUT, @pPXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetContactTranParticipant
    FROM
	   OPENXML(@sPDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT, 
			wContactTranRid BIGINT, 
			wAgentCodeIn VARCHAR(14), 
			wParticipated CHAR(1), 
			wStatus CHAR(1), 
			wCrtDt DATETIME2, 
			wCrtBy BIGINT, 
			wUpdDt DATETIME2, 
			wUpdBy BIGINT
		   );
	--
	-- Agent Dating Tasksheet
	EXEC sp_xml_preparedocument @sTDocHandle OUTPUT, @pTXML;

	SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetTaskSheet
    FROM
	   OPENXML(@sTDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT, wCompNo INT, wCounterRid BIGINT, wDeptCd VARCHAR(30), wUsrRid BIGINT, wDate DATE, wTaskType VARCHAR(30),  
			wSubTaskType VARCHAR(30), wIsInhouse CHAR(1), wContent NVARCHAR(4000), wRemark NVARCHAR(500),  
			wRelateAgentCodeIn VARCHAR(14), wRelatedType VARCHAR(30), wRelatedRid BIGINT, wHasDoc CHAR(1),  
			wStatus CHAR(1), wCrtDt DATETIME2, wCrtBy BIGINT, wUpdDt DATETIME2, wUpdBy BIGINT, 
			wFollowUpDt DATETIME2, wFollowUpBy BIGINT, wTaskSheetStatus VARCHAR(30), wTaskSheetUsrLstXML NVARCHAR(MAX)
		   );

	BEGIN TRY
		
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		SELECT @sUpdBy = ISNULL(wUpdBy,1000000000)
		FROM #sDataSet_SUNMD_SetAgentDating

		--Agent Dating
		SELECT @sActionType = CASE WHEN ISNULL(ac.RowID, -1) = -1 THEN 'I' ELSE 'U' END
		FROM #sDataSet_SUNMD_SetAgentDating AS ssad
		LEFT JOIN CRM.dbo.eContactTran AS ac ON ac.RowID = ssad.RowID

		SET @pXML = (	SELECT TOP 1
						ssad.RowID,
						ssad.wCompNo,
						ssad.wContactTypeName,
						wRefNo = CASE WHEN @sActionType = 'I' THEN '' ELSE ac.wRefNo END,
						ssad.wLocation,
						ssad.wCategoryCd,
                        ssad.wSubCategoryCd,
						ssad.wDeptCd,
						ssad.wExpAmount,
						ssad.wExpAmountCurrCode,
						ssad.wDateFrom,
						ssad.wDateTo,
						ssad.wContactStatus,
						ssad.wRemark,
						ssad.wStatus,
						CASE WHEN @sActionType = 'I' THEN @sUpdDt ELSE ac.wCrtDt END AS wCrtDt,--ssad.wCrtDt, 2018-03-31 Terry說直接改成Insert的時候用wUpdDt，修改的時候wCrtDt不變
						wCrtBy = CASE WHEN @sActionType = 'I' THEN ISNULL(@sUpdBy, 1000000000) ELSE ac.wCrtBy END,--ISNULL(mcu.RowID, 1000000000),2018-03-31 Terry說直接改成Insert的時候用wUpdBy，修改的時候wCrtBy不變
						@sUpdDt AS wUpdDt,--ssad.wUpdDt, 2018-03-31 Terry說直接改成系統時間
						wUpdBy = ISNULL(@sUpdBy, 1000000000),
                        wReason = isnull(ssad.wReason,''),
                        wPurpose = ISNULL(ssad.wPurpose,''),
                        ssad.wAdviceRid,
                       wPeriod =  ISNULL(ssad.wPeriod,''),
                       wApprover =  ISNULL(ssad.wApprover,''),
                       wRegion =  ISNULL(ssad.wRegion,''),
                       wAssistantDt = ISNULL(ssad.wAssistantDt,'0001-01-01 00:00:00.0000000'),--2018-04-08 因為Terry 反應說API報Error, wAssistantDt & wApproverDt 這兩個Value  API可以為NULL.
                       wApproverDt  = ISNULL(ssad.wApproverDt,'0001-01-01 00:00:00.0000000')
					FROM #sDataSet_SUNMD_SetAgentDating AS ssad
					LEFT JOIN CRM.dbo.eContactTran AS ac ON ac.RowID = ssad.RowID
					LEFT JOIN dbo.mUsr AS mu ON mu.RowID = ssad.wUpdBy
					LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = ssad.wCrtBy
					FOR XML RAW('Record'), ROOT('DataSet')
				 );

	   -- SELECT @pXML;

		INSERT INTO @sRtn
		EXEC CRM.spa.SetContactTran @pXML = @pXML, -- xml
			@pActionType = @sActionType,
			@pMainCompNo = NULL, -- int
			@pNonceToken = '', -- varchar(64)
			@pReturnResultSet = 'Y' ,
			@pErrCode = @pErrCode OUTPUT, -- int
			@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

		SELECT TOP 1 @sRowID = RowID FROM @sRtn

		--Agent Dating User
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetContactTranUsr
		WHILE @sRuningIndex <= @sRecCount BEGIN
			IF (
				SELECT COUNT(*)
				FROM #sDataSet_SetContactTranUsr sctu
				INNER JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sctu.wUsrRid
				WHERE tm.wStatus = 'A' AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
				AND sctu.wRowNum = @sRuningIndex) = 0 
			BEGIN
				 set @pErrCode = 9999
				 set @pErrMsg = N'找不到員工相關部門/小組'
				 RAISERROR (@pErrMsg, 11, 1)
			END
			
			SELECT @sActionType = CASE WHEN ISNULL(ctu.RowID, -1) = -1 THEN 'I' ELSE 'U' END
			FROM #sDataSet_SetContactTranUsr AS sctu
			LEFT JOIN CRM.dbo.eContactTranUsr AS ctu ON sctu.RowID = ctu.RowID
			WHERE sctu.wRowNum = @sRuningIndex 

			SET @pUXML = (	SELECT TOP 1
				    sctu.RowID,
				    wContactTranRid = @sRowID,
				    sctu.wUsrRid,
				    wDeptCd = de.wCode,
				    sctu.wStatus,
					wCrtDt = CASE WHEN @sActionType = 'I' THEN @sUpdDt ELSE d.wCrtDt END, --CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE d.wCrtDt END, 2018-03-31 Terry說直接改成系統時間
				    wCrtBy = CASE WHEN @sActionType = 'I' THEN ISNULL(@sUpdBy, 1000000000) ELSE d.wCrtBy END,--ISNULL(mcu.RowID, 1000000000),2018-03-31 Terry說直接改成Insert的時候用wUpdBy，修改的時候wCrtBy不變
					wUpdDt = @sUpdDt ,
					wUpdBy = ISNULL(@sUpdBy, 1000000000)			    
				FROM #sDataSet_SetContactTranUsr AS sctu
				LEFT JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sctu.wUsrRid 
					AND tm.wStatus = 'A' 
					AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
				LEFT JOIN dbo.mTeam t ON t.RowID = tm.wTeamRID
				LEFT JOIN dbo.mDepartment de ON de.RowID = t.wDeptRID
				LEFT JOIN CRM.dbo.eContactTranUsr d ON d.RowID = sctu.RowID
				LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sctu.wUpdBy
				LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = sctu.wCrtBy
				WHERE sctu.wRowNum = @sRuningIndex
				FOR XML RAW('Record'), ROOT('DataSet')
			 );

		   -- SELECT @pXML;
			EXEC CRM.spa.SetContactTranUsr @pXML = @pUXML, -- xml
				@pActionType = @sActionType,
				@pMainCompNo = NULL, -- int
				@pNonceToken = '', -- varchar(64)
				@pReturnResultSet = 'N' ,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
			
			SET @sRuningIndex = @sRuningIndex + 1;
		END

		--Agent Dating Participant
		SET @sRuningIndex = 1;
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetContactTranParticipant
		WHILE @sRuningIndex <= @sRecCount BEGIN
			SELECT @sActionType = CASE WHEN ISNULL(ctp.RowID, -1) = -1 THEN 'I' ELSE 'U' END
			FROM #sDataSet_SetContactTranParticipant AS sctp
			LEFT JOIN CRM.dbo.eContactTranParticipant AS ctp ON sctp.RowID = ctp.RowID
			WHERE sctp.wRowNum = @sRuningIndex

			SET @pPXML = (	SELECT TOP 1
							sctp.RowID,
							wContactTranRid = @sRowID,
							sctp.wAgentCodeIn,
							sctp.wParticipated,
							sctp.wStatus,
							wCrtDt = CASE WHEN @sActionType = 'I' THEN @sUpdDt ELSE d.wCrtDt END,--CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE d.wCrtDt END, 2018-03-31 Terry說直接改成Insert的時候用wUpdDt，修改的時候wCrtDt不變
							wCrtBy = CASE WHEN @sActionType = 'I' THEN ISNULL(@sUpdBy, 1000000000) ELSE d.wCrtBy END,--ISNULL(mcu.RowID, 1000000000), 2018-03-31 Terry說直接改成Insert的時候用wUpdBy，修改的時候wCrtBy不變
							wUpdDt = @sUpdDt ,
							wUpdBy = ISNULL(@sUpdBy, 1000000000)			    
						FROM #sDataSet_SetContactTranParticipant AS sctp
						LEFT JOIN CRM.dbo.eContactTranParticipant d ON d.RowID = sctp.RowID
						LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sctp.wUpdBy
						LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = sctp.wCrtBy
						WHERE sctp.wRowNum = @sRuningIndex
						FOR XML RAW('Record'), ROOT('DataSet')
					 );

		   -- SELECT @pXML;
			EXEC CRM.spa.SetContactTranParticipant @pXML = @pPXML, -- xml
				@pActionType = @sActionType,
				@pMainCompNo = NULL, -- int
				@pNonceToken = '', -- varchar(64)
				@pReturnResultSet = 'N' ,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

		SET @sRuningIndex = @sRuningIndex + 1;
		END
		--

		--Agent Dating Task Sheet
		SET @sRuningIndex = 1;
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetTaskSheet
		WHILE @sRuningIndex <= @sRecCount BEGIN
			DELETE FROM @stRtn 

			IF (
				SELECT COUNT(*)
				FROM #sDataSet_SetTaskSheet sts
				INNER JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sts.wUsrRid
				WHERE tm.wStatus = 'A' AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
				AND sts.wRowNum = @sRuningIndex) = 0 
			BEGIN
				 set @pErrCode = 9999
				 set @pErrMsg = N'找不到員工相關部門/小組'
				 RAISERROR (@pErrMsg, 11, 1)
			END

			SELECT @sActionType = CASE WHEN ISNULL(ctu.RowID, -1) = -1 THEN 'I' ELSE 'U' END
			FROM #sDataSet_SetTaskSheet AS sts
			LEFT JOIN CRM.dbo.eTaskSheet AS ctu ON sts.RowID = ctu.RowID
			WHERE sts.wRowNum = @sRuningIndex

			SET @pTXML = (	SELECT TOP 1
							sts.RowID,
							wCompNo = sc.wRollexCompNo , --wCompNo
							sts.wCounterRid,
							wDeptCd = de.wCode,
							sts.wUsrRid,
							sts.wDate,
							sts.wTaskType,
							sts.wSubTaskType,
							sts.wIsInhouse,
							sts.wContent,
							sts.wRemark,
							sts.wRelateAgentCodeIn,
							wRelatedType = 'eContactTran',
							wRelatedRid = @sRowID,
							sts.wHasDoc,
							sts.wStatus,
							wCrtDt = CASE WHEN @sActionType = 'I' THEN @sUpdDt ELSE ts.wCrtDt END,--CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE ts.wCrtDt END, 2018-03-31 Terry說直接改成系統時間
							wCrtBy = CASE WHEN @sActionType = 'I' THEN ISNULL(@sUpdBy, 1000000000) ELSE ts.wCrtBy END,--ISNULL(mcu.RowID, 1000000000), 2018-03-31 Terry說直接改成Insert的時候用wUpdBy，修改的時候wCrtBy不變
							wUpdDt = @sUpdDt ,
							wUpdBy = ISNULL(@sUpdBy, 1000000000)	,
							wFollowUpDt = CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE ts.wFollowUpDt END,
							wFollowUpBy =ISNULL(mu.RowID, 1000000000), --CASE WHEN @sActionType = 'I' THEN ISNULL(mu.RowID, 1000000000) ELSE ts.wFollowUpBy END,
							sts.wTaskSheetStatus    
						FROM #sDataSet_SetTaskSheet AS sts
						LEFT JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sts.wUsrRid 
							AND tm.wStatus = 'A' 
							AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
						LEFT JOIN dbo.mTeam t ON t.RowID = tm.wTeamRID
						LEFT JOIN dbo.mDepartment de ON de.RowID = t.wDeptRID
						LEFT JOIN CRM.dbo.eTaskSheet ts ON ts.RowID = sts.RowID
						LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = sts.wCounterRid AND sc.wStatus = 'A'
						LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sts.wUpdBy
						LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = sts.wCrtBy
						WHERE sts.wRowNum = @sRuningIndex
						FOR XML RAW('Record'), ROOT('DataSet')
					 );

		   -- SELECT @pXML;

		    INSERT INTO @stRtn
			EXEC CRM.spa.SetTaskSheet @pXML = @pTXML, -- xml
				@pActionType = @sActionType,
				@pMainCompNo = NULL, -- int
				@pNonceToken = '', -- varchar(64)
				@pReturnResultSet = 'Y' ,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			--Task Sheet User
			IF OBJECT_ID('tempdb..#sDataSet_TaskSheetUsr') IS NOT NULL
				DROP TABLE #sDataSet_TaskSheetUsr
			SELECT TOP 1 @sTRowID = RowID FROM @stRtn;
			Select @sTRowID;
			SELECT @pTUXML = CAST(wTaskSheetUsrLstXML as XML) FROM #sDataSet_SetTaskSheet sts WHERE sts.wRowNum = @sRuningIndex
			EXEC sp_xml_preparedocument @sTUDocHandle OUTPUT, @pTUXML;

			SELECT
			   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
			   *
			INTO #sDataSet_TaskSheetUsr
			FROM
			   OPENXML(@sTUDocHandle, 'DataSet/Record', 1)
			   WITH (	  
					[RowID] BIGINT ,
					[wTaskSheetRid] BIGINT ,
					[wUsrRid] BIGINT ,
					[wStatus] CHAR(1) ,
					[wDeptCd] VARCHAR(30) ,
					[wRemark] NVARCHAR(500),
					[wCrtDt] DATETIME2(7) ,
					[wCrtBy] BIGINT ,
					[wUpdDt] DATETIME2(7) ,
					[wUpdBy] BIGINT
				   );

			SET @sSubRuningIndex = 1;
			SELECT @sSubRecCount = COUNT(*) FROM #sDataSet_TaskSheetUsr
			WHILE @sSubRuningIndex <= @sSubRecCount BEGIN 
				IF (
					SELECT COUNT(*)
					FROM #sDataSet_TaskSheetUsr stsu
					INNER JOIN dbo.eTeamMembers tm ON tm.wUsrRID = stsu.wUsrRid
					WHERE tm.wStatus = 'A' AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
					AND stsu.wRowNum = @sSubRuningIndex) = 0 
				BEGIN
					 set @pErrCode = 9999
					 set @pErrMsg = N'找不到員工相關部門/小組'
					 RAISERROR (@pErrMsg, 11, 1)
				END

				SELECT @sActionType = CASE WHEN ISNULL(ctu.RowID, -1) = -1 THEN 'I' ELSE 'U' END
				FROM #sDataSet_TaskSheetUsr AS stsu
				LEFT JOIN CRM.dbo.eTaskSheetUsr AS ctu ON stsu.RowID = ctu.RowID
				WHERE stsu.wRowNum = @sSubRuningIndex

				SET @pTUXML = (	SELECT TOP 1
						sts.RowID,
						wTaskSheetRid = @sTRowID,
						sts.wUsrRid,
						sts.wStatus,
						wDeptCd = de.wCode,
						sts.wRemark,					
						wCrtDt = CASE WHEN @sActionType = 'I' THEN @sUpdDt ELSE tsu.wCrtDt END,--CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE tsu.wCrtDt END, 2018-03-31 Terry說直接改成Insert的時候用wUpdDt，修改的時候wCrtDt不變
						wCrtBy = CASE WHEN @sActionType = 'I' THEN ISNULL(@sUpdBy, 1000000000) ELSE tsu.wCrtBy END,--ISNULL(mcu.RowID, 1000000000), 2018-03-31 Terry說直接改成Insert的時候用wUpdBy，修改的時候wCrtBy不變
						wUpdDt = @sUpdDt ,
						wUpdBy = ISNULL(@sUpdBy, 1000000000)
					FROM #sDataSet_TaskSheetUsr AS sts
					LEFT JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sts.wUsrRid 
						AND tm.wStatus = 'A' 
						AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
					LEFT JOIN dbo.mTeam t ON t.RowID = tm.wTeamRID
					LEFT JOIN dbo.mDepartment de ON de.RowID = t.wDeptRID
					LEFT JOIN CRM.dbo.eTaskSheetUsr tsu ON @sTRowID = sts.RowID
					LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sts.wUpdBy
					LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = sts.wCrtBy
					WHERE sts.wRowNum = @sSubRuningIndex
					FOR XML RAW('Record'), ROOT('DataSet')
				 );

				EXEC CRM.spa.SetTaskSheetUsr @pXML = @pTUXML, -- xml
				@pActionType = @sActionType,
				@pMainCompNo = NULL, -- int
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
				SET @sSubRuningIndex = @sSubRuningIndex + 1
			END

			SET @sRuningIndex = @sRuningIndex + 1;
		END
		
		SELECT top 1 @pRtnRid = RowID FROM @sRtn;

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
	        
	END CATCH
    

    EXEC sp_xml_removedocument @sDocHandle;

END;
GO
