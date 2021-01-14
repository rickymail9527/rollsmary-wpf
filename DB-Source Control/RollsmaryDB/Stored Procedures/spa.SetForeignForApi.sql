SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetForeignForApi] (
/*
	由SetForeignTour call入黎
*/
    @pRtnCode 					INT = 0 OUTPUT,
	@pErrMessage				NVARCHAR(MAX) = '' OUTPUT,
    @pSessionInfo				NVARCHAR(255) = '',
	@pMainCompNo				INT,
    @pUserLineGrp nvarchar(10),
	@pXMLForeignTranDtl			XML, -- vwForeignTranDtl
    @pXMLForeignTranAgentLst	XML, -- List<vwForeignTranAgent>    
	@pXMLForeignTranDtlInOut	XML -- List<vwForeignTranDtlInOut>    
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

    SELECT @pRtnCode = -1, @pErrMessage = 'INIT';

    DECLARE 
    	@sDocHandleForeignTranDtl		INT,
        @sDocHandleForeignTranAgent		INT,		
		@sDocHandleForeignTranDtlInOut	INT		

	DECLARE
	        @sThisTableName			VARCHAR(50) = 'eForeignTranDtl',
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@pNonceToken			VARCHAR(64),
			@pErrCode				INT = 0,
			@pErrMsg				NVARCHAR(200)

    BEGIN TRY
	    EXEC sp_xml_preparedocument @sDocHandleForeignTranDtl OUTPUT, @pXMLForeignTranDtl
		EXEC sp_xml_preparedocument @sDocHandleForeignTranAgent OUTPUT, @pXMLForeignTranAgentLst
		EXEC sp_xml_preparedocument @sDocHandleForeignTranDtlInOut OUTPUT, @pXMLForeignTranDtlInOut
    
		SELECT
			*
		INTO
			#sForeignTranDtl
		FROM OPENXML (@sDocHandleForeignTranDtl, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wForeignTranRID BIGINT, wSeqNo INT, wCompNo INT, wCageCodeIn varchar(14), wCurDateTime DATETIME2, wDate DATETIME2, wShift NVARCHAR(1), 
			wGunterID NVARCHAR(30), wPeriodCodeIn varchar(14), wGameSite varchar(30),wGameSiteTax NUMERIC(18, 4), wAgentCodeIn varchar(14),  wRollTranNo varchar(14),  wCommType VARCHAR(5),
			wCommRate NUMERIC(18, 4), wTableName NVARCHAR(50), wPlayType VARCHAR(10),wRemark NVARCHAR(1000), wStatusPlace VARCHAR(5), wStatusForeign VARCHAR(5), wStatusSMS VARCHAR(5),
			wCapital NUMERIC(18, 4), wCapitalThisGame NUMERIC(18, 4), wCapitalTemp NUMERIC(18, 4), wCapitalTempSMS NUMERIC(18, 4), wCapitalCurrCode varchar(3), wCapitalFxRate NUMERIC(12,6), wCustAmount NUMERIC(18, 4), 
			wCustCurrCode varchar(3), wCustFxRate NUMERIC(12,6),wSettleCurrCode varchar(3) ,wAmount NUMERIC(18, 4), wRolling NUMERIC(18, 4), wWinLoss NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2,
			wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30),  wUpdCName NVARCHAR(30), 
			wUpdEName NVARCHAR(40), wCustomerRID BIGINT, wttlRolling NUMERIC(18, 4), wttlWinLose NUMERIC(18, 4), wttlCapital NUMERIC(18, 4), wRefNo varchar(20), wHRowID BIGINT,
			wCustCName NVARCHAR(30), wGameSiteName NVARCHAR(50), wIntroducerAgentCName NVARCHAR(30),wNewGameSite VARCHAR(50), wStartBy BIGINT, wEndBy BIGINT, wSendAgentSMS VARCHAR(1),
			wSPIOURefNo varchar(15), wOpenBalance NUMERIC(18, 4), wOpenBalanceRemark NVARCHAR(500),            
			wGunterLogin NVARCHAR(30), wGunterPassword NVARCHAR(30), wExternalAgentCodeName NVARCHAR(100),
			wFollowStaff NVARCHAR(100), wFollowStaffTel NVARCHAR(100), wCapitalFxRateDiv NUMERIC(12,6), wCustFxRateDiv NUMERIC(12,6), wCapitalTempRemark NVARCHAR(100), wMainDailySeqNo int,
			wCustToCompFxRate NUMERIC(12,6), wCustToCompFxRateDiv NUMERIC(12,6),
			wCapitalToCompFxRate NUMERIC(12,6), wCapitalToCompFxRateDiv NUMERIC(12,6),
			wCompCommRate NUMERIC(18, 4), wCompDrinkRate NUMERIC(18, 4), wCompDiscountRebateRate NUMERIC(18, 4),
			wOnTableCapitalAmt NUMERIC(18, 4),
			wIsAdminMode VARCHAR(10),
			wForeignType NVARCHAR(2),wForeignTourNo NVARCHAR(20),
			wCurrCode varchar(3),wCountryCode NVARCHAR(50),wGameSiteCode VARCHAR(30),
			wAddCustType VARCHAR(1),
			wCapitalType NVARCHAR(15),
			wDrinkRate NUMERIC(18, 4),wDiscountRebateRate NUMERIC(18, 4), wCreditDay NUMERIC(18, 4),wExpense NUMERIC(18, 4),wCashOut NUMERIC(18, 4), wAirTicketRebate NUMERIC(18, 4),
			wCustExtID NVARCHAR(20),wCustExtName NVARCHAR(50),
			wInDateTime DATETIME2(7), wOutDateTime DATETIME2(7), wAuthBy BIGINT,wPoint NUMERIC(18, 4), wCreditExpireDate DATETIME2, wQuickRepayDay INT, 
				wQuickRepayExpireDate DATETIME2, wQuickRepayCommRebateRate NUMERIC, wForeignCashRollQuickRepayRebateRate NUMERIC
		)
        
		SELECT
			*
		INTO
			#sForeignTranAgent
		FROM OPENXML (@sDocHandleForeignTranAgent, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wForeignTranRID BIGINT, wAgentCodeIn varchar(14), wParticipantName NVARCHAR(40), wParticipantType NVARCHAR(15), 
			wRatio NUMERIC(18, 4), wCommRate NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2, wCName NVARCHAR(50), RecordState VARCHAR(1)
		)        

		SELECT
			*
		INTO
			#sForeignTranDtlInOut
		FROM OPENXML (@sDocHandleForeignTranDtlInOut, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wForeignTranDtlRID BIGINT, wCurDateTime DATETIME2,wInOutType NVARCHAR(5),wAmount NUMERIC(18,4),
		wCustFxRate NUMERIC(12,6),wCustFxRateDiv NUMERIC(12,6),wCustToCompFxRate NUMERIC(12,6), wCustToForeignSiteFxRate NUMERIC(12,6),
		wCustomerRID BIGINT,wCustName NVARCHAR(50),wCustExtID NVARCHAR(25),wCustExtName NVARCHAR(50),wForeignTourNo NVARCHAR(20),
		wCustToCompFxRateDiv NUMERIC(12,6), wCustToForeignSiteFxRateDiv NUMERIC(12,6),
		wRemark NVARCHAR(500), wUpdBy BIGINT, wUpdDt DATETIME2, wCName NVARCHAR(50), wExpType NVARCHAR(5), wRecordState int
		)	
    
   	DECLARE
    	@sForeignTranRID					BIGINT,
       	@sForeignTranDtlRID					BIGINT,
        @sForeignTranDtlSeqNo				INT,
        @sForeignTranRollTranNo				VARCHAR(14),
        @sForeignTranUpdDt					DATETIME2,
        @sForeignTranUpdBy					BIGINT,
        @sForeignCompCommRate				NUMERIC(18, 4),
		@sForeignCompDrinkRate				NUMERIC(18, 4),		
		@sForeignCompDiscountRebateRate		NUMERIC(18, 4),	
        @sForeignSite						NVARCHAR(50),
        @sForeignSiteTax					NUMERIC(18, 4),
        @sForeignTranRefNo 					varchar(20) = '',
        @sForeignTranSPIOURefNo 			varchar(15) = '',
        @sDtlStatusForeign					VARCHAR(5) = '',
        @sDtlStatusPlace					VARCHAR(5) = '',
        @sDtlIsAdminMode					VARCHAR(10) = 'N',
        @sIsMainCompInvolve					INT = 0,
        
        @sGameSiteExists					varchar(30) = '',
        @sGameSiteActive					VARCHAR(1) = 'Y',
        @sGameSiteCode						varchar(30),
        @sGameSiteSeqNo						INT,
        @sGameSiteTaxExists					INT = 0,

		@sCurrentDateTime					DATETIME2,
		@sCurrentAccountDate				DATETIME, -- used by eForeignTran and eForeignTranDtl wDate column
		@sCurrentAccountShift				VARCHAR(1),
		@sTranCompNo						INT,
		@sForeignType						VARCHAR(2),
		@sForeignTourNo						VARCHAR(20),
		@sCapital							NUMERIC(18, 4),
		@sForeignTourGuide					BIGINT,
		@sAddCustType						VARCHAR(1),
		@sForeignDtlRemark					NVARCHAR(1000),
		@sCapitalType						VARCHAR(15),
		@sCustomerRID						BIGINT,
		@sCustCName							NVARCHAR(20),
		@sCustExtID							NVARCHAR(20),
		@sCustExtName						NVARCHAR(50),
		@sTourType							VARCHAR(10),
		@sXMLStr							NVARCHAR(MAX)	-- For Update Record


	Create Table #tempForeignTourDtl(
		RowID				BIGINT,	
		wForeignTranRID		bigint,
		wForeignTourRID		bigint,
		wCapitalType		VARCHAR(15),
		wCapitalAmt			numeric(18,4) default 0,
		wCustomerRid		bigint,
		wCustName			NVARCHAR(30),
		wCustExtID			NVARCHAR(20),
		wCustExtName		NVARCHAR(30),
		wForeignTranRefNo	VARCHAR(20),
		wGameSiteCode		VARCHAR(30),
		wForeignTourNo		VARCHAR(20),
		wTourType			VARCHAR(10)	,
	)


	Create Table #tmpDeletedForeignTranDtlInOut(
		RowID BIGINT,
		wForeignTranDtlRID BIGINT, 
		wRecordState INT
	)

	
	SELECT @sCustCName = wCustCName,@sAddCustType = wAddCustType,@sCapital = wCapital,@sForeignDtlRemark = wRemark, @sForeignTranUpdBy = wUpdBy, 
           @sForeignTranUpdDt = wUpdDt,@sCapitalType = wCapitalType FROM #sForeignTranDtl
		    
	SELECT @sForeignTourNo = wForeignTourNo,@sForeignTranRID = wForeignTranRID,@sCustExtID = wCustExtID,@sCustExtName = wCustExtName FROM #sForeignTranDtl

	--To Get the tour leader Guide (wAgentcodeIn)
	SELECT @sForeignTourGuide = wAgentCodeIn,@sTourType = wTourType FROM mForeignTour WHERE wForeignTourNo = @sForeignTourNo
	SELECT @sCustomerRID = wCustomerRID ,@sForeignTranRefNo = wRefNo FROM #sForeignTranDtl

	SELECT @sForeignTranDtlSeqNo = wSeqNo,@sDtlStatusForeign = wStatusForeign,@sDtlStatusPlace = wStatusPlace FROM #sForeignTranDtl    



	INSERT INTO #tmpDeletedForeignTranDtlInOut(RowID,wForeignTranDtlRID,wRecordState)
	SELECT RowID,wForeignTranDtlRID,wRecordState FROM #sForeignTranDtlInOut WHERE wRecordState = 2

	DECLARE @sRtnForeignTranRefNo BIGINT
    DECLARE @sUpdBy BIGINT;
    SELECT @sUpdBy = wUpdBy FROM #sForeignTranDtl;

	----------------------------------------------------------------------------------------------------------------------------------------------	
	--To check the tour has added customer or not
	 IF (@sAddCustType = 'Y') 
	 BEGIN
		DECLARE @TourCustCount INT
		SET @TourCustCount = (SELECT count(*) FROM mForeignTourDtl mDtl
					INNER JOIN mForeignTour m ON m.RowId =  mDtl.wForeignTourRID
					LEFT JOIN mCustomer mc ON mDtl.wCustomerRid = mc.rowId  
					WHERE m.wForeignTourNo = @sForeignTourNo and mDtl.wStatus = 'O')
		
			IF (@TourCustCount = 0)
			BEGIN
				 SET @pErrMessage = 'NOCUSTEXIST';
				 GOTO NO_CUST_EXIST_LABEL
			END	
	 END
	
	---------------------------------------------------------------------------------------------------------------------------------------------------
	--to Check the new added customer or new changed customer takes part in the tour or not

	 IF (@sAddCustType = 'N') 
	 BEGIN
		DECLARE @CustCount INT
		SET @CustCount = (SELECT Count(*) FROM mForeignTourDtl mDtl 
										  left join mForeignTour m on m.RowId =  mDtl.wForeignTourRID
										  left join mCustomer mc on mDtl.wCustomerRid = mc.rowId  
										  WHERE m.wForeignTourNo = @sForeignTourNo  and 
										    ((isnull(@sCustomerRID,0) != 0 and mDtl.wCustomerRid = @sCustomerRID) or (isnull(@sCustExtID,'') != '' and mDtl.wCustExtID = @sCustExtID)) and mDtl.wStatus = 'O')


		IF (@CustCount = 0 and (@sCustomerRID != 0 or @sCustExtID != ''))
		BEGIN
			DECLARE @ForeignTourRID bigint
			SET @ForeignTourRID = (SELECT rowID FROM mForeignTour WHERE wForeignTourNo = @sForeignTourNo)
			--select * from mForeignTourDtl
			INSERT INTO mForeignTourDtl(wForeignTourRID, wCustomerRid, wCapitalType, wCapitalAmt, wRemark, wUpdBy, wUpdDt, wStatus,wCustExtID,wCustExtName)
			VALUES(@ForeignTourRID, @sCustomerRID, @sCapitalType, @sCapital, @sForeignDtlRemark, @sForeignTranUpdBy, @sForeignTranUpdDt,'O',@sCustExtID,@sCustExtName)
		END
	END
	---------------------------------------------------------------------------------------------------------------------------------------------------
	
   	-----------------------------------------------------------------------------------------------------------------------------------------------	
	--to Create a List which contain the tour customer information
	if ((isnull(@sForeignTranRID,'') = '' ) or (@sForeignTranRID = 0))
	BEGIN
		if (@sAddCustType = 'Y') --'Y' For add the whole foreign customer in the tour list in once time process
		BEGIN
			--- Auto Add Whole Tour Customer Opening Detail
  			INSERT INTO #tempForeignTourDtl(RowId, wForeignTranRID, wForeignTourRID, wCapitalType, wCapitalAmt, wForeignTranRefNo,
										    wCustomerRid, wCustName, wGameSiteCode, wForeignTourNo,wTourType,wCustExtID,wCustExtName)
			SELECT mDtl.RowId, 0, mDtl.wForeignTourRID, mDtl.wCapitalType, mDtl.wCapitalAmt, '',
				   mDtl.wCustomerRid, mc.wCustCName,
				   m.wGameSite, m.wForeignTourNo,m.wTourType,mDtl.wCustExtID,mDtl.wCustExtName
					FROM mForeignTourDtl mDtl
					inner join mForeignTour m ON m.RowId =  mDtl.wForeignTourRID
					left join mCustomer mc ON mDtl.wCustomerRid = mc.rowId  
					WHERE m.wForeignTourNo = @sForeignTourNo and mDtl.wStatus = 'O'		
					
	    END
		ELSE if (@sAddCustType = 'N') --'N' For add an individual customer
		BEGIN		
			INSERT INTO #tempForeignTourDtl(RowId, wForeignTranRID, wForeignTourRID, wCapitalType, wCapitalAmt, wForeignTranRefNo,
										    wCustomerRid, wCustName, wGameSiteCode, wForeignTourNo,wTourType,wCustExtID,wCustExtName)
			SELECT mDtl.RowId, 0, mDtl.wForeignTourRID, @sCapitalType, @sCapital, '',
				   mc.RowID,mc.wCustCName,
				   m.wGameSite, m.wForeignTourNo,m.wTourType,mDtl.wCustExtID,mDtl.wCustExtName 
					FROM mForeignTourDtl mDtl
					left join mForeignTour m on m.RowId =  mDtl.wForeignTourRID
					left join mCustomer mc on mDtl.wCustomerRid = mc.rowId
					WHERE m.wForeignTourNo = @sForeignTourNo  and 
					 ((isnull(@sCustomerRID,0) != 0 and mDtl.wCustomerRid = @sCustomerRID) or (isnull(@sCustExtID,'') != '' and mDtl.wCustExtID = @sCustExtID)) and mDtl.wStatus = 'O'
				 
		END

	--select * from #tempForeignTourDtl ;return;
		----------------------------------------------------------------------------------------------------
		DECLARE @cuRowId BIGINT, @cuForeignTourRID BIGINT, @cuForeignTranRID BIGINT,@cuCustomerRid BIGINT
		DECLARE @cuwCapitalAmt NUMERIC(18,4),@cuGameSiteCode VARCHAR(30),@cuwForeignTourNo VARCHAR(20)
		
		DECLARE cuForeignTour CURSOR local static read_only		
		FOR 
			SELECT RowId 
				FROM #tempForeignTourDtl 
				WHERE wForeignTourNo = @sForeignTourNo  ORDER BY RowId
								
		OPEN cuForeignTour
		FETCH NEXT FROM cuForeignTour INTO @cuRowId 
		WHILE (@@FETCH_STATUS = 0)
		BEGIN			
			declare @sTmpRtnForeignTranRefNo varchar(15) = ''
			exec dbo.spaGetAutoGenRefNo -1, @sTranCompNo, 'F_TRAN', @sTmpRtnForeignTranRefNo output;

			update #tempForeignTourDtl set wForeignTranRefNo = @sTmpRtnForeignTranRefNo where rowId = @cuRowId

			FETCH NEXT FROM cuForeignTour INTO @cuRowId 
		END
		CLOSE cuForeignTour
		DEALLOCATE cuForeignTour

	END
	ELSE
	BEGIN	
		-- Set @sCapital = (select wCapital from #sForeignTranDtl)

		insert into #tempForeignTourDtl(RowId, wForeignTranRID, wForeignTourRID, wCapitalType, wCapitalAmt, wForeignTranRefNo,
					                     wCustomerRid, wCustName, wGameSiteCode, wForeignTourNo,wTourType,wCustExtID,wCustExtName)
		select mDtl.RowID, mDtl.wForeignTranRID, m.RowID, mDtl.wCapitalType, mDtl.wCapital, mDtl.wRefNo,
			   mDtl.wCustomerRid, mc.wCustCName,
			   m.wGameSite, m.wForeignTourNo,m.wTourType,mDtl.wCustExtID,mDtl.wCustExtName 
			from #sForeignTranDtl mDtl
			inner join mForeignTour m on m.wForeignTourNo = mDtl.wForeignTourNo
			left join mCustomer mc on mDtl.wCustomerRid = mc.rowId  
			where mDtl.wForeignTourNo = @sForeignTourNo and 
			 ((isnull(@sCustomerRID,0) != 0 and mDtl.wCustomerRid = @sCustomerRID) or (isnull(@sCustExtID,'') != '' and mDtl.wCustExtID = @sCustExtID))
			
	END
	-------------------------------------------------------------------------------------------------------------------------------------------------


