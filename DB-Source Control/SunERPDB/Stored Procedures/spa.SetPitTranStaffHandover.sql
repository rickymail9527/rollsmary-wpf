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
        wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY ,      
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
    SELECT  
		CompNo = T.tmp.value('@CompNo', 'INT') ,
        CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)') ,
        ToFollowBy = T.tmp.value('@ToFollowBy', 'BIGINT') ,
        FromFollowBy = T.tmp.value('@FromFollowBy', 'BIGINT')
    FROM @pXML.nodes('/DataSet/Record') T ( tmp )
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

	CREATE TABLE #sShowDataList 
	(
		UUID			VARCHAR(30),
		LastUpdDT		DATETIME2(7)
	)


	DECLARE @sNewPitTranLog AS TABLE (
		RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), UUID VARCHAR(30), PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType VARCHAR(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark NVARCHAR(1000), 
		LeaveRemark NVARCHAR(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18, 4), RollingAmt NUMERIC(18, 4), TableAmt NUMERIC(18, 4), 
		TmpTableAmt NUMERIC(18, 4), TableUpAmt NUMERIC(18, 4), AuthName NVARCHAR(100), CustName NVARCHAR(50), FromFollowBy BIGINT, 
		ToFollowBy BIGINT, OperateType VARCHAR(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, 
		UpdDT DATETIME2(7), StartDT DATETIME2(7), EndDT DATETIME2(7), PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18, 4), 
		ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10),
		-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
		CustReferRID BIGINT, MemberClubCode NVARCHAR(200), CustRemark NVARCHAR(500), ID NVARCHAR(100), Nationality VARCHAR(3), ProvinceCode VARCHAR(14), 
		CityCode VARCHAR(14), CountyCode VARCHAR(14), CustomerRemark NVARCHAR(500), AdmissionID BIGINT, IsNextShiftCheckIn CHAR(1), 
		IsNextShiftCheckOut CHAR(1), PitDate DATE, CheckoutPitDate DATE, Contact NVARCHAR(2000), SPName VARCHAR(100), InputType VARCHAR(10),
		PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	)


	;WITH cteLastFollowStatus AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY ptf.CageCodeIn, ptf.TableRID, ptf.FollowBy ORDER BY ptf.UpdDT DESC) AS RowNum,
            ptf.CompNo,
            ptf.CageCodeIn,
            ptf.CrtTimestamp,
            ptf.TableRID,
            ptf.FollowBy,
            ptf.RecStatus,
            ptf.StartDT,
            ptf.UpdBy,
            ptf.UpdDT
		FROM dbo.PitTranTableFollow ptf
		INNER JOIN @vDataSet_SetPitTranStaffHandover dssptsh
			ON ptf.CompNo = dssptsh.CompNo
			AND ptf.CageCodeIn = dssptsh.CageCodeIn
			AND ptf.FollowBy = dssptsh.FromFollowBy
		
	)
	INSERT INTO #stmpFollow
	(
	    CompNo,
	    CageCodeIn,
	    TableRID,
	    FollowBy,
	    RecStatus,
	    StartDT,
	    UpdBy,
	    UpdDT
	)
	SELECT 
		lfs.CompNo,
		lfs.CageCodeIn,
		lfs.TableRID,
		lfs.FollowBy,
		lfs.RecStatus,
		lfs.StartDT,
		lfs.UpdBy,
		lfs.UpdDT 
	FROM cteLastFollowStatus lfs
	WHERE lfs.RowNum = 1
	
	-- 交俾開工同事
	INSERT INTO #sPitTranTableFollow
	(   
		RowID,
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
		0 AS RowID ,
		sf.CompNo AS CompNo ,
		sf.CageCodeIn AS CageCodeIn ,
		sf.TableRID AS TableRID ,
		vdssptsh.ToFollowBy AS FollowBy ,
		'A' AS RecStatus ,
		@sNow AS StartDT ,
		vdssptsh.ToFollowBy AS UpdBy ,
		@sNow AS UpdDT ,
		'I' AS RecordState
	FROM #stmpFollow sf
	INNER JOIN @vDataSet_SetPitTranStaffHandover vdssptsh
		ON sf.followBy = vdssptsh.FromFollowBy
	WHERE 
		sf.RecStatus = 'A'

	-- 收工
	INSERT INTO #sPitTranTableFollow
	(   
		RowID,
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
		0 AS RowID,
		sf.CompNo AS CompNo ,
		sf.CageCodeIn AS CageCodeIn ,
		sf.TableRID AS TableRID ,
		vdssptsh.FromFollowBy AS FollowBy ,
		'T' AS RecStatus ,
		@sNow AS StartDT ,
		vdssptsh.FromFollowBy AS UpdBy ,
		@sNow AS UpdDT ,
		'I' AS RecordState
	FROM #stmpFollow sf
	INNER JOIN @vDataSet_SetPitTranStaffHandover vdssptsh
		ON sf.followBy = vdssptsh.FromFollowBy
	WHERE 
		sf.RecStatus = 'A'

	INSERT INTO #sShowDataList
	(
	    UUID,
	    LastUpdDT
	)
	SELECT
		ptr.UUID,
		MAX(ptr.UpdDT)
	FROM dbo.PitTranRequest ptr
	INNER JOIN @vDataSet_SetPitTranStaffHandover vdssptsh
		ON vdssptsh.FromFollowBy = ptr.FollowBy
		AND vdssptsh.CompNo = ptr.CompNo
		AND vdssptsh.CageCodeIn = ptr.CageCodeIn
	where 
		ptr.RecStatus IN ('W','I')
	GROUP BY 
		ptr.UUID

	;WITH cteExpiredRequest AS (
		SELECT ssdl.UUID FROM #sShowDataList ssdl
		WHERE ssdl.LastUpdDT < DATEADD(DAY, -1, @sNow)
	)	
	DELETE ssdl
	FROM #sShowDataList ssdl
	INNER JOIN cteExpiredRequest cer
		ON cer.UUID = ssdl.UUID

	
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
	SELECT 
		ptr.RowID,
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
		ptr.AuthAgentCodeIn, -- added on 12/02/2020
		ptr.IVRType, -- added on 12/02/2020
		ptr.TableTranRID, -- added on 12/02/2020
		ptr.AppointmentCode, -- added on 12/02/2020
		ptr.UpdBy,
		ptr.UpdDT ,
		'U'
	FROM dbo.PitTranRequest ptr
	INNER JOIN #sShowDataList ssdl 
		ON ssdl.UUID = ptr.UUID
	INNER JOIN @vDataSet_SetPitTranStaffHandover vdssptsh 
		ON ptr.FollowBy = vdssptsh.FromFollowBy
		AND vdssptsh.CompNo = ptr.CompNo
		AND vdssptsh.CageCodeIn = ptr.CageCodeIn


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
                FROM #sPitTranTableFollow sptf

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
				RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, 
				LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, 
				Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
				-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
				CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, 
				IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, SPName, InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			)
			SELECT 
			0, 0, CompNo, CageCodeIn, '', '', '', '', 0, '', 0, '', N'', 
			N'', '', NULL, NULL, NULL, NULL, NULL, N'', N'', FromFollowBy, ToFollowBy, '', 
			N'', N'', 0, 0, SYSDATETIME(), SYSDATETIME(), SYSDATETIME(), 'A', N'', 0, '', NULL, '',
			0, N'', '', N'', '', '', '', '', N'', 0, ' ',
			' ', NULL, NULL, N'', OBJECT_NAME(@@PROCID), 'PITPAD', NULL, NULL, NULL, N''
			FROM @vDataSet_SetPitTranStaffHandover
				

			SET @sLogXMLStr = (SELECT 
			tempXML.RowID, tempXML.PitTranRID, tempXML.CompNo, tempXML.CageCodeIn, tempXML.AgentCodeIn, 1 AS Step, '11' AS OperationType, -- OperationType varchar(400) 交接 
			tempXML.UUID, tempXML.PitAuthType, tempXML.AgentType, tempXML.TableRID, tempXML.SeatType, tempXML.SeatID, tempXML.SeatStatus, 
			tempXML.CapitalRemark, tempXML.LeaveRemark, tempXML.CurrCode, tempXML.WinLoss, tempXML.RollingAmt, tempXML.TableAmt, tempXML.TmpTableAmt, 
			tempXML.TableUpAmt, tempXML.AuthName, tempXML.CustName, tempXML.FromFollowBy, tempXML.ToFollowBy, tempXML.OperateType, tempXML.Remark, 
			tempXML.SMSRemark, tempXML.FollowBy, tempXML.UpdBy, tempXML.UpdDT, tempXML.StartDT, tempXML.EndDT, tempXML.PitStatus, tempXML.CustNickName, 
			tempXML.CapitalAmt, tempXML.ChangeSeatType, tempXML.CustBirthDate, tempXML.CustType, 
			-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020 
			tempXML.CustReferRID, tempXML.MemberClubCode, tempXML.CustRemark, tempXML.ID, tempXML.Nationality, tempXML.ProvinceCode, tempXML.CityCode, 
			tempXML.CountyCode, tempXML.CustomerRemark, tempXML.AdmissionID, tempXML.IsNextShiftCheckIn, tempXML.IsNextShiftCheckOut, tempXML.PitDate, 
			tempXML.CheckoutPitDate, tempXML.Contact, tempXML.SPName, tempXML.InputType, 
			tempXML.PitTranRollPitDate, tempXML.WinLossOld, tempXML.TableAmtOld, PitRemark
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
	IF OBJECT_ID('tempdb..#sShowDataList') IS NOT NULL 
		DROP TABLE #sShowDataList

	
END
GO
