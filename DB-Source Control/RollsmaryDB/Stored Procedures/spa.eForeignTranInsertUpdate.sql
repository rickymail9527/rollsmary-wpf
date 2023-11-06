SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spa].[eForeignTranInsertUpdate] (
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
	        @sRowID					BIGINT = 0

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
			wCapital NUMERIC(18, 4), wCapitalTemp NUMERIC(18, 4), wCapitalTempSMS NUMERIC(18, 4), wCapitalCurrCode varchar(3), wCapitalFxRate NUMERIC(12,6), wCustAmount NUMERIC(18, 4), 
			wCustCurrCode varchar(3), wCustFxRate NUMERIC(12,6),wSettleCurrCode varchar(3) ,wAmount NUMERIC(18, 4), wRolling NUMERIC(18, 4), wWinLoss NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2,
			wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30),  wUpdCName NVARCHAR(30), 
            wUpdEName NVARCHAR(40), wCustomerRID BIGINT, wttlRolling NUMERIC(18, 4), wttlWinLose NUMERIC(18, 4), wttlCapital NUMERIC(18, 4), wRefNo varchar(20), wHRowID BIGINT,
			wCustCName NVARCHAR(30), wGameSiteName NVARCHAR(50), wIntroducerAgentCName NVARCHAR(30),wNewGameSite VARCHAR(50), wStartBy BIGINT, wEndBy BIGINT, wSendAgentSMS VARCHAR(1),
            wSPIOURefNo varchar(15), wOpenBalance NUMERIC(18, 4), wOpenBalanceRemark NVARCHAR(500),            
    	    wGunterLogin NVARCHAR(30), wGunterPassword NVARCHAR(30), wExternalAgentCodeName NVARCHAR(100),
	        wFollowStaff NVARCHAR(100), wCapitalFxRateDiv NUMERIC(12,6), wCustFxRateDiv NUMERIC(12,6), wCapitalTempRemark NVARCHAR(100),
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
			wInDateTime DATETIME2(7), wOutDateTime DATETIME2(7), wAuthBy BIGINT,wPoint NUMERIC(18, 4)
		)
        
		SELECT
			*
		INTO
			#sForeignTranAgent
		FROM OPENXML (@sDocHandleForeignTranAgent, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wForeignTranRID BIGINT, wAgentCodeIn varchar(14), wParticipantName NVARCHAR(40), wParticipantType NVARCHAR(15), 
			wRatio NUMERIC(18, 4), wCommRate NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2, wCName NVARCHAR(50)
		)        

		SELECT
			*
		INTO
			#sForeignTranDtlInOut
		FROM OPENXML (@sDocHandleForeignTranDtlInOut, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wForeignTranDtlRID BIGINT, wCurDateDateTime DATETIME2,wInOutType NVARCHAR(5),wAmount NUMERIC(18,4),
			wCustFxRate NUMERIC(12,6),wCustFxRateDiv NUMERIC(12,6),wCustToCompFxRate NUMERIC(12,6), wCustToForeignSiteFxRate NUMERIC(12,6),
			wCustomerRID BIGINT,wCustCName NVARCHAR(50),wCustExtID NVARCHAR(25),wCustExtName NVARCHAR(50),wForeignTourNo NVARCHAR(20),
			wCustToCompFxRateDiv NUMERIC(12,6), wCustToForeignSiteFxRateDiv NUMERIC(12,6),
			wRemark NVARCHAR(500), wUpdBy BIGINT, wUpdDt DATETIME2, wCName NVARCHAR(50), wExpType NVARCHAR(5), wRecordState INT
		)		

		CREATE TABLE #temp  (
			wRowNum BIGINT,
			RowID BIGINT,
			wForeignTranRID BIGINT,
			wSeqNo INT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wCurDateTime DATETIME2,
			wDate DATETIME2,
			wShift NVARCHAR(1),
			wGunterID NVARCHAR(30),
			wPeriodCodeIn VARCHAR(14),
			wGameSite VARCHAR(30),
			wGameSiteTax NUMERIC(18, 4),
			wAgentCodeIn VARCHAR(14),
			wRollTranNo VARCHAR(14),
			wCommType VARCHAR(5),
			wCommRate NUMERIC(18, 4),
			wTableName NVARCHAR(50),
			wPlayType VARCHAR(10),
			wRemark NVARCHAR(1000),
			wStatusPlace VARCHAR(5),
			wStatusForeign VARCHAR(5),
			wStatusSMS VARCHAR(5),
			wCapital NUMERIC(18, 4),
			wCapitalTemp NUMERIC(18, 4),
			wCapitalTempSMS NUMERIC(18, 4),
			wCapitalCurrCode VARCHAR(3),
			wCapitalFxRate NUMERIC(12, 6),
			wCustAmount NUMERIC(18, 4),
			wCustCurrCode VARCHAR(3),
			wCustFxRate NUMERIC(12, 6),
			wSettleCurrCode VARCHAR(3),
			wAmount NUMERIC(18, 4),
			wRolling NUMERIC(18, 4),
			wWinLoss NUMERIC(18, 4),
			wUpdBy BIGINT,
			wUpdDt DATETIME2,
			wAgentCode_Display NVARCHAR(30),
			wAgentCName NVARCHAR(30),
			wUpdCName NVARCHAR(30),
			wUpdEName NVARCHAR(40),
			wCustomerRID BIGINT,
			wttlRolling NUMERIC(18, 4),
			wttlWinLose NUMERIC(18, 4),
			wttlCapital NUMERIC(18, 4),
			wRefNo VARCHAR(20),
			wHRowID BIGINT,
			wCustCName NVARCHAR(30),
			wGameSiteName NVARCHAR(50),
			wIntroducerAgentCName NVARCHAR(30),
			wNewGameSite VARCHAR(50),
			wStartBy BIGINT,
			wEndBy BIGINT,
			wSendAgentSMS VARCHAR(1),
			wSPIOURefNo VARCHAR(15),
			wOpenBalance NUMERIC(18, 4),
			wOpenBalanceRemark NVARCHAR(500),
			wGunterLogin NVARCHAR(30),
			wGunterPassword NVARCHAR(30),
			wExternalAgentCodeName NVARCHAR(100),
			wFollowStaff NVARCHAR(100),
			wCapitalFxRateDiv NUMERIC(12, 6),
			wCustFxRateDiv NUMERIC(12, 6),
			wCapitalTempRemark NVARCHAR(100),
			wCustToCompFxRate NUMERIC(12, 6),
			wCustToCompFxRateDiv NUMERIC(12, 6),
			wCapitalToCompFxRate NUMERIC(12, 6),
			wCapitalToCompFxRateDiv NUMERIC(12, 6),
			wCompCommRate NUMERIC(18, 4),
			wCompDrinkRate NUMERIC(18, 4),
			wCompDiscountRebateRate NUMERIC(18, 4),
			wOnTableCapitalAmt NUMERIC(18, 4),
			wIsAdminMode VARCHAR(10),
			wForeignType NVARCHAR(2),
			wForeignTourNo NVARCHAR(20),
			wCurrCode VARCHAR(3),
			wCountryCode NVARCHAR(50),
			wGameSiteCode VARCHAR(30),
			wAddCustType VARCHAR(1),
			wCapitalType NVARCHAR(15),
			wDrinkRate NUMERIC(18, 4),
			wDiscountRebateRate NUMERIC(18, 4),
			wCreditDay NUMERIC(18, 4),
			wExpense NUMERIC(18, 4),
			wCashOut NUMERIC(18, 4),
			wAirTicketRebate NUMERIC(18, 4),
			wCustExtID NVARCHAR(20),
			wCustExtName NVARCHAR(50),
			wInDateTime DATETIME2(7),
			wOutDateTime DATETIME2(7),
			wAuthBy BIGINT,
			wPoint NUMERIC(18, 4)
		)
        
    -- CHECKING
    -- 檢查Status是否可以改  

	--declare @Str int
	--select @str = wRecordState from #sForeignTranDtlInOut
	--SELECT @pRtnCode = -1, @pErrMessage = 'B' + ' ' + Convert(nvarchar(4),(select count(*) from #sForeignTranDtlInOut)) + 
	--			' RecordState' +   Convert(nvarchar(4),@str)  return;

	   
    
   	DECLARE		
    	@sIsNewForeignTran					BIT = 0,
    	@sForeignTranRID					BIGINT,
       	@sForeignTranDtlRID					BIGINT,
        @sForeignTranDtlSeqNo				INT,
        --@sForeignTranMultiplyPercentage		NUMERIC(18, 4),
        @sForeignTranRollTranNo varchar(14),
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
        --@sDtlIsMainIntroduce				VARCHAR(1) = 'Y',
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
		@sTourType							VARCHAR(10)


Create Table #tempForeignTourDtl(
	RowID bigint,	
	wForeignTranRID bigint,
	wForeignTourRID bigint,
	wCapitalType	VARCHAR(15),
	wCapitalAmt		numeric(18,4) default 0,
	wCustomerRid	bigint,
	wCustName		NVARCHAR(30),
	wCustExtID		NVARCHAR(20),
	wCustExtName	NVARCHAR(30),
	wForeignTranRefNo varchar(20),
	wGameSiteCode   varchar(30),
	wForeignTourNo  VARCHAR(20),
	wTourType	    VARCHAR(10)	,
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
	
	-----------------------------------------------------------------------------------------------------------------------------------------------		
	--To check the ForeignTourNo has ever been created or not when choosing the all tour customer created at once option

	--remark : if looping in [spaUpdateForeignTour] the 2nd time will fall into exist error
	--IF ((isnull(@sForeignTourNo,'') != '') and @sForeignTranDtlSeqNo = 1 and (@sDtlStatusForeign = '1' or @sDtlStatusForeign = '2') and (@sForeignTranRID = 0 and @sAddCustType = 'Y'))
	--BEGIN
	--  DECLARE @CountTourNo INT
	--  SET @CountTourNo = (SELECT count(*) FROM eForeignTran WHERE wForeignTourNo = @sForeignTourNo);
	--  IF (@CountTourNo > 0)
	--  BEGIN
	--	 SET @pErrMessage = 'EXIST';
	--	GOTO TOUR_NO_EXIST_LABEL
	--  END
	--END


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
										  --((@sTourType = 'LOCAL' and mDtl.wCustomerRid = @sCustomerRID) or (@sTourType = 'FOREIGN' and mDtl.wCustExtID = @sCustExtID)) and mDtl.wStatus = 'O')

		--IF (@CustCount = 0 and ((@sTourType = 'LOCAL' and @sCustomerRID != 0) or (@sTourType = 'FOREIGN' and @sCustExtID != '')))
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
					
			--UPDATE #sForeignTranDtl SET wStatusForeign = '2'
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
					--where m.wForeignTourNo = @sForeignTourNo or mc.rowId = @sCustomerRID
					WHERE m.wForeignTourNo = @sForeignTourNo  and 
					--((@sTourType = 'LOCAL' and mDtl.wCustomerRid = @sCustomerRID) or (@sTourType = 'FOREIGN' and mDtl.wCustExtID = @sCustExtID)) and mDtl.wStatus = 'O'
					 ((isnull(@sCustomerRID,0) != 0 and mDtl.wCustomerRid = @sCustomerRID) or (isnull(@sCustExtID,'') != '' and mDtl.wCustExtID = @sCustExtID)) and mDtl.wStatus = 'O'
				 
		END

	--select * from #tempForeignTourDtl ;return;
		----------------------------------------------------------------------------------------------------
		DECLARE @cuRowId BIGINT, @cuForeignTourRID BIGINT, @cuForeignTranRID BIGINT,@cuCustomerRid BIGINT
		DECLARE @cuwCapitalAmt NUMERIC(18,4),@cuGameSiteCode VARCHAR(30),@cuwForeignTourNo VARCHAR(20)
		
		DECLARE cuForeignTour CURSOR local static read_only		
		FOR 
			SELECT RowId --, 0, wForeignTourRID,wCapitalAmt,wCustomerRid,wGameSiteCode,wForeignTourNo 
				FROM #tempForeignTourDtl 
				WHERE wForeignTourNo = @sForeignTourNo  ORDER BY RowId
								
		OPEN cuForeignTour
		FETCH NEXT FROM cuForeignTour INTO @cuRowId --,@cuForeignTranRID, @cuForeignTourRID, @cuwCapitalAmt,@cuCustomerRid,@cuGameSiteCode,@cuwForeignTourNo
		WHILE (@@FETCH_STATUS = 0)
		BEGIN			
			declare @sTmpRtnForeignTranRefNo varchar(15) = ''
			exec dbo.spaGetAutoGenRefNo -1, @sTranCompNo, 'F_TRAN', @sTmpRtnForeignTranRefNo output;

			--EXEC spaGetRowID 10, 'eForeignTranRefNo', 1, @sTmpRtnForeignTranRefNo OUTPUT
			--SELECT @sTmpRtnForeignTranRefNo = 'FTA' + 
			--	CASE WHEN LEN(@sTmpRtnForeignTranRefNo) < 6
   			--	THEN RIGHT('000000'+ CONVERT(VARCHAR, @sTmpRtnForeignTranRefNo),6)
			--	ELSE CAST(@sTmpRtnForeignTranRefNo varchar(15)) END

			update #tempForeignTourDtl set wForeignTranRefNo = @sTmpRtnForeignTranRefNo where rowId = @cuRowId

			FETCH NEXT FROM cuForeignTour INTO @cuRowId --,@cuForeignTranRID, @cuForeignTourRID, @cuwCapitalAmt,@cuCustomerRid,@cuGameSiteCode,@cuwForeignTourNo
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
			where mDtl.wForeignTourNo = @sForeignTourNo  and 
			--((@sTourType = 'LOCAL' and mDtl.wCustomerRid = @sCustomerRID) or (@sTourType = 'FOREIGN' and mDtl.wCustExtID = @sCustExtID))
			 ((isnull(@sCustomerRID,0) != 0 and mDtl.wCustomerRid = @sCustomerRID) or (isnull(@sCustExtID,'') != '' and mDtl.wCustExtID = @sCustExtID))
			
	END
	-------------------------------------------------------------------------------------------------------------------------------------------------




--/*
    SELECT @sForeignTranRollTranNo = MAX(wRollTranNo), @sTranCompNo = MAX(wCompNo), @sForeignCompCommRate = MAX(wCompCommRate),
			@sForeignCompDrinkRate = MAX(wCompDrinkRate), @sForeignCompDiscountRebateRate= MAX(wCompDiscountRebateRate) FROM #sForeignTranDtl;   

	--IF (@sForeignCompCommRate = 0) BEGIN
	--	SELECT @sForeignCompCommRate = wValue FROM mSysTable sys WHERE wItemCode = 'FOREIGN_COMPCOMMRATE';
	--END 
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

/*
	-----------------------------------------------------------------------------------------------------------------------------
	/*
            -- NOT suncity cage 外場 OR 沒有太股佔成 ------------------------------------------------------------------By remark Eric
    --        SELECT 
    --        	@sIsMainCompInvolve = COUNT(*)
    --        FROM
    --        	#sForeignTranAgent otc
    --        INNER JOIN
    --        	mAgent oc ON otc.wAgentCodeIn = oc.wAgentCodeIn
    --        AND
    --        	--oc.wMain = 1 AND otc.wRatio > 0
				--otc.wRatio > 0
	*/
    -----------------------------------------------------------------------------------------------------------------------------------
*/
	-----------------------------------------------------------------------------------------------------------------------------------
	
	/*
			--remark by Eric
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
                wRemark = CASE WHEN wStatusForeign = '5' THEN ISNULL(wRemark + CHAR(13), '') + '加彩' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, 2, 2) AS NVARCHAR(30)) + '萬, ' + wCapitalTempRemark ELSE wRemark END
			FROM 
				#sForeignTranDtl tmp 
			LEFT JOIN
				mCompany c ON tmp.wGameSite = c.wCompNo
            WHERE
            	@sIsMainCompInvolve = 0 OR c.wCompNo IS NULL
	--*/
             ----------------------------------------------------------------------------------------------------------------------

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
            
   	SELECT 
       	@sForeignSite = CASE WHEN ISNULL(wNewGameSite, '') = '' THEN wGameSiteName ELSE wNewGameSite END, 
        --@sForeignTranMultiplyPercentage = wMutiplyPercentage,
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

        --@sDtlIsMainIntroduce = wIsMainIntroduce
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
           	DECLARE @sRtnForeignTranRefNo BIGINT
            DECLARE @sUpdBy BIGINT;
            SELECT @sUpdBy = wUpdBy FROM #sForeignTranDtl;

			INSERT INTO eForeignTran (
            	wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, 
                wAgentCodeIn, wStatus, wStatusSMS, 
	            wCapital, wRolling, wWinLoss,
                wUpdBy, wUpdDt,  wRefNo, wStartDate, wEndDate, wLastSeqNo,
				wForeignType,wForeignTourNo,
				wCurrCode,wGameSiteCode,
				wCustomerRID,wCustCName,wCustExtID,wCustExtName,wCompCommRate,wCompDrinkRate,
				wCompDiscountRebateRate
                )
            SELECT
            	wCompNo, wCageCodeIn, @sCurrentDateTime, @sCurrentAccountDate, @sCurrentAccountShift, f.wPeriodCodeIn,
                f.wAgentCodeIn, CASE WHEN wStatusForeign = '1' THEN '1' ELSE '2' END, 'O', 
                ftd.wCapitalAmt,0,0,--wCapital, wRolling, wWinLoss, 
                f.wUpdBy, @sCurrentDateTime,  ftd.wForeignTranRefNo,--@sForeignTranRefNo,
				f.wDate as wStartDate, null as wEndDate, 1 as wLastSeqNo,
				f.wForeignType,@sForeignTourNo,
				f.wCurrCode,ftd.wGameSiteCode,
				ftd.wCustomerRID, ftd.wCustName,ftd.wCustExtID,ftd.wCustExtName,f.wCompCommRate,f.wCompDrinkRate,f.wCompDiscountRebateRate
        	FROM
            	#sForeignTranDtl f
				INNER JOIN  #tempForeignTourDtl ftd on ftd.wForeignTourNo =  f.wForeignTourNo
			
			ORDER BY ftd.rowID
                
		
			UPDATE t SET t.wForeignTranRID = e.RowID  FROM #tempForeignTourDtl t
			INNER JOIN eForeignTran e on e.wRefNo = t.wForeignTranRefNo 
            
			SET @sForeignTranRID = (SELECT TOP 1 wForeignTranRId FROM #tempForeignTourDtl ORDER BY wForeignTranRId)
			SET @sForeignTranRID = SCOPE_IDENTITY();
            SET @sIsNewForeignTran = 1;
        END
--*/

 SELECT @pRtnCode = -1, @pErrMessage = 'B';
--/*

        SELECT TOP 1 @sForeignTranDtlRID = RowID FROM #sForeignTranDtl
		IF ISNULL(@sForeignTranDtlRID, 0) = 0 
		BEGIN -- 新增ForeignTranDtl
        	SELECT @sForeignTranDtlSeqNo = MAX(wSeqNo) FROM eForeignTranDtl WHERE RowID = @sForeignTranDtlRID
			SET @sForeignTranDtlSeqNo = ISNULL(@sForeignTranDtlSeqNo, 0)

        	--UPDATE #sForeignTranDtl SET wSeqNo = @sForeignTranDtlSeqNo + 1
                
			 INSERT INTO 
    	    	#temp (wRowNum, wForeignTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn,  wRollTranNo, wCommType, wCommRate, wTableName, 
                wPlayType, wRemark, wStatusPlace, wStatusForeign, wStatusSMS, wCapital, wCapitalCurrCode, wCapitalFxRate, wCustAmount, 
                wCustCurrCode, wCustFxRate,wSettleCurrCode, wAmount, wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, wOpenBalance, 
                wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, wCustFxRateDiv, 
                wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wOnTableCapitalAmt,wCapitalType,
				wDrinkRate, wDiscountRebateRate, wCreditDay, wExpense, wCashOut, wAirTicketRebate, wInDateTime, wOutDateTime, wAuthBy,wPoint)
        
			SELECT ROW_NUMBER() OVER(ORDER BY wSeqNo),
        		ftd.wForeignTranRID, f.wSeqNo, f.wCompNo, wCageCodeIn, @sCurrentDateTime, @sCurrentAccountDate, @sCurrentAccountShift, wGunterID, wPeriodCodeIn, 
                ftd.wGameSiteCode, wGameSiteTax, wAgentCodeIn,  wRollTranNo,  wCommType, wCommRate, wTableName, 
                wPlayType, ISNULL(wRemark, ''), wStatusPlace, wStatusForeign, '0', ftd.wCapitalAmt, wCapitalCurrCode, wCapitalFxRate, 
                wCustAmount, wCustCurrCode, wCustFxRate,wSettleCurrCode, 				
				(CASE WHEN wAmount = 0 THEN
					ftd.wCapitalAmt  
					* dbo.fnZeroThanOneElseValue(wCapitalFxRate) 
					* dbo.fnZeroThanOneElseValue(wCustFxRate) 
					/ dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)
					/ dbo.fnZeroThanOneElseValue(wCustFxRateDiv) ELSE wAmount END) as wAmount,
				wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, 
                wOpenBalance, wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, 
                wCustFxRateDiv, wCapitalTempRemark,
				--wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv,
				wCustFxRate, wCustFxRateDiv, wCapitalFxRate, wCapitalFxRateDiv,
			    wOnTableCapitalAmt,ftd.wCapitalType,
				f.wDrinkRate, f.wDiscountRebateRate, f.wCreditDay, f.wExpense, f.wCashOut, f.wAirTicketRebate, f.wInDateTime, f.wOutDateTime, f.wAuthBy,f.wPoint
	        FROM 
    	    	#sForeignTranDtl f
    		INNER JOIN  #tempForeignTourDtl ftd ON ftd.wForeignTourNo = f.wForeignTourNo

			--- Temp add by mark 2016-12-29 OP#6563
			SELECT @sRecCount = COUNT(*) FROM #temp
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE #temp SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END   

			INSERT INTO 
    	    	eForeignTranDtl (RowID, wForeignTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn,  wRollTranNo, wCommType, wCommRate, wTableName, 
                wPlayType, wRemark, wStatusPlace, wStatusForeign, wStatusSMS, wCapital, wCapitalCurrCode, wCapitalFxRate, wCustAmount, 
                wCustCurrCode, wCustFxRate,wSettleCurrCode, wAmount, wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, wOpenBalance, 
                wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, wCustFxRateDiv, 
                wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wOnTableCapitalAmt,wCapitalType,
				wDrinkRate, wDiscountRebateRate, wCreditDay, wExpense, wCashOut, wAirTicketRebate, wInDateTime, wOutDateTime, wAuthBy,wPoint)

			SELECT t.RowID, wForeignTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn,  wRollTranNo, wCommType, wCommRate, wTableName, 
                wPlayType, wRemark, wStatusPlace, wStatusForeign, wStatusSMS, wCapital, wCapitalCurrCode, wCapitalFxRate, wCustAmount, 
                wCustCurrCode, wCustFxRate,wSettleCurrCode, wAmount, wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, wOpenBalance, 
                wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, wCustFxRateDiv, 
                wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wOnTableCapitalAmt,wCapitalType,
				wDrinkRate, wDiscountRebateRate, wCreditDay, wExpense, wCashOut, wAirTicketRebate, wInDateTime, wOutDateTime, wAuthBy,wPoint 
			FROM #temp t
			
			/*
			--- Auto Add Whole Tour Customer Opening Detail
			if (@sAddCustType = 'Y') 
			BEGIN
				--- Add Agent Detail (default: FOREIGN)
				INSERT INTO 
    	    			eForeignTranAgent(wForeignTranRID, wAgentCodeIn, wParticipantName, wParticipantType, wRatio, wCommRate, wUpdBy, wUpdDt)
        			SELECT 
						ftd.wForeignTranRID, '', '海外賭場', 'FOREIGN', 0, 0, f.wUpdBy, f.wUpdDt
    				FROM 
        				#sForeignTranDtl f
    				INNER JOIN  #tempForeignTourDtl ftd on ftd.wForeignTourNo = f.wForeignTourNo
				--- Add Agent Detail (default: FOREIGN)
				INSERT INTO 
    	    			eForeignTranAgent(wForeignTranRID, wAgentCodeIn, wParticipantName, wParticipantType, wRatio, wCommRate, wUpdBy, wUpdDt)
        			SELECT 
						ftd.wForeignTranRID, '', '公司', 'COMP', 0, 0, f.wUpdBy, f.wUpdDt
    				FROM 
        				#sForeignTranDtl f
    				INNER JOIN  #tempForeignTourDtl ftd on ftd.wForeignTourNo = f.wForeignTourNo
			END          
			*/

        	--SET @sForeignTranDtlRID = SCOPE_IDENTITY();
			SET @sForeignTranDtlRID = (SELECT TOP 1 rowId FROM eForeignTranDtl ORDER BY wCurDateTime DESC)

			/*
            -- 續場更新 IOU * 拖數 = SIOU Amount --------------------------------
            IF @sForeignTranDtlSeqNo > 1 BEGIN
            	DECLARE
                	@sIOUTotalAmount		NUMERIC(18, 4) = 0
                    
                SELECT @sForeignTranSPIOURefNo = wSPIOURefNo FROM eForeignTran WHERE RowID = @sForeignTranRID    
                    
				SELECT
                	@sIOUTotalAmount = SUM(wAmount)
                FROM
                	eIOUTran iou WITH (NOLOCK)
                WHERE
                	iou.wSPIOURefNo = @sForeignTranSPIOURefNo
                AND
                	RIGHT(iou.wTranType, 1) = 'O'

				UPDATE
                	eSpecialIOUTran
                SET
                	wAmountHKD = @sIOUTotalAmount, --* @sForeignTranMultiplyPercentage,
                    --remark by me   wRemark = wRemark + '[系統修改, ' + CONVERT(VARCHAR(50), @sCurrentDateTime, 21) + '續場修改金額:' + CAST(@sIOUTotalAmount * @sForeignTranMultiplyPercentage AS VARCHAR(50)) + ']' + CHAR(13)
					wRemark = wRemark + '[系統修改, ' + CONVERT(VARCHAR(50), @sCurrentDateTime, 21) + '續場修改金額:' + CAST(@sIOUTotalAmount AS VARCHAR(50)) + ']' + CHAR(13)
                WHERE
                	wRefNo = @sForeignTranSPIOURefNo
                AND
                	RIGHT(wTranType, 1) = 'O'
            END			
            -- END 續場更新 IOU * 拖數 = SIOU Amount ----------------------------
			*/
		END
        ELSE BEGIN -- 修改ForeignTranDtl
        	SELECT @sForeignTranRID = wForeignTranRID FROM #sForeignTranDtl;
            
            -- !!!!! Seems useless, check later ----------------
        	UPDATE 
            	ot
            SET
            	wCustomerRID = otd.wCustomerRID,
                wAgentCodeIn = otd.wAgentCodeIn,
                --wCapitalHKD = otd.wCapital, 
                --wRollingHKD = otd.wRolling, 
                --wWinLossHKD = otd.wWinLoss
				wCapital = otd.wCapital, 
                wRolling = otd.wRolling, 
                wWinLoss = otd.wWinLoss,
				wCustExtID = otd.wCustExtId,
				wCustExtName = otd.wCustExtName,
				wCompCommRate = otd.wCompCommRate,
				wCompDrinkRate = otd.wCompDrinkRate,
				wCompDiscountRebateRate = otd.wCompDiscountRebateRate,
				wGameSiteCode = otd.wGameSite
            FROM
            	eForeignTran ot
            INNER JOIN
            	#sForeignTranDtl otd ON ot.rowID = otd.wForeignTranRID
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
			-- END !!!!! Seems useless, check later ----------------
            
			UPDATE ot SET 
            	wCustomerRID = tmp.wCustomerRID,
                wCustCName = tmp.wCustCName
            FROM
            	eForeignTran ot 
            INNER JOIN
            	#sForeignTranDtl tmp ON ot.RowID = tmp.wForeignTranRID
            WHERE
            	tmp.wSeqNo = 1
            AND
            	(ot.wCustomerRID = tmp.wCustomerRID OR ot.wCustCName = tmp.wCustCName)

			---edit record
	        UPDATE
            	otd
            SET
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
                --wIntroducer = tmp.wIntroducer, 
                wRollTranNo = tmp.wRollTranNo, 
                --wMutiplyPercentage = tmp.wMutiplyPercentage, 
                wCommType = tmp.wCommType, 
               
                wTableName = tmp.wTableName, 
                wPlayType = tmp.wPlayType, 
                wRemark = ISNULL(tmp.wRemark,''), 
                wStatusPlace = tmp.wStatusPlace, 
                wStatusForeign = tmp.wStatusForeign, 
                wStatusSMS = tmp.wStatusSMS, 
                wCapital = tmp.wCapital, 
                wCapitalTemp = tmp.wCapitalTemp,
                wCapitalTempSMS = tmp.wCapitalTempSMS,
                wCapitalCurrCode = tmp.wCapitalCurrCode, 
              
                wCustAmount = tmp.wCustAmount, 
                wCustCurrCode = tmp.wCustCurrCode, 
               
				wSettleCurrCode=tmp.wSettleCurrCode,
                wAmount = tmp.wAmount, 
			    wRolling = tmp.wRolling, 
                wWinLoss = tmp.wWinLoss, 
                wUpdBy = tmp.wUpdBy, 
                wUpdDt = tmp.wUpdDt,
                wStartBy = tmp.wStartBy,
                wEndBy = tmp.wEndBy,
                wSendAgentSMS = tmp.wSendAgentSMS,
                wOpenBalance = tmp.wOpenBalance,
                wOpenBalanceRemark = tmp.wOpenBalanceRemark,
				wGunterLogin = tmp.wGunterLogin, 
                wGunterPassword = tmp.wGunterPassword, 
                wExternalAgentCodeName = tmp.wExternalAgentCodeName, 
                wFollowStaff = tmp.wFollowStaff, 
           
                wCapitalTempRemark = tmp.wCapitalTempRemark,
               
                wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,
				wCapitalType = tmp.wCapitalType,
				wExpense = tmp.wExpense,
				wCashOut = tmp.wCashOut,
				wCommRate = tmp.wCommRate,
				wDrinkRate = tmp.wDrinkRate, 
				wAirTicketRebate = tmp.wAirTicketRebate,
				wDiscountRebateRate = tmp.wDiscountRebateRate,
				wCreditDay = tmp.wCreditDay,

				wCapitalFxRate = tmp.wCapitalFxRate, 
				wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
				wCustFxRate = tmp.wCustFxRate,  
                wCustFxRateDiv = tmp.wCustFxRateDiv,

				wCustToCompFxRate = tmp.wCustFxRate, 
                wCustToCompFxRateDiv = tmp.wCustFxRateDiv,
                wCapitalToCompFxRate = tmp.wCapitalFxRate,
                wCapitalToCompFxRateDiv = tmp.wCapitalFxRateDiv,
				/*
				客與公司Rate should be the same
				--wCustToCompFxRate = tmp.wCustToCompFxRate, 
    --            wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
    --            wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,
    --            wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
				*/
				wInDateTime = tmp.wInDateTime,
				wOutDateTime = tmp.wOutDateTime,
				wAuthBy = tmp.wAuthBy,
				wPoint = tmp.wPoint
	        FROM 
            	eForeignTranDtl otd
            INNER JOIN
    	    	#sForeignTranDtl tmp ON otd.RowID = tmp.RowID

			--Add by Jacky 2014-10-10 for sync the record -- 
			UPDATE 
				otd
			SET 
				wCreditDay = tmp.wCreditDay
			   ,wCommRate = tmp.wCommRate
			   ,wDrinkRate = tmp.wDrinkRate
			   ,wDiscountRebateRate = tmp.wDiscountRebateRate
			   ,wAirTicketRebate = tmp.wAirTicketRebate
			FROM 
				eForeignTranDtl otd
			INNER JOIN 
				#sForeignTranDtl tmp
				ON otd.RowID != tmp.RowID
				and otd.wForeignTranRID = tmp.wForeignTranRID
			-------------------------------------------------

        END

		--*/
        -- END eForeignTran, suppose only 1 row data for each call ---------------------------------------------
--*/
 SELECT @pRtnCode = -1, @pErrMessage = 'C';

--/*
		-- ADMIN Mode -----------------------------------------------------------------------------------------------
		UPDATE
			otd
        SET
			wCapitalCurrCode = tmp.wCapitalCurrCode,
			wCapitalFxRate = tmp.wCapitalFxRate,
            wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
            wCapitalToCompFxRate = tmp.wCapitalToCompFxRate, 
            wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
        	wCustCurrCode = tmp.wCustCurrCode,
            wCustFxRate = tmp.wCustFxRate,
            wCustFxRateDiv = tmp.wCustFxRateDiv,
            wCustToCompFxRate = tmp.wCustToCompFxRate, 
            wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
			wAmount = dbo.fnZeroThanOneElseValue(otd.wCapital) * dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRateDiv),
			wCommType = tmp.wCommType,
			wCommRate = tmp.wCommRate,
			wDrinkRate = tmp.wDrinkRate,
			wCreditDay = tmp.wCreditDay,
			wDiscountRebateRate = tmp.wDiscountRebateRate,
			wAirTicketRebate = tmp.wAirTicketRebate	
            --wMutiplyPercentage = tmp.wMutiplyPercentage,
            --wIntroducer = tmp.wIntroducer
        FROM
          	eForeignTranDtl otd
        INNER JOIN
           	#sForeignTranDtl tmp ON otd.wForeignTranRID = tmp.wForeignTranRID
        WHERE
           	tmp.wIsAdminMode = 'Y'
        AND
        	otd.RowID != tmp.RowID
            
		UPDATE
			otd
        SET
        	wStatusForeign = CASE tmp.wStatusForeign 
            					WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
								WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
								WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
								ELSE tmp.wStatusForeign END,
            wStatusPlace = '2'
        FROM
          	eForeignTranDtl otd
        INNER JOIN
           	#sForeignTranDtl tmp ON otd.wForeignTranRID = tmp.wForeignTranRID
        WHERE
           	tmp.wIsAdminMode = 'Y'

        -- END ADMIN Mode -------------------------------------------------------------------------------------------

		-- UPDATE HEADER --------------------------------------------------------------------------------------------
		SELECT 
			TOP 1
			@sForeignTranSPIOURefNo = iou.wSPIOURefNo 
		FROM 
			#sForeignTranDtl tmp
		INNER JOIN
			eRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = tmp.wRollTranNo
		INNER JOIN
			eIOUTran iou WITH (NOLOCK) ON rtd.wIOURefNo = iou.wRefNo
		WHERE 
			rtd.wSetType = 'KEY'
		AND 
			RIGHT(iou.wTranType,1) = 'O' AND ISNULL(iou.wSPIOURefNo, '') != ''

		IF ISNULL(@sForeignTranSPIOURefNo, '') = '' BEGIN
			SELECT @sForeignTranSPIOURefNo = wSPIOURefNo FROM #sForeignTranDtl;
		END
		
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
				/* remark by me
				wCapitalHKD = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wRollingHKD = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wWinLossHKD = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				*/
				wCapital = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wRolling = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wWinLoss = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				-- 第一場的來貨人
				--wIntroducer = MAX(CASE WHEN wSeqNo = 1 THEN wIntroducer ELSE '0' END),
				--wMutiplyPercentage = MAX(CASE WHEN wSeqNo = 1 THEN wMutiplyPercentage ELSE '0' END),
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
		/*
			wCapitalHKD = ISNULL(otd.wCapitalHKD, 0),
			wRollingHKD = ISNULL(otd.wRollingHKD, 0),
			wWinLossHKD = ISNULL(otd.wWinLossHKD, 0),*/
		    wCapital = ISNULL(otd.wCapital, 0),
			wRolling = ISNULL(otd.wRolling, 0),
			wWinLoss = ISNULL(otd.wWinLoss, 0),
			--wIntroducer = otd.wIntroducer,
			--wRefNo = ISNULL(@sForeignTranRefNo, ''),
			wSPIOURefNo = ISNULL(@sForeignTranSPIOURefNo, ''),
			--wMutiplyPercentage = ISNULL(otd.wMutiplyPercentage, 0),
			wStatus = CASE 
						WHEN wLastStatusForeign = '1' OR (wLastStatusForeign ='6' AND wLastStatusPlace='2') OR wLastStatusForeign = '9' THEN '1' 
						WHEN wLastStatusForeign BETWEEN 2 AND 5 OR (wLastStatusForeign ='6' AND wLastStatusPlace='1') THEN '2'
						WHEN wLastStatusForeign = '10' THEN '3'
						WHEN wLastStatusForeign = '11' THEN '4' 
                        ELSE '1' END,
			wCompCommRate = @sForeignCompCommRate,
			wCompDrinkRate = @sForeignCompDrinkRate, 
			wCompDiscountRebateRate = @sForeignCompDiscountRebateRate,
            --wIsMainIntroduce = @sDtlIsMainIntroduce,
			wLastSeqNo = ISNULL(otd.wLastSeqNo, 0)
		FROM
			eForeignTran ot
		LEFT JOIN
			cteUpdateHeader otd ON ot.RowID = otd.wForeignTranRID
		WHERE
			ot.RowID = @sForeignTranRID
            
        -- When ot.wStatus updated to 1 CALL SP TO REMOVE SIOU & 凍結存款 -------------------------------------------
        
        -- END When ot.wStatus updated to 1 CALL SP TO REMOVE SIOU & 凍結存款 ---------------------------------------
        
		-- END UPDATE HEADER ----------------------------------------------------------------------------------------
   --*/
   -- Update eForeignTranDtlInOut

    SELECT @pRtnCode = -1, @pErrMessage = 'EEE' 
   
		IF (SELECT COUNT(*) FROM #sForeignTranDtlInOut) > 0 BEGIN
   				--- New
				INSERT INTO eForeignTranDtlInOut

					( wForeignTranDtlRID, wCurDateTime, wInOutType, wAmount,wCustFxRate,wCustFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv,
					  wCustToForeignSiteFxRate, wCustToForeignSiteFxRateDiv, wExpType, wRemark, wUpdBy, wUpdDt,
					  wCustomerRID,wCustExtID,wCustExtName,wForeignTourNo)

				SELECT @sForeignTranDtlRID, GETDATE(), wInOutType,  wAmount,wCustFxRate,wCustFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv,
					   wCustToForeignSiteFxRate, wCustToForeignSiteFxRateDiv, wExpType, wRemark, wUpdBy, GETDATE(),
					   @sCustomerRID,wCustExtID,wCustExtID,@sForeignTourNo
					FROM #sForeignTranDtlInOut WHERE wRecordState = 0


				---------------------

				--- Update
				UPDATE 
					eFTD 
				SET 
					 wForeignTranDtlRID=tFTD.wForeignTranDtlRID,  
					 wInOutType=tFTD.wInOutType, 
					 wExpType =tFTD.wExpType,
					 wAmount=tFTD.wAmount, 
					 wCustFxRate=tFTD.wCustFxRate, 
					 wCustFxRateDiv=tFTD.wCustFxRateDiv, 
					 wCustToCompFxRate=tFTD.wCustToCompFxRate, 
					 wCustToCompFxRateDiv=tFTD.wCustToCompFxRateDiv, 
					 wCustToForeignSiteFxRate=tFTD.wCustToForeignSiteFxRate, 
					 wCustToForeignSiteFxRateDiv=tFTD.wCustToForeignSiteFxRateDiv, 
					 wRemark=tFTD.wRemark,
					 wCustomerRID = tFTD.wCustomerRID,
					 wCustExtID =  tFTD.wCustExtID,
					 wCustExtName =   tFTD.wCustExtName,
					 wUpdBy=tFTD.wUpdBy, 
					 wUpdDt=tFTD.wUpdDt
				FROM 
					eForeignTranDtlInOut AS eFTD inner join #sForeignTranDtlInOut AS tFTD ON eFTD.RowID=tFTD.RowID and tFTD.wRecordState=1 
				

				
				---------------------
				--- Delete
				--DELETE eForeignTranDtlInOut FROM eForeignTranDtlInOut eFTD INNER join #sForeignTranDtlInOut as tFTD on eFTD.RowID=eFTD.RowID  where   tFTD.wRecordState = 2  

				DELETE FROM eForeignTranDtlInOut WHERE rowID in (SELECT rowId FROM #tmpDeletedForeignTranDtlInOut )
				
		END 

   --End eForeignTranDtlInOut
   SELECT @pRtnCode = -1, @pErrMessage = 'E' ;
   --/*    
        -- eForeignTranComp & Admin Mode ----------------------------------------------------------------------------
		IF (@sForeignTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') BEGIN
            DELETE eForeignTranAgent WHERE wForeignTranRID = @sForeignTranRID
	
				DECLARE  @cuForeignTranDtlRID bigint
				DECLARE cuForeignTour CURSOR local static read_only		
				FOR 
					SELECT DISTINCT(wForeignTranRID) FROM #tempForeignTourDtl WHERE wForeignTourNo = @sForeignTourNo 
				
				OPEN cuForeignTour
				FETCH NEXT FROM cuForeignTour INTO @cuForeignTranDtlRID 
				WHILE (@@FETCH_STATUS = 0)
				BEGIN		
					 INSERT INTO 
    	    			eForeignTranAgent(wForeignTranRID, wAgentCodeIn, wParticipantName, wParticipantType, wRatio, wCommRate, wUpdBy, wUpdDt)
        			SELECT 
						@cuForeignTranDtlRID, (case when tmp.wParticipantName<>'' then '' else tmp.wAgentCodeIn end) , tmp.wParticipantName, tmp.wParticipantType, tmp.wRatio, tmp.wCommRate, tmp.wUpdBy, tmp.wUpdDt
    				FROM 
        				#sForeignTranAgent tmp	

					FETCH NEXT FROM cuForeignTour INTO @cuForeignTranDtlRID 
				END

				CLOSE cuForeignTour
				DEALLOCATE cuForeignTour
    
        END
        -- END eForeignTranComp & Admin Mode -----------------------------------------------------------------
    --*/

	 SELECT @pRtnCode = -1, @pErrMessage = 'F';
	--/*    
        -- eForeignTranIOU
        IF ISNULL(@sForeignTranRollTranNo,'') != '' BEGIN
	        SELECT 
            	wIOURID = iou.RowID, wIOURefNo = iou.wRefNo, wIOUType = iou.wIOUType,
                wSPIOURID = siou.RowID, wSPIOURefNo = siou.wRefNo
                INTO #sIOUTran 
            FROM 
            	eIOUTran iou
            LEFT JOIN
            	eSpecialIOUTran siou ON iou.wSPIOURefNo = siou.wRefNo AND RIGHT(siou.wTranType, 1) = 'O'
            WHERE 
            	RIGHT(iou.wTranType, 1) = 'O' 
            AND 
            	iou.wRefNo IN (SELECT DISTINCT wIOURefNo FROM eRollTranDtl rtd WITH (NOLOCK) WHERE wTranNo = @sForeignTranRollTranNo)
			
			/*
            -- Check any changes
            DECLARE @sCheckIOUAnyChanges		INT = 0
            SELECT
            	@sCheckIOUAnyChanges = COUNT(*)
            FROM
            	#sIOUTran iou
            INNER JOIN
            	eForeignTranIOU otiou 
            ON 
            	otiou.wForeignTranDtlRID = @sForeignTranDtlRID AND 
                ISNULL(otiou.wSPIOURID,0) = ISNULL(iou.wSPIOURID,0) AND 
                ISNULL(otiou.wSPIOURefNo,'') = ISNULL(iou.wSPIOURefNo,'') AND
                ISNULL(otiou.wIOURID,0) = ISNULL(iou.wIOURID,0) AND
                ISNULL(otiou.wIOURefNo,'') = ISNULL(iou.wIOURefNo,'') AND
                ISNULL(otiou.wIOUType,'') = ISNULL(iou.wIOUType,'')
            
            IF (SELECT COUNT(*) FROM #sIOUTran) != @sCheckIOUAnyChanges BEGIN
            	DELETE eForeignTranIOU WHERE wForeignTranDtlRID = @sForeignTranDtlRID;
                
            	INSERT INTO 
                	eForeignTranIOU(wForeignTranDtlRID, wSPIOURID, wSPIOURefNo, wIOURID, wIOUType, wIOURefNo, wUpdBy, wUpdDt)
		        SELECT 
        			@sForeignTranDtlRID, wSPIOURID, wSPIOURefNo, wIOURID, wIOUType, wIOURefNo, @sForeignTranUpdBy, @sForeignTranUpdDt 
		        FROM 
        			#sIOUTran
            END
			*/
        END
	--*/
	 SELECT @pRtnCode = -1, @pErrMessage = 'G';
        
        SET @pRtnCode = 0;
      
		IF (isnull(@sForeignTranRID,'') != '' )
		BEGIN
		  SET @pErrMessage = @sForeignTranDtlRID;
		   --SELECT @pRtnCode = -1, @pErrMessage = 'H';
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

    -- Create Settle Record
    /*
    IF @sIsNewForeignTran = 1 AND FALSE 
	BEGIN
	    DECLARE 
		   	@sSettleRtnCode		INT,
        	@sSettleErrMsg		NVARCHAR(2000)
		EXEC [spa].[eForeignSettleProcess] @sForeignTranRID, 'N', @sSettleRtnCode OUTPUT, @sSettleErrMsg OUTPUT
    END
    */
    -- END Create Settle Record

    -- Clean XML document In db
    EXEC sp_xml_removedocument @sDocHandleForeignTranDtl
    EXEC sp_xml_removedocument @sDocHandleForeignTranAgent
	EXEC sp_xml_removedocument @sDocHandleForeignTranDtlInOut


	if object_id('tempdb..#tempForeignTourDtl') is not null
    drop table #tempForeignTourDtl
	if object_id('tempdb..#tmpDeletedForeignTranDtlInOut') is not null
    drop table #tmpDeletedForeignTranDtlInOut

	--IF EXISTS(SELECT 1 FROM #tempForeignTourDtl) 
	--	DROP TABLE #tempForeignTourDtl
	--IF EXISTS(SELECT 1 FROM #tmpDeletedForeignTranDtlInOut) 
	--	DROP TABLE #tmpDeletedForeignTranDtlInOut    

END
GO