--/*
    SELECT @sForeignTranRollTranNo = MAX(wRollTranNo), @sTranCompNo = MAX(wCompNo), @sForeignCompCommRate = MAX(wCompCommRate),
			@sForeignCompDrinkRate = MAX(wCompDrinkRate), @sForeignCompDiscountRebateRate= MAX(wCompDiscountRebateRate) FROM #sForeignTranDtl;   

 --*/
	-------------------------------------------------------------------------------------------------------------------------------------	
    SET @sCurrentDateTime = GETDATE();
	SELECT @sCurrentAccountDate=wDate, @sCurrentAccountShift=wShift from eCompShift Where wCompNo = @sTranCompNo And wComplete = 0
	-------------------------------------------------------------------------------------------------------------------------------------

   

   --/*         
    -- If wStatusForeign = 2, save wUpdBy to wStartBy, if =5, save to wEndBy
    UPDATE
        #sForeignTranDtl
    SET
        wStartBy = CASE WHEN wStatusForeign = '2' THEN wUpdBy ELSE wStartBy END,
        wEndBy = CASE WHEN wStatusForeign = '6' THEN wUpdBy ELSE wEndBy END
    -- END wStartBy, wEndBy

    -- IF THERE IS wStatusForeign Changes ---
    UPDATE
        tmp
    SET
        -- 已結算就唔轉PlaceStatus
        tmp.wStatusPlace = CASE WHEN tmp.wStatusForeign = '11' THEN 2 ELSE 1 END
	FROM 
        eForeignTranDtl otd
    INNER JOIN
    	#sForeignTranDtl tmp ON otd.RowID = tmp.RowID
    WHERE
        otd.wStatusForeign != tmp.wStatusForeign
    OR
        (otd.wStatusForeign = '5' AND tmp.wCapital != ISNULL(tmp.wCapitalTemp + tmp.wCapital, tmp.wCapital))
    -- END If THERE IS wStatusForeign Changes 

	-----------------------------------------------------------------------------------------------------------------------------------

	UPDATE
        tmp
    SET
        wStatusPlace = '2',
        wStatusForeign = CASE wStatusForeign 
                			WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
                            WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
                            WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
                			ELSE wStatusForeign END,
        wCapital = CASE WHEN wStatusForeign = '5' THEN wCapital + wCapitalTemp ELSE wCapital END,
        wCapitalTempSMS = CASE WHEN wStatusForeign = '5' THEN wCapitalTemp ELSE 0 END,
        wRemark = CASE WHEN wStatusForeign = '5' THEN ISNULL(wRemark + CHAR(13), '') + N'加彩' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, 2, 2) AS VARCHAR(30)) + N'萬, ' + wCapitalTempRemark ELSE wRemark END
	FROM 
		#sForeignTranDtl tmp 
		WHERE
        --@sIsMainCompInvolve = 0 OR c.wCompNo IS NULL
		tmp.wForeignTranRID = (select top 1 wForeignTranRID from #sForeignTranDtl)
			 
			   
	-- 加完彩清番個數佢
	UPDATE
        tmp
    SET 
        wCapitalTemp = 0
	FROM 
		#sForeignTranDtl tmp 
	LEFT JOIN
		mCompany c ON tmp.wGameSite = c.wCompNo
    WHERE
        c.wCompNo IS NULL 
    -- END NOT suncity cage 外場 OR 沒有太股佔成 ------------------------------------------------------------------

	SELECT TOP 1 
		eftdr.RowID ,
		eftdr.wForeignTranDtlRID ,
		eftdr.wCapitalType ,
		eftdr.wCapital ,
		eftdr.wRolling ,
		eftdr.wCommRate ,
		eftdr.wUpdBy ,
		eftdr.wUpdDt,
		'U' AS RecordState
	INTO #sForeignTranDtlRoll
	FROM dbo.eForeignTranDtlRoll eftdr
	INNER JOIN #sForeignTranDtl sftd
		ON sftd.RowID = eftdr.wForeignTranDtlRID

	UPDATE sftdr
	SET 
		sftdr.wCapital = sftd.wCapital,
		sftdr.wRolling = sftd.wRolling
	FROM #sForeignTranDtlRoll sftdr
	INNER JOIN #sForeignTranDtl sftd
		ON sftd.RowID = sftdr.wForeignTranDtlRID
            
   	SELECT 
       	@sForeignSite = CASE WHEN ISNULL(wNewGameSite, '') = '' THEN wGameSiteName ELSE wNewGameSite END,
        @sForeignTranDtlSeqNo = wSeqNo,
        @sForeignSiteTax = wGameSiteTax, 
        @sForeignTranUpdBy = wUpdBy, 
        @sForeignTranUpdDt = wUpdDt,
        @sForeignTranRID = wForeignTranRID,
        @sDtlStatusForeign = wStatusForeign,
        @sDtlStatusPlace = wStatusPlace,
        @sDtlIsAdminMode = wIsAdminMode,
		@sForeignType = 'FT',
		@sForeignTourNo = wForeignTourNo
    FROM 
      	#sForeignTranDtl    

   --SELECT * from #sForeignTranDtl;

--select * from #tempForeignTourDtl; return; 
    -- INSERT INTO TABLE
    BEGIN TRAN tranForeignTranDtl
    	-- Check mLookup for GameSite & Tax --------------------------------------------------------------------------
        IF ISNULL(@sForeignSite, '') != '' BEGIN
	        SELECT @sGameSiteExists = COUNT(*), @sGameSiteActive = MAX(wActive) FROM mLookUp WHERE wType = 'F_GAMESITE' AND wTitle = @sForeignSite AND wUserLineGrp = @pUserLineGrp
        
    	    IF ISNULL(@sGameSiteExists, 0) = 0 BEGIN
        		SELECT 
                	@sGameSiteCode = RIGHT('00000'+ CONVERT(VARCHAR(5), MAX(CAST(wCode AS INT))+1), 5), 
                    @sGameSiteSeqNo = MAX(wSeqNo) + 1 
                FROM mLookUp WHERE wType = 'F_GAMESITE' AND wUserLineGrp = @pUserLineGrp

        		INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp)
	            VALUES ('F_GAMESITE', @sGameSiteCode, @sGameSiteSeqNo, @sForeignSite, N'海外地點', 'Y', 0, @sCurrentDateTime, @pUserLineGrp)

    	        UPDATE #sForeignTranDtl SET wGameSite = @sGameSiteCode
        	END
	        ELSE BEGIN
    	    	IF (@sGameSiteActive != 'Y') BEGIN
	    	    	UPDATE
    	    	    	mLookUp
        	    	SET
            			wActive = 'Y'
		        	WHERE
    		        	wType = 'F_GAMESITE' AND wTitle = @sForeignSite AND wUserLineGrp = @pUserLineGrp
        	    END
            
            	SELECT @sGameSiteCode = wCode FROM mLookup WHERE wType = 'F_GAMESITE' AND wTitle = @sForeignSite AND wUserLineGrp = @pUserLineGrp
        	
            	UPDATE #sForeignTranDtl SET wGameSite = @sGameSiteCode
        	END
        END
        ELSE BEGIN
        	SELECT @sForeignSite = wTitle, @sGameSiteCode = wCode FROM mLookUp lu INNER JOIN #sForeignTranDtl tmp ON lu.wType = 'F_GAMESITE' AND lu.wCode = tmp.wGameSiteName AND lu.wUserLineGrp = @pUserLineGrp
        END
        
		SELECT @sGameSiteTAXExists = COUNT(*) FROM mLookUp WHERE wType = 'FOREIGNSITETAX' AND wCode = @sGameSiteCode AND wUserLineGrp = @pUserLineGrp
        IF @sGameSiteTAXExists = 0 BEGIN
        	INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp)
            VALUES ('FOREIGNSITETAX', @sGameSiteCode, ISNULL(@sGameSiteSeqNo, 1), @sForeignSiteTax, N'海外地點稅率', 'Y', 0, @sCurrentDateTime, @pUserLineGrp)
        END
        ELSE BEGIN
        	UPDATE
   	        	mLookUp
       	    SET
           		wTitle = @sForeignSiteTax
        	WHERE
   	        	wType = 'FOREIGNSITETAX' AND wCode = @sGameSiteCode AND wUserLineGrp = @pUserLineGrp
        END
        -- END Check mLookup for GameSite & Tax ----------------------------------------------------------------------

		-- eForeignTran, suppose only 1 row data for each call -------------------------------------------------
        IF (SELECT COUNT(*) FROM #sForeignTranDtl WHERE wForeignTranRID = 0) > 0 BEGIN
								
			SET @sXMLStr = '';
			SET @sXMLStr = (SELECT
				wCompNo = f.wCompNo,
				wCageCodeIn = f.wCageCodeIn,
				wCurDateTime = @sCurrentDateTime,
				wDate = @sCurrentAccountDate,
				wShift = @sCurrentAccountShift,
				wPeriodCodeIn = f.wPeriodCodeIn,
				wAgentCodeIn = f.wAgentCodeIn,
				wStatus = CASE WHEN f.wStatusForeign = '1' THEN '1' ELSE '2' END,
				wStatusSMS = 'O',
				wCapital = ftd.wCapitalAmt,
				wRolling = 0,
				wWinLoss = 0,
				wUpdBy = @sUpdBy,
				wUpdDt = @sCurrentDateTime,
				wRefNo = ftd.wForeignTranRefNo,
				wStartDate = f.wDate,
				--wEndDate,
				wLastSeqNo = 1,
				wForeignType = f.wForeignType,
				wForeignTourNo = @sForeignTourNo,
				wCurrCode = f.wCurrCode,
				wGameSiteCode = ftd.wGameSiteCode,
				wCustomerRID = ftd.wCustomerRID,
				wCustCName = ftd.wCustName,
				wCustExtID = ftd.wCustExtID,
				wCustExtName = ftd.wCustExtName,
				wCompCommRate = f.wCompCommRate,
				wCompDrinkRate = f.wCompDrinkRate,
				wCompDiscountRebateRate = f.wCompDiscountRebateRate
			FROM
			#sForeignTranDtl f 
			INNER JOIN #tempForeignTourDtl ftd
				ON ftd.wForeignTourNo = f.wForeignTourNo
			ORDER BY ftd.rowID
			FOR XML RAW('Record'), ROOT('DataSet'))
            
			IF	ISNULL(@sXMLStr,'') != ''
			BEGIN
				--------------------EXEC INSERT ForeignTran --------------------------
				EXEC spa.SetForeignTran @sXMLStr, 'I', @pMainCompNo, @pNonceToken, 'N',@sRowID output,@pErrCode output,@pErrMsg output;     
		
				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE ForeignTran ERROR', 16, 1);
				END
			END

			UPDATE t SET t.wForeignTranRID = e.RowID  FROM #tempForeignTourDtl t
			INNER JOIN eForeignTran e on e.wRefNo = t.wForeignTranRefNo 
            
			SET @sForeignTranRID = @sRowID
        END
--*/

 SELECT @pRtnCode = -1, @pErrMessage = 'B';
