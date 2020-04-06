SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_SetPitTranCapital_ByReferID]

/*
EXEC spa.SetPitTranCapital_ByReferID @pXMLCapital = N'<DataSet><Record RowID="0" PitTranRID="80000000010605" SeqNo="1" PitDate="2019-03-01" RecType="CAPITAL" LeaveAction="" Amt="100.0000" AmtType="M" IsAddCapital="Y" RecStatus="A" UUID="" UpdBy="1000000000" UpdDT="2019-03-15 10:39:57.9066302" VoidUUID="" VoidBy="0" VoidDT="" RecordState="I"></Record></DataSet>',          -- xml
                                     @pInputType = 'SCM',             -- varchar(10)
                                     @pMacAddress = '90CFBC56-BDB6-47DB',            -- varchar(100)
                                     @pRolling = 10000,             -- numeric(18, 4)
                                     @pWinLoss = 10000,             -- numeric(18, 4)
                                     @pMainCompNo = 80,             -- int
                                     @pTestMode = 0,               -- int
                                     @pErrCode = @pErrCode OUTPUT, -- int
                                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
*/

	@pXMLCapital	XML,
	@pInputType		VARCHAR(10),
	@pMacAddress	VARCHAR(100),
	@pRolling		NUMERIC(18,4),
	@pWinLoss		NUMERIC(18,4),
    @pMainCompNo	INT,     
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,		
		@sXML_SMS				XML,
		@sXML_Roll				XML,
		@sXML_Capital			XML,
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now()	,
		@sPitTranRID			BIGINT,
		@sUpdBy					BIGINT,
		@sIsShiftSum			CHAR(1) = 'Y',
		@sUUID					VARCHAR(30),
		@sOrgXMLStr				NVARCHAR(MAX),
        @sLogXMLStr				NVARCHAR(MAX);


	DECLARE @vDataSet_SetPitTranCapital TABLE
			(
				wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
				RowID BIGINT,
				PitTranRID BIGINT,
				SeqNo INT,
				PitDate DATE,
				RecType VARCHAR(10),
				LeaveAction VARCHAR(10),
				Amt NUMERIC,
				AmtType VARCHAR(10),
				IsAddCapital CHAR(1),
				RecStatus CHAR(1),
				UUID VARCHAR(30),
				UpdBy BIGINT,
				UpdDT DATETIME2(7),
				VoidUUID VARCHAR(30),
				VoidBy BIGINT,
				VoidDT DATETIME2(7),
				RecordState CHAR(1)
			);
			
	DECLARE @sOrgPitTranLog AS TABLE (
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
		FollowBy   BIGINT,
		UpdBy   BIGINT,
		UpdDT   datetime2(7),
		StartDT   datetime2(7),
		EndDT   datetime2(7),
		RecStatus VARCHAR(1)			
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
		FollowBy   BIGINT,
		UpdBy   BIGINT,
		UpdDT   datetime2(7),
		StartDT   datetime2(7),
		EndDT   datetime2(7),
		RecStatus VARCHAR(1)				
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	CREATE TABLE #sPitTranSMS (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CrtTimestamp	DATETIME2(7),
		InputType		VARCHAR(10), 
		CheckInSMS		CHAR(1), 
		CheckOutSMS		CHAR(1), 
		EditSMS			CHAR(1), 
		AddCapitalSMS	CHAR(1), 
		PotentialSMS	CHAR(1), 
		FollowSMS		CHAR(1), 
		RecStatus		CHAR(1), 
		UUID			VARCHAR(30), 
		MacAddress	VARCHAR(100), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	CREATE TABLE #sPitTranCapital
	(
		RowID BIGINT,
		PitTranRID BIGINT,
		SeqNo INT,
		PitDate DATE,
		CrtTimestamp DATETIME2(7),
		RecType VARCHAR(10),
		LeaveAction VARCHAR(10),
		Amt NUMERIC,
		AmtType VARCHAR(10),
		IsAddCapital CHAR(1),
		RecStatus CHAR(1),
		UUID VARCHAR(30),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		VoidUUID VARCHAR(30),
		VoidBy BIGINT,
		VoidDT DATETIME2(7),
		RecordState CHAR(1)
	);

	CREATE TABLE #sPitTran ( 					
		CurrCode       VARCHAR(3),
		IsTableUp	   CHAR(1),
		OperateType	   VARCHAR(5),
		AgentType	   varchar(15),
	)	

	
	CREATE TABLE #sPitCapital
	(
		PitTranRID            BIGINT,
		CapitalAmt_M_Display  VARCHAR(20),
		CapitalAmt_C_Display  VARCHAR(20),
		CapitalAmt_NN_Display VARCHAR(20),
		LeaveAmt_M_Display    VARCHAR(20),
		LeaveAmt_C_Display    VARCHAR(20),
		LeaveAmt_NN_Display   VARCHAR(20),
		DelCapitalAmt_M_Display  VARCHAR(20),
		DelCapitalAmt_C_Display  VARCHAR(20),
		DelCapitalAmt_NN_Display VARCHAR(20),
		DelLeaveAmt_M_Display    VARCHAR(20),
		DelLeaveAmt_C_Display    VARCHAR(20),
		DelLeaveAmt_NN_Display   VARCHAR(20),
	);


	CREATE TABLE #sPitTranRoll (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		PitDate			DATE, 
		CrtTimestamp	DATETIME2(7), 
		Rolling			NUMERIC(18,4), 
		WinLoss			NUMERIC(18,4), 
		TableAmt		NUMERIC(18,4), 
		TmpTableAmt		NUMERIC(18,4), 
		UUID			VARCHAR(30), 
		RecStatus		CHAR(1), 
		IsShiftSum		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)			  

        INSERT INTO @vDataSet_SetPitTranCapital
                    ( RowID ,
                      PitTranRID ,
                      SeqNo ,
                      PitDate ,
                      RecType ,
                      LeaveAction ,
                      Amt ,
                      AmtType ,
                      IsAddCapital ,
					  RecStatus,
                      UUID ,
                      UpdBy ,
                      UpdDT,
					  VoidUUID,
					  VoidBy,
					  VoidDT,
					  RecordState
                    )
                    SELECT  RowID = T.tmp.value('@RowID', 'BIGINT') ,
                            PitTranRID = T.tmp.value('@PitTranRID', 'BIGINT') ,
                            SeqNo = T.tmp.value('@SeqNo', 'INT') ,
                            PitDate =T.tmp.value('@PitDate', 'DATE'),
                            RecType = T.tmp.value('@RecType', 'VARCHAR(10)') ,
                            LeaveAction = T.tmp.value('@LeaveAction',
                                                      'VARCHAR(10)') ,
                            Amt = T.tmp.value('@Amt', 'NUMERIC') ,
                            AmtType = T.tmp.value('@AmtType', 'VARCHAR(10)') ,
                            IsAddCapital = T.tmp.value('@IsAddCapital', 'CHAR(1)') ,
							RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)') ,
                            UUID = T.tmp.value('@UUID', 'VARCHAR(30)') ,							
                            UpdBy = T.tmp.value('@UpdBy', 'BIGINT') ,
                            UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
							VoidUUID = T.tmp.value('@VoidUUID', 'VARCHAR(30)') ,
							VoidBy = T.tmp.value('@VoidBy', 'BIGINT') ,
                            VoidDT = T.tmp.value('@VoidDT', 'DATETIME2(7)'),
							RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
                    FROM    @pXMLCapital.nodes('/DataSet/Record') T ( tmp )
					WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

			
		--INSERT INTO @vDataSet_SetPitTranSMS
		--(
		--	InputType,
		--	MacAddress
		--)		
  --          SELECT  InputType = T.tmp.value('@InputType', 'VARCHAR(10)') ,
  --                  MacAddress = T.tmp.value('@MacAddress', 'VARCHAR(100)')
  --          FROM    @pXMLSMS.nodes('/DataSet/Record') T ( tmp )
		--	WHERE T.tmp.value('@MacAddress', 'VARCHAR(100)') IS NOT NULL;

		--INSERT INTO @vDataSet_SetPitTranRoll
		--(
		--    Rolling,
		--    WinLoss
		--)
  --          SELECT  Rolling = T.tmp.value('@Rolling', 'NUMERIC') ,
  --                  WinLoss = T.tmp.value('@WinLoss', 'NUMERIC')
  --          FROM    @pXMLRoll.nodes('/DataSet/Record') T ( tmp )
		--	WHERE T.tmp.value('@Rolling', 'NUMERIC') IS NOT NULL;

		SELECT @sPitTranRID = PitTranRID, @sUpdBy = UpdBy FROM @vDataSet_SetPitTranCapital	

		INSERT INTO #sPitTran
		(
		    CurrCode,
		    IsTableUp,
		    OperateType,
		    AgentType
		)
		SELECT 
		pt.CurrCode,
		pts.IsTableUp,
		pt.OperateType,
		pt.AgentType
		FROM dbo.pittran pt
		INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID = @sPitTranRID
		WHERE pt.RowID = @sPitTranRID
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

			SELECT @sPitTranRID = PitTranRID FROM @vDataSet_SetPitTranCapital
			DECLARE @sCheckInSMS CHAR(1)= 'N' ,
					@sCheckOutSMS CHAR(1)= 'N' ,
                    @sEditSMS CHAR(1) = 'N' ,
                    @sAddCapitalSMS CHAR(1)= 'N' ,
                    @sPotentialSMS CHAR(1) = 'N',
                    @sFollowSMS CHAR(1) = 'N', 
					@sAddCapitalAmt NUMERIC(18, 4),
					@sTotalCapitalAmt NUMERIC(18, 4),
					@sCount_PitTranCapital INT = 0, 
					@sOrgCount_PitTranCapital INT = 0;
			    --SMS Logic
				
				SELECT @sCount_PitTranCapital = COUNT(1), @sOrgCount_PitTranCapital= COUNT(1)
				FROM dbo.PitTranCapital WHERE PitTranRID = @sPitTranRID
				AND RecType = 'CAPITAL'

				SELECT @sAddCapitalAmt = ISNULL(SUM(Amt),0) FROM @vDataSet_SetPitTranCapital 
				WHERE RecType = 'CAPITAL'
				SELECT @sTotalCapitalAmt = ISNULL(SUM(ptc.Amt),0) FROM dbo.PitTranCapital ptc
				WHERE ptc.RecType = 'CAPITAL' AND ptc.PitTranRID = @sPitTranRID

				;WITH cteCapitalCount AS (
				SELECT SUM(CASE WHEN RecordState = 'I' AND RowID = 0 THEN 1 ELSE 0 END) AS InsPitTranCapitalCount,
				SUM(CASE WHEN RecordState = 'D' THEN 1 ELSE 0 END) AS DelPitTranCapitalCount
				FROM @vDataSet_SetPitTranCapital
				GROUP BY PitTranRID )
				SELECT @sCount_PitTranCapital = @sCount_PitTranCapital + InsPitTranCapitalCount - DelPitTranCapitalCount
				FROM cteCapitalCount

				DECLARE @sPotentialCapital NUMERIC(18, 4) ,@sFollowCapital NUMERIC(18, 4) ;
				SELECT @sPotentialCapital = wValue FROM RollsMary.dbo.mSysTable 
				INNER JOIN #sPitTran spt ON 1 = 1
				WHERE wItemCode = 'Potential_Capital_' + spt.CurrCode

				SELECT @sFollowCapital = wValue FROM RollsMary.dbo.mSysTable 
				INNER JOIN #sPitTran spt ON 1 = 1
				WHERE wItemCode = 'Follow_Capital_' + spt.CurrCode
					
				SELECT @sPotentialSMS = 'Y' FROM #sPitTran spt
				WHERE spt.OperateType = 'EXOP' Or spt.AgentType = 'GAMBLERS' OR (@sAddCapitalAmt + @sTotalCapitalAmt) >= @sPotentialCapital OR spt.IsTableUp = 'Y'
				SELECT @sFollowSMS = 'Y' FROM #sPitTran spt
				WHERE (@sAddCapitalAmt + @sTotalCapitalAmt) >= @sFollowCapital AND (@sAddCapitalAmt + @sTotalCapitalAmt) < @sPotentialCapital AND @sPotentialSMS = 'N'

				--checkinSMS, editSMS, addCapitalSMS 冇入capital唔會Y		
				IF @sCount_PitTranCapital = 1 OR (@sCount_PitTranCapital > 0 AND @sOrgCount_PitTranCapital = 0) BEGIN
					SET @sCheckInSMS = 'Y' 
				END
				ELSE 
					BEGIN
						SET @sAddCapitalSMS = 'Y' 
					END
				SELECT @sEditSMS = 'Y' FROM @vDataSet_SetPitTranCapital
				WHERE RecordState = 'D' AND RowID > 0
				SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')

			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END
			

				--pitTran
				;WITH ctePitTranCapital AS (
					SELECT 
					0 AS RowID,
				   CASE WHEN vdssptc.PitTranRID = 0 THEN @sPitTranRID ELSE vdssptc.PitTranRID END AS PitTranRID ,
					vdssptc.SeqNo  ,
					vdssptc.PitDate  ,
					dbo.fnUTC8Now() AS CrtTimestamp,
					vdssptc.RecType ,
					vdssptc.LeaveAction  ,
					vdssptc.Amt ,
					vdssptc.AmtType ,
					vdssptc.IsAddCapital ,
					vdssptc.RecStatus,
					@sUUID AS UUID,
					vdssptc.UpdBy ,
				    @sUpdDT AS UpdDT,
					@sUUID AS VoidUUID,
					vdssptc.VoidBy,
					vdssptc.VoidDT,
					'I' AS RecordState
					FROM @vDataSet_SetPitTranCapital vdssptc
					WHERE
					vdssptc.RowID = 0 AND vdssptc.RecordState = 'I' 
					UNION ALL            
					SELECT 
					ptc.RowID,
					vdssptc.PitTranRID,
					vdssptc.SeqNo  ,
					vdssptc.PitDate  ,
					dbo.fnUTC8Now() AS CrtTimestamp,
					vdssptc.RecType ,
					vdssptc.LeaveAction  ,
					vdssptc.Amt ,
					vdssptc.AmtType ,
					vdssptc.IsAddCapital ,
					'T' AS RecStatus,
					ptc.UUID,
				    vdssptc.UpdBy,
				    vdssptc.UpdDT,
					@sUUID AS VoidUUID,
					vdssptc.VoidBy,
					vdssptc.VoidDT,
					vdssptc.RecordState AS RecordState
					FROM @vDataSet_SetPitTranCapital vdssptc
					INNER JOIN dbo.PitTranCapital ptc
					ON ptc.PitTranRID = vdssptc.PitTranRID AND ptc.RowID = vdssptc.RowID
					WHERE vdssptc.RowID > 0 AND vdssptc.PitTranRID > 0 AND (vdssptc.RecordState = 'D')
				)

				
                INSERT  INTO #sPitTranCapital
                        ( RowID ,
                          PitTranRID ,
                          SeqNo ,
                          PitDate ,
                          CrtTimestamp ,
                          RecType ,
                          LeaveAction ,
                          Amt ,
                          AmtType ,
                          IsAddCapital ,
						  RecStatus,
                          UUID ,
                          UpdBy ,
                          UpdDT ,
						  VoidUUID,
						  VoidBy,
						  VoidDT,
                          RecordState
				        )
                        SELECT  cptc.RowID ,
                                cptc.PitTranRID ,
                                cptc.SeqNo ,
                                cptc.PitDate ,
                                cptc.CrtTimestamp ,
                                cptc.RecType ,
                                cptc.LeaveAction ,
                                cptc.Amt ,
                                cptc.AmtType ,
                                cptc.IsAddCapital ,
								cptc.RecStatus,
                                cptc.UUID ,
                                cptc.UpdBy ,
                                cptc.UpdDT,
								cptc.VoidUUID,
								cptc.VoidBy,
								cptc.VoidDT,
								cptc.RecordState
                        FROM    ctePitTranCapital cptc;

					
                SET @sXML_Capital = '';					
                SELECT  @sXML_Capital = (
				 SELECT sptc2.RowID ,
                        sptc2.PitTranRID ,
                        sptc2.SeqNo ,
                        sptc2.PitDate ,
                        sptc2.CrtTimestamp ,
                        sptc2.RecType ,
                        sptc2.LeaveAction ,
                        sptc2.Amt ,
                        sptc2.AmtType ,
                        sptc2.IsAddCapital ,
						sptc2.RecStatus,
                        sptc2.UUID ,
                        sptc2.UpdBy ,
                        sptc2.UpdDT ,
						sptc2.VoidUUID,
						sptc2.VoidBy,
						sptc2.VoidDT,
                        sptc2.RecordState
                FROM      #sPitTranCapital AS sptc2
            FOR
                XML RAW('Record') ,
                    ROOT('DataSet')
            );
				
                EXEC spa.SetPitTranCapital @pXML = @sXML_Capital,                 -- xml
                    @pMainCompNo = @pMainCompNo,             -- int
                    @pTestMode = @pTestMode, --int
                    @pNonceToken = '',            -- varchar(64)
                    @pErrCode = @pErrCode OUTPUT, -- int
                    @pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)
				
				SELECT @pErrMsg , 'SetPitTranCapital'
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				--PitTranSMS
				;WITH ctePitTranSMS AS (
					SELECT 
						0 AS RowID,
						@sPitTranRID AS PitTranRID,
						dbo.fnUTC8Now() AS CrtTimestamp,
						@pInputType AS InputType,						
						'N' AS CheckInSMS,
						'N' AS CheckOutSMS,
						@sEditSMS AS EditSMS,
						@sAddCapitalSMS AS AddCapitalSMS,
						@sPotentialSMS AS PotentialSMS,
						@sFollowSMS AS FollowSMS,
						'A' AS RecStatus,
						@sUUID AS UUID,
						@pMacAddress AS MacAddress,
						@sUpdBy AS UpdBy,
						@sUpdDT AS UpdDT,
						'I' AS RecordState
					UNION ALL                 
					SELECT 
						pts.RowID,
                        pts.PitTranRID,
                        pts.CrtTimestamp,
                        pts.InputType,
                        pts.CheckInSMS,
                        pts.CheckOutSMS,
                        pts.EditSMS,
                        pts.AddCapitalSMS,
                        pts.PotentialSMS,
                        pts.FollowSMS,
                        'T' AS RecStatus,
                        pts.UUID,
						pts.MacAddress,
                        pts.UpdBy,
                        @sUpdDT AS UpdDT,
						'U' AS RecordState
					FROM dbo.PitTranSMS pts
					WHERE 
						pts.RecStatus = 'A' AND pts.PitTranRID = @sPitTranRID
				)
		
				INSERT INTO #sPitTranSMS
				(
				    RowID,
				    PitTranRID,
				    CrtTimestamp,
				    InputType,
				    CheckInSMS,
				    CheckOutSMS,
				    EditSMS,
				    AddCapitalSMS,
				    PotentialSMS,
				    FollowSMS,
				    RecStatus,
				    UUID,
					MacAddress,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
					pr.RowID,
                    pr.PitTranRID,
					pr.CrtTimestamp,
                    pr.InputType,              
                    pr.CheckInSMS,
                    pr.CheckOutSMS,
                    pr.EditSMS,
                    pr.AddCapitalSMS,
                    pr.PotentialSMS,
                    pr.FollowSMS,
                    pr.RecStatus,
                    pr.UUID,
					pr.MacAddress,
                    pr.UpdBy,
                    pr.UpdDT,
                    pr.RecordState 
				FROM ctePitTranSMS pr
				
				SET @sXML_SMS = '';					
				SELECT @sXML_SMS = (
					SELECT 
						spts.RowID,
                        spts.PitTranRID,
                        spts.CrtTimestamp,
                        spts.InputType,
                        spts.CheckInSMS,
                        spts.CheckOutSMS,
                        spts.EditSMS,
                        spts.AddCapitalSMS,
                        spts.PotentialSMS,
                        spts.FollowSMS,
                        spts.RecStatus,
                        spts.UUID,
						spts.MacAddress,
                        spts.UpdBy,
                        spts.UpdDT,
                        spts.RecordState
					FROM #sPitTranSMS spts

					FOR XML RAW('Record'),
						ROOT('DataSet')
					);
			
				--EXEC spa.SetPitTranSMS @pXML = @sXML_SMS,                 -- xml
				--                       @pMainCompNo = @pMainCompNo,             -- int
				--					   @pTestMode = @pTestMode, --int
				--                       @pNonceToken = '',            -- varchar(64)
				--                       @pErrCode = @pErrCode OUTPUT, -- int
				--                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)exec spa,
			
				--IF @pErrCode > 0 BEGIN
				--	RAISERROR (@pErrMsg, 16, 1);
				--END

				--get the most updated data
				;WITH ctePitTranRoll AS (
				SELECT TOP 1 ptr.RowID FROM dbo.PitTranRoll ptr
				WHERE ptr.PitTranRID = @sPitTranRID
				ORDER BY ptr.UpdDT desc
				)

				INSERT INTO #sPitTranRoll
				(
				    RowID,
				    PitTranRID,
				    PitDate,
				    CrtTimestamp,
				    Rolling,
				    WinLoss,
				    TableAmt,
					TmpTableAmt,
				    UUID,
				    RecStatus,
				    IsShiftSum,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
					0 AS RowID,
					@sPitTranRID AS PitTranRID,
					ptr.PitDate,
					dbo.fnUTC8Now() AS CrtTimestamp,
					@pRolling,
                    @pWinLoss,
                    ptr.TableAmt,
					ptr.TmpTableAmt,
                    @sUUID AS UUID,
                    'A' AS RecStatus,
                    'N' AS IsShiftSum,
                    @sUpdBy AS UpdBy,
					@sUpdDT AS UpdDT,
					'I' AS RecordState
				FROM dbo.PitTranRoll ptr
				INNER JOIN ctePitTranRoll ctpr ON ptr.RowID = ctpr.RowID
				AND ptr.RecStatus = 'A' 


				INSERT INTO #sPitTranRoll
				(
				    RowID,
				    PitTranRID,
				    PitDate,
				    CrtTimestamp,
				    Rolling,
				    WinLoss,
				    TableAmt,
					TmpTableAmt,
				    UUID,
				    RecStatus,
				    IsShiftSum,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
					ptr.RowID,
                    ptr.PitTranRID,
                    ptr.PitDate,
                    ptr.CrtTimestamp,
                    ptr.Rolling,
                    ptr.WinLoss,
                    ptr.TableAmt,
					ISNULL(ptr.TmpTableAmt,0),
                    ptr.UUID,
                    'T' AS RecStatus,
                    ptr.IsShiftSum,
                    ptr.UpdBy,
                    ptr.UpdDT AS UpdDT,
					'U' AS RecordState
				FROM  dbo.PitTranRoll ptr
				WHERE 
					ptr.RecStatus = 'A'
					AND ptr.IsShiftSum = 'N'
					AND ptr.PitTranRID = @sPitTranRID
				        SET @sXML_Roll = '';
                        SELECT  @sXML_Roll =
						 ( SELECT   sptr.RowID ,
									sptr.PitTranRID ,
									sptr.PitDate ,
									sptr.CrtTimestamp ,
									sptr.Rolling ,
									sptr.WinLoss ,
									sptr.TableAmt ,
									sptr.TmpTableAmt,
									sptr.UUID ,
									sptr.RecStatus ,
									sptr.IsShiftSum ,
									sptr.UpdBy ,
									sptr.UpdDT ,
									sptr.RecordState
							FROM     #sPitTranRoll sptr
							FOR
							XML RAW('Record') ,
								ROOT('DataSet')
							);	

       --                 EXEC spa.SetPitTranRoll @pXML = @sXML_Roll,                 -- xml
       --                     @pMainCompNo = @pMainCompNo,             -- int
							--@pTestMode = @pTestMode, --int
       --                     @pNonceToken = '',            -- varchar(64)
       --                     @pErrCode = @pErrCode OUTPUT, -- int
       --                     @pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)
				
       --                 IF @pErrCode > 0
       --                     BEGIN
       --                         RAISERROR (@pErrMsg, 16, 1);
       --                     END;


		-- 拎本金
		;WITH cteCapitalAmt AS (
		SELECT 
		spc.PitTranRID,
		SUM(CASE WHEN spc.AmtType IN ( 'M', 'SM', 'WKM' ) AND spc.RecType = 'CAPITAL' AND spc.RecordState = 'I' THEN spc.Amt ELSE 0 END) / 10000 AS CapitalAmt_M_Add,
		SUM(CASE WHEN spc.AmtType IN ( 'C', 'WC', 'CC', 'CA', 'CCRD', 'WKC' ) AND spc.RecType = 'CAPITAL' AND spc.RecordState = 'I' THEN spc.Amt ELSE 0 END) / 10000 AS CapitalAmt_C_Add,
		SUM(CASE WHEN spc.AmtType = 'CH' AND spc.RecType = 'CAPITAL' AND spc.RecordState = 'I' THEN spc.Amt ELSE 0 END) / 10000 AS CapitalAmt_NN_Add,
		SUM(CASE WHEN spc.AmtType IN ( 'M', 'OM', 'WKM' ) AND spc.RecType = 'LEAVE' AND spc.RecordState = 'I' THEN spc.Amt ELSE 0 END) / 10000 AS LeaveAmt_M_Add,
		SUM(CASE WHEN spc.AmtType IN ( 'WC', 'CA', 'NIL', 'WKC' ) AND spc.RecType = 'LEAVE' AND spc.RecordState = 'I' THEN spc.Amt ELSE 0 END) / 10000 AS LeaveAmt_C_Add,
		SUM(CASE WHEN spc.AmtType = 'CH' AND spc.RecType = 'LEAVE' AND spc.RecordState = 'I' THEN spc.Amt ELSE 0 END) / 10000 AS LeaveAmt_NN_Add,
		SUM(CASE WHEN spc.AmtType IN ( 'M', 'SM', 'WKM' ) AND spc.RecType = 'CAPITAL' AND spc.RecordState = 'D' THEN spc.Amt ELSE 0 END) / 10000 AS CapitalAmt_M_Sub,
		SUM(CASE WHEN spc.AmtType IN ( 'C', 'WC', 'CC', 'CA', 'CCRD', 'WKC' ) AND spc.RecType = 'CAPITAL' AND spc.RecordState = 'D' THEN spc.Amt ELSE 0 END) / 10000 AS CapitalAmt_C_Sub,
		SUM(CASE WHEN spc.AmtType = 'CH' AND spc.RecType = 'CAPITAL' AND spc.RecordState = 'D' THEN spc.Amt ELSE 0 END) / 10000 AS CapitalAmt_NN_Sub,
		SUM(CASE WHEN spc.AmtType IN ( 'M', 'OM', 'WKM' ) AND spc.RecType = 'LEAVE' AND spc.RecordState = 'D' THEN spc.Amt ELSE 0 END) / 10000 AS LeaveAmt_M_Sub,
		SUM(CASE WHEN spc.AmtType IN ( 'WC', 'CA', 'NIL', 'WKC' ) AND spc.RecType = 'LEAVE' AND spc.RecordState = 'D' THEN spc.Amt ELSE 0 END) / 10000 AS LeaveAmt_C_Sub,
		SUM(CASE WHEN spc.AmtType = 'CH' AND spc.RecType = 'LEAVE' AND spc.RecordState = 'D' THEN spc.Amt ELSE 0 END) / 10000 AS LeaveAmt_NN_Sub
		FROM #sPitTranCapital spc
		GROUP BY spc.PitTranRID
		)
		
	INSERT INTO #sPitCapital
	(
		PitTranRID,
		CapitalAmt_M_Display,
		CapitalAmt_C_Display,
		CapitalAmt_NN_Display,
		LeaveAmt_M_Display,
		LeaveAmt_C_Display,
		LeaveAmt_NN_Display,
		DelCapitalAmt_M_Display,
		DelCapitalAmt_C_Display,
		DelCapitalAmt_NN_Display,
		DelLeaveAmt_M_Display,
		DelLeaveAmt_C_Display,
		DelLeaveAmt_NN_Display
	)
		SELECT 
		cca.PitTranRID,
		CASE WHEN cca.CapitalAmt_M_Add > 0 THEN '+ ' + CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_M_Add) AS VARCHAR(10)) + 'M ' ELSE '' END AS CapitalAmt_MDisplay,
		CASE WHEN cca.CapitalAmt_C_Add > 0  THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_C_Add) AS VARCHAR(10)) + 'C ' ELSE '' END AS CapitalAmt_CDisplay,
		CASE WHEN cca.CapitalAmt_NN_Add > 0  THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_NN_Add) AS VARCHAR(10)) + 'NN ' ELSE ''  END AS CapitalAmt_NNDisplay,
		CASE WHEN cca.LeaveAmt_M_Add > 0 THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_M_Add) AS VARCHAR(10)) + 'M ' ELSE '' END AS LeaveAmt_MDisplay,
		CASE WHEN cca.LeaveAmt_C_Add > 0  THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_C_Add) AS VARCHAR(10)) + 'C ' ELSE ''  END AS LeaveAmt_CDisplay,
		CASE WHEN cca.LeaveAmt_NN_Add > 0 THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_NN_Add) AS VARCHAR(10)) + 'NN ' ELSE '' END AS LeaveAmt_NNDisplay,
		CASE WHEN cca.CapitalAmt_M_Sub > 0 THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_M_Sub) AS VARCHAR(10)) + 'M ' ELSE '' END AS DelCapitalAmt_MDisplay,
		CASE WHEN cca.CapitalAmt_C_Sub > 0 THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_C_Sub) AS VARCHAR(10)) + 'C ' ELSE ''  END AS DelCapitalAmt_CDisplay,
		CASE WHEN cca.CapitalAmt_NN_Sub > 0 THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_NN_Sub) AS VARCHAR(10)) + 'NN ' ELSE ''  END AS DelCapitalAmt_NNDisplay,
		CASE WHEN cca.LeaveAmt_M_Sub > 0 THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_M_Sub) AS VARCHAR(10)) + 'M ' ELSE '' END AS DelLeaveAmt_MDisplay,
		CASE WHEN cca.LeaveAmt_C_Sub > 0 THEN '+ ' +CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_C_Sub) AS VARCHAR(10)) + 'C ' ELSE ''  END AS DelLeaveAmt_CDisplay,
		CASE WHEN cca.LeaveAmt_NN_Sub > 0 THEN'+ ' + CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_NN_Sub) AS VARCHAR(10)) + 'NN ' ELSE '' END AS DelLeaveAmt_NNDisplay
		FROM cteCapitalAmt cca
					SELECT 'V1',@sPitTranRID
			--寫log
		INSERT INTO @sOrgPitTranLog
			(	RowID,		  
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
			    FollowBy,
			    UpdBy,
			    UpdDT,
			    StartDT,
			    EndDT,
				RecStatus
			)
			EXEC spq.GetPitTranForLog @pPitTranRID = @sPitTranRID -- bigint

			SELECT 'V2'
			INSERT INTO @sNewPitTranLog
			(	RowID,		 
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
			    FollowBy,
			    UpdBy,
			    UpdDT,
			    StartDT,
			    EndDT,
				RecStatus
				
			)
			SELECT RowID,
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
                   FollowBy,
                   UpdBy,
                   UpdDT,
                   StartDT,
                   EndDT,
				   RecStatus FROM @sOrgPitTranLog



				UPDATE swptl SET
				swptl.WinLoss = @pWinLoss,
				swptl.RollingAmt = @pRolling,
				swptl.UpdDT = @sUpdDT,
				swptl.UpdBy = @supdBy,
				swptl.CapitalRemark = ISNULL(RIGHT(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display + spc.DelCapitalAmt_M_Display + spc.DelCapitalAmt_C_Display + spc.DelCapitalAmt_NN_Display,
				CASE WHEN (LEN(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display + spc.DelCapitalAmt_M_Display + spc.DelCapitalAmt_C_Display + spc.DelCapitalAmt_NN_Display) - 1) > 0 THEN LEN(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display + spc.DelCapitalAmt_M_Display + spc.DelCapitalAmt_C_Display + spc.DelCapitalAmt_NN_Display) - 1 ELSE 0 END), '') ,
		   		swptl.LeaveRemark = ISNULL(RIGHT(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display + spc.DelLeaveAmt_M_Display + spc.DelLeaveAmt_C_Display + spc.DelLeaveAmt_NN_Display, 
		        CASE WHEN (LEN(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display +  spc.DelLeaveAmt_M_Display + spc.DelLeaveAmt_C_Display + spc.DelLeaveAmt_NN_Display) - 1) > 0 THEN LEN(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display +  spc.DelLeaveAmt_M_Display + spc.DelLeaveAmt_C_Display + spc.DelLeaveAmt_NN_Display) - 1 ELSE 0 END), '')
				FROM @sNewPitTranLog swptl
				INNER JOIN #sPitCapital spc ON spc.PitTranRID = swptl.PitTranRID

			SET @sOrgXMLStr = (SELECT tempXML.RowID,
									  tempXML.PitTranRID,
									  tempXML.CompNo,
									  tempXML.CageCodeIn,
									  tempXML.AgentCodeIn,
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
									  tempXML.FollowBy,
									  tempXML.UpdBy,
									  tempXML.UpdDT,
									  tempXML.StartDT,
									  tempXML.EndDT,
									  tempXML.RecStatus
									   FROM @sOrgPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			

			SET @sLogXMLStr = (SELECT tempXML.RowID,
									  tempXML.PitTranRID,
                                      tempXML.CompNo,
                                      tempXML.CageCodeIn,
                                      tempXML.AgentCodeIn,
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
                                      tempXML.FollowBy,
                                      tempXML.UpdBy,
                                      tempXML.UpdDT,
                                      tempXML.StartDT,
                                      tempXML.EndDT,
									  tempXML.RecStatus FROM @sNewPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			

			EXEC spa.ProcessPitTranLog @pXML = @sLogXMLStr,      -- xml
			                           @pOldXML = @sOrgXMLStr,   -- xml
			                           @pActionType = 'I', -- char(1)
			                           @pMainCompNo = @pMainCompNo,  -- int
			                           @pNonceToken = NULL, -- varchar(64)
			                           @pRtnRowID = 0,    -- bigint
			                           @pErrCode = @pErrCode OUTPUT , -- int
									   @pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)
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
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL 
		DROP TABLE #sPitTranSMS
	IF OBJECT_ID('tempdb..#sPitTranCapital') IS NOT NULL 
		DROP TABLE #sPitTranCapital
	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL 
		DROP TABLE #sPitTran
	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
		DROP TABLE #sPitTranRoll
	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital

END







GO
