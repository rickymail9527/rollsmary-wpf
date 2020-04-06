SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--//============================================
--//Demo Remark
--//============================================
/*
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	exec [SUNERP].[spa].[SetTelebetTipsTransfer] 
  		 @PitYear='2019'
		,@PitMonth	='04'
		,@CurrCode	='CNY'
		,@Ratio	= 0.00 
		,@pTestMode= 0	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		,@pNonceToken=''
		,@pErrCode=''
		,@pErrMsg=''

	SELECT @pErrCode, @pErrMsg

	select * from RollsMary.dbo.eChipTran order by wCurDateTime desc
	select * from sunerp.dbo.TelebetTipsTransfer_Log order by CrtTimestamp desc

*/
CREATE PROCEDURE [spa].[SetTelebetTipsTransfer]
(
  	 @PitYear		VARCHAR(4)
	,@PitMonth		VARCHAR(2)
	,@CurrCode		VARCHAR(3)
	,@Ratio			NUMERIC(18,4)
	,@pTestMode		INT = 0	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    ,@pNonceToken	VARCHAR(64)
    ,@pErrCode		INT = 0 OUTPUT
    ,@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	--//============================================
	--//
	--//============================================	
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
    DECLARE @sBeginTranCount	INT = 0;
	DECLARE @sUpdDt				DATETIME2(7) = dbo.fnUTC8Now();
	DECLARE @tempPMainCageCodeIn VARCHAR(10);
	DECLARE @pJson NVARCHAR(MAX);
	DECLARE @pJson2 NVARCHAR(MAX);
	DECLARE @pMainCompNum	INT = 97;  --compNo:97 for system gen.
	DECLARE @pGetUUID VARCHAR(30) ;

	CREATE TABLE #sDataSet_TelebetGameHist
	(			
		RowID			BIGINT
		,CompNo			INT
		,CageCodeIn		VARCHAR(14)
		,CageDate		DATETIME2(7)
		,CageShift		VARCHAR(1)
		,CrtTimeStamp	DATETIME2(7)
		,AgentCodeIn	BIGINT
		,TranType		VARCHAR(2)
		,ActionType		VARCHAR(8)
		,StoreType		VARCHAR(7)
		,CapitalType	VARCHAR(1)
		,CurrCode		VARCHAR(3)
		,Ratio			NUMERIC(18, 4)
		,Amount			NUMERIC(18, 4)
		,AmountC		NUMERIC(18, 4)
		,AmountS		NUMERIC(18, 4)
		,AmountI		NUMERIC(18, 4)
		,AmountCI		NUMERIC(18, 4)
		,AmountMI		NUMERIC(18, 4)
		,SysStatus		VARCHAR(1)
		,Remark			VARCHAR(1)
		,UUID			VARCHAR(1)
		,UUIDChipB		VARCHAR(1)
		,UUIDMarker		VARCHAR(1)
		,UpdBy			BIGINT
		,AuthBy			BIGINT
		,UpdDt			DATETIME2(7)
		,RecordState	VARCHAR(1)
	)

	CREATE TABLE #sDataSet_TelebetTipsTransferLog
	(			
		RowID				BIGINT
		,eChipTran_wGuid	varchar(30)
		,action_PitYear		varchar(4)
		,action_PitMonth	varchar(2)
		,action_CurrCode	varchar(3)
		,action_Ratio		numeric(18, 4)
		,CrtTimestamp		datetime2(7)
		,RecordState		VARCHAR(1)
	)
	--//============================================
	--//
	--//============================================	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0
			, @pErrMsg = '';

	SET @tempPMainCageCodeIn = CONCAT(TRIM(STR(@pMainCompNum)),'00000001');

	--//============================================
	--//Get target data
	--//============================================	
	;WITH cteAdmissionID AS
	(
		SELECT ttd.AdmissionID 
		FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
		WHERE ttd.ActionType = 'TRANSFER_FUND_IN' AND
			ttd.TelbTranVer = 1 AND
			ttd.SysStatus = 'C'
		GROUP BY ttd.AdmissionID
	)
	, cteTelebetTran AS 
	(
		SELECT tt.AdmissionID, ebpta.wRatio --取得開數 Agent wRatio =0, 有B數單爲偷食
		FROM dbo.TelebetTran tt WITH(NOLOCK)
			INNER JOIN dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
			INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
			INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn			
	)
	, cteResultData AS
	(
		SELECT
			0 AS RowID
			,tgh.CompNo AS CompNo 
			,tgh.CageCodeIn AS CageCodeIn
			,@sUpdDt  AS CageDate --?'2019-07-10 00:00:00.000000'
			,'1' AS CageShift --?
			,@sUpdDt AS CrtTimestamp
			,ma.wAgentCodeIn  AS AgentCodeIn --ma.wAgentCodeIn AS AgentCodeIn 1000050325  AS AgentCodeIn
			,'CR' AS TranType --?
			,'CASH_OUT' AS ActionType --?
			,'CAPITAL' AS StoreType --?
			,'' AS CapitalType
			,tt.CurrCode AS CurrCode
			,ISNULL(cbp.wRatio, tt.Ratio) AS Ratio
			,SUM((-1 * (tgh.CashChipAmt + tgh.NNChipAmt)))  AS Amount--水錢
			,0 AS AmountC
			,0 AS AmountS 
			,0 AS AmountI
			,0 AS AmountCI 
			,0 AS AmountMI
			,'O' AS SysStatus 
			,'' AS Remark
			,'' AS UUID 
			,'' AS UUIDChipB 
			,'' AS UUIDMarker 
			,1000000000 AS UpdBy
			,0 AS AuthBy
			,@sUpdDt AS UpdDT
			,'I' AS RecordState 
		FROM SUNERP.dbo.TelebetGameHist tgh
			INNER JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID 
			INNER JOIN RollsMary.dbo.mCage mcg ON mcg.wCompNo = tgh.CompNo AND mcg.wCageCodeIn = tgh.CageCodeIn
			INNER JOIN Rollsmary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = tt.AgentCodeIn
			INNER JOIN Rollsmary.dbo.mCustomer mc WITH(NOLOCK)  ON mc.RowID = tt.CustomerRID
			LEFT JOIN cteAdmissionID ctfi ON ctfi.AdmissionID = tgh.AdmissionID
			LEFT JOIN Rollsmary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = tgh.UpdBy
			LEFT JOIN cteTelebetTran cbp  ON cbp.AdmissionID = tt.AdmissionID
		WHERE  tgh.TranTypeCd = 'PT'
			AND tgh.PitYear = @PitYear
			AND tgh.PitMonth = @PitMonth
			AND tt.CurrCode = @CurrCode
			AND ISNULL(cbp.wRatio, tt.Ratio) = @Ratio
			--AND tgh.CompNo = @pMainCompNum
		Group by
			tgh.CompNo
			,tgh.CageCodeIn
			,ma.wAgentCodeIn
			,tt.CurrCode
			,ISNULL(cbp.wRatio, tt.Ratio)
	)
	INSERT INTO 
		#sDataSet_TelebetGameHist
	SELECT *
	FROM cteResultData Table_A
	ORDER By Table_A.compNo, Table_A.AgentCodeIn



	--//============================================
	--//
	--//============================================	
	BEGIN TRY
		--//============================================
		--//Check [SUNERP].[dbo].[TelebetGameHist] - (#sDataSet_TelebetGameHist) Target Data count
		--//============================================	
		IF (SELECT COUNT(1) FROM #sDataSet_TelebetGameHist) = 0
			BEGIN
				SET @pErrCode = 001
				SET @pErrMsg = N'No Record'
				SELECT @pErrCode, @pErrMsg
				Return;
			END

			--//============================================
			--//insert - TelebetTips record
			--//============================================	
			SET @pJson = (SELECT *
						  FROM #sDataSet_TelebetGameHist
						 FOR JSON AUTO)
						
			-- Try to make the transaction scope as small as possible to reduce locking
			IF @sBeginTranCount = 0 
				BEGIN
        			BEGIN TRAN
				END
		
				---------------------
				------For Debug view data only						
				--SELECT  
				--	@pJson
				--SELECT *
				--		  FROM #sDataSet_TelebetGameHist
				---------------------		

				exec [spa].[SetTelebetTipsTransfer_PART2] 
													@pJson
													, @pMainCompNo= @pMainCompNum --10
													, @pMainCageCodeIn= @tempPMainCageCodeIn -- '1000000001'
													, @pMainCounter='1'
													, @pNonceToken=NULL
													, @pUpdBy=1000000000
													, @pAuthBy=0
													, @pTryRun='N'
													,@pErrCode=@pErrCode  OUTPUT
													,@pErrMsg=@pErrMsg  OUTPUT
													,@pUUID=@pGetUUID  OUTPUT
									

			--//============================================
			--//insert - TelebetTipsTransfer_Log
			--//============================================	
							
			INSERT INTO 
				#sDataSet_TelebetTipsTransferLog
			SELECT 
				RowID = 0
				,eChipTran_wGuid	=@pGetUUID
				,action_PitYear		=@PitYear
				,action_PitMonth	=@PitMonth
				,action_CurrCode	=@CurrCode
				,action_Ratio		=@Ratio
				,CrtTimestamp		=@sUpdDt
				,RecordState		= 'I'

			SET @pJson2 = (SELECT *
						  FROM #sDataSet_TelebetTipsTransferLog
						  FOR JSON AUTO)	

			-----------------------
			----For Debug view data only						
			--SELECT  
			--	@pJson
			-----------------------	
			exec [SUNERP].[spa].[SetTelebetTipsTransfer_Log] 
													@pJson2
													, 'I'
													, @pMainCompNum --10
													,NULL
													, 0
													, ''
													,0;										
				
			--//============================================
			--//
			--//============================================	
			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END
		--//============================================
		--//
		--//============================================	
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
  		EXEC spa.WriteErrorLog @pMainCompNum, @pMainCompNum, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

END
GO