--/*

        SELECT TOP 1 @sForeignTranDtlRID = RowID FROM #sForeignTranDtl
		IF ISNULL(@sForeignTranDtlRID, 0) = 0 
		BEGIN -- 新增ForeignTranDtl
        	SELECT @sForeignTranDtlSeqNo = MAX(wSeqNo) FROM eForeignTranDtl WHERE RowID = @sForeignTranDtlRID
			SET @sForeignTranDtlSeqNo = ISNULL(@sForeignTranDtlSeqNo, 0)

        	
			SELECT ROW_NUMBER() OVER(ORDER BY wSeqNo),
				f.wDrinkRate, f.wDiscountRebateRate, f.wCreditDay, f.wExpense, f.wCashOut, f.wAirTicketRebate, f.wInDateTime, f.wOutDateTime, f.wAuthBy,f.wPoint
	        FROM 
    	    	#sForeignTranDtl f
    		INNER JOIN  #tempForeignTourDtl ftd ON ftd.wForeignTourNo = f.wForeignTourNo
			SET @sForeignTranDtlRID = (SELECT TOP 1 rowId FROM eForeignTranDtl ORDER BY wCurDateTime DESC)


			SET @sXMLStr = '';
			SET @sXMLStr = (SELECT
				wForeignTranRID = ftd.wForeignTranRID, 
				wSeqNo = f.wSeqNo, 
				wCompNo = f.wCompNo, 
				wCageCodeIn = wCageCodeIn, 
				wCurDateTime = @sCurrentDateTime, 
				wDate = @sCurrentAccountDate,
				wShift = @sCurrentAccountShift, 
				wGunterID = f.wGunterID,
				wPeriodCodeIn = f.wPeriodCodeIn, 
				wGameSite = ftd.wGameSiteCode, 
				wGameSiteTax = f.wGameSiteTax,
				wAgentCodeIn = f.wAgentCodeIn, 
				wRollTranNo = f.wRollTranNo, 
				wCommType = f.wCommType,
				wCommRate = f.wCommRate,
				wTableName = f.wTableName,
				wPlayType = f.wPlayType,
				wRemark = ISNULL(f.wRemark, ''), 
				wStatusPlace = f.wStatusPlace,
				wStatusForeign = f.wStatusForeign, 
				wStatusSMS = '0', 
				wCapital = ftd.wCapitalAmt, 
				wCapitalThisGame = f.wCapitalThisGame,
				wCapitalCurrCode = f.wCapitalCurrCode, 
				wCapitalFxRate = f.wCapitalFxRate, 
				wCustAmount = f.wCustAmount, 
				wCustCurrCode = f.wCustCurrCode, 
				wCustFxRate = f.wCustFxRate,
				wSettleCurrCode = f.wSettleCurrCode, 
				wAmount = (CASE WHEN f.wAmount = 0 THEN
							ftd.wCapitalAmt 
							* dbo.fnZeroThanOneElseValue(f.wCapitalFxRate) 
							* dbo.fnZeroThanOneElseValue(f.wCustFxRate) 
							/ dbo.fnZeroThanOneElseValue(f.wCapitalFxRateDiv) 
							/ dbo.fnZeroThanOneElseValue(f.wCustFxRateDiv) ELSE f.wAmount END),
				wRolling = f.wRolling, 
				wWinLoss = f.wWinLoss, 
				wStartBy = f.wStartBy, 
				wEndBy = f.wEndBy, 
				wUpdBy = f.wUpdBy,
				wUpdDt = f.wUpdDt, 
				wSendAgentSMS = f.wSendAgentSMS, 
				wOpenBalance = f.wOpenBalance, 
				wOpenBalanceRemark = f.wOpenBalanceRemark,
				wGunterLogin = f.wGunterLogin, 
				wGunterPassword = f.wGunterPassword, 
				wExternalAgentCodeName = f.wExternalAgentCodeName, 
				wFollowStaff = f.wFollowStaff, 
				wFollowStaffTel = f.wFollowStaffTel,
				wCapitalFxRateDiv = f.wCapitalFxRateDiv, 
				wCustFxRateDiv = f.wCustFxRateDiv, 
				wCapitalTempRemark = f.wCapitalTempRemark, 
				wCustToCompFxRate = f.wCustFxRate, 
				wCustToCompFxRateDiv = f.wCustFxRateDiv, 
				wCapitalToCompFxRate = f.wCapitalFxRate, 
				wCapitalToCompFxRateDiv = f.wCapitalFxRateDiv, 
				wOnTableCapitalAmt = f.wOnTableCapitalAmt,
				wCapitalType = ftd.wCapitalType,
				wDrinkRate = f.wDrinkRate, 
				wDiscountRebateRate = f.wDiscountRebateRate, 
				wCreditDay = f.wCreditDay, 
				wExpense = f.wExpense, 
				wCashOut = f.wCashOut, 
				wAirTicketRebate = f.wAirTicketRebate, 
				wInDateTime = f.wInDateTime, 
				wOutDateTime = f.wOutDateTime, 
				wAuthBy = f.wAuthBy,
				wPoint = f.wPoint,
				wCreditExpireDate = f.wCreditExpireDate,
				wQuickRepayDay = f.wQuickRepayDay,
				wQuickRepayExpireDate = f.wQuickRepayExpireDate,
				wQuickRepayCommRebateRate = f.wQuickRepayCommRebateRate,
				wForeignCashRollQuickRepayRebateRate = f.wForeignCashRollQuickRepayRebateRate,
				wIsTourFinish = 'N',

				wAddCustType = f.wAddCustType
			FROM
			#sForeignTranDtl f 
			INNER JOIN #tempForeignTourDtl ftd
				ON ftd.wForeignTourNo = f.wForeignTourNo
			FOR XML RAW('Record'), ROOT('DataSet'))

			IF	ISNULL(@sXMLStr,'') != ''
			BEGIN
				--------------------EXEC INSERT ForeignTranDtl --------------------------
				EXEC spa.SetForeignTranDtl @sXMLStr, 'I', @pMainCompNo, @pNonceToken, 'N', @sRowID output, @pErrCode output, @pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
				END
			END

			SET @sForeignTranDtlRID = @sRowID
			UPDATE t SET RowID = @sRowID FROM #sForeignTranDtl t
		END
        ELSE BEGIN -- 修改ForeignTranDtl
        	SELECT @sForeignTranRID = wForeignTranRID FROM #sForeignTranDtl;
            
			SET @sXMLStr = '';
			SET @sXMLStr = (SELECT
				RowID = ot.RowID,
				wCompNo = ot.wCompNo,
				wCageCodeIn = ot.wCageCodeIn,
				wCurDateTime = ot.wCurDateTime,
				wDate = ot.wDate,
				wShift = ot.wShift,
				wPeriodCodeIn = ot.wPeriodCodeIn,
				wForeignTourNo = ot.wForeignTourNo,
				wRefNo = ot.wRefNo,
				wSPIOURefNo = ot.wSPIOURefNo,
				wAgentCodeIn = otd.wAgentCodeIn,
				wCustomerRID = otd.wCustomerRID,
				wCustCName = ot.wCustCName,
				wForeignType = ot.wForeignType,
				wStatus = ot.wStatus,
				wStatusSMS = ot.wStatusSMS,
				wCurrCode = otd.wCurrCode,
				wCapital = otd.wCapital,
				wRolling = otd.wRolling,
				wWinLoss = otd.wWinLoss,
				wStartDate = ot.wStartDate,
				wEndDate = ot.wEndDate,
				wLastSeqNo = ot.wLastSeqNo,
				wUpdBy = @sUpdBy,
				wUpdDt = @sCurrentDateTime,
				wGameSiteCode = otd.wGameSite,
				wCountryCode = ot.wCountryCode,
				wCustExtID = otd.wCustExtId,
				wCustExtName = otd.wCustExtName,
				wCompCommRate = otd.wCompCommRate,
				wCompDrinkRate = otd.wCompCommRate,
				wCompDiscountRebateRate = otd.wCompDiscountRebateRate
			FROM
				eForeignTran ot 
			INNER JOIN
				#sForeignTranDtl otd ON ot.RowID = otd.wForeignTranRID
			WHERE
				ot.wCustomerRID != otd.wCustomerRID OR
				ot.wAgentCodeIn != otd.wAgentCodeIn OR
				ot.wCapital != otd.wCapital OR
				ot.wRolling != otd.wRolling OR
				ot.wWinLoss != otd.wWinLoss OR
				ot.wCustExtID != otd.wCustExtID OR
				ot.wCompCommRate != otd.wCompCommRate OR
				ot.wCompDrinkRate != otd.wCompDrinkRate OR
				ot.wCompDiscountRebateRate != otd.wCompDiscountRebateRate OR
				isnull(ot.wGameSiteCode,0) != otd.wGameSite
			FOR XML RAW('Record'), ROOT('DataSet'))

			IF	ISNULL(@sXMLStr,'') != ''
			BEGIN
				--------------------EXEC Update ForeignTran --------------------------
				EXEC spa.SetForeignTran @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE ForeignTran ERROR', 16, 1);
				END
			END
            

			---edit record
			SET @sXMLStr = '';
			SET @sXMLStr = (SELECT
				RowID = otd.RowID,
				wForeignTranRID = tmp.wForeignTranRID,
				wSeqNo = tmp.wSeqNo,
				wCompNo = tmp.wCompNo,
				wCageCodeIn = tmp.wCageCodeIn,
				wCurDateTime = tmp.wCurDateTime,
				wDate = tmp.wDate,
				wShift = tmp.wShift,
				wGunterID = tmp.wGunterID,
				wPeriodCodeIn = tmp.wPeriodCodeIn,
				wGameSite = tmp.wGameSite,
				wGameSiteTax = tmp.wGameSiteTax,
				wAgentCodeIn = tmp.wAgentCodeIn,
				wRollTranNo = tmp.wRollTranNo,
				wCommType = tmp.wCommType,
				wCommRate = tmp.wCommRate,
				wDrinkRate = tmp.wDrinkRate,
				wDiscountRebateRate = tmp.wDiscountRebateRate,
				wTableName = tmp.wTableName,
				wPlayType = tmp.wPlayType,
				wRemark = tmp.wRemark,
				wStatusPlace = tmp.wStatusPlace,
				wStatusForeign = tmp.wStatusForeign,
				wStatusSMS = tmp.wStatusSMS,
				wCapitalType = tmp.wCapitalType,
				wCapital = tmp.wCapital,
				wCapitalThisGame = tmp.wCapitalThisGame,
				wCapitalTemp = tmp.wCapitalTemp,
				wCapitalTempSMS = tmp.wCapitalTempSMS,
				wCapitalCurrCode = tmp.wCapitalCurrCode,
				wCapitalFxRate = tmp.wCapitalFxRate,
				wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
				wCustAmount = tmp.wCustAmount,
				wCustCurrCode = tmp.wCustCurrCode,
				wCustFxRate = tmp.wCustFxRate,
				wCustFxRateDiv = tmp.wCustFxRateDiv,
				wSettleCurrCode = tmp.wSettleCurrCode,
				wAmount = tmp.wAmount,
				wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,
				wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
				wCustToCompFxRate = tmp.wCustToCompFxRate,
				wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
				wRolling = tmp.wRolling,
				wWinLoss = tmp.wWinLoss,
				wSendAgentSMS = tmp.wSendAgentSMS,
				wOpenBalance = tmp.wOpenBalance,
				wOpenBalanceRemark = tmp.wOpenBalanceRemark,
				wStartBy = tmp.wStartBy,
				wEndBy = tmp.wEndBy,
				wUpdBy = @sUpdBy,
				wUpdDt = @sCurrentDateTime,
				wGunterLogin = tmp.wGunterLogin,
				wGunterPassword = tmp.wGunterPassword,
				wExternalAgentCodeName = tmp.wExternalAgentCodeName,
				wFollowStaff = tmp.wFollowStaff,
				wFollowStaffTel = tmp.wFollowStaffTel,
				wCapitalTempRemark = tmp.wCapitalTempRemark,
				wMainDailySeqNo = tmp.wMainDailySeqNo,
				wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,
				wExpense = tmp.wExpense,
				wCashOut = tmp.wCashOut,
				wCreditDay = tmp.wCreditDay,
				wAirTicketRebate = tmp.wAirTicketRebate,
				wInDateTime = tmp.wInDateTime,
				wOutDateTime = tmp.wOutDateTime,
				wAuthBy = tmp.wAuthBy,
				wPoint = tmp.wPoint,

				wCreditExpireDate = tmp.wCreditExpireDate,
				wQuickRepayDay = tmp.wQuickRepayDay,
				wQuickRepayExpireDate = tmp.wQuickRepayExpireDate,
				wQuickRepayCommRebateRate = tmp.wQuickRepayCommRebateRate,
				wForeignCashRollQuickRepayRebateRate = tmp.wForeignCashRollQuickRepayRebateRate
			FROM 
				eForeignTranDtl otd
			INNER JOIN #sForeignTranDtl tmp 
				ON otd.RowID = tmp.RowID
			FOR XML RAW('Record'), ROOT('DataSet'))
			
			IF ISNULL(@sXMLStr,'') != ''
			BEGIN
				--------------------EXEC Update ForeignTranDtl --------------------------
				EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
				END
			END  

			

			-- for sync the record -- 
			SET @sXMLStr = '';
			SET @sXMLStr = (SELECT
				RowID = otd.RowID,
				wForeignTranRID = otd.wForeignTranRID,
				wSeqNo = otd.wSeqNo,
				wCompNo = otd.wCompNo,
				wCageCodeIn = otd.wCageCodeIn,
				wCurDateTime = otd.wCurDateTime,
				wDate = otd.wDate,
				wShift = otd.wShift,
				wGunterID = otd.wGunterID,
				wPeriodCodeIn = otd.wPeriodCodeIn,
				wGameSite = otd.wGameSite,
				wGameSiteTax = otd.wGameSiteTax,
				wAgentCodeIn = otd.wAgentCodeIn,
				wRollTranNo = otd.wRollTranNo,
				wCommType = otd.wCommType,
				wCommRate = tmp.wCommRate,
				wDrinkRate = tmp.wDrinkRate,
				wDiscountRebateRate = tmp.wDiscountRebateRate,
				wTableName = otd.wTableName,
				wPlayType = otd.wPlayType,
				wRemark = otd.wRemark,
				wStatusPlace = otd.wStatusPlace,
				wStatusForeign = otd.wStatusForeign,
				wStatusSMS = otd.wStatusSMS,
				wCapitalType = otd.wCapitalType,
				wCapital = otd.wCapital,
				wCapitalThisGame = otd.wCapitalThisGame,
				wCapitalTemp = otd.wCapitalTemp,
				wCapitalTempSMS = otd.wCapitalTempSMS,
				wCapitalCurrCode = otd.wCapitalCurrCode,
				wCapitalFxRate = otd.wCapitalFxRate,
				wCapitalFxRateDiv = otd.wCapitalFxRateDiv,
				wCustAmount = otd.wCustAmount,
				wCustCurrCode = otd.wCustCurrCode,
				wCustFxRate = otd.wCustFxRate,
				wCustFxRateDiv = otd.wCustFxRateDiv,
				wSettleCurrCode = otd.wSettleCurrCode,
				wAmount = otd.wAmount,
				wCapitalToCompFxRate = otd.wCapitalToCompFxRate,
				wCapitalToCompFxRateDiv = otd.wCapitalToCompFxRateDiv,
				wCustToCompFxRate = otd.wCustToCompFxRate,
				wCustToCompFxRateDiv = otd.wCustToCompFxRateDiv,
				wRolling = otd.wRolling,
				wWinLoss = otd.wWinLoss,
				wSendAgentSMS = otd.wSendAgentSMS,
				wOpenBalance = otd.wOpenBalance,
				wOpenBalanceRemark = otd.wOpenBalanceRemark,
				wStartBy = otd.wStartBy,
				wEndBy = otd.wEndBy,
				wUpdBy = @sUpdBy,
				wUpdDt = @sCurrentDateTime,
				wGunterLogin = otd.wGunterLogin,
				wGunterPassword = otd.wGunterPassword,
				wExternalAgentCodeName = otd.wExternalAgentCodeName,
				wFollowStaff = otd.wFollowStaff,
				wFollowStaffTel = otd.wFollowStaffTel,
				wCapitalTempRemark = otd.wCapitalTempRemark,
				wMainDailySeqNo = otd.wMainDailySeqNo,
				wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
				wExpense = otd.wExpense,
				wCashOut = otd.wCashOut,
				wCreditDay = tmp.wCreditDay,
				wAirTicketRebate = tmp.wAirTicketRebate,
				wInDateTime = otd.wInDateTime,
				wOutDateTime = otd.wOutDateTime,
				wAuthBy = otd.wAuthBy,
				wPoint = otd.wPoint,

				wCreditExpireDate = tmp.wCreditExpireDate,
				wQuickRepayDay = tmp.wQuickRepayDay,
				wQuickRepayExpireDate = tmp.wQuickRepayExpireDate,
				wQuickRepayCommRebateRate = tmp.wQuickRepayCommRebateRate,
				wForeignCashRollQuickRepayRebateRate = tmp.wForeignCashRollQuickRepayRebateRate
			FROM 
				eForeignTranDtl otd
			INNER JOIN #sForeignTranDtl tmp 
				ON otd.RowID != tmp.RowID
				and otd.wForeignTranRID = tmp.wForeignTranRID
			FOR XML RAW('Record'), ROOT('DataSet'))
			
			IF	ISNULL(@sXMLStr,'') != ''
			BEGIN
				--------------------EXEC Update ForeignTranDtl --------------------------
				EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
				END
			END
			-------------------------------------------------

        END

		--*/
        -- END eForeignTran, suppose only 1 row data for each call ---------------------------------------------
