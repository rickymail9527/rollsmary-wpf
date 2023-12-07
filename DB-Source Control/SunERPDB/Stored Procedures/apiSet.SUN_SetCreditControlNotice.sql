SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	
CREATE PROCEDURE [apiSet].[SUN_SetCreditControlNotice]
/*
	Description:
	************
	This SP is used to update dbo.CreditControlNotice by using SUN APP

	Remarks: 
	********
	declare @pErrCode int,
	@pErrMsg nvarchar(200)
	exec apiSet.SUN_SetCreditControlNotice @pJson = N'[
							{"RowID":0,
							"CompNo":80,
							"CageCodeIn":"8000000001",
							"CrtTimestamp":"",
							"AgentCodeIn":"1000010180",
							"NoticeGrp":"=bw5Rk",
							"Notice":"99",
							"NoticeDate":"2019-09-25",
							"ApprovalRemark":"testt new cols",
							"ApprovedBy":10000000019783,
							"UpdBy":10000000019783,
							"UpdDt":"",
							"NoticeTitle":"ATTENTIONACC",
							"ApproverSuggestion":"",
							"SupervisorSuggestion":"",
							"SupervisorStatus":"A",
							"PresidentSuggestion":"testing",
							"RecordState":"I"}]',      
                           @pBaseJson = N'{"TestMode":0,"NonceToken":""}',                 -- nvarchar(max)
                           @pMainCompNo = 80,             -- int
						   @pIsReturnRID = 'Y',
                           @pErrCode = @pErrCode OUTPUT, -- int
                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		select * from dbo.CreditControlNotice 

	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
	/*
	DECLARE @sresultTable TABLE
		(
			RowID	bigint			 
		)

		SELECT * FROM @sresultTable st
		RETURN
	*/
			
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64),
	@sNoticeJson			NVARCHAR(MAX); -- added on 28/08/2019


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		
		DECLARE @vDataSet_SUN_SetCreditControlNotice TABLE
		(
			wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT,
			CompNo INT,
			CageCodeIn VARCHAR(14),
			CrtTimestamp DATETIME2(7),
			AgentCodeIn VARCHAR(14),
			NoticeGrp VARCHAR(10),
			Notice NVARCHAR(MAX),
			NoticeDate DATE,
			ApprovalRemark NVARCHAR(1000),
			ApprovedBy BIGINT,
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			NoticeTitle VARCHAR(30),
			ApproverSuggestion NVARCHAR(1000),
			SupervisorSuggestion NVARCHAR(1000),
			SupervisorStatus CHAR(1),
			PresidentSuggestion NVARCHAR(1000),
			RecordState VARCHAR(1)
		);

		CREATE TABLE #sCreditControlNotice
		(		
			RowID BIGINT,
			CompNo INT,
			CageCodeIn VARCHAR(14),
			CrtTimestamp DATETIME2(7),
			AgentCodeIn VARCHAR(14),
			NoticeGrp VARCHAR(10),
			Notice NVARCHAR(MAX),
			NoticeDate DATE,
			ApprovalRemark NVARCHAR(1000),
			ApprovalStatus	CHAR(1),
			ApprovedBy BIGINT,
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			NoticeTitle VARCHAR(30),
			ApproverSuggestion NVARCHAR(1000),
			SupervisorSuggestion NVARCHAR(1000),
			SupervisorStatus CHAR(1),
			PresidentSuggestion NVARCHAR(1000),
			RecType VARCHAR(15),
			RecordState VARCHAR(1)
		)

		INSERT INTO @vDataSet_SUN_SetCreditControlNotice
		(
			RowID,
			CompNo,
			CageCodeIn,
			CrtTimestamp,
			AgentCodeIn,
			NoticeGrp,
			Notice,
			NoticeDate,
			ApprovalRemark,
			ApprovedBy,
			UpdBy,
			UpdDT,
			NoticeTitle,
			ApproverSuggestion,
			SupervisorSuggestion,
			SupervisorStatus,		
			PresidentSuggestion,
			RecordState
		)
		SELECT RowID,
			   CompNo,
			   CageCodeIn,
			   CrtTimestamp,
			   AgentCodeIn,
			   NoticeGrp,
			   Notice,
			   NoticeDate,
			   ApprovalRemark,
			   ApprovedBy,
			   UpdBy,
			   UpdDt,
			   NoticeTitle,
			   ApproverSuggestion,
			   SupervisorSuggestion,
			   SupervisorStatus,
			   PresidentSuggestion,
			   RecordState
		FROM
			OPENJSON(@pJson)
			WITH
			(
				RowID					BIGINT '$.RowID',
				CompNo					INT '$.CompNo',
				CageCodeIn				VARCHAR(14) '$.CageCodeIn',
				CrtTimestamp			DATETIME2(7) '$.CrtTimestamp',
				AgentCodeIn				VARCHAR(14) '$.AgentCodeIn',
				NoticeGrp				VARCHAR(10) '$.NoticeGrp',
				Notice					NVARCHAR(MAX) '$.Notice',
				NoticeDate				DATE '$.NoticeDate',
				ApprovalRemark			NVARCHAR(1000) '$.ApprovalRemark',
				ApprovedBy				BIGINT '$.ApprovedBy',
				UpdBy					BIGINT '$.UpdBy',
				UpdDt					DATETIME2(7) '$.UpdDt',
				NoticeTitle				VARCHAR(30) '$.NoticeTitle',
				ApproverSuggestion		NVARCHAR(1000) '$.ApproverSuggestion',
				SupervisorSuggestion	NVARCHAR(1000) '$.SupervisorSuggestion',
				SupervisorStatus		CHAR(1) '$.SupervisorStatus',
				PresidentSuggestion		NVARCHAR(1000) '$.PresidentSuggestion',
				RecordState				VARCHAR(1) '$.RecordState'
			);

		IF EXISTS (SELECT 1 FROM @vDataSet_SUN_SetCreditControlNotice ds 
			LEFT JOIN dbo.CreditControlNotice ccn
			ON ds.RowID = ccn.RowID
			AND ds.RecordState = 'U'
			WHERE ccn.ApprovalStatus IN ('A', 'R')
		)
		BEGIN
			SET @pErrCode = 9999
			SET @pErrMsg = 'Status not pending, please refresh'
			RETURN
		END

		INSERT INTO #sCreditControlNotice ( RowID ,
		                                    CompNo ,
		                                    CageCodeIn ,
		                                    CrtTimestamp ,
		                                    AgentCodeIn ,
		                                    NoticeGrp ,
		                                    Notice ,
		                                    NoticeDate ,
		                                    ApprovalRemark ,
		                                    ApprovalStatus ,
		                                    ApprovedBy ,
		                                    UpdBy ,
		                                    UpdDT ,
		                                    NoticeTitle ,
		                                    ApproverSuggestion ,
		                                    SupervisorSuggestion ,
		                                    SupervisorStatus ,
		                                    PresidentSuggestion ,
											RecType,
		                                    RecordState )
		SELECT 
               vdssccn.RowID ,
               vdssccn.CompNo ,
               vdssccn.CageCodeIn ,
               vdssccn.CrtTimestamp ,
               vdssccn.AgentCodeIn ,
               vdssccn.NoticeGrp ,
               vdssccn.Notice ,
               vdssccn.NoticeDate ,
               vdssccn.ApprovalRemark ,
			   ccn.ApprovalStatus,
               vdssccn.ApprovedBy ,
               vdssccn.UpdBy ,
               vdssccn.UpdDT ,
               vdssccn.NoticeTitle ,
               vdssccn.ApproverSuggestion ,
               vdssccn.SupervisorSuggestion ,
               vdssccn.SupervisorStatus ,
               vdssccn.PresidentSuggestion ,
			   ccn.RecType,
               vdssccn.RecordState FROM @vDataSet_SUN_SetCreditControlNotice vdssccn
			   INNER JOIN dbo.CreditControlNotice AS ccn
			   ON vdssccn.RowID = ccn.RowID


		--OP 41630: ATTTOPRESSOLUTIONFOLLOWUP 不需要輸入審批內容，可直接按審批。
		UPDATE #sCreditControlNotice
		SET PresidentSuggestion = N'沒有內容'
		WHERE NoticeTitle = 'ATTTOPRESSOLUTIONFOLLOWUP'
		AND ApprovalStatus = 'C' -- 待總裁審批
		AND SupervisorStatus = 'A' -- 審批
		AND PresidentSuggestion = ''

		UPDATE #sCreditControlNotice  --noticeflow1
		SET ApprovalStatus = SupervisorStatus
		FROM #sCreditControlNotice
		WHERE NoticeTitle IN (
			'DISCONNECTACC'
			,'NOSOLUTIONACC'
			,'APPOINTFAILACC'
			,'ASSETACC'
			,'SOLUTIONFOLLOWUPACC'
			,'SOLUTIONPROCRASTACC'
			,'DEPTSOLUTIONFOLLOWUPACC'
			,'PRESSOLUTIONFOLLOWUPACC'
			,'LITIGATEACC'
			,'ATTENTIONACC'
			--現金M
			,'CASHLOANNOSOLUTIONACC'
			,'CASHLOANSOLUTIONFOLLOWUPACC'
		)


		--待審批/ 已拒絕  直出approvalStatus --noticeflow2
		UPDATE ccn 
		SET ccn.ApprovalStatus = 
		CASE WHEN ccn.SupervisorStatus IN ('P', 'R') 
		THEN ccn.SupervisorStatus 
		ELSE 
			CASE WHEN ISNULL(ccn.ApproverSuggestion, '') = ''  --審批者建議未加入, 所以是待審批
			THEN 'P' 
			ELSE CASE WHEN ISNULL(a.ApproverType, '') = 'APPROVER'  --審批者, 所以是待審批
				THEN 'S' 
				ELSE ccn.SupervisorStatus 
				END
			END 
		END
		FROM #sCreditControlNotice ccn
		LEFT JOIN dbo.Approver a
			ON ccn.ApprovedBy = a.UserID
			AND a.GroupType = 'CREDITNOTICEV2'
		WHERE NoticeTitle = 'SOLUTIONFAILACC'

		--待主管建議 noticeflow3
		UPDATE #sCreditControlNotice 
		SET ApprovalStatus = 
		CASE WHEN SupervisorStatus IN ('P', 'R') 
		THEN SupervisorStatus 
		ELSE 
			CASE WHEN ISNULL(ApproverSuggestion, '') = ''  --審批者建議未加入, 所以是待審批
			THEN 'P' 
			ELSE 
				CASE WHEN ISNULL(SupervisorSuggestion, '') = ''--主管建議未加入, 所以是待主管審批
				THEN 'S'
				ELSE SupervisorStatus
				END 
			END 
		END
		FROM #sCreditControlNotice
		WHERE NoticeTitle = 'SOLUTIONREPEATFAILACC' 
	
		--待總裁建議 noticeflow4
		UPDATE #sCreditControlNotice 
		SET ApprovalStatus = 
		CASE WHEN SupervisorStatus IN ('P', 'R') 
		THEN SupervisorStatus 
		ELSE 
			CASE WHEN ISNULL(ApproverSuggestion, '') = ''  --審批者建議未加入, 所以是待審批
			THEN 'P' 
			ELSE 
				CASE WHEN ISNULL(SupervisorSuggestion, '') = ''--主管建議未加入, 所以是待主管審批
				THEN 'S'
				ELSE 
					CASE WHEN ISNULL(PresidentSuggestion, '') = ''--總裁建議未加入, 所以是待總裁審批
					THEN 'C'
					ELSE SupervisorStatus 
					END
				END 
			END 
		END
		FROM #sCreditControlNotice
		WHERE NoticeTitle IN (
		'AGGRAVATEFAILACC',
		'DEPTSOLUTIONFAILACC',
		'PRESFAILACC',
		'PRESAGGRAVATEFAILACC',
		'ATTTOPRESSOLUTIONFOLLOWUP',
		'FAILGRPTOBADDEBT',
		--現金M
		'CASHLOANFAILACC')	



        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
		SET @sNoticeJson = ''
		SELECT @sNoticeJson =
		( SELECT  
			RowID ,
            CompNo ,
            CageCodeIn ,
            CrtTimestamp ,
            AgentCodeIn ,
            NoticeGrp ,
            Notice ,
            NoticeDate ,
            ApprovalRemark ,
            ApprovalStatus ,
            ApprovedBy ,
            UpdBy ,
            UpdDT ,
            NoticeTitle ,
            ApproverSuggestion ,
            SupervisorSuggestion ,
            SupervisorStatus ,
            PresidentSuggestion ,
			RecType,
            RecordState FROM #sCreditControlNotice		 
			FOR JSON PATH, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER )


		EXEC spa.SetCreditControlNotice @pBaseJson = @pBaseJson,             -- nvarchar(max)
										@pJson = @sNoticeJson,                 -- nvarchar(max)
										@pMainCompNo = @pMainCompNo,             -- int
										@pIsReturnRID = @pIsReturnRID,           -- char(1)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	

	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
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
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

		IF OBJECT_ID('tempdb..#sCreditControlNotice') IS NOT NULL
		DROP TABLE #sCreditControlNotice

END


GO
