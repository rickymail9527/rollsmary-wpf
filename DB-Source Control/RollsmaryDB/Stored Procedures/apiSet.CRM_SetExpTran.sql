SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[CRM_SetExpTran]
	(
		/*
			exec  [apiSet].[CRM_SetExpTran]
		*/
         @pRowID			BIGINT,				-- ACS RowID
         @pCRMRefSysId		VARCHAR(40),		-- CRM Record ID
         @pCompNo			INT,
         @pAgentCodeIn		VARCHAR(14),
         @pCustName			NVARCHAR(30),
         @pExpenseDateTime	DATETIME2(7),
         @pInvoiceDatetime	DATETIME2(7),
         @pExpType			VARCHAR(2),
         @pRoomNo			VARCHAR(200),
         @pUnit				INT,
		 @pPrice			NUMERIC(18,4),
         @pExpDesc			NVARCHAR(200),
		 @pAmount			NUMERIC(18,4),
         @pAmountActual_CRM	NUMERIC(18,4),		-- CRM Actual expense Amount
         @pVoucherNo		NVARCHAR(400),
         @pCardNo			VARCHAR(100),
         @pExtUpdBy			NVARCHAR(50),
         @pRemark			NVARCHAR(500),
		 @pAuthorizerName	NVARCHAR(200)='',
		 @pExpCategory		NVARCHAR(20)='',
		 @pIsDeposit		CHAR(1) = 'N',
		 @pIsDepositDone	CHAR(1) = 'N',
		 @pAcsId_In			bigint OUTPUT,		-- return ACS Rowid
	     @pErrCode_In		INT = 0 OUTPUT,
	     @pErrMsg_In		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eExpTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
			
		DECLARE 
			@dXmlRowId BIGINT,
			@dAgentLineGrp AS nvarchar(10),
			@dAgentCodeIn AS varchar(14),
			@vXML					XML
	    
		DECLARE 
	        @sErrorNum		INT, 
	        @xstate			INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog	INT,
	        @sErrMessageLog NVARCHAR(4000),
			@sLogXML		XML,
			@sErrMsg		nvarchar(max)
			    
	    DECLARE @sReturn TABLE (
	    	RowID		BIGINT,
			wErrCode	INT,
			wErrMsg		NVARCHAR(200)
	    )
		-- dbml
		--SELECT * FROM @sReturn; RETURN
		
		set @sProcedureName = OBJECT_NAME(@@PROCID)
		SELECT @sLogXML =( Select 
							 pRowID=CAST(@pRowID AS BIGINT),
							 pCRMRefSysId=@pCRMRefSysId,	
							 pCompNo=@pCompNo,
							 pAgentCodeIn=@pAgentCodeIn,	
							 pCustName=@pCustName,		
							 pExpenseDateTime=@pExpenseDateTime,
							 pInvoiceDatetime=@pInvoiceDatetime,
							 pExpType=@pExpType,			
							 pRoomNo=@pRoomNo,			
							 pUnit=@pUnit,				
							 pPrice=@pPrice,			
							 pExpDesc=@pExpDesc,			
							 pAmount=@pAmount,			
							 pAmountActual_CRM=@pAmountActual_CRM,	
							 pVoucherNo=@pVoucherNo,		
							 pCardNo=@pCardNo,			
							 pExtUpdBy=@pExtUpdBy,			
							 pRemark=@pRemark,
							 pAuthorizerName=@pAuthorizerName
			 			FOR XML RAW ('Record'), ROOT ('DataSet') )

		SET @pErrMsg_In ='';
		---------------------------------------------------------------------------		
		-- Checking
		IF (Select count(*) From mCompany Where wCompNo=@pCompNo And wStatus='A')=0 BEGIN
			SET @pErrCode_In = 1;				
			SET @pErrMsg_In = 'Company number not exists'
			goto ERRHANDLE;	
		END
		IF (Select count(*) From mAgent Where wAgentCodeIn=@pAgentCodeIn And wType IN ('AGENT','STORE','STOREC') And wStatus='A')=0 BEGIN
			SET @pErrCode_In = 2;				
			SET @pErrMsg_In = 'Agent number not exists'
			goto ERRHANDLE;	
		END
		IF (@pCRMRefSysId='') BEGIN
			SET @pErrCode_In = 6;
            SET @pErrMsg_In = 'RefSysId does not exists'
			goto ERRHANDLE;	
		END
				
		---------------------------------------------------------------------------	
		DECLARE @sXML XML,
				@sActionType CHAR(1),
				@sMainCompNo INT = 10,
				@sNonceToken VARCHAR(64) = '',
				@sTranNo VARCHAR(14)='',
				@sCurrCode VARCHAR(3)=''
				--@sErrCode_In INT = 0,
				--@sErrMsg_In NVARCHAR(200) = ''
		
		IF (@pCRMRefSysId != '') BEGIN	--- CRM Record Id existed
			IF EXISTS (SELECT RowID FROM eExpTran WHERE wReferId = @pCRMRefSysId and wExpGroup='CRM' ) AND (@pIsDeposit != 'Y') BEGIN
				-- Rollsmary CRM, 按金既話, 要Keep Transaction History, 就唔好理個 Booking ReferRid 喇
				--SET @pRowID = (Select RowID	FROM eExpTran WHERE wReferId = @pCRMRefSysId); 
				SELECT @pRowID=RowID, @sTranNo=wTranNo	FROM eExpTran WHERE wReferId = @pCRMRefSysId and wExpGroup ='CRM'
				SET @sActionType = 'U'
			END
			ELSE BEGIN
				SET @sActionType = 'I'
			END
		END
		ELSE BEGIN		-- 理論上是不會有非CRM transaction 出現
			IF EXISTS (SELECT RowID FROM eExpTran WHERE RowID = @pRowID) BEGIN
				SET @sActionType = 'U'
			END
			ELSE BEGIN
				SET @sActionType = 'I'
			END			
		END
		
		DECLARE @sDefaultMainCompNo int,
				@sDate Date,
				@sCageCodeIn VARCHAR(14), 
				@sYearMth VARCHAR(6),				
				@sCompShift CHAR(1), @sPeriodCodeIn VARCHAR(14),
				@sExpTypeCode VARCHAR(30) ='',
				@sExpTargetCode VARCHAR(30) ='',
				@sExpCode VARCHAR(30) ='',
				@sFxRateHKD NUMERIC(12,6),
				@sFxRateRMB NUMERIC(12,6)

		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(@pCompNo, '')
		Select TOP 1 @sCageCodeIn = wCageCodeIn FROM mCage c WHERE wCompNo = @pCompNo AND wStatus = 'A' ORDER BY c.wCageCodeIn;
		---------------------------------------------------------------------------
		--- if before 8點, wDate is 上一日, otherwise, current date
		SET @sDate = convert(date, @pExpenseDateTime);
		SET @sDate = (CASE WHEN convert(int, convert(varchar(2), @pExpenseDateTime, 108)) < 8 THEN dateadd(day, -1, @sDate) ELSE @sDate END);

		---------------------------------------------------------------------------
		--- Comp Shift (if not exist, create the period)
		IF (Select count(*) FROM eCompShift WHERE wCompNo = @pcompNo AND wLineGrp = '' AND wDate=@sDate) =0 BEGIN			
			exec spqGetCompPeriod @sDefaultMainCompNo, @pCompNo, @sDate, 'Y', 'N'
			SELECT @sCompShift = '1'
		END
		ELSE BEGIN
			SET @sCompShift = (Select top 1 wShift FROM eCompShift WHERE wCompNo = @pcompNo AND wLineGrp = '' AND wDate=@sDate Order by wShift desc);
		END
		Select top 1 @sPeriodCodeIn = wPeriodCodeIn, @sYearMth = wYear+wMonth
			FROM mSettlePeriod WHERE wCompNo = @pCompNo AND @sDate BETWEEN wStartDate AND wEndDate;
		---
		IF (isnull(@sPeriodCodeIn,'') = '') BEGIN
			SET @pErrCode_In = 3;	
			SET @pErrMsg_In = 'Settle Period CodeIn not exists'
			goto ERRHANDLE;	
		END

		---------------------------------------------------------------------------
		-- check the month end process or not
		Declare @sIsEnable_ImportCRMExp_AfterMthEnd CHAR(1)='N';
		SET @sIsEnable_ImportCRMExp_AfterMthEnd = isnull((Select wValue From mSysTable Where wItemCode = 'IS_ENABLE_IMPORTCRMEXP_AFTERMTHEND'),'N')
		IF (Select count(*) from eSettleTran Where wSettleLineGrp='' And wYearMth = isnull(@sYearMth,'')) > 0 BEGIN 
			IF (@sIsEnable_ImportCRMExp_AfterMthEnd ='N') BEGIN
				IF (@sActionType ='U') BEGIN
					IF (Select count(*) From eExpTran Where RowID = @pRowID 
							And (wCompNo != @pCompNo Or wAgentCodeIn != @pAgentCodeIn Or wPeriodCodeIn != @sPeriodCodeIn Or wAmount != @pAmount))>0 BEGIN
						SET @pErrCode_In = 5;	
						SET @pErrMsg_In = 'Month End already existed (cannot change any related grpFooter)'
						goto ERRHANDLE;	
					END
				END
				ELSE BEGIN
					SET @pErrCode_In = 4;	
					SET @pErrMsg_In = 'Month End already existed (cannot add expense)'
					goto ERRHANDLE;	
				END
			END
		END
		
		---------------------------------------------------------------------------
		--- Get Expense Type
		--- 7 機票, 8 私人飛機, 9 機場VIP通道, 10 遊艇, 12 演唱會, 13 水舞間, 14 高爾夫球場, 15 銀河電影院戲票, 18 短期活動門票, 22 流動登機服務, 23 房間消費
		SET @sExpTypeCode = (CASE	WHEN @pExpType ='1' THEN 'HOTEL' WHEN @pExpType ='3' THEN 'CAR'	WHEN @pExpType ='4' THEN 'DRINK'
									WHEN @pExpType ='5' THEN 'SHIP'	WHEN @pExpType ='6' THEN 'HP' WHEN @pExpType ='7' THEN 'TICKET 2'
									WHEN @pExpType ='8' THEN 'TICKET 2'	WHEN @pExpType ='9' THEN 'OTHER' WHEN @pExpType ='10' THEN 'OTHER'
									WHEN @pExpType ='12' THEN 'TICKET 2' WHEN @pExpType ='13' THEN 'TICKET 1' WHEN @pExpType ='14' THEN 'OTHER'
									WHEN @pExpType ='15' THEN 'TICKET 1' WHEN @pExpType ='18' THEN 'TICKET 2' WHEN @pExpType ='22' THEN 'OTHER'
									WHEN @pExpType ='23' THEN 'OTHER'
									ELSE 'OTHER' END
							)
		SET @sExpTargetCode = (CASE	WHEN @pExpType ='7' THEN '1000000020'
									WHEN @pExpType ='8' THEN '1000000020' WHEN @pExpType ='9' THEN '1000000017' WHEN @pExpType ='10' THEN '1000000017'
									WHEN @pExpType ='12' THEN '1000000037' WHEN @pExpType ='13' THEN '1000000019' WHEN @pExpType ='14' THEN '1000000017'
									WHEN @pExpType ='15' THEN '1000000019' WHEN @pExpType ='18' THEN '1000000020'
									WHEN @pExpType ='23' THEN '1000000017'
									ELSE '' END
							  )
		SET @sExpCode = (CASE	WHEN @pExpType ='7' THEN '1000007993'
									WHEN @pExpType ='8' THEN '1000088653' WHEN @pExpType ='9' THEN '1000008228' WHEN @pExpType ='10' THEN '1000088673'
									WHEN @pExpType ='12' THEN '1000055923' WHEN @pExpType ='13' THEN '1000016996' WHEN @pExpType ='14' THEN '1000049095'
									WHEN @pExpType ='15' THEN '1000088655' WHEN @pExpType ='18' THEN '1000088870'
									WHEN @pExpType ='23' THEN '9000006562'
									ELSE '' END
						)		
		---------------------------------------------------------------------------
		--- Get Currency
		SET @sCurrCode = (Select wCurrCode From mCompany Where wCompNo = @pCompNo)
		SET @sFxRateHKD = null;
		SET @sFxRateRMB = null;

		---------------------------------------------------------------------------
		SELECT @sXML = (SELECT
					RowID = CAST(@pRowID AS BIGINT),
					wCompNo = @pCompNo,
					wCageCodeIn = @sCageCodeIn,
					wTranNo = @sTranNo,
					wDate = @sDate,
				 	wCurDateTime =dbo.fnUTC8Now(),				--@pExpenseDateTime,
					wShift = @sCompShift,
					wAgentCodeIn = @pAgentCodeIn,
					wCardCodeIn = '',
					wCustName = @pCustName,
					wShopName = '', 
					wExpTypeCode= @sExpTypeCode, 
					wExpTargetCode = @sExpTargetCode, 
					wExpCode= @sExpCode, 
					wExpSubCode1 = '',
					wCurCode = @sCurrCode,
					wRoomNo = @pRoomNo,
					wRoomCfmCode = '', 
					wRoomBookDt = NULL, 
					wRoomCheckInDt = null, 
					wRoomDeptDt = null, 
					wNight = null, 
					wUnit = @pUnit, 
					wPrice = @pPrice, 
					wRoomExpAmt = null,
					wAmount = @pAmount,
					wExpLocation = '', 
					wVoucherNo = @pVoucherNo, 
					wVoucherDt = @pExpenseDateTime, 
					wRemark = @pRemark,
					wPeriodCodeIn = @sPeriodCodeIn,
					wExpType = 'I',			
					wExpGroup = 'CRM',					
					wDedcutType = '', 
					wPrtPage = 0,
					wPrtRow = 0, 
					wTotSetAmt = 0, 
					wUpdBy = CASE WHEN ISNULL(@pAcsId_In, -1) > 0 THEN @pAcsId_In ELSE 1000001713 END, 
					wUpdDt = dbo.fnUTC8Now(), 
					wRefRid = 0,
					wReferId = @pCRMRefSysId, 
					wExpSite ='', 
					wReferUpdBy = '', 
					wEliteCodeIn = '', 
					wSettleInstantTranNo = '',
					wIsAdj = 'N', 
					wDeductType='',
					wForeignTranRefNo = '', 
					wFxRateHKD = @sFxRateHKD, 
					wFxRateRMB = @sFxRateRMB, 
					wExpDesc = @pExpDesc,
					wExtUpdBy = @pExtUpdBy,
					wAmountActual_CRM=@pAmountActual_CRM,
					wInvoiceDateTime_CRM=@pInvoiceDatetime,
					wCardNo_CRM=@pCardNo,
					wAuthorizer_CRM=@pAuthorizerName,
					wExpCategory = @pExpCategory,
					wIsDeposit = @pIsDeposit,
					wIsDepositDone = @pIsDepositDone,
					wProductCategory = '',
					wProductDetail = '',
					wBookingRid = -1,
					wBookingActionRid = -1,
					wIsDepositExposed = 'N'
			FOR XML RAW ('Record'), ROOT ('DataSet') )
    
		INSERT INTO @sReturn (RowID )
			EXEC [spa].[SetExpTran] @sXML, @sActionType, @pCompNo, @sNonceToken, @pErrCode_In OUTPUT ,@pErrMsg_In OUTPUT
			
		IF ISNULL((SELECT count(*) from @sReturn),0)>0
		BEGIN
		  SELECT TOP 1 @pAcsId_In=RowID FROM @sReturn 
		  UPDATE e set e.wErrCode =@pErrCode_In,
					e.wErrMsg =@pErrMsg_In 
		  from @sReturn e		  
		END
		ELSE
		BEGIN
			SET @pAcsId_In =0
			SET @sErrMsg = convert(nvarchar(max), @sLogXML)
			SET @sErrMsg = convert(nvarchar(max), ('pErrCode_In='+cast(@pErrCode_In as varchar) + ', pErrMsg_In='+ @pErrMsg_In+', ' +@sErrMsg))
			-- Write Log
			EXEC spa.WriteErrorLog -1, -1, @sProcedureName, @sErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END
		-- Return
		SELECT * FROM @sReturn 
		RETURN
ERRHANDLE:		
		SET @pAcsId_In =0		
		SET @sErrMsg = convert(nvarchar(max), @sLogXML)	
		SET @sErrMsg = convert(nvarchar(max), ('pErrCode_In='+cast(@pErrCode_In as varchar) + ', pErrMsg_In='+ @pErrMsg_In+', ' +@sErrMsg))
		-- Write Log
		EXEC spa.WriteErrorLog -1, -1, @sProcedureName, @sErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		SELECT * FROM @sReturn 
	END
GO
