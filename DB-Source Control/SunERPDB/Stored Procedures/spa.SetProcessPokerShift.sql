SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerShift](
	@pPokerShiftDate    DATE,	
	@pCageCodeIn	VARCHAR(14)='',
    @pMainCompNo	INT=10,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64)='', 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200)='' OUTPUT
	)
AS
BEGIN

	SET NOCOUNT ON;
	DECLARE
     
    	@sBeginTranCount		INT = 0,
        @sRuningIndex			INT = 1,
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),	
	    @sSetPokerTranXML XML,
		@sSetPokerTranAgentRoll XML,
		@sRowID BIGINT,
		@sSetPokerAgentRollCapital XML,
		@sSetPokerReserveXML XML,
		@sPokerTranAgentRollRID BIGINT;

	--	 for dbml
		DECLARE @rtn TABLE(
			RowID BIGINT	
		)

		DECLARE @PokerTranrtn TABLE(
			RowID BIGINT	
		)
	--	SELECT * FROM  @rtn

		--*/
	
	/*
		DECLARE @vDataSet_SetPokerShift TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,        
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		PokerDate				DATE,
		StartDT				DATETIME2(7), 
		EndDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)	
    );

	INSERT INTO @vDataSet_SetPokerShift
	(
	    CompNo,
	    CageCodeIn,
	    PokerDate,
	    StartDT,
	    EndDT,
	    UpdBy,
	    UpdDT	 
	)	
	SELECT
		CompNo					= T.tmp.value('@CompNo',			'INT'), 
		CageCodeIn				= T.tmp.value('@CageCodeIn',		'VARCHAR(14)'), 
		PokerDate				= T.tmp.value('@PokerDate',			'DATE'),		
		StartDT					= T.tmp.value('@StartDT',			'DATETIME2(7)'), 
		EndDT					= T.tmp.value('@EndDT',				'DATETIME2(7)'), 
		UpdBy					= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT					= T.tmp.value('@UpdDT',				'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@CompNo', 'INT') IS NOT NULL
	*/



	create TABLE #tempPokerTableLst(
		TableRID BIGINT,
		PokerDate DATE,
		CompNo INT,
		CageCodeIn VARCHAR(14)
	)  

		DECLARE @vDataSet_SetPokerAgentRollCapital TABLE
		(
			RowNum    int,
			RowID	bigint,
			PokerAgentRollRID	bigint,	
			PokerTranAgentRollRID	bigint,	
			SeqNo	int,
			CrtTimestamp	datetime2(7),
			RecType	varchar(10),
			LeaveAction	varchar(10),
			Amt	numeric(18, 4),
			AmtType	varchar(10),
			IsAddCapital	char(1),
			RecStatus	char(1),
			UpdBy	bigint,
			UpdDT	datetime2(7),
			VoidBy	bigint,
			VoidDT	datetime2(7),
			RecordState    VARCHAR(1)
		);		

	DECLARE @vDataSet_SetPokerTranAgentRoll TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,
        PokerTranRID      BIGINT,
		PokerAgentRollRID BIGINT,
        AgentCodeIn       VARCHAR(14),
		SeatID            INT,
        SeatType          VARCHAR(5),
        RecStatus         CHAR(1),
        StartDT           DATETIME2(7),
        EndDT             DATETIME2(7),
        UpdBy             BIGINT,
        UpdDT             DATETIME2(7),
		ChipAmt			  NUMERIC(18,4),
		TableChipAmt      NUMERIC(18,4),
		WinLossAmt        NUMERIC(18,4),
		CrtBy			  BIGINT,
		CrtTimestamp	  DATETIME2(7),
		PlayType		  VARCHAR(10),
		CustType		  VARCHAR(10),
		CustRid			  BIGINT,
		CustCName		  NVARCHAR(50),
		CustNickName	  NVARCHAR(50),
		SMSStage		  VARCHAR(10),
        RecordState       VARCHAR(1)
    );	


    DECLARE @vDataSet_SetPokerTran TABLE
    (
        RowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID          BIGINT,
        RefNo          VARCHAR(20),
        PokaiAppRID    VARCHAR(36),
        GameType       VARCHAR(15),
        CompetitionRID VARCHAR(36),
        CompNo         INT,
        CageCodeIn     VARCHAR(14),
        TableRID       BIGINT,
        CurrCode       VARCHAR(3),
        PokerDate      DATE,
        StartDT        DATETIME2(7),
        EndDT          DATETIME2(7),
        BigBlind       NUMERIC(18, 4),
        SmallBlind     NUMERIC(18, 4),
        MinCapital     NUMERIC(18, 4),
        EntryFee       NUMERIC(18, 4),
        RecStatus      CHAR(1),
        RecStage       VARCHAR(10),
        MinPlayer      INT,
        MaxPlayer      INT,
        PrivacyJoin    VARCHAR(10),
        PrivacyView    VARCHAR(10),
        Remark         NVARCHAR(200),
        CrtBy          BIGINT,
        CrtTimestamp   DATETIME2(7),
        UpdBy          BIGINT,
        UpdDT          DATETIME2(7),
		TableType	   VARCHAR(15),
        RecordState    VARCHAR(1)
    );
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

		   	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
			
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
				
		
		;WITH cteGameType AS (
			SELECT wSeqNo AS RowID,wTitle AS wCName,wCode AS wName,wActive AS wStatus,wUpdDt AS wCreateTime,wUpdDt,wUpdBy
			FROM RollsMary.dbo.mLookUp WHERE wType = 'GameType' AND wActive = 'Y' AND wTitle='POKER' 
		), cteOneWeekDay AS (
			SELECT @pPokerShiftDate AS PokerDate
			UNION ALL
			SELECT DATEADD(DAY,1,s.PokerDate)
			from cteOneWeekDay s 
			WHERE  s.PokerDate < DATEADD(DAY,7,@pPokerShiftDate)
		)	
		INSERT INTO #tempPokerTableLst
		SELECT mt.RowID AS TableRID,cteOneWeekDay.PokerDate,mt.wCompNo,mt.wCageCodeIn 
		FROM RollsMary.dbo.mTable mt
		INNER JOIN cteGameType ctegt ON ctegt.RowID=mt.wGameRid
		INNER JOIN cteOneWeekDay ON 1=1
	--	INNER JOIN dbo.PokerTran pt ON pt.TableRID=mt.RowID AND pt.GameType='open_area'
		WHERE (mt.wCompNo=@pMainCompNo OR @pMainCompNo=0)
		  AND (mt.wCageCodeIn=@pCageCodeIn OR @pCageCodeIn='')


		 INSERT INTO @vDataSet_SetPokerTran
		  SELECT pt.RowID,
                   pt.RefNo,
                   pt.PokaiAppRID,
                   pt.GameType,
                   pt.CompetitionRID,
                   pt.CompNo,
                   pt.CageCodeIn,
                   ptl.TableRID,
                   pt.CurrCode,
                   ptl.PokerDate,
                   pt.StartDT,
                   @sNow as EndDT,
                   pt.BigBlind,
                   pt.SmallBlind,
                   pt.MinCapital,
                   pt.EntryFee,
                   'T' AS RecStatus,
                   'FINISHED' AS RecStage,
                   pt.MinPlayer,
                   pt.MaxPlayer,
                   pt.PrivacyJoin,
                   pt.PrivacyView,
                   pt.Remark,
                   pt.CrtBy,
                   pt.CrtTimestamp,
                   1000000000 AS UpdBy,
                   @sNow AS UpdDT,    
				   pt.TableType,
				   'U' AS RecordState
			FROM dbo.PokerTran pt
			INNER JOIN #tempPokerTableLst ptl ON ptl.TableRID= pt.TableRID AND  ptl.PokerDate=pt.PokerDate AND  ptl.PokerDate=@pPokerShiftDate	
			WHERE  pt.GameType='open_area'



			INSERT INTO  @vDataSet_SetPokerTran
			SELECT CASE WHEN pt.RowID IS NULL THEN 0 ELSE  pt.RowID END AS RowID,
				   CASE WHEN pt.RowID IS NULL THEN '' ELSE  pt.RefNo END AS RefNo,
                   CASE WHEN pt.RowID IS NULL THEN '' ELSE  pt.PokaiAppRID END AS PokaiAppRID,
                   'open_area' AS GameType,
                   CASE WHEN pt.RowID IS NULL THEN dsspt.CompetitionRID ELSE pt.CompetitionRID END AS CompetitionRID,
                   ptl.CompNo,
                   ptl.CageCodeIn,
                   ptl.TableRID,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.CurrCode,'') ELSE  pt.CurrCode END AS CurrCode,
                   ptl.PokerDate,
                   CASE WHEN ptl.PokerDate = DATEADD(DAY,+1,@pPokerShiftDate) THEN ptl.PokerDate ELSE ISNULL(pt.StartDT,ptl.PokerDate) END  as StartDT,
                   NULL AS EndDT,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.BigBlind,0) ELSE  pt.BigBlind END AS  BigBlind,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.SmallBlind,0) ELSE  pt.SmallBlind END AS  SmallBlind,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.MinCapital,0) ELSE  pt.MinCapital END AS  MinCapital,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.EntryFee,0) ELSE  pt.EntryFee END AS EntryFee,
                   'A'  AS RecStatus,
                   CASE WHEN ptl.PokerDate = DATEADD(DAY,+1,@pPokerShiftDate) THEN  'OPEN' ELSE 'PENDING'END   AS RecStage,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.MinPlayer,0) ELSE  pt.MinPlayer END AS MinPlayer,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.MaxPlayer,0) ELSE  pt.MaxPlayer END AS MaxPlayer,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.PrivacyJoin,'') ELSE  pt.PrivacyJoin END AS PrivacyJoin,
                   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.PrivacyView,'') ELSE  pt.PrivacyView END AS PrivacyView,
				   '' AS Remark,
                   1000000000 AS  CrtBy,
                   @sNow AS CrtTimestamp,
                   1000000000 AS UpdBy,
                   @sNow AS UpdDT,           
				   CASE WHEN pt.RowID IS NULL THEN ISNULL(dsspt.TableType,'texas') ELSE  pt.TableType END AS TableType,
				  CASE WHEN pt.RowID IS NULL THEN 'I' ELSE	'U' END AS RecordState 	
			 FROM #tempPokerTableLst ptl		
			 LEFT JOIN dbo.PokerTran pt ON ptl.TableRID= pt.TableRID AND ptl.PokerDate = pt.PokerDate AND ptl.CompNo = pt.CompNo AND  pt.GameType='open_area'
			 LEFT JOIN @vDataSet_SetPokerTran dsspt ON dsspt.TableRID=ptl.TableRID 	
		 	 WHERE    ptl.PokerDate>@pPokerShiftDate  AND dsspt.RowID IS NOT NULL
             
				

	         DECLARE @sRefNo VARCHAR(15),@sLoopCount INT =1;			
			
		
			WHILE @sLoopCount<=(SELECT COUNT(1) FROM @vDataSet_SetPokerTran)
			BEGIN			
			
				IF (SELECT RefNo FROM @vDataSet_SetPokerTran WHERE RowNum=@sLoopCount)=''
				BEGIN
			
				EXEC RollsMary.dbo.spaGetAutoGenRefNo @pCompNo = 0,
													  @pLocationGrp = '',
													  @pType = 'POKER',
													  @rtn = @sRefNo OUTPUT;

					 UPDATE @vDataSet_SetPokerTran SET RefNo=@sRefNo 
					 WHERE RowNum=@sLoopCount


					
				 END       
				 
				 
				 IF (SELECT Rowid FROM @vDataSet_SetPokerTran  WHERE RowNum=@sLoopCount) = 0 BEGIN

				 				   
					 EXEC spa.GetRowID @pMainCompNo, 'PokerTran', @sRowID OUTPUT;					
						
						
					UPDATE @vDataSet_SetPokerTran SET 
						RowID=@sRowID ,
						PokaiAppRID = CAST(@sRowID AS VARCHAR(36))
					WHERE RowNum=@sLoopCount
					 
				 END

				INSERT @rtn (RowID)						
				SELECT RowID FROM @vDataSet_SetPokerTran WHERE RowNum=@sLoopCount AND RecordState='I'
                 
				SET @sLoopCount=@sLoopCount+1
			END			

	

			set	@sSetPokerTranXML =
            (
               SELECT vdsspptp.RowID,
                      vdsspptp.RefNo,
                      vdsspptp.PokaiAppRID,
                      vdsspptp.GameType,
                      vdsspptp.CompetitionRID,
                      vdsspptp.CompNo,
                      vdsspptp.CageCodeIn,
                      vdsspptp.TableRID,
                      vdsspptp.CurrCode,
                      vdsspptp.PokerDate,
                      vdsspptp.StartDT,
                      vdsspptp.EndDT,
                      vdsspptp.BigBlind,
                      vdsspptp.SmallBlind,
                      vdsspptp.MinCapital,
                      vdsspptp.EntryFee,
                      vdsspptp.RecStatus,
                      vdsspptp.RecStage,
                      vdsspptp.MinPlayer,
                      vdsspptp.MaxPlayer,
                      vdsspptp.PrivacyJoin,
                      vdsspptp.PrivacyView,
                      vdsspptp.Remark,
                      vdsspptp.CrtBy,
                      vdsspptp.CrtTimestamp,
                      vdsspptp.UpdBy,
                      vdsspptp.UpdDT,
					  vdsspptp.TableType,
                      vdsspptp.RecordState
                FROM @vDataSet_SetPokerTran AS vdsspptp           
                FOR XML RAW('Record'), ROOT('DataSet')
            );
		
			
			INSERT INTO @PokerTranrtn
			 EXEC spa.SetPokerTran @pXML = @sSetPokerTranXML,
                              @pMainCompNo = @pMainCompNo,
                              @pTestMode = 0,
                              @pNonceToken = '',
                              @pErrCode = @pErrCode OUTPUT,
                              @pErrMsg = @pErrMsg OUTPUT;


			;WITH ctePlayer AS(
				SELECT ptar.RowID,
                       ptar.PokerAgentRollRID,
                       ptar.PokerTranRID,
                       ptar.AgentCodeIn,
                       ptar.SeatID,
                       ptar.SeatType,
                       'S' AS RecStatus,
                       ptar.StartDT,
                       ptar.EndDT,
                       ptar.UpdBy,
                       ptar.UpdDT,
					   ptar.ChipAmt,
					   ptar.TableChipAmt,
					   ptar.WinLossAmt,
					   ptar.CrtBy,
					   ptar.CrtTimestamp,
					   ptar.PlayType,
					   ptar.CustType,
					   ptar.CustRid,
					   ptar.CustCName,
					   ptar.CustNickName,
					   ptar.SMSStage,
					   'U' AS RecordState
				 FROM PokerTran pt
				 INNER JOIN  dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID AND ptar.RecStatus='A' 			
				 INNER JOIN #tempPokerTableLst tptl ON tptl.TableRID=pt.TableRID AND tptl.PokerDate=pt.PokerDate		
				 WHERE pt.PokerDate=@pPokerShiftDate AND pt.GameType='open_area'
			/* 	 UNION ALL
			     SELECT 0 AS RowID,
                       ptar.PokerAgentRollRID,
                       newpt.RowID AS PokerTranRID,
                       ptar.AgentCodeIn,
                       ptar.SeatID,
                       ptar.SeatType,
                       'A' AS RecStatus,
                       ptar.StartDT,
                       ptar.EndDT,
                       1000000000 AS   UpdBy,
					   @sNow  AS UpdDT,
					   'I' AS RecordState
				 FROM dbo.PokerTran pt
				 INNER JOIN  dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID AND ptar.RecStatus='A' 			
				 INNER JOIN #tempPokerTableLst tptl ON tptl.TableRID=pt.TableRID AND tptl.PokerDate=@pPokerShiftDate	AND pt.GameType='open_area'	 			
			     INNER JOIN dbo.PokerTran newpt ON newpt.TableRID=tptl.TableRID AND newpt.PokerDate=DATEADD(DAY,1,tptl.PokerDate) AND newpt.RecStatus='A' AND newpt.RecStage = 'OPEN'*/
			)			
			INSERT INTO @vDataSet_SetPokerTranAgentRoll
			(	RowNum,
			    RowID,
			    PokerTranRID,
			    PokerAgentRollRID,
			    AgentCodeIn,
			    SeatID,
			    SeatType,
			    RecStatus,
			    StartDT,
			    EndDT,
			    UpdBy,
			    UpdDT,
				ChipAmt,
				TableChipAmt,
				WinLossAmt,
				CrtBy,
				CrtTimestamp,
				PlayType,
				CustType,
				CustRid,
				CustCName,
				CustNickName,
				SMSStage,
			    RecordState
			)
				SELECT	ROW_NUMBER() OVER(ORDER BY d.RowID ASC) AS RowNum,
						   d.RowID,
						   d.PokerTranRID,
                           d.PokerAgentRollRID,                      
                           d.AgentCodeIn,
                           d.SeatID,
                           d.SeatType,
                           d.RecStatus,
                           d.StartDT,
                           d.EndDT,
                           d.UpdBy,
                           d.UpdDT,
						   d.ChipAmt,
						   d.TableChipAmt,
						   d.WinLossAmt,
						   d.CrtBy,
						   d.CrtTimestamp,
						   d.PlayType,
						   d.CustType,
						   d.CustRid,
						   d.CustCName,
						   d.CustNickName,
						   d.SMSStage,
                           d.RecordState FROM ctePlayer AS d 


 
	SET @sLoopCount=1;
	WHILE @sLoopCount<=(SELECT max(RowNum) FROM @vDataSet_SetPokerTranAgentRoll) BEGIN	

	
		EXEC spa.GetRowID @pMainCompNo, 'PokerTranAgentRoll', @sPokerTranAgentRollRID OUTPUT;               		
		
		
		INSERT INTO @vDataSet_SetPokerTranAgentRoll
		(		
		    RowID,
		    PokerTranRID,
		    PokerAgentRollRID,
		    AgentCodeIn,
		    SeatID,
		    SeatType,
		    RecStatus,
		    StartDT,
		    EndDT,
		    UpdBy,
		    UpdDT,
			ChipAmt,
			TableChipAmt,
			WinLossAmt,
			CrtBy,
			CrtTimestamp,
			PlayType,
			CustType,
			CustRid,
			CustCName,
			CustNickName,
			SMSStage,
		    RecordState
		)		
		SELECT @sPokerTranAgentRollRID,
			   newpt.RowID AS PokerTranRID,
               ptar.PokerAgentRollRID,           
               ptar.AgentCodeIn,
               ptar.SeatID,
               ptar.SeatType,
               'A' AS RecStatus,
               ptar.StartDT,
               ptar.EndDT,
               ptar.UpdBy,
               ptar.UpdDT,
			   ptar.ChipAmt,
			   ptar.TableChipAmt,
			   ptar.WinLossAmt,
			   ptar.CrtBy,
			   ptar.CrtTimestamp,
			   ptar.PlayType,
			   ptar.CustType,
			   ptar.CustRid,
			   ptar.CustCName,
			   ptar.CustNickName,
			   ptar.SMSStage,
			   'I' AS RecordState
			   FROM @vDataSet_SetPokerTranAgentRoll ptar
			   INNER JOIN dbo.PokerTran pt ON pt.RowID=ptar.PokerTranRID 
		--	   INNER JOIN #tempPokerTableLst tptl ON tptl.TableRID=pt.TableRID AND tptl.PokerDate=@pPokerShiftDate	AND pt.GameType='open_area'	 		
			   INNER JOIN dbo.PokerTran newpt ON newpt.TableRID=pt.TableRID AND newpt.PokerDate=DATEADD(DAY,1,@pPokerShiftDate) 
			   AND newpt.RecStatus='A' AND newpt.RecStage = 'OPEN'		
			   WHERE ptar.RowNum=@sLoopCount	
		 

		; WITH ctePokerCapitalLst AS (
			SELECT 0 AS RowID,
                   parc.PokerAgentRollRID,
                   @sPokerTranAgentRollRID AS PokerTranAgentRollRID,
                   parc.SeqNo,
                   @sNow  AS CrtTimestamp,
                   parc.RecType,
                   parc.LeaveAction,
                   parc.Amt,
                   parc.AmtType,
                   parc.IsAddCapital,
                   parc.RecStatus,
                   parc.UpdBy,
                   @sNow AS UpdDT,
                   parc.VoidBy,
                   parc.VoidDT 
			FROM dbo.PokerAgentRollCapital parc
		    INNER JOIN @vDataSet_SetPokerTranAgentRoll ptar ON ptar.RowID=parc.PokerTranAgentRollRID AND ptar.RowNum=@sLoopCount
		    WHERE parc.RecStatus='A'
		 )
		 INSERT INTO @vDataSet_SetPokerAgentRollCapital
		 (		    
		     RowID,
		     PokerAgentRollRID,
		     PokerTranAgentRollRID,
		     SeqNo,
		     CrtTimestamp,
		     RecType,
		     LeaveAction,
		     Amt,
		     AmtType,
		     IsAddCapital,
		     RecStatus,
		     UpdBy,
		     UpdDT,
		     VoidBy,
		     VoidDT,
		     RecordState
		 )
		 SELECT ctepcl.RowID,
                ctepcl.PokerAgentRollRID,
                ctepcl.PokerTranAgentRollRID,
                ctepcl.SeqNo,
                ctepcl.CrtTimestamp,
                ctepcl.RecType,
                ctepcl.LeaveAction,
                ctepcl.Amt,
                ctepcl.AmtType,
                ctepcl.IsAddCapital,
                ctepcl.RecStatus,
                ctepcl.UpdBy,
                ctepcl.UpdDT,
                ctepcl.VoidBy,
                ctepcl.VoidDT,
				'I' FROM ctePokerCapitalLst ctepcl


		SET @sLoopCount=@sLoopCount+1;
	END
			

			SELECT @sSetPokerTranAgentRoll= ( 

					SELECT d.RowID,
                           d.PokerAgentRollRID,
                           d.PokerTranRID,
                           d.AgentCodeIn,
                           d.SeatID,
                           d.SeatType,
                           d.RecStatus,
                           d.StartDT,
                           d.EndDT,
                           d.UpdBy,
                           d.UpdDT,
						   d.ChipAmt,
						   d.TableChipAmt,
						   d.WinLossAmt,
						   d.CrtBy,
						   d.CrtTimestamp,
						   d.PlayType,
						   d.CustType,
						   d.CustRid,
						   d.CustCName,
						   d.CustNickName,
						   d.SMSStage,
                           d.RecordState FROM @vDataSet_SetPokerTranAgentRoll AS d FOR XML RAW('Record'), ROOT('DataSet')
			 );
			 	

		
		
		EXEC spa.SetPokerTranAgentRoll @pXML = @sSetPokerTranAgentRoll,                 -- xml
			                               @pMainCompNo = @pMainCompNo,             -- int
			                               @pTestMode = 0,               -- int
			                               @pNonceToken = '',            -- varchar(64)
			                               @pErrCode = @pErrCode OUTPUT, -- int
			                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
										   
										   
										   
			SELECT @sSetPokerAgentRollCapital= ( 

					SELECT d.RowID,
                           d.PokerAgentRollRID,
                           d.PokerTranAgentRollRID,
                           d.SeqNo,
                           d.CrtTimestamp,
                           d.RecType,
                           d.LeaveAction,
                           d.Amt,
                           d.AmtType,
                           d.IsAddCapital,
                           d.RecStatus,
                           d.UpdBy,
                           d.UpdDT,
                           d.VoidBy,
                           d.VoidDT,
                           d.RecordState FROM @vDataSet_SetPokerAgentRollCapital AS d FOR XML RAW('Record'), ROOT('DataSet')
			 );		
	
		EXEC spa.SetPokerAgentRollCapital @pXML = @sSetPokerAgentRollCapital,                 -- xml
		                                  @pMainCompNo = @pMainCompNo,             -- int
		                                  @pTestMode = 0,               -- int
		                                  @pNonceToken = '',            -- varchar(64)
		                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		/*
		INSERT INTO dbo.PokerReserve
		(
		    RowID,
		    GameType,
		    PokerAgentRollRID,
		    AgentCodeIn,
		    CompNo,
		    PokerTranRID,
		    PokerDate,
		    ReservedDT,
		    ReservedCount,
		    RecStatus,
		    RecStage,
		    CrtTimestamp,
		    UpdBy,
		    UptDT,
		    CrtBy,
		    CageCodeIn
		)*/

		SELECT pr.RowID,
			pr.GameType,
			pr.PokerAgentRollRID,
			pr.AgentCodeIn,
			pr.CompNo,
			newpt.RowID AS PokerTranRID,
			newpt.PokerDate,
			pr.ReservedDT,
			pr.ReservedCount,
			pr.RecStatus,
			pr.RecStage,
			pr.CrtTimestamp,
			pr.UpdBy,
			pr.UpdDT,
			pr.CrtBy,
			pr.CageCodeIn,
			'U' AS RecordState
		INTO #tmpPokerReserve
		FROM @vDataSet_SetPokerTran ds 
		INNER JOIN dbo.PokerReserve AS pr ON ds.RowID = pr.PokerTranRID AND pr.RecStatus = 'A' AND pr.RecStage = 'WAITING'
		INNER JOIN dbo.PokerTran newpt ON newpt.TableRID=ds.TableRID AND newpt.PokerDate=DATEADD(DAY,1,@pPokerShiftDate) 
		WHERE ds.RecStage = 'FINISHED' 

		INSERT INTO #tmpPokerReserve
		(
		    RowID,
		    GameType,
		    PokerAgentRollRID,
		    AgentCodeIn,
		    CompNo,
		    PokerTranRID,
		    PokerDate,
		    ReservedDT,
		    ReservedCount,
		    RecStatus,
		    RecStage,
		    CrtTimestamp,
		    UpdBy,
		    UpdDT,
		    CrtBy,
		    CageCodeIn,
			RecordState
		)
		SELECT
			pr.RowID,
			pr.GameType,
			pr.PokerAgentRollRID,
			pr.AgentCodeIn,
			pr.CompNo,
			pr.PokerTranRID,
			pr.PokerDate,
			pr.ReservedDT,
			pr.ReservedCount,
			'T' AS RecStatus,
			pr.RecStage,
			pr.CrtTimestamp,
			pr.UpdBy,
			pr.UpdDT,
			pr.CrtBy,
			pr.CageCodeIn,
			'U' AS RecordState
		FROM @vDataSet_SetPokerTran ds 
		INNER JOIN dbo.PokerReserve AS pr ON ds.RowID = pr.PokerTranRID AND pr.RecStatus = 'A' AND pr.RecStage <> 'WAITING'
		WHERE ds.RecStage = 'FINISHED' 

		SELECT @sSetPokerReserveXML = (
			SELECT tpr.RowID,
				tpr.GameType,
				tpr.PokerAgentRollRID,
				tpr.AgentCodeIn,
				tpr.CompNo,
				tpr.PokerTranRID,
				tpr.PokerDate,
				tpr.ReservedDT,
				tpr.ReservedCount,
				tpr.RecStatus,
				tpr.RecStage,
				tpr.CrtTimestamp,
				tpr.UpdBy,
				tpr.UpdDT,
				tpr.CrtBy,
				tpr.CageCodeIn,
				tpr.RecordState
			FROM #tmpPokerReserve AS tpr
			FOR XML RAW('Record'), ROOT('DataSet')
		)

		EXEC spa.SetPokerReserve @pXML = @sSetPokerReserveXML,                 -- xml
		                         @pMainCompNo = @pMainCompNo,             -- int
		                         @pTestMode = 0,               -- int
		                         @pNonceToken = '',            -- varchar(64)
		                         @pErrCode = @pErrCode OUTPUT, -- int
		                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			
		/*
		SELECT * FROM @vDataSet_SetPokerAgentRollCapital
		SELECT * FROM @vDataSet_SetPokerTran
		SELECT * FROM @vDataSet_SetPokerTranAgentRoll*/

		 SELECT RowID FROM @rtn
	  			

        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        	IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
        END		
    END TRY
    BEGIN CATCH
		DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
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

	IF OBJECT_ID('tempdb..#tempPokerTableLst') IS NOT NULL
		DROP TABLE #tempPokerTableLst

END
















GO
