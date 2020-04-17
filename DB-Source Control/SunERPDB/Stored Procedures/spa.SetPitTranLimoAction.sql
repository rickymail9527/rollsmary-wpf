SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranLimoAction]
	@pXMLLimo			XML ,
	@pXMLLimoDtl		XML,
	@pActionType	CHAR(1), -- I/U/D
    @pMainCompNo		INT,     
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sXML_Limo				XML,
		@sXML_LimoDtl			XML,
		@sUUID					VARCHAR(30) ,
		@sLimoTranNo			VARCHAR(20),
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now()
		

	DECLARE @vDataSet_SetPitTranLimo TABLE(
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		LimoTranNo			VARCHAR(20), 
		BookingAgentCodeIn	VARCHAR(14), 
		CustType			VARCHAR(10), 
		ReferRID			BIGINT, 
		CustName			NVARCHAR(50), 
		BookingCustName		NVARCHAR(50), 
		BookingTelNo		VARCHAR(30), 
		BookingDT			DATETIME2(7), 
		RequestUsrRID		BIGINT, 
		Remark				NVARCHAR(500), 
		RecStatus			CHAR(1), 
		OrderRID			BIGINT, 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
    );

	DECLARE @vDataSet_SetPitTranLimoDtl TABLE
	(
		RowID BIGINT,
		PitTranLimoRID BIGINT,
		SeqNo INT,
		PointName NVARCHAR(200),
		Latitude NUMERIC(12,10),  
		Longitude NUMERIC(12,10),  
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		TotalPoint INT,
		RecordState CHAR(1)
	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetPitTranLimo
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
		LimoTranNo,
	    BookingAgentCodeIn,
	    CustType,
	    ReferRID,
	    CustName,
	    BookingCustName,
	    BookingTelNo,
	    BookingDT,
	    RequestUsrRID,
	    Remark,
	    RecStatus,
	    OrderRID,
	    UpdBy,
	    UpdDT
	)
	SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
		   CompNo = T.tmp.value('@CompNo', 'INT'),
		   CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
		   LimoTranNo = T.tmp.value('@LimoTranNo', 'VARCHAR(20)'),
		   BookingAgentCodeIn = T.tmp.value('@BookingAgentCodeIn', 'VARCHAR(14)'),
		   CustType = T.tmp.value('@CustType', 'VARCHAR(10)'),
		   ReferRID = T.tmp.value('@ReferRID', 'BIGINT'),
		   CustName = T.tmp.value('@CustName', 'NVARCHAR(50)'),
		   BookingCustName = T.tmp.value('@BookingCustName', 'NVARCHAR(50)'),
		   BookingTelNo = T.tmp.value('@BookingTelNo', 'VARCHAR(30)'),
		   BookingDT = T.tmp.value('@BookingDT', 'DATETIME2(7)'),
		   RequestUsrRID = T.tmp.value('@RequestUsrRID', 'BIGINT'),
		   Remark = T.tmp.value('@Remark', 'NVARCHAR(500)'),
		   RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
		   OrderRID = T.tmp.value('@OrderRID', 'BIGINT'),
		   UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		   UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)')
	FROM @pXMLLimo.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	INSERT INTO @vDataSet_SetPitTranLimoDtl
	(
		RowID,
		PitTranLimoRID,
		SeqNo,
		PointName,
		UpdBy,
		UpdDT,
		TotalPoint,
		RecordState
	)
	SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
		   PitTranLimoRID = T.tmp.value('@PitTranLimoRID', 'BIGINT'),
		   SeqNo = T.tmp.value('@SeqNo', 'INT'),
		   PointName = T.tmp.value('@PointName', 'NVARCHAR(200)'),
		   UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		   UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		   TotalPoint = T.tmp.value('@TotalPoint', 'INT'),
		   RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
	FROM @pXMLLimoDtl.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	CREATE TABLE #sPittranLimoOrder
	(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		LimoTranNo VARCHAR(20),
		BookingAgentCodeIn VARCHAR(14),
		CustType VARCHAR(10),
		ReferRID BIGINT,
		CustName NVARCHAR(50),
		BookingCustName NVARCHAR(50),
		BookingTelNo VARCHAR(30),
		BookingDT DATETIME2(7),
		RequestUsrRID BIGINT,
		Remark NVARCHAR(500),
		RecStatus CHAR(1),
		UUID VARCHAR(30),
		OrderRID BIGINT,
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
	);

	CREATE TABLE #sPittranLimoOrderDtl
	(
		RowID BIGINT,
		PitTranLimoRID BIGINT,
		SeqNo INT,
		PointName NVARCHAR(200),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		RecordState CHAR(1)
	);

	CREATE TABLE #sRowID (
		RowID BIGINT
	)
	
	
			
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
			SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')

			--exec [spa].[GetAutoGenRefNo] 0, '', '', '', @sLimoTranNo output;

					;WITH ctePitTranLimoOrder AS (
					SELECT 
					0 AS RowID,
					vsptl.CompNo,
					vsptl.CageCodeIn,
					vsptl.LimoTranNo AS LimoTranNo,
					vsptl.BookingAgentCodeIn,
					vsptl.CustType,
					vsptl.ReferRID,
					vsptl.CustName,
					vsptl.BookingCustName,
					vsptl.BookingTelNo,
					vsptl.BookingDT,
					vsptl.RequestUsrRID,
					vsptl.Remark,
					'W' AS RecStatus,
					@sUUID AS UUID,
					vsptl.OrderRID,
					vsptl.UpdBy,
				    @sUpdDT AS UpdDT
					FROM @vDataSet_SetPitTranLimo vsptl
					WHERE
					vsptl.RowID = 0 AND @pActionType = 'I'
					UNION ALL            
					SELECT 
					ptl.RowID,
					ptl.CompNo,
					ptl.CageCodeIn,
					ptl.LimoTranNo,
					vsptl.BookingAgentCodeIn,
					vsptl.CustType,
					vsptl.ReferRID,
					vsptl.CustName,
					vsptl.BookingCustName,
					vsptl.BookingTelNo,
					vsptl.BookingDT,
					vsptl.RequestUsrRID,
					vsptl.Remark,
					vsptl.RecStatus,
					ptl.UUID,
					ptl.OrderRID,
					vsptl.UpdBy,
				    @sUpdDT AS UpdDT
					FROM @vDataSet_SetPitTranLimo vsptl
					INNER JOIN dbo.PitTranLimo ptl
					ON ptl.RowID = vsptl.RowID
					WHERE vsptl.RowID > 0 AND @pActionType = 'U'
				)

                INSERT  INTO #sPittranLimoOrder
                (
                    RowID,
                    CompNo,
                    CageCodeIn,
                    LimoTranNo,
                    BookingAgentCodeIn,
                    CustType,
                    ReferRID,
                    CustName,
                    BookingCustName,
                    BookingTelNo,
                    BookingDT,
                    RequestUsrRID,
                    Remark,
                    RecStatus,
                    UUID,
                    OrderRID,
                    UpdBy,
                    UpdDT
                )
               
                SELECT  
					cptlo.RowID,
                    cptlo.CompNo,
                    cptlo.CageCodeIn,
                    cptlo.LimoTranNo,
                    cptlo.BookingAgentCodeIn,
                    cptlo.CustType,
                    cptlo.ReferRID,
                    cptlo.CustName,
                    cptlo.BookingCustName,
                    cptlo.BookingTelNo,
                    cptlo.BookingDT,
                    cptlo.RequestUsrRID,
                    cptlo.Remark,
                    cptlo.RecStatus,
                    cptlo.UUID,
                    cptlo.OrderRID,
                    cptlo.UpdBy,
                    cptlo.UpdDT
                FROM ctePitTranLimoOrder cptlo

				SET @sXML_Limo = ''
				SELECT @sXML_Limo = (
					SELECT 
 					sptfo.RowID,
                    sptfo.CompNo,
                    sptfo.CageCodeIn,
                    sptfo.LimoTranNo,
                    sptfo.BookingAgentCodeIn,
                    sptfo.CustType,
                    sptfo.ReferRID,
                    sptfo.CustName,
                    sptfo.BookingCustName,
                    sptfo.BookingTelNo,
                    sptfo.BookingDT,
                    sptfo.RequestUsrRID,
                    sptfo.Remark,
                    sptfo.RecStatus,
                    sptfo.UUID,
                    sptfo.OrderRID,
                    sptfo.UpdBy,
                    sptfo.UpdDT
					FROM #sPittranLimoOrder sptfo
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);	


			 IF @sBeginTranCount = 0 BEGIN
			 BEGIN TRAN
			 END
			
				INSERT INTO #sRowID
				(
				    RowID
				)	
				EXEC spa.SetPitTranLimo @pXML = @sXML_Limo,                 -- xml
				                        @pActionType = @pActionType,            -- char(1)
				                        @pMainCompNo = @pMainCompNo,             -- int
				                        @pTestMode = @pTestMode,               -- int
				                        @pIsReturnRID = 'Y',           -- char(1)
				                        @pNonceToken = '',            -- varchar(64)
				                        @pErrCode = @pErrCode OUTPUT, -- int
				                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
				

				UPDATE vsptld 
				SET PitTranLimoRID = sr.RowID  from @vDataSet_SetPitTranLimoDtl vsptld
				INNER JOIN #sRowID sr ON 1 = 1

		
					;WITH ctePitTranLimoOrderDtl AS (
					SELECT 
					0 AS RowID,
					vsptld.PitTranLimoRID,
					vsptld.SeqNo,
					vsptld.PointName,
					vsptld.UpdBy,
					@sUpdDT AS UpdDT,
					'I' AS RecordState
					FROM @vDataSet_SetPitTranLimoDtl vsptld
					INNER JOIN #sRowID sr ON 1 = 1
					WHERE
					vsptld.RowID = 0 AND vsptld.RecordState = 'I'
					UNION ALL            
					SELECT 
					ptld.RowID,
					vsptld.PitTranLimoRID,
					vsptld.SeqNo,
					vsptld.PointName,
					vsptld.UpdBy,
				    @sUpdDT AS UpdDT,
					'U' AS RecordState
					FROM @vDataSet_SetPitTranLimoDtl vsptld
					INNER JOIN dbo.PitTranLimoDtl ptld
					ON ptld.RowID = vsptld.RowID
					WHERE vsptld.RowID > 0 AND vsptld.RecordState = 'U'
				)
			INSERT INTO #sPittranLimoOrderDtl
			(
			    RowID,
			    PitTranLimoRID,
			    SeqNo,
			    PointName,
			    UpdBy,
			    UpdDT,
			    RecordState
			)
			SELECT  
				RowID,
			    PitTranLimoRID,
			    SeqNo,
			    PointName,
			    UpdBy,
			    UpdDT,
			    RecordState
			FROM ctePitTranLimoOrderDtl

	
				SET @sXML_LimoDtl = ''
				SELECT @sXML_LimoDtl = (
					SELECT 
 					splod.RowID,
					splod.PitTranLimoRID,
					splod.SeqNo,
					splod.PointName,
					splod.UpdBy,
					splod.UpdDT,
					splod.RecordState
					FROM #sPittranLimoOrderDtl splod
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);	

				EXEC spa.SetPitTranLimoDtl @pXML = @sXML_LimoDtl,                 -- xml
				                           @pMainCompNo = @pMainCompNo,             -- int
				                           @pTestMode = @pTestMode,               -- int
				                           @pIsReturnRID = 'N',           -- char(1)
				                           @pNonceToken = '',            -- varchar(64)
				                           @pErrCode = @pErrCode OUTPUT, -- int
				                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				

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

	IF OBJECT_ID('tempdb..#sPittranLimoOrder') IS NOT NULL 
		DROP TABLE #sPittranLimoOrder

	IF OBJECT_ID('tempdb..#sPittranLimoOrderDtl') IS NOT NULL 
		DROP TABLE #sPittranLimoOrderDtl

	IF OBJECT_ID('tempdb..#sRowID') IS NOT NULL 
		DROP TABLE #sRowID

END













GO