--*/
 SELECT @pRtnCode = -1, @pErrMessage = 'C';

--/*
		-- ADMIN Mode -----------------------------------------------------------------------------------------------
		SET @sXMLStr = '';
		SET @sXMLStr = (SELECT
			RowID = otd.RowID,
			wForeignTranRID = otd.wForeignTranRID,
			wSeqNo = otd.wSeqNo,
			wCompNo = otd.wCompNo,
			wCageCodeIn = otd.wCageCodeIn,
			wCurDateTime = otd.wCurDateTime,
			wDate = otd.wDate,
			wShift = otd.wShift,
			wGunterID = otd.wGunterID,
			wPeriodCodeIn = otd.wPeriodCodeIn,
			wGameSite = otd.wGameSite,
			wGameSiteTax = otd.wGameSiteTax,
			wAgentCodeIn = otd.wAgentCodeIn,
			wRollTranNo = otd.wRollTranNo,
			wCommType = otd.wCommType,
			wCommRate = otd.wCommRate,
			wDrinkRate = otd.wDrinkRate,
			wDiscountRebateRate = otd.wDiscountRebateRate,
			wTableName = otd.wTableName,
			wPlayType = otd.wPlayType,
			wRemark = otd.wRemark,
			wStatusPlace = '2',
			--wStatusForeign = tmp.wStatusForeign,
			wStatusForeign = CASE tmp.wStatusForeign 
            				WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
						WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
						WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
						ELSE tmp.wStatusForeign END,
			wStatusSMS = otd.wStatusSMS,
			wCapitalType = otd.wCapitalType,
			wCapital = otd.wCapital,
			wCapitalThisGame = tmp.wCapitalThisGame,
			wCapitalTemp = otd.wCapitalTemp,
			wCapitalTempSMS = otd.wCapitalTempSMS,
			wCapitalCurrCode = otd.wCapitalCurrCode,
			wCapitalFxRate = otd.wCapitalFxRate,
			wCapitalFxRateDiv = otd.wCapitalFxRateDiv,
			wCustAmount = otd.wCustAmount,
			wCustCurrCode = otd.wCustCurrCode,
			wCustFxRate = otd.wCustFxRate,
			wCustFxRateDiv = otd.wCustFxRateDiv,
			wSettleCurrCode = otd.wSettleCurrCode,
			wAmount = otd.wAmount,
			wCapitalToCompFxRate = otd.wCapitalToCompFxRate,
			wCapitalToCompFxRateDiv = otd.wCapitalToCompFxRateDiv,
			wCustToCompFxRate = otd.wCustToCompFxRate,
			wCustToCompFxRateDiv = otd.wCustToCompFxRateDiv,
			wRolling = otd.wRolling,
			wWinLoss = otd.wWinLoss,
			wSendAgentSMS = otd.wSendAgentSMS,
			wOpenBalance = otd.wOpenBalance,
			wOpenBalanceRemark = otd.wOpenBalanceRemark,
			wStartBy = otd.wStartBy,
			wEndBy = otd.wEndBy,
			wUpdBy = @sUpdBy,
			wUpdDt = @sCurrentDateTime,
			wGunterLogin = otd.wGunterLogin,
			wGunterPassword = otd.wGunterPassword,
			wExternalAgentCodeName = otd.wExternalAgentCodeName,
			wFollowStaff = otd.wFollowStaff,
			wFollowStaffTel = tmp.wFollowStaffTel,
			wCapitalTempRemark = otd.wCapitalTempRemark,
			wMainDailySeqNo = otd.wMainDailySeqNo,
			wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
			wExpense = otd.wExpense,
			wCashOut = otd.wCashOut,
			wCreditDay = otd.wCreditDay,
			wAirTicketRebate = otd.wAirTicketRebate,
			wInDateTime = otd.wInDateTime,
			wOutDateTime = otd.wOutDateTime,
			wAuthBy = otd.wAuthBy,
			wPoint = otd.wPoint,

			wCreditExpireDate = tmp.wCreditExpireDate,
			wQuickRepayDay = tmp.wQuickRepayDay,
			wQuickRepayExpireDate = tmp.wQuickRepayExpireDate,
			wQuickRepayCommRebateRate = tmp.wQuickRepayCommRebateRate,
			wForeignCashRollQuickRepayRebateRate = tmp.wForeignCashRollQuickRepayRebateRate
		FROM 
		eForeignTranDtl otd
		INNER JOIN #sForeignTranDtl tmp 
			ON otd.RowID = tmp.RowID
		WHERE
			tmp.wIsAdminMode = 'Y'
		FOR XML RAW('Record'), ROOT('DataSet'))
			
		IF	ISNULL(@sXMLStr,'') != ''
		BEGIN
			--------------------EXEC Update ForeignTranDtl --------------------------
			EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
			END
		END

		SET @sXMLStr = '';
		SET @sXMLStr = (SELECT
			RowID = otd.RowID,
			wForeignTranRID = otd.wForeignTranRID,
			wSeqNo = otd.wSeqNo,
			wCompNo = otd.wCompNo,
			wCageCodeIn = otd.wCageCodeIn,
			wCurDateTime = otd.wCurDateTime,
			wDate = otd.wDate,
			wShift = otd.wShift,
			wGunterID = otd.wGunterID,
			wPeriodCodeIn = otd.wPeriodCodeIn,
			wGameSite = otd.wGameSite,
			wGameSiteTax = otd.wGameSiteTax,
			wAgentCodeIn = otd.wAgentCodeIn,
			wRollTranNo = otd.wRollTranNo,
			wCommType = tmp.wCommType,
			wCommRate = tmp.wCommRate,
			wDrinkRate = tmp.wDrinkRate,
			wDiscountRebateRate = tmp.wDiscountRebateRate,
			wTableName = otd.wTableName,
			wPlayType = otd.wPlayType,
			wRemark = otd.wRemark,
			wStatusPlace = otd.wStatusPlace,
			wStatusForeign = otd.wStatusForeign,
			wStatusSMS = otd.wStatusSMS,
			wCapitalType = otd.wCapitalType,
			wCapital = otd.wCapital,
			wCapitalThisGame = otd.wCapitalThisGame,
			wCapitalTemp = otd.wCapitalTemp,
			wCapitalTempSMS = otd.wCapitalTempSMS,
			wCapitalCurrCode = tmp.wCapitalCurrCode,
			wCapitalFxRate = tmp.wCapitalFxRate,
			wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
			wCustAmount = otd.wCustAmount,
			wCustCurrCode = tmp.wCustCurrCode,
			wCustFxRate = tmp.wCustFxRate,
			wCustFxRateDiv = tmp.wCustFxRateDiv,
			wSettleCurrCode = otd.wSettleCurrCode,
			wAmount = dbo.fnZeroThanOneElseValue(otd.wCapital) * dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRate) / 
				dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRateDiv),
			wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,
			wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
			wCustToCompFxRate = tmp.wCustToCompFxRate,
			wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
			wRolling = otd.wRolling,
			wWinLoss = otd.wWinLoss,
			wSendAgentSMS = otd.wSendAgentSMS,
			wOpenBalance = otd.wOpenBalance,
			wOpenBalanceRemark = otd.wOpenBalanceRemark,
			wStartBy = otd.wStartBy,
			wEndBy = otd.wEndBy,
			wUpdBy = @sUpdBy,
			wUpdDt = @sCurrentDateTime,
			wGunterLogin = otd.wGunterLogin,
			wGunterPassword = otd.wGunterPassword,
			wExternalAgentCodeName = otd.wExternalAgentCodeName,
			wFollowStaff = tmp.wFollowStaff,
			wFollowStaffTel = otd.wFollowStaffTel,
			wCapitalTempRemark = otd.wCapitalTempRemark,
			wMainDailySeqNo = otd.wMainDailySeqNo,
			wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
			wExpense = otd.wExpense,
			wCashOut = otd.wCashOut,
			wCreditDay = tmp.wCreditDay,
			wAirTicketRebate = tmp.wAirTicketRebate,
			wInDateTime = otd.wInDateTime,
			wOutDateTime = otd.wOutDateTime,
			wAuthBy = otd.wAuthBy,
			wPoint = otd.wPoint,

			wCreditExpireDate = otd.wCreditExpireDate,
			wQuickRepayDay = otd.wQuickRepayDay,
			wQuickRepayExpireDate = otd.wQuickRepayExpireDate,
			wQuickRepayCommRebateRate = otd.wQuickRepayCommRebateRate,
			wForeignCashRollQuickRepayRebateRate = otd.wForeignCashRollQuickRepayRebateRate
		FROM 
		eForeignTranDtl otd
		INNER JOIN #sForeignTranDtl tmp 
			ON otd.wForeignTranRID = tmp.wForeignTranRID
		WHERE
			tmp.wIsAdminMode = 'Y' AND otd.RowID != tmp.RowID
		FOR XML RAW('Record'), ROOT('DataSet'))
			
		IF	ISNULL(@sXMLStr,'') != ''
		BEGIN
			--------------------EXEC Update ForeignTranDtl --------------------------
			EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
			END
		END  
        -- END ADMIN Mode -------------------------------------------------------------------------------------------

		-- UPDATE HEADER --------------------------------------------------------------------------------------------
		SELECT 
			TOP 1
			@sForeignTranSPIOURefNo = iou.wSPIOURefNo 
		FROM 
			eRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN dbo.eRollTranDtlIOU rtdi WITH (NOLOCK) ON rtd.RowID = rtdi.wReferRID
		INNER JOIN
			#sForeignTranDtl tmp ON rtd.wTranNo = tmp.wRollTranNo
		INNER JOIN
			eIOUTran iou WITH (NOLOCK) ON rtdi.wIOURefNo = iou.wRefNo
		WHERE 
			rtd.wSetType = 'KEY'
		AND 
			RIGHT(iou.wTranType,1) = 'O' AND ISNULL(iou.wSPIOURefNo, '') != ''

		IF ISNULL(@sForeignTranSPIOURefNo, '') = '' BEGIN
			SELECT @sForeignTranSPIOURefNo = wSPIOURefNo FROM #sForeignTranDtl;
		END

		DECLARE
			@upCapital		    NUMERIC(18, 4),
			@upRolling		    NUMERIC(18, 4),
			@upWinLoss		    NUMERIC(18, 4),
			@upStatus		    varchar(5),
			@upLastSeqNo	    int
		
		;WITH cteForeignTranSeqNo AS (
			SELECT
    			wForeignTranRID,
		        wLastSeqNo = COUNT(wSeqNo)
		    FROM
    			eForeignTranDtl
	    	WHERE
    			wStatusForeign != '9' AND wForeignTranRID = @sForeignTranRID
		    GROUP BY
    			wForeignTranRID
		),
		cteUpdateHeader AS (
			SELECT
				otd.wForeignTranRID, ls.wLastSeqNo,
				-- 最後一場的本金
				wCapital = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wRolling = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wWinLoss = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
                wLastStatusForeign = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusForeign ELSE '' END),
                wLastStatusPlace = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusPlace ELSE '' END)
			FROM
				eForeignTranDtl otd
            LEFT JOIN
            	cteForeignTranSeqNo ls ON otd.wForeignTranRID = ls.wForeignTranRID
			WHERE
				otd.wForeignTranRID = @sForeignTranRID
			AND
				otd.wStatusForeign NOT IN ('9')
			GROUP BY
				otd.wForeignTranRID, ls.wLastSeqNo
		)
    --*/
    --SELECT @pRtnCode = -1, @pErrMessage = 'D';
	--/*    
		UPDATE
			ot
		SET
		    @upCapital = ISNULL(otd.wCapital, 0),
			@upRolling = ISNULL(otd.wRolling, 0),
			@upWinLoss = ISNULL(otd.wWinLoss, 0),
			@upStatus = CASE 
					WHEN wLastStatusForeign = '1' OR (wLastStatusForeign ='6' AND wLastStatusPlace='2') OR wLastStatusForeign = '9' THEN '1' 
					WHEN wLastStatusForeign BETWEEN 2 AND 5 OR (wLastStatusForeign ='6' AND wLastStatusPlace='1') THEN '2'
					WHEN wLastStatusForeign = '10' THEN '3'
					WHEN wLastStatusForeign = '11' THEN '4' 
				ELSE '1' END,
			@upLastSeqNo = ISNULL(otd.wLastSeqNo, 0)
		FROM
			eForeignTran ot
		LEFT JOIN
			cteUpdateHeader otd ON ot.RowID = otd.wForeignTranRID
		WHERE
			ot.RowID = @sForeignTranRID

		SET @sXMLStr = '';
		SET @sXMLStr = (SELECT
			RowID = f.RowID,
			wCompNo = f.wCompNo,
			wCageCodeIn = f.wCageCodeIn,
			wCurDateTime = f.wCurDateTime,
			wDate = f.wDate,
			wShift = f.wShift,
			wPeriodCodeIn = f.wPeriodCodeIn,
			wAgentCodeIn = f.wAgentCodeIn,
			wStatus = @upStatus,
			wStatusSMS = 'O',
			wCapital = @upCapital,
			wRolling = @upRolling,
			wWinLoss = @upWinLoss,
			wUpdBy = @sUpdBy,
			wUpdDt = @sCurrentDateTime,
			wRefNo = f.wRefNo,
			wSPIOURefNo = ISNULL(@sForeignTranSPIOURefNo, ''),
			wStartDate = f.wDate,
			wEndDate = f.wEndDate,
			wLastSeqNo = @upLastSeqNo,
			wForeignType = f.wForeignType,
			wForeignTourNo = @sForeignTourNo,
			wCurrCode = f.wCurrCode,
			wGameSiteCode = f.wGameSiteCode,
			wCustomerRID = f.wCustomerRID,
			wCustCName = f.wCustCName,
			wCustExtID = f.wCustExtID,
			wCustExtName = f.wCustExtName,
			wCompCommRate = @sForeignCompCommRate,
			wCompDrinkRate = @sForeignCompDrinkRate,
			wCompDiscountRebateRate = @sForeignCompDiscountRebateRate
		FROM
			eForeignTran f 
		WHERE
			f.RowID = @sForeignTranRID
		FOR XML RAW('Record'), ROOT('DataSet'))
        
		IF	ISNULL(@sXMLStr,'') != ''
		BEGIN    
			--------------------EXEC Update ForeignTran --------------------------
			EXEC spa.SetForeignTran @sXMLStr, 'U', @pMainCompNo, @pNonceToken, 'N',@sRowID output,@pErrCode output,@pErrMsg output;

			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTran ERROR', 16, 1);
			END
        END
		-- END UPDATE HEADER ----------------------------------------------------------------------------------------
   --*/
	   -- Update eForeignTranDtlInOut

		SELECT @sXMLStr = (SELECT 
			RowID,
			wForeignTranDtlRID,
			wCurDateTime,
			wInOutType,
			wAmount,
			wCustFxRate,
			wCustFxRateDiv,
			wCustToCompFxRate,
			wCustToCompFxRateDiv,
			wRemark,
			wUpdBy = @sUpdBy,
			wUpdDt = @sCurrentDateTime,
			wCustomerRID,
			wCustExtID,
			wCustExtName,
			wForeignTourNo,
			wCustName,
			wCustToForeignSiteFxRate,
			wCustToForeignSiteFxRateDiv,
			wExpType,
			wRecordState AS RecordState
		FROM #sForeignTranDtlInOut
		FOR XML RAW('Record'), ROOT('DataSet'))

		IF	ISNULL(@sXMLStr,'') != ''
		BEGIN 
			--------------------EXEC INSERT ForeignTranDtlInOut --------------------------
			EXEC spa.SetForeignTranDtlInOut @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTranDtlInOut ERROR', 16, 1);
			END
		END
	   --End eForeignTranDtlInOut
   
   --/*    
        -- eForeignTranComp & Admin Mode ----------------------------------------------------------------------------
		IF (@sForeignTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') BEGIN
			IF (SELECT COUNT(RowID) FROM dbo.eForeignTranAgent efta WHERE efta.wForeignTranRID = @sForeignTranRID ) > 0
			BEGIN
				SET @sXMLStr = (SELECT 
					RowID,
					wForeignTranRID,
					wAgentCodeIn,
					wParticipantName,
					wParticipantType,
					wRatio,
					wCommRate,
					wUpdBy,
					wUpdDt,
					RecordState = 'D'
				FROM eForeignTranAgent f
				where
					f.wForeignTranRID = @sForeignTranRID
				FOR XML RAW('Record'), ROOT('DataSet'))

				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN
					--------------------EXEC Update ForeignTranAgent --------------------------
					EXEC spa.SetForeignTranAgent @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE ForeignTranAgent ERROR', 16, 1);
					END
				END
			END
            			
			UPDATE #sForeignTranAgent SET wForeignTranRID = @sForeignTranRID

            IF (@sAddCustType = 'Y') --'Y' For add the whole foreign customer in the tour list in once time process
			BEGIN
				SET @sXMLStr = (
					SELECT 
						RowID = f.RowID,
						wForeignTranRID = fd.RowID,
						wAgentCodeIn = f.wAgentCodeIn,
						wParticipantName = f.wParticipantName,
						wParticipantType = f.wParticipantType,
						wRatio = f.wRatio,
						wCommRate = f.wCommRate,
						wUpdBy = @sUpdBy,
						wUpdDt = @sCurrentDateTime,
						RecordState = f.RecordState
					FROM eForeignTran fd
					left join #sForeignTranAgent f
						ON fd.wForeignTourNo = @sForeignTourNo
						AND fd.RowID != f.wForeignTranRID
					where
						f.RecordState = 'I'
					order by fd.RowID
				FOR XML RAW('Record'), ROOT('DataSet'))

				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN
					------------------EXEC Update ForeignTranAgent --------------------------
					EXEC spa.SetForeignTranAgent @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE ForeignTranAgent ERROR', 16, 1);
					END
				END 
			END
			ELSE 
			BEGIN
				SET @sXMLStr = (
					SELECT 
						RowID = f.RowID,
						wForeignTranRID = f.wForeignTranRID,
						wAgentCodeIn = f.wAgentCodeIn,
						wParticipantName = f.wParticipantName,
						wParticipantType = f.wParticipantType,
						wRatio = f.wRatio,
						wCommRate = f.wCommRate,
						wUpdBy = @sUpdBy,
						wUpdDt = @sCurrentDateTime,
						RecordState = f.RecordState
					FROM #sForeignTranAgent f
					where
						f.RecordState = 'I'
				FOR XML RAW('Record'), ROOT('DataSet'))

				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN
					------------------EXEC Update ForeignTranAgent --------------------------
					EXEC spa.SetForeignTranAgent @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE ForeignTranAgent ERROR', 16, 1);
					END
				END
			END
        END
        -- END eForeignTranComp & Admin Mode -----------------------------------------------------------------
    --*/

	-- Start Update eForeignTranDtlRoll --------------------------------------------------------------
	-- For Update
	SET @sXMLStr = (SELECT 
		RowID ,
		wForeignTranDtlRID ,
		wCapitalType ,
		wCapital ,
		wRolling ,
		wCommRate ,
		wUpdBy = @sUpdBy,
		wUpdDt = @sCurrentDateTime,
		RecordState
	FROM #sForeignTranDtlRoll f
	FOR XML RAW('Record'), ROOT('DataSet'))

	IF	ISNULL(@sXMLStr,'') != ''
	BEGIN
		--------------------EXEC Update ForeignTranDtlRoll --------------------------
		EXEC spa.SetForeignTranDtlRoll @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

		IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE ForeignTranDtlRoll ERROR', 16, 1);
		END
	END
	-- End Update eForeignTranDtlRoll --------------------------------------------------------------

	 
	 SELECT @pRtnCode = -1, @pErrMessage = 'G';
        
    SET @pRtnCode = 0;
      
	IF (isnull(@sForeignTranRID,'') != '' )
	BEGIN
		SET @pErrMessage = @sForeignTranDtlRID;
	END
	ELSE IF (isnull(@sForeignTranRID,'') = '' )
	BEGIN
			SET @pRtnCode = -1;
			SET @pErrMessage = 'Tour ' + convert(VARCHAR(18),@sForeignTourNo) + ' does not exists';
	END
	drop table #tempForeignTourDtl
	--*/
		
		COMMIT TRAN tranForeignTranDtl

	TOUR_NO_EXIST_LABEL:

	if (@pErrMessage = 'EXIST')
	BEGIN
		 SET @pRtnCode = -1;
		 SET @pErrMessage = 'Tour ' + convert(VARCHAR(18),@sForeignTourNo) + ' already exists';
	END
	ELSE
	BEGIN
		 SET @pRtnCode = 0;
	END

	NO_CUST_EXIST_LABEL:

	if (@pErrMessage = 'NOCUSTEXIST')
	BEGIN
		SET @pRtnCode = -1;
		SET @pErrMessage = 'Tour ' + convert(VARCHAR(18),@sForeignTourNo) + ' does not have any customers';
	END
	ELSE
	BEGIN
		 SET @pRtnCode = 0;
	END

	
    END TRY
	BEGIN CATCH
	
	--/*
	
    DECLARE @sA NVARCHAR(50);
    SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));
	IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        ROLLBACK TRANSACTION;
    END

	DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
    DECLARE @sRtnCodeLog INT;
    DECLARE @sErrMessageLog NVARCHAR(MAX)
	SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
    SELECT @sProc = OBJECT_NAME(@@PROCID)
	SET @pRtnCode = -1;
	SET @pErrMessage = 'UNHANDLED_EXCEPTION';
		
	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
    
    END CATCH

    -- Clean XML document In db
    EXEC sp_xml_removedocument @sDocHandleForeignTranDtl
    EXEC sp_xml_removedocument @sDocHandleForeignTranAgent
	EXEC sp_xml_removedocument @sDocHandleForeignTranDtlInOut


	if object_id('tempdb..#tempForeignTourDtl') is not null
    drop table #tempForeignTourDtl
	if object_id('tempdb..#tmpDeletedForeignTranDtlInOut') is not null
    drop table #tmpDeletedForeignTranDtlInOut
  

END
GO
