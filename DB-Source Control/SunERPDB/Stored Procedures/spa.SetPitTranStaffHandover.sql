SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranStaffHandover]
	@pXML			XML,
    @pMainCompNo	INT,     
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sXML_Handover			XML,
		@sXML_PitTranRequest	XML,
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),
		@sLogXMLStr				NVARCHAR(MAX);

    DECLARE @vDataSet_SetPitTranStaffHandover TABLE
        (
          wRowNum BIGINT IDENTITY(1, 1)
                         PRIMARY KEY ,      
          CompNo INT ,
          CageCodeIn VARCHAR(14) ,
          ToFollowBy BIGINT ,
          FromFollowBy BIGINT 
        );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranStaffHandover
	(	    
		CompNo,
		CageCodeIn,	    
	    ToFollowBy,
		FromFollowBy
	)
    SELECT  CompNo = T.tmp.value('@CompNo', 'INT') ,
            CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)') ,
            ToFollowBy = T.tmp.value('@ToFollowBy', 'BIGINT') ,
            FromFollowBy = T.tmp.value('@FromFollowBy', 'BIGINT')
    FROM    @pXML.nodes('/DataSet/Record') T ( tmp )
	WHERE T.tmp.value('@CompNo', 'INT') IS NOT NULL
    
	CREATE TABLE #sPitTranTableFollow (
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14),
		TableRID			BIGINT, 
		FollowBy			BIGINT, 
		RecStatus			CHAR(1), 
		StartDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	)

	CREATE TABLE #stmpFollow (
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14),
		TableRID			BIGINT, 
		FollowBy			BIGINT, 
		RecStatus			CHAR(1), 
		StartDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
	)

	CREATE TABLE #sPitTranRequest(
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		TicketNumber		VARCHAR(10), 
		TickType			VARCHAR(5),
		ReferTable			VARCHAR(30),
		ReferRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		CustType			VARCHAR(10), 
		CustReferRID		BIGINT, 
		CustName			NVARCHAR(50), 
		CustTel				VARCHAR(20), 
		TranType			VARCHAR(20), 
		RecStatus			CHAR(1), 
		RequestRemark		NVARCHAR(2000), 
		ResponseRemark		NVARCHAR(2000), 
		UUID				VARCHAR(30), 
		SettleUUID			VARCHAR(30), 
		IsIVR				CHAR(1),
		IVRPwd				varchar(500),
		ImportRID			BIGINT,  -- added on 05/02/2020
		SeqNo				INT,
		FollowBy			BIGINT,
		AuthAgentCodeIn		VARCHAR(14), -- added on 12/02/2020
		IVRType				VARCHAR(20), -- added on 12/02/2020
		TableTranRID		BIGINT, -- added on 12/02/2020
		AppointmentCode		VARCHAR(14),  -- added on 12/02/2020
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	)


	DECLARE @sNewPitTranLog AS TABLE (
		RowID  BIGINT,
		PitTranRID  BIGINT,
		CompNo  INT,
		CageCodeIn  varchar(14),
		AgentCodeIn  varchar(14),
		UUID  varchar(30),
		PitAuthType  varchar(10),
		AgentType  varchar(15),
		TableRID  BIGINT,
		SeatType  varchar(5),
		SeatID   INT,
		SeatStatus CHAR(1),
		CapitalRemark   nvarchar(1000),
		LeaveRemark   nvarchar(400),
		CurrCode   varchar(3),
		WinLoss   numeric(18, 4),
		RollingAmt   numeric(18, 4),
		TableAmt   numeric(18, 4),
		TmpTableAmt   numeric(18, 4),
		TableUpAmt   numeric(18, 4),
		AuthName   nvarchar(50),
		CustName   nvarchar(50),
		FromFollowBy BIGINT,
		ToFollowBy BIGINT,
		OperateType   varchar(5),
		Remark		NVARCHAR(500),
		SMSRemark		NVARCHAR(500),
		FollowBy   BIGINT,
		UpdBy   BIGINT,
		UpdDT   datetime2(7),
		StartDT   datetime2(7),
		EndDT   datetime2(7),
		PitStatus CHAR(1),
		CustNickName NVARCHAR(50), -- added on 10/02/2020
		CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
		ChangeSeatType CHAR(1) -- added on 18/02/2020
		)


			;WITH cteLastFollowStatus AS (
			SELECT 		
				MAX(ptf.UpdDT) AS UpdDT,
				ptf.TableRID,
				ptf.FollowBy
			FROM dbo.PitTranTableFollow ptf
			INNER JOIN @vDataSet_SetPitTranStaffHandover dssptsh
			ON ptf.CompNo = dssptsh.CompNo
			AND ptf.CageCodeIn = dssptsh.CageCodeIn
			AND ptf.FollowBy = dssptsh.FromFollowBy
			GROUP BY 
			ptf.CompNo, ptf.CageCodeIn, ptf.TableRID, ptf.FollowBy
		)
				
			INSERT INTO #stmpFollow
			SELECT 
				pttf.RowID,
				pttf.CompNo,
				pttf.CageCodeIn,
				pttf.TableRID,
				pttf.FollowBy,
				pttf.RecStatus,
				pttf.StartDT,
				pttf.UpdBy,
				pttf.UpdDT 
			FROM dbo.PitTranTableFollow pttf
			INNER JOIN cteLastFollowStatus lfs
				ON lfs.UpdDT = pttf.UpdDT
				AND lfs.FollowBy = pttf.FollowBy
				AND lfs.TableRID = pttf.TableRID				
			WHERE pttf.RecStatus = 'A'
	
			;WITH ctePitTranStaffHandover AS (
            SELECT  0 AS RowID ,
                    sf.CompNo AS CompNo ,
                    sf.CageCodeIn AS CageCodeIn ,
                    sf.TableRID AS TableRID ,
                    vdssptsh.ToFollowBy AS FollowBy ,
                    'A' AS RecStatus ,
                    @sNow AS StartDT ,
                    sf.UpdBy AS UpdBy ,
                    @sNow AS UpdDT ,
                    'I' AS RecordState
            FROM    #stmpFollow sf
			INNER JOIN @vDataSet_SetPitTranStaffHandover vdssptsh
			ON sf.followBy = vdssptsh.FromFollowBy       
            UNION ALL
            SELECT  sf.RowID,
                    sf.CompNo AS CompNo ,
                    sf.CageCodeIn AS CageCodeIn ,
                    sf.TableRID AS TableRID ,
                    vdssptsh.FromFollowBy AS FollowBy ,
                    'T' AS RecStatus ,
                    @sNow AS StartDT ,
                    sf.UpdBy AS UpdBy ,
                    @sNow AS UpdDT ,
                    'I' AS RecordState
           FROM    #stmpFollow sf
			INNER JOIN @vDataSet_SetPitTranStaffHandover vdssptsh
			ON sf.followBy = vdssptsh.FromFollowBy       
		)
			
				INSERT INTO #sPitTranTableFollow
				(   RowID,
				    CompNo,
				    CageCodeIn,
				    TableRID,
				    FollowBy,
				    RecStatus,
				    StartDT,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
					vdssptsh.RowID,
				    vdssptsh.CompNo,
				    vdssptsh.CageCodeIn,
				    vdssptsh.TableRID,
				    vdssptsh.FollowBy,
				    vdssptsh.RecStatus,
				    vdssptsh.StartDT,
				    vdssptsh.UpdBy,
				    vdssptsh.UpdDT,
				    vdssptsh.RecordState
				FROM ctePitTranStaffHandover vdssptsh

			;WITH cteHandOverTicketNum AS (
				SELECT DISTINCT ptr.TicketNumber FROM dbo.PitTranRequest ptr
				INNER JOIN @vDataSet_SetPitTranStaffHandover vdssptsh
				ON vdssptsh.FromFollowBy = ptr.FollowBy
				where RecStatus IN ('W','I','R')
			)
		INSERT INTO #sPitTranRequest
		(
			RowID,
			CompNo,
			CageCodeIn,
			TicketNumber,
			TickType,
			ReferTable,
			ReferRID,
			AgentCodeIn,
			CustType,
			CustReferRID,
			CustName,
			CustTel,
			TranType,
			RecStatus,
			RequestRemark,
			ResponseRemark,
			UUID,
			SettleUUID,
			IsIVR,
			IVRPwd,
			ImportRID,  -- added on 05/02/2020
			SeqNo,
			FollowBy,
			AuthAgentCodeIn, -- added on 12/02/2020
			IVRType, -- added on 12/02/2020
			TableTranRID, -- added on 12/02/2020
			AppointmentCode, -- added on 12/02/2020
			UpdBy,
			UpdDT,
			RecordState
		)
		SELECT ptr.RowID,
			   ptr.CompNo,
			   ptr.CageCodeIn,
			   ptr.TicketNumber,
			   ptr.TickType,
			   ptr.ReferTable,
			   ptr.ReferRID,
			   ptr.AgentCodeIn,
			   ptr.CustType,
			   ptr.CustReferRID,
			   ptr.CustName,
			   ptr.CustTel,
			   ptr.TranType,
			   ptr.RecStatus,
			   ptr.RequestRemark,
			   ptr.ResponseRemark,
			   ptr.UUID,
			   ptr.SettleUUID,
			   ptr.IsIVR,
			   ptr.IVRPwd,
			   ptr.ImportRID,  -- added on 05/02/2020
			   ptr.SeqNo,
			   vdssptsh.ToFollowBy,
			   AuthAgentCodeIn, -- added on 12/02/2020
			   IVRType, -- added on 12/02/2020
			   TableTranRID, -- added on 12/02/2020
			   AppointmentCode, -- added on 12/02/2020
			   ptr.UpdBy,
			   ptr.UpdDT ,
			   'U'
			   FROM dbo.PitTranRequest ptr
			   INNER JOIN cteHandOverTicketNum ctehotn ON ctehotn.TicketNumber = ptr.TicketNumber 
			   INNER JOIN @vDataSet_SetPitTranStaffHandover vdssptsh ON 1 = 1


	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking


        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

					SET @sXML_Handover = ''
				SELECT @sXML_Handover = (
                    SELECT  sptf.RowID ,
                            sptf.CompNo ,
                            sptf.CageCodeIn ,
                            sptf.TableRID ,
                            sptf.FollowBy ,
                            sptf.RecStatus ,
                            sptf.StartDT ,
                            sptf.UpdBy ,
                            sptf.UpdDT ,
                            sptf.RecordState
                    FROM    #sPitTranTableFollow sptf

					FOR XML RAW('Record'),
						ROOT('DataSet')
					);	
				
				EXEC spa.SetPitTranTableFollow  @pXML = @sXML_Handover,     -- xml
												@pMainCompNo = @pMainCompNo,             -- int
												@pNonceToken = '',            -- varchar(64)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				SET @sXML_PitTranRequest = ''
				SELECT @sXML_PitTranRequest = (
                    SELECT  RowID,
                            CompNo,
                            CageCodeIn,
                            TicketNumber,
							TickType,
                            ReferTable,
                            ReferRID,
                            AgentCodeIn,
                            CustType,
                            CustReferRID,
                            CustName,
                            CustTel,
                            TranType,
                            RecStatus,
                            RequestRemark,
                            ResponseRemark,
                            UUID,
                            SettleUUID,
                            IsIVR,
							IVRPwd,
							ImportRID,  -- added on 05/02/2020
                            SeqNo,
                            FollowBy,
							AuthAgentCodeIn, -- added on 12/02/2020
							IVRType, -- added on 12/02/2020
							TableTranRID, -- added on 12/02/2020
							AppointmentCode, -- added on 12/02/2020
                            UpdBy,
                            UpdDT,
                            RecordState FROM #sPitTranRequest

					FOR XML RAW('Record'),
						ROOT('DataSet')
					);	
				
	
				EXEC spa.SetPitTranRequest @pXML = @sXML_PitTranRequest,                 -- xml
				                           @pMainCompNo = @pMainCompNo,             -- int
				                           @pTestMode = 1,               -- int
				                           @pIsReturnRID = 'N',           -- char(1)
				                           @pNonceToken = '',            -- varchar(64)
				                           @pErrCode = @pErrCode OUTPUT, -- int
				                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				INSERT INTO @sNewPitTranLog
				(
				    RowID,
				    PitTranRID,
				    CompNo,
				    CageCodeIn,
				    AgentCodeIn,
				    UUID,
				    PitAuthType,
				    AgentType,
				    TableRID,
				    SeatType,
				    SeatID,
				    SeatStatus,
				    CapitalRemark,
				    LeaveRemark,
				    CurrCode,
				    WinLoss,
				    RollingAmt,
				    TableAmt,
				    TmpTableAmt,
				    TableUpAmt,
				    AuthName,
				    CustName,
				    FromFollowBy,
				    ToFollowBy,
				    OperateType,
					Remark,
					SMSRemark,
				    FollowBy,
				    UpdBy,
				    UpdDT,
				    StartDT,
				    EndDT,
				    PitStatus,
					CustNickName, -- added on 10/02/2020
					CapitalAmt, -- added on 18/02/2020
					ChangeSeatType -- added on 18/02/2020
				)
				SELECT 
					0,             -- RowID - bigint
				    0,             -- PitTranRID - bigint
				    CompNo,             -- CompNo - int
				    CageCodeIn,            -- CageCodeIn - varchar(14)
				    '',            -- AgentCodeIn - varchar(14)
				    '',            -- UUID - varchar(30)
				    '',            -- PitAuthType - varchar(10)
				    '',            -- AgentType - varchar(15)
				    0,             -- TableRID - bigint
				    '',            -- SeatType - varchar(5)
				    0,             -- SeatID - int
				    '',            -- SeatStatus - char(1)
				    N'',           -- CapitalRemark - nvarchar(1000)
				    N'',           -- LeaveRemark - nvarchar(400)
				    '',            -- CurrCode - varchar(3)
				    NULL,          -- WinLoss - numeric(18, 4)
				    NULL,          -- RollingAmt - numeric(18, 4)
				    NULL,          -- TableAmt - numeric(18, 4)
				    NULL,          -- TmpTableAmt - numeric(18, 4)
				    NULL,          -- TableUpAmt - numeric(18, 4)
				    N'',           -- AuthName - nvarchar(50)
				    N'',           -- CustName - nvarchar(50)
				    FromFollowBy,             -- FromFollowBy - bigint
				    ToFollowBy,             -- ToFollowBy - bigint
				    '',            -- OperateType - varchar(5)
					N'',           -- Remark
					N'',			-- SMSRemark
				    0,             -- FollowBy - bigint
				    0,             -- UpdBy - bigint
				    SYSDATETIME(), -- UpdDT - datetime2(7)
				    SYSDATETIME(), -- StartDT - datetime2(7)
				    SYSDATETIME(),  -- EndDT - datetime2(7)
					'A',			-- PitStatus
					N'',			-- CustNickName
					0,				-- CapitalAmt
					''				-- ChangeSeatType
				 FROM @vDataSet_SetPitTranStaffHandover
				

					SET @sLogXMLStr = (SELECT tempXML.RowID,
									  tempXML.PitTranRID,
                                      tempXML.CompNo,
                                      tempXML.CageCodeIn,
                                      tempXML.AgentCodeIn,
									  1 AS Step, --Step INT
									  '11' AS OperationType, -- OperationType varchar(400) 交接 
                                      tempXML.UUID,
                                      tempXML.PitAuthType,
                                      tempXML.AgentType,
                                      tempXML.TableRID,
                                      tempXML.SeatType,
                                      tempXML.SeatID,
									  tempXML.SeatStatus,
                                      tempXML.CapitalRemark,
                                      tempXML.LeaveRemark,
                                      tempXML.CurrCode,
                                      tempXML.WinLoss,
                                      tempXML.RollingAmt,
                                      tempXML.TableAmt,
                                      tempXML.TmpTableAmt,
                                      tempXML.TableUpAmt,
                                      tempXML.AuthName,
                                      tempXML.CustName,
									  tempXML.FromFollowBy,
									  tempXML.ToFollowBy,
                                      tempXML.OperateType,
									  tempXML.Remark,
									  tempXML.SMSRemark,
                                      tempXML.FollowBy,
                                      tempXML.UpdBy,
                                      tempXML.UpdDT,
                                      tempXML.StartDT,
                                      tempXML.EndDT,
									  tempXML.PitStatus,
									  tempXML.CustNickName,
									  tempXML.CapitalAmt,
									  tempXML.ChangeSeatType
					FROM @sNewPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			

				EXEC spa.SetPitTranLog @pXML = @sLogXMLStr,                   -- xml
				                       @pActionType = 'I',              -- char(1)
				                       @pMainCompNo = @pMainCompNo,               -- int
				                       @pNonceToken = '',              -- varchar(64)
				                       @pRtnRowID = 0 , -- bigint
				                       @pErrCode = @pErrCode OUTPUT,   -- int
				                       @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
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
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
			SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sPitTranTableFollow') IS NOT NULL 
		DROP TABLE #sPitTranTableFollow
	IF OBJECT_ID('tempdb..#stmpFollow') IS NOT NULL 
		DROP TABLE #stmpFollow
	IF OBJECT_ID('tempdb..#sPitTranRequest') IS NOT NULL 
		DROP TABLE #sPitTranRequest

	
END





GO
