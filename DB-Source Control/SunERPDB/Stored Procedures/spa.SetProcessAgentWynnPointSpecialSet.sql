SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessAgentWynnPointSpecialSet]
(
	/*
	 版面： 戶口特批的通用設定

	 2019-05-24 特別處理mSettlePeriod沒有合適的Date時, YearMonth爲Empty的問題
	 
	 2019-05-27 Fix Remark NULL

	 DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
	 exec  [SUNERP].[spa].[SetProcessAgentWynnPointSpecialSet]
	           N'<DataSet><Record RowID="0" CompNo="10" CageCodeIn="100000001" CrtBy="100000001" AgentCodeIn="1000010060" RecStatus="ACTIVE" 
			                      Remark="testu" UpdBy="1000000000" UpdDT="2018-12-03" RecordState="I" /></DataSet>'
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentWynnPointSpecialSet', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
			@pRowID				BIGINT = 0,
			@pRecStatus			VARCHAR(10),
			@pRecordState	    VARCHAR(1),
			@sDbRecStatus		VARCHAR(10),		
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sAgentCodeIn		VARCHAR(14),
			@sEffectYearMth     VARCHAR(6) =  '',
			@sNowYearMonth      VARCHAR(6) =  '';
        
		--SET @sNowYearMonth =CONVERT(VARCHAR(4), YEAR(@sNow)) + CASE WHEN MONTH(@sNow)<10 THEN '0' ELSE '' END  + CONVERT(VARCHAR(4), MONTH(@sNow))

		 -- 2019-03-05 取得當前時間的月份
		 SELECT @sNowYearMonth = msp.wYear + msp.wMonth
		   FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		   WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime
		
		--2019-05-24 特別處理mSettlePeriod沒有合適的Date時, YearMonth爲Empty的問題
		IF ISNULL(@sNowYearMonth,'') = ''
		BEGIN
			SET @sNowYearMonth = CONVERT(VARCHAR(6),@sNow,112);
		END

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
		DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), CrtTimestamp DATETIME2(7), CrtBy BIGINT, AgentCodeIn VARCHAR(14), RecStatus VARCHAR(10), EffectYearMth VARCHAR(6), ExpiredYearMth VARCHAR(6), Remark NVARCHAR(500), UpdBy BIGINT, UpdDT DATETIME2(7), 
			RecordState VARCHAR(1)
		)
        
		INSERT INTO @vDataSet_TemDataForSet(
			RowID, CompNo, CageCodeIn, CrtTimestamp, CrtBy, AgentCodeIn, RecStatus, EffectYearMth, ExpiredYearMth, Remark, UpdBy, UpdDT,
			RecordState 
		)
	    SELECT RowID	 = T.tmp.value('@RowID', 'BIGINT'), CompNo	 = T.tmp.value('@CompNo', 'INT'), CageCodeIn	 = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), CrtBy	 = T.tmp.value('@CrtBy', 'BIGINT'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), RecStatus	 = T.tmp.value('@RecStatus', 'VARCHAR(10)'), EffectYearMth	 = T.tmp.value('@EffectYearMth', 'VARCHAR(6)'), ExpiredYearMth	 = T.tmp.value('@ExpiredYearMth', 'VARCHAR(6)'), Remark	 = T.tmp.value('@Remark', 'NVARCHAR(500)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
			RecordState  = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXML.nodes('/DataSet/Record') T (tmp)
		        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			DECLARE @sProcessXML  XML;

			--只允許傳一條Record
			IF(SELECT COUNT(1) FROM @vDataSet_TemDataForSet) <> 1
			BEGIN
				SET @pErrCode = 1002;
				SET @pErrMsg = N'ERR_ONLY_ALLOW_ONE_RECORD';
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForSet WHERE CompNo NOT IN (SELECT wCompNo FROM RollsMary.dbo.mCompany))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'ERR_COMPNO_INVALID'
				RAISERROR(@pErrMsg,16,1);
			END
			

			IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForSet WHERE AgentCodeIn NOT IN (SELECT wAgentCodeIn FROM RollsMary.dbo.mAgent WHERE wStatus = 'A'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'ERR_AGENTCODEIN_INVALID'
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForSet WHERE RecStatus NOT IN ('ACTIVE','EXPIRED','CANCEL'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'ERR_RECSTATUS_INVALID'
				RAISERROR(@pErrMsg,16,1);
			END

		    IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForSet WHERE RecStatus = 'ACTIVE' AND RecordState = 'I' AND AgentCodeIn IN (SELECT AgentCodeIn FROM dbo.AgentWynnPointSpecialSet WHERE RecStatus = 'ACTIVE'))
			BEGIN
				DECLARE @sAgentCodeDisplay NVARCHAR(100)
				SELECT @sAgentCodeDisplay = ma.wAgentCode_Display FROM   RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn  IN(SELECT AgentCodeIn FROM  @vDataSet_TemDataForSet)
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'特批記錄已經存在 ' + @sAgentCodeDisplay + ''
				RAISERROR(@pErrMsg,16,1);
			END

			--取得當前的ID & Status
		   SELECT @pRowID = RowID,@pRecordState = RecordState,@pRecStatus = RecStatus FROM @vDataSet_TemDataForSet;
		   IF @pRecordState = 'U'
		   BEGIN
			  SELECT @sDbRecStatus = RecStatus  FROM  dbo.AgentWynnPointSpecialSet WHERE RowID = @pRowID;
		   END
		
			
			UPDATE @vDataSet_TemDataForSet SET CrtTimestamp = @sNow ,EffectYearMth = @sNowYearMonth WHERE RecordState = 'I'
			UPDATE @vDataSet_TemDataForSet SET ExpiredYearMth = @sNowYearMonth WHERE RecStatus = 'EXPIRED' OR RecStatus = 'CANCEL'
			--2019-05-27 Fix Remark NULL
            SELECT @sProcessXML =  (SELECT RowID, CompNo, CageCodeIn, CrtTimestamp, CrtBy, AgentCodeIn, RecStatus, EffectYearMth, ISNULL(ExpiredYearMth,'') AS ExpiredYearMth, ISNULL(Remark,'') AS Remark, UpdBy, UpdDT,
			RecordState   FROM @vDataSet_TemDataForSet FOR XML RAW('Record'),ROOT('DataSet'));

			---2019-05-31 更新這個SP的時候, 要更新AgentAccTypeSnapshot的AccountType='G01'
			SELECT @sAgentCodeIn = AgentCodeIn, @sEffectYearMth = EffectYearMth FROM @vDataSet_TemDataForSet
			UPDATE AgentAccTypeSnapshot SET AccountType = 'G01' WHERE AgentCodeIn = @sAgentCodeIn AND YearMth = @sEffectYearMth
			
			EXEC [spa].[SetAgentWynnPointSpecialSet] @sProcessXML, @pMainCompNo ,@pTestMode, @pNonceToken ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg, 11, 1);
			END

		   ---當狀態為有效(新增)或者取消時（修改）， 要更改轉換戶口積分 [spa].[SetWynnPointExchange]
		   --新增，或狀態有修改，並且是改爲取消時，才要Call 
		   IF ((@pRecordState = 'I' AND @pRecStatus = 'ACTIVE') OR
				 (@pRecordState = 'U' AND @pRecStatus <> @sDbRecStatus AND @pRecStatus = 'CANCEL'))
			BEGIN
				DECLARE 
						@sSpParam nvarchar(max),
						@sCompNo INT,
				        @sActionType VARCHAR(30),
						@sRowID  BIGINT,
						@sUpdBy BIGINT,
					    @sYearMth VARCHAR(6);

				SELECT @sAgentCodeIn = AgentCodeIn,   
					   @sUpdBy = UpdBy,
					   @sYearMth = EffectYearMth,
					   @sCompNo = CompNo
					FROM @vDataSet_TemDataForSet WHERE RowID = @pRowID


				IF(@pRecStatus = 'ACTIVE')
				BEGIN
					SET @sActionType = 'NONSHARE_TO_SHARE'
				END
				ELSE IF(@pRecStatus = 'CANCEL')
				BEGIN
					SET @sActionType = 'SHARE_TO_NONSHARE'
				END
				IF(@pRecordState = 'I')
				BEGIN
					SET @sYearMth = @sNowYearMonth
				END

				PRINT @sAgentCodeIn
				PRINT @sActionType
				PRINT @sUpdBy

				SET @sSpParam = '@pAgentCodeIn='''+ CONVERT(VARCHAR(14),@sAgentCodeIn) + '''' +
								',@pActionType=''' + CONVERT(VARCHAR(30),@sActionType) + '''' +
								',@pUpdBy=''' + CONVERT(VARCHAR(20), @sUpdBy) + '''' +
								',@pYearMth=''' + CONVERT(VARCHAR(6),ISNULL(@sYearMth,'')) +  '''' +
								', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
								', @pErrMsg=@pErrMsg OUTPUT' 	--@pErrMsg same with [spa].[ExecuteQueProcs]


			   	EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
				INSERT INTO RollsMary.dbo.eQueProcs
				(
					RowID,
					wCompNo,
					wProcsType,
					wSpName,
					wSpParam,
					wStatus,
					wCrtDt,
					wCrtBy,
					wUpdDt,
					wUpdBy,
					wResponse,
					wPriority
				)
				VALUES
				( 
					@sRowID,	--RowId bigint
					ISNULL(@pMainCompNo,@sCompNo),	-- wCompNo - int
					'SETWYNNPOINTEXCHANGE',		-- wProcsType - varchar(50)
					'spa.SetWynnPointExchange',		-- wSpName - varchar(50)
					@sSpParam,		--wSpParam - nvarchar(max)
					'O',			-- wStatus - varchar(1)
					SYSDATETIME(), -- wCrtDt - datetime2(7)
					1000000000,             -- wCrtBy - bigint
					SYSDATETIME(), -- wUpdDt - datetime2(7)
					1000000000,             -- wUpdBy - bigint
					N'',           -- wResponse - nvarchar(max)
					5              -- wPriority - int
				)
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
