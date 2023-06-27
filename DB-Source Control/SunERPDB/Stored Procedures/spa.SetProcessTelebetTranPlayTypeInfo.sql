SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetProcessTelebetTranPlayTypeInfo]
(
	/*
	 DECLARE   @pErrCode INT = 0 ,
      @pErrMsg NVARCHAR(200);
	 exec  [spa].[SetProcessTelebetTranPlayTypeInfo] 
	 N'<DataSet><Record RowID="1" AdmissionID="10010010" PlayType="BPLAY" RefNo="1002230" RecordState="I" /></DataSet>'
	 ,10,0,'','Y', @pErrCode OUTPUT, @pErrMsg OUTPUT
     SELECT @pErrCode, @pErrMsg
	*/
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'TelebetTranPlayTypeInfo', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

		DECLARE @sCallApiTable TABLE(
			wRowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
			AdmissionID BIGINT
		)
    
		DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, AdmissionID BIGINT, PlayType VARCHAR(15), RefNo VARCHAR(30), 
			RecordState VARCHAR(1),IsCallApiFundInBPlayInfo VARCHAR(1) --因為有個手動修改B數單和營運單的界面，所以需要這個參數去控制需不需要call api fundInBPlayInfo
		)
        
		INSERT INTO @vDataSet_TemDataForSet(
			RowID, AdmissionID, PlayType, RefNo,
			RecordState,IsCallApiFundInBPlayInfo 
		)
	    SELECT RowID	 = T.tmp.value('@RowID', 'BIGINT'), 
			   AdmissionID	 = T.tmp.value('@AdmissionID', 'BIGINT'), 
			   PlayType	 = T.tmp.value('@PlayType', 'VARCHAR(15)'), 
			   RefNo	 = T.tmp.value('@RefNo', 'VARCHAR(30)'),
			   RecordState  = T.tmp.value('@RecordState', 'VARCHAR(1)'),
			   IsCallApiFundInBPlayInfo = T.tmp.value('@IsCallApiFundInBPlayInfo', 'VARCHAR(1)')
	    FROM @pXML.nodes('/DataSet/Record') T (tmp)
		        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForSet GROUP BY AdmissionID, PlayType, RefNo HAVING COUNT(1) > 1)
			BEGIN
				SET @pErrCode = 1001;
				SET @pErrMsg = N'不可以操作重複記錄'
				RAISERROR(@pErrMsg,16,1);
			END


        	DECLARE @sProcessXML  XML,
			        @sCurrIndex	  INT = 1,
					@sPlayType VARCHAR(15),
					@sRefNo VARCHAR(20),
					@sRecordState VARCHAR(1),
					@sAdmissionID BIGINT;

            SELECT @sRecCount = COUNT(*) FROM @vDataSet_TemDataForSet

			WHILE @sCurrIndex <= @sRecCount BEGIN
				 SELECT @sPlayType = PlayType, @sRefNo = RefNo, @sAdmissionID = AdmissionID, @sRecordState = RecordState
				 FROM @vDataSet_TemDataForSet 
				 WHERE wRowNum = @sCurrIndex;

				 --Check 入場編號是否存在
				 IF NOT EXISTS(SELECT 1 FROM dbo.TelebetTranDtl WHERE AdmissionID = @sAdmissionID AND ActionType IN ('FUND_IN_REQUEST','TRANSFER_FUND_IN'))
				 BEGIN
				     SET @pErrCode = 1002;
					 SET @pErrMsg = N'入場編號不存在'
					 RAISERROR(@pErrMsg,16,1);
				 END

				 IF(ISNULL(@sRefNo,'') = '' AND @sRecordState = 'I')
				 BEGIN
					SET @pErrCode = 1003;

					SET @pErrMsg = N'不可以插入空白編號'
					RAISERROR(@pErrMsg,16,1);
				 END

				 IF @sPlayType = 'BPLAY' AND (@sRefNo <> '' OR @sRecordState <> 'U') --因為RefNo為空的時候是可以Save的，相当於Delete
				 BEGIN
					 IF(ISNULL(@sRefNo,'') = '' AND @sRecordState = 'I')
					 BEGIN
						SET @pErrCode = 1004;
						SET @pErrMsg = N'B數編號不可以為空'
						RAISERROR(@pErrMsg,16,1);
					 END

					IF EXISTS(SELECT 1 FROM dbo.TelebetTranPlayTypeInfo ttpti WHERE ttpti.RefNo = @sRefNo AND ttpti.AdmissionID <> @sAdmissionID)
					BEGIN
						SET @pErrCode = 1005;
						SET @pErrMsg = N'B數單已經被其他入場編號綁定'
						RAISERROR(@pErrMsg,16,1);
					END

					IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.eBPlayTran WHERE wRefNo = @sRefNo)
					BEGIN
						SET @pErrCode = 1006;
						SET @pErrMsg = N'B數單不存在'
						RAISERROR(@pErrMsg,16,1);
					END

					IF NOT EXISTS(SELECT 1 FROM dbo.TelebetTranPlayTypeInfo ttpti WHERE ttpti.RefNo = @sRefNo AND ttpti.AdmissionID = @sAdmissionID)
					BEGIN
						IF NOT EXISTS(SELECT 1
									  FROM RollsMary.dbo.vwBPlayTranDtl vbtd
									  WHERE vbtd.wRefNo = @sRefNo AND vbtd.wStatusBPlay IN ('1','2','3','4','5') OR (vbtd.wStatusBPlay = '6' AND vbtd.wStatusPlace = '1'))
						BEGIN 
							SET @pErrCode = 1007;
							SET @pErrMsg = N'B數單不存在/已取消/已離場/已結算'
							RAISERROR(@pErrMsg,16,1);
						END
					END
				 END

				 IF @sPlayType = 'OPERATE' AND (@sRefNo <> '' OR @sRecordState <> 'U')
				 BEGIN
					--營運單是否存在在Wcf端Check,因為營運用api去call準點，用opt.eOPTranDtlSection還是不夠即時

					IF(ISNULL(@sRefNo,'') = '' AND @sRecordState = 'I')
					BEGIN
					SET @pErrCode = 1008;
					SET @pErrMsg = N'營運編號不可以為空'
					RAISERROR(@pErrMsg,16,1);
					END

					IF EXISTS(SELECT 1 
							  FROM dbo.TelebetTranPlayTypeInfo ttpti 
							  INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttpti.AdmissionID
							  WHERE ttpti.RefNo = @sRefNo AND 
								    ttpti.AdmissionID <> @sAdmissionID AND
									tt.SysStatus = 'O')
					BEGIN
						SET @pErrCode = 1009;
						SET @pErrMsg = N'營運單已經被其他入場編號綁定'
						RAISERROR(@pErrMsg,16,1);
					END
				 END

				 SET @sCurrIndex = @sCurrIndex + 1;
			END	
				
            SELECT @sProcessXML =  (SELECT RowID, AdmissionID, PlayType, RefNo,
			RecordState  FROM @vDataSet_TemDataForSet FOR XML RAW('Record'),ROOT('DataSet'));

			EXEC [spa].[SetTelebetTranPlayTypeInfo] @sProcessXML, @pMainCompNo ,@pTestMode, @pNonceToken ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF ISNULL(@pErrMsg,'') = ''
			BEGIN
				--綁定B數單之後，要update telebetTran ratio
				IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForSet WHERE PlayType = 'BPLAY' AND ISNULL(RefNo,'') <> '')
				BEGIN
					;WITH cteRatio AS(
						SELECT ds.AdmissionID, SUM(ebpta.wRatio) AS wRatio --包括營運和公司的佔成
						FROM @vDataSet_TemDataForSet ds
						LEFT JOIN dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = ds.AdmissionID AND ttpti.PlayType = 'BPLAY'
						INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ds.AdmissionID
						INNER JOIN RollsMary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
						INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND tt.AgentCodeIn=ebpta.wAgentCodeIn--偷食的話，也需要update到TelebetTran
						WHERE ds.PlayType = 'BPLAY' AND 
							  ISNULL(ds.RefNo,'') <> '' 
						GROUP BY ds.AdmissionID
					)
					UPDATE tt
					SET tt.Ratio = ISNULL(cr.wRatio,0)
					FROM cteRatio cr
					INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = cr.AdmissionID
					
				END
			END 

			--手動修改B數單或者營運單,並且已經有成功的FUND_IN_REQUEST需要call api fundInBPlayInfo
			--注意，因為有可能B數單和營運單都清空了，所以call api fundInBPlayInfo的時候營運單號和B數單號都會空是正常的
			INSERT INTO @sCallApiTable
			(
			    AdmissionID
			)
			SELECT ds.AdmissionID
			FROM @vDataSet_TemDataForSet ds
			INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = ds.AdmissionID
			WHERE ds.IsCallApiFundInBPlayInfo = 'Y' AND 
				ttd.ActionType IN ('FUND_IN_REQUEST','TRANSFER_FUND_IN') AND
				ttd.SysStatus = 'C' AND
				ttd.ResponseStatus = 'S'
			GROUP BY ds.AdmissionID

			IF EXISTS(SELECT 1
					  FROM @sCallApiTable)
			BEGIN
				DECLARE @sRuningIndex INT = 1

				SELECT @sRecCount = COUNT(1)
				FROM @sCallApiTable scat

				WHILE @sRuningIndex <= @sRecCount 
				BEGIN
				    SELECT @sAdmissionID = scat.AdmissionID
					FROM @sCallApiTable scat
					WHERE scat.wRowNum = @sRuningIndex

					EXEC spa.SetApi_FundInBPlayInfo @pAdmissionID = @sAdmissionID,            -- bigint
					            @pMainCompNo = @pMainCompNo,             -- int
					            @pTestMode = @pTestMode,               -- int
					            @pErrCode = @pErrCode OUTPUT, -- int
					            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 
					BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END

					SET @sRuningIndex = @sRuningIndex + 1
				END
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
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH
END
GO
