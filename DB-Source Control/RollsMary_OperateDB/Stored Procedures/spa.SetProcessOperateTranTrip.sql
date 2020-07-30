SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessOperateTranTrip]
(
	/*
	版面：營運記錄-關聯單號保存
	2020-06-18 OP#38809, 營運記錄 - 加入關聯單號
	2020-07-07_18:49:12 客人可以不一樣， 但貨幣要一樣(需求 From Terry)
	2020-07-30 舊DB不支持Json, 參數改為XML方式

	DECLARE   @pErrCode INT = 0 ,
	          @pErrMsg NVARCHAR(200);
	EXEC [spa].[SetProcessOperateTranTrip] 
	     N'<DataSet><Record wRefNo="YTA100352" wOperateRefNo="YTA100351"  wStatus = "A" wUpdBy = "1000001432"/></DataSet>',
	     10,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/ 
	  --@pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pXML XML,
	  @pMainCompNo  INT,
	  @pTestMode INT = 0,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'eOperateTranTrip', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = ''; 

		----------Base Param------------------------------------
		--DECLARE 
		--	@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		--	@sNonceToken VARCHAR(64) = '',			
		--	@sLastUpdDT datetime2(7) = dbo.fnUTC8Now();  -- For Checking Update is valid

		--SELECT * 
		--INTO #sBaseDataSet_SetProcessOperateTranTrip
		--FROM OPENJSON(@pBaseJson) WITH (			 	  
		--	TestMode INT, 
		--	NonceToken VARCHAR(64),			
		--	LastUpdDT DATETIME2(7) 
		-- );
	
		--IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessOperateTranTrip ds)
		--BEGIN
		--	SELECT TOP 1 
		--		@sTestMode = ISNULL(ds.TestMode, 0),
		--		@sNonceToken = ISNULL(ds.NonceToken, ''),
		--		@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		--	FROM #sBaseDataSet_SetProcessOperateTranTrip ds
		--END
		---------- END Base Param------------------------------------ 
		DECLARE @sDocHandleXML INT;
		EXEC sp_xml_preparedocument @sDocHandleXML OUTPUT, @pXML

		SELECT RowNum = ROW_NUMBER() OVER (ORDER BY wOperateRefNo)
		       ,* 
		INTO #sDataSet_SetProcessOperateTranTrip
		FROM OPENXML(@sDocHandleXML, 'DataSet/Record', 1) WITH (
           wRefNo VARCHAR(20), wOperateRefNo VARCHAR(20), wStatus CHAR(1), wUpdBy BIGINT
		)

		--SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY wOperateRefNo ) ,
  --              *
  --      INTO    #sDataSet_SetProcessOperateTranTrip
  --      FROM    
		--	OPENJSON(@pJson)		
		--WITH (
  --        wRefNo VARCHAR(20), wOperateRefNo VARCHAR(20), wStatus CHAR(1), wUpdBy BIGINT);        
        
		DECLARE @sRefNo VARCHAR(20),
		        @sOperateRefNo VARCHAR(20),
		        @sStatus CHAR(1),
		        @sUpdBy BIGINT,
				@sTripGroupNo VARCHAR(20),
				@sRID BIGINT;

		CREATE TABLE #sData_OperateTranTrip(
		    RowID BIGINT, wTripGroupNo VARCHAR(20), wOperateRefNo VARCHAR(20), 
			wSysRemark NVARCHAR(200), wStatus CHAR(1), wCrtBy BIGINT, wUpdBy BIGINT, RecordState VARCHAR(1)
		)

		SELECT TOP 1 @sRefNo = wRefNo, @sOperateRefNo = wOperateRefNo, @sStatus = wStatus, @sUpdBy = wUpdBy  
		FROM #sDataSet_SetProcessOperateTranTrip
    
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

        	DECLARE @sProcessXML XML,
			        @sBaseXML XML;
            SET @sBaseXML = (SELECT TestMode = @pTestMode,NonceToken = '',LastUpdDT = @sNow FOR XML RAW('Record'),ROOT('DataSet'))

		   ;WITH cteOpTranLastSeqNo AS (
			  SELECT wOperateTranRID,MAX(wSeqNo) wSeqNo 
			  FROM [dbo].[eOperateTranDtl] 
			  GROUP BY wOperateTranRID
			),cteCurOperateTran AS (
				SELECT ot.wRefNo,(CASE WHEN otds.wSectionNo <> otd.wLastSectionNo THEN '2' ELSE otd.wStatusPlace END) AS wStatusPlace,
					   (CASE WHEN otds.wSectionNo <> otd.wLastSectionNo THEN (CASE WHEN otd.wStatusOperate = '11' THEN '11' ELSE '10' END) ELSE otd.wStatusOperate END) AS wStatusOperate,
						ot.wCustomerRID,otd.wCustCurrCode,ot.wUpdDt
				FROM [dbo].[eOperateTran] ot
				INNER JOIN cteOpTranLastSeqNo otn ON ot.RowID = otn.wOperateTranRID
				INNER JOIN [dbo].[eOperateTranDtl] otd ON  otn.wOperateTranRID = otd.wOperateTranRID AND otd.wSeqNo = otn.wSeqNo
				LEFT JOIN dbo.eOperateTranDtlSection otds ON otds.wOperateTranDtlRID = otd.RowID
				WHERE ot.wRefNo IN (@sRefNo,@sOperateRefNo)
			)
			SELECT ot.wRefNo,ot.wStatusOperate,ot.wStatusPlace,ot.wCustomerRID, ot.wCustCurrCode, ot.wUpdDt 
			INTO #sDataSet_CurOperateTran
			FROM cteCurOperateTran ot

			IF (@sStatus = 'T' AND NOT EXISTS(SELECT 1 FROM #sDataSet_CurOperateTran WHERE wRefNo = @sRefNo))
			   OR (@sStatus = 'A' AND NOT EXISTS(SELECT 1 FROM #sDataSet_CurOperateTran WHERE wRefNo = @sOperateRefNo)) BEGIN
			     SET @pErrCode = 1001;
				 SET @pErrMsg = N'營運單或關聯單號不存在'
			     RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_CurOperateTran WHERE wRefNo = @sRefNo AND wStatusOperate = '12') BEGIN
			     SET @pErrCode = 1001;
				 SET @pErrMsg = N'營運單已結算不能修改關聯'
			     RAISERROR(@pErrMsg,16,1);
			END

			IF (SELECT COUNT(*) FROM (SELECT wCustCurrCode FROM #sDataSet_CurOperateTran ot GROUP BY wCustCurrCode) d) = 2 BEGIN
				 SET @pErrCode = 1001;
				 SET @pErrMsg =  N'不能關聯，該單貨幣不同';
				 RAISERROR(@pErrMsg,16,1);
			END

            IF @sStatus = 'A' AND NOT EXISTS(SELECT 1 FROM #sDataSet_CurOperateTran ot
			                     WHERE wRefNo = @sOperateRefNo 
								   AND (((ot.wStatusOperate = '2' AND ot.wStatusPlace = '2') 
										   OR ot.wStatusOperate IN ('3','5','7') 
										   OR ((ot.wStatusOperate = '4' OR ot.wStatusOperate = '6') AND ot.wStatusPlace = '1'))
										 OR ((ot.wStatusOperate IN ('10','11') OR (ot.wStatusOperate = '6' AND ot.wStatusPlace = '2')) AND ot.wUpdDt >= DATEADD(DAY,-5,(SELECT wUpdDt FROM #sDataSet_CurOperateTran WHERE wRefNo = @sRefNo)))
										)
			) BEGIN
			     SET @pErrCode = 1001;
				 SET @pErrMsg = N'營運單狀態不能關聯或相差超過5天'
			     RAISERROR(@pErrMsg,16,1);
			END

			IF @sStatus = 'A' BEGIN	--A關聯單號，T取消關聯
			  IF EXISTS(SELECT 1 FROM [dbo].[eOperateTranTrip] WHERE wStatus = 'A' AND wOperateRefNo = @sOperateRefNo) BEGIN 
			     --已有GroupNo
				 INSERT INTO #sData_OperateTranTrip([RowID], [wTripGroupNo], [wOperateRefNo], [wSysRemark], [wStatus], [wCrtBy], [wUpdBy], RecordState) 
				 SELECT 0 AS RowID, wTripGroupNo, @sRefNo AS wOperateRefNo, (@sRefNo + '-->' + @sOperateRefNo)  AS wSysRemark, 'A' AS wStatus, @sUpdBy AS wCrtBy, @sUpdBy AS wUpdBy, 'I' AS RecordState
				 FROM [dbo].[eOperateTranTrip] WHERE wStatus = 'A' AND wOperateRefNo = @sOperateRefNo
			  END ELSE BEGIN
			     --沒有GroupNo，新加一個
				 EXEC spa.GetRowID 10,'eOperateTranTripGroupNo',@pReturnRID = @sRID OUTPUT;
				 SELECT @sTripGroupNo = 'G' + CONVERT(VARCHAR,CONVERT(INT,SUBSTRING(CONVERT(VARCHAR ,@sRID),3,12)))

				 IF EXISTS(SELECT 1 FROM [dbo].[eOperateTranTrip] WHERE wStatus = 'A' AND wTripGroupNo = @sTripGroupNo) BEGIN
					 SET @pErrCode = 1002;
					 SET @pErrMsg = N'wTripGroupNo已存在，需要檢查數據'+ @sTripGroupNo
					 RAISERROR(@pErrMsg,16,1);
				 END

				 INSERT INTO #sData_OperateTranTrip([RowID], [wTripGroupNo], [wOperateRefNo], [wSysRemark], [wStatus], [wCrtBy], [wUpdBy], RecordState) 
				 SELECT 0 AS RowID, @sTripGroupNo AS wTripGroupNo, @sOperateRefNo AS wOperateRefNo, (@sRefNo + '-->' + @sOperateRefNo)  AS wSysRemark, 'A' AS wStatus, @sUpdBy AS wCrtBy, @sUpdBy AS wUpdBy, 'I' AS RecordState
				 UNION ALL
				 SELECT 0 AS RowID, @sTripGroupNo AS wTripGroupNo, @sRefNo AS wOperateRefNo, (@sRefNo + '-->' + @sOperateRefNo)  AS wSysRemark, 'A' AS wStatus, @sUpdBy AS wCrtBy, @sUpdBy AS wUpdBy, 'I' AS RecordState
			  END
			END
		
			--已有關係刪除
			IF (SELECT COUNT(*) FROM [dbo].[eOperateTranTrip] t1 INNER JOIN [dbo].[eOperateTranTrip] t2 ON t2.wStatus = 'A' AND t2.wOperateRefNo = @sRefNo AND t1.wTripGroupNo = t2.wTripGroupNo WHERE t1.wStatus = 'A') = 2 BEGIN
				INSERT INTO #sData_OperateTranTrip([RowID], [wTripGroupNo], [wOperateRefNo], [wSysRemark], [wStatus], [wCrtBy], [wUpdBy], RecordState) 
				SELECT t1.RowID, t1.wTripGroupNo, t1.wOperateRefNo, t1.wSysRemark, t1.wStatus, t1.wCrtBy, t1.wUpdBy, 'D' AS RecordState
				FROM [dbo].[eOperateTranTrip] t1 
				INNER JOIN [dbo].[eOperateTranTrip] t2 ON t2.wStatus = 'A' AND t2.wOperateRefNo = @sRefNo AND t1.wTripGroupNo = t2.wTripGroupNo
				WHERE t1.wStatus = 'A' 
			END ELSE BEGIN
				INSERT INTO #sData_OperateTranTrip([RowID], [wTripGroupNo], [wOperateRefNo], [wSysRemark], [wStatus], [wCrtBy], [wUpdBy], RecordState) 
				SELECT RowID,wTripGroupNo,wOperateRefNo, wSysRemark,wStatus,wCrtBy,wUpdBy, 'D' AS RecordState
				FROM [dbo].[eOperateTranTrip] WHERE wStatus = 'A' AND wOperateRefNo = @sRefNo
			END

			SELECT @sProcessXML = (
				SELECT *
				FROM #sData_OperateTranTrip
				FOR XML RAW('Record'),ROOT('DataSet')			
			);

			EXEC [spa].[SetOperateTranTrip] @pBaseTripXML = @sBaseXML,
				@pTripXML = @sProcessXML,
				@pMainCompNo= @pMainCompNo,
				@pReturnResultSet = @pReturnResultSet,
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT

			IF ISNULL(@pErrCode,0) != 0 BEGIN
			   RAISERROR(@pErrMsg,16,1);
			END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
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
		
                     EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;  
                END;
            ELSE
                THROW;
	    END CATCH

		EXEC sp_xml_removedocument @sDocHandleXML

		IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessOperateTranTrip') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetProcessOperateTranTrip;
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessOperateTranTrip') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessOperateTranTrip;
		IF OBJECT_ID('tempdb..#sDataSet_CurOperateTran') IS NOT NULL
            DROP TABLE #sDataSet_CurOperateTran;
END
GO
