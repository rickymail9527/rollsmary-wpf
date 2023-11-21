SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SC_SetExpTran]
(
         @pRowID			BIGINT,				-- ACS RowID
         @pRefSysId			VARCHAR(40),		-- CRM Record ID
		 @pVoucherNo		NVARCHAR(800),
         @pCompNo			INT,
         @pAgentCodeIn		VARCHAR(14),
         @pCustName			NVARCHAR(30),
		 @pDebitDate		DATE,
         @pExpenseDateTime	DATETIME2(7),
         @pExpTypeCode		VARCHAR(50),
         @pUnit				INT,
		 @pPrice			NUMERIC(18,4),
		 @pAmount			NUMERIC(18,4),
         @pAmountActual_CRM	NUMERIC(18,4),		-- CRM Actual expense Amount
         @pRemark			NVARCHAR(500),
		 @pExpCategory		NVARCHAR(20)= '',
		 @pExpGroup			VARCHAR(50) = '',
		 @pOperateion		VARCHAR(50), -- INSERT / UPDATE / REFUND
		 @pRefundRid		BIGINT,
		 @pShopName			NVARCHAR(100) = '',
		 @pProductDetail    NVARCHAR(200) = '',
		 @pCurrCode			VARCHAR(3) = '',
		 @pExpType			CHAR(1) = 'I',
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
		
		DECLARE @sCurrCode VARCHAR(3)=ISNULL(@pCurrCode, ''),
				@sExpType CHAR(1)=ISNULL(@pExpType, 'I')
		IF @sCurrCode = ''
			SET @sCurrCode = (Select wCurrCode From mCompany Where wCompNo = @pCompNo)
		IF @sExpType = ''
			SET @sExpType = 'I'
		
		SET @pProductDetail = ISNULL(@pProductDetail,'')
		
		set @sProcedureName = OBJECT_NAME(@@PROCID)
		SELECT @sLogXML =( Select 
							 pRowID=CAST(@pRowID AS BIGINT),
							 pCRMRefSysId=@pRefSysId,
							 pVoucher = @pVoucherNo,	
							 pCompNo=@pCompNo,
							 pAgentCodeIn=@pAgentCodeIn,	
							 pCustName=@pCustName,
							 pDebitDate = @pDebitDate,
							 pExpenseDateTime=@pExpenseDateTime,
							 pExpTypeCode=@pExpTypeCode,	
							 pUnit=@pUnit,				
							 pPrice=@pPrice,				
							 pAmount=@pAmount,			
							 pAmountActual_CRM=@pAmountActual_CRM,	
							 pRemark=@pRemark,
							 pExpCategory = @pExpCategory,
							 pExpGroup = @pExpGroup,
							 pOperateion = @pOperateion,
							 pRefundRid = @pRefundRid,
							 pShopName = @pShopName,
							 pProductDetail = @pProductDetail,
							 pCurrCode = @sCurrCode,
							 pExpType = @sExpType
			 			FOR XML RAW ('Record'), ROOT ('DataSet') )

		SET @pErrMsg_In ='';
		---------------------------------------------------------------------------		
		-- Checking
		IF (Select count(1) From mCompany Where wCompNo=@pCompNo And wStatus='A')=0 BEGIN
			SET @pErrCode_In = 1;				
			SET @pErrMsg_In = 'Company number not exists'
			goto ERRHANDLE;	
		END
		IF (Select count(1) From mAgent Where wAgentCodeIn=@pAgentCodeIn And wType IN ('AGENT','STORE','STOREC') And wStatus='A')=0 BEGIN
			SET @pErrCode_In = 2;				
			SET @pErrMsg_In = 'Agent number not exists'
			goto ERRHANDLE;	
		END
		IF (@pRefSysId='') BEGIN
			SET @pErrCode_In = 6;
            SET @pErrMsg_In = 'RefSysId does not exists'
			goto ERRHANDLE;	
		END
		ELSE BEGIN
			IF (@pRowID != 0) BEGIN
				IF NOT EXISTS(SELECT 1 FROM dbo.eExpTran WHERE RowID = @pRowID AND wReferId = @pRefSysId) BEGIN
					SET @pErrCode_In = 7;
					SET @pErrMsg_In = 'Incorrect ID pair for update records, check acsRowId and referenceNo please.'
					GOTO ERRHANDLE;	
				END
			END
		END
		IF (@pOperateion = 'REFUND') BEGIN
			IF NOT EXISTS(SELECT 1 FROM dbo.eExpTran et (NOLOCK) WHERE RowID = @pRefundRid AND wAmount = -1 * @pAmount) BEGIN
				SET @pErrCode_In = 7;
				SET @pErrMsg_In = 'Refund amount miss match'
				goto ERRHANDLE;	
			END
		END
		---------------------------------------------------------------------------	
		DECLARE @sXML XML,
				@sActionType CHAR(1),
				@sMainCompNo INT = 10,
				@sNonceToken VARCHAR(64) = '',
				@sTranNo VARCHAR(14)=''
				
				--@sErrCode_In INT = 0,
				--@sErrMsg_In NVARCHAR(200) = ''
		
		IF (@pRefSysId != '') BEGIN	--- CRM Record Id existed
			IF EXISTS (SELECT RowID FROM eExpTran WHERE wReferId = @pRefSysId and wExpGroup=@pExpGroup) BEGIN
				-- Rollsmary CRM, 按金既話, 要Keep Transaction History, 就唔好理個 Booking ReferRid 喇
				--SET @pRowID = (Select RowID	FROM eExpTran WHERE wReferId = @pRefSysId); 
				SELECT @pRowID=RowID, @sTranNo=wTranNo	FROM eExpTran WHERE wReferId = @pRefSysId and wExpGroup =@pExpGroup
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
				@sCageCodeIn VARCHAR(14), 
				@sYearMth VARCHAR(6),				
				@sCompShift CHAR(1), @sPeriodCodeIn VARCHAR(14),
				@sFxRateHKD NUMERIC(12,6),
				@sFxRateRMB NUMERIC(12,6)

		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(@pCompNo, '')
		Select TOP 1 @sCageCodeIn = wCageCodeIn FROM mCage c WHERE wCompNo = @pCompNo AND wStatus = 'A' ORDER BY c.wCageCodeIn;
		---------------------------------------------------------------------------
		--- Comp Shift (if not exist, create the period)
		IF (Select count(1) FROM eCompShift WHERE wCompNo = @pcompNo AND wLineGrp = '' AND wDate= @pDebitDate) =0 BEGIN			
			exec spqGetCompPeriod @sDefaultMainCompNo, @pCompNo, @pDebitDate, 'Y', 'N'
			SELECT @sCompShift = '1'
		END
		ELSE BEGIN
			SET @sCompShift = (Select top 1 wShift FROM eCompShift WHERE wCompNo = @pcompNo AND wLineGrp = '' AND wDate=@pDebitDate Order by wShift desc);
		END
		Select top 1 @sPeriodCodeIn = wPeriodCodeIn, @sYearMth = wYear+wMonth
			FROM mSettlePeriod WHERE wCompNo = @pCompNo AND @pDebitDate BETWEEN wStartDate AND wEndDate;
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
		IF (Select count(1) from eSettleTran Where wSettleLineGrp='' And wYearMth = isnull(@sYearMth,'')) > 0 BEGIN 
			IF (@sIsEnable_ImportCRMExp_AfterMthEnd ='N') BEGIN
				IF (@sActionType ='U') BEGIN
					IF (Select count(1) From eExpTran Where RowID = @pRowID 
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
		
		--- Get Currency
		SET @sFxRateHKD = null;
		SET @sFxRateRMB = null;

		---------------------------------------------------------------------------
		BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			SELECT @sXML = (SELECT
						RowID = CAST(@pRowID AS BIGINT),
						wCompNo = @pCompNo,
						wCageCodeIn = @sCageCodeIn,
						wTranNo = @sTranNo,
						wDate = @pDebitDate,
				 		wCurDateTime =dbo.fnUTC8Now(),				--@pExpenseDateTime,
						wShift = @sCompShift,
						wAgentCodeIn = @pAgentCodeIn,
						wCardCodeIn = '',
						wCustName = @pCustName,
						wShopName = @pShopName, 
						wExpTypeCode = @pExpTypeCode, 
						wExpTargetCode = '', 
						wExpCode= '', 
						wExpSubCode1 = '',
						wCurCode = @sCurrCode,
						wRoomNo = '',
						wRoomCfmCode = '', 
						wRoomBookDt = NULL, 
						wRoomCheckInDt = null, 
						wRoomDeptDt = null, 
						wNight = 0, 
						wUnit = @pUnit, 
						wPrice = @pPrice, 
						wRoomExpAmt = 0,
						wAmount = @pAmount,
						wExpLocation = '', 
						wVoucherNo = @pVoucherNo, 
						wVoucherDt = @pExpenseDateTime, 
						wRemark = @pRemark,
						wPeriodCodeIn = @sPeriodCodeIn,
						wExpType = @sExpType,			
						wExpGroup = @pExpGroup,					
						wDedcutType = '', 
						wPrtPage = 0,
						wPrtRow = 0, 
						wTotSetAmt = 0, 
						wUpdBy = CASE WHEN ISNULL(@pAcsId_In, -1) > 0 THEN @pAcsId_In ELSE 1000001713 END, 
						wUpdDt = dbo.fnUTC8Now(), 
						wRefRid = 0,
						wReferId = @pRefSysId, 
						wExpSite ='', 
						wReferUpdBy = '', 
						wEliteCodeIn = '', 
						wSettleInstantTranNo = '',
						wIsAdj = 'N', 
						wDeductType='',
						wForeignTranRefNo = '', 
						wFxRateHKD = @sFxRateHKD, 
						wFxRateRMB = @sFxRateRMB, 
						wExpDesc = N'戶口扣數',
						wExtUpdBy = '',
						wAmountActual_CRM=@pAmountActual_CRM,
						wInvoiceDateTime_CRM = NULL,
						wCardNo_CRM = '',
						wAuthorizer_CRM = '',
						wExpCategory = @pExpCategory,
						wIsDeposit = 'N',
						wIsDepositDone = 'N',
						wProductCategory = '',
						wProductDetail = @pProductDetail,
						wBookingStatus = '',
						wBookingRid = -1,
						wBookingActionRid = -1,
						wIsDepositExposed = 'N'
			FOR XML RAW ('Record'), ROOT ('DataSet') )
    
			INSERT INTO @sReturn (RowID )
				EXEC [spa].[SetExpTran] @sXML, @sActionType, @pCompNo, @sNonceToken, @pErrCode_In OUTPUT ,@pErrMsg_In OUTPUT
			
			IF ISNULL((SELECT count(1) from @sReturn),0)>0
			BEGIN
				SELECT TOP 1 @pAcsId_In = RowID
				FROM @sReturn

				UPDATE e
				SET e.wErrCode = @pErrCode_In,
					e.wErrMsg = @pErrMsg_In
				FROM @sReturn e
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

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			
	    END TRY
	    BEGIN CATCH
			GOTO ERRHANDLE;	
	    END CATCH
	
ERRHANDLE:		
		SET @pAcsId_In =0		
		SET @sErrMsg = convert(nvarchar(max), @sLogXML)	
		SET @sErrMsg = convert(nvarchar(max), ('pErrCode_In='+cast(@pErrCode_In as varchar) + ', pErrMsg_In='+ @pErrMsg_In+', ' +@sErrMsg))
		-- Write Log
		EXEC spa.WriteErrorLog -1, -1, @sProcedureName, @sErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		SELECT * FROM @sReturn 
END
GO
