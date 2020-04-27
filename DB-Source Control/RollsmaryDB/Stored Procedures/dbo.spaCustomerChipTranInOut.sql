SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaCustomerChipTranInOut] (

	-- exec dbo.spaCustomerChipTranInOut  '', 0, 0, '', '', '', ''
	@pSessionInfo			NVARCHAR(255) = '',
    @pMainCompNo			INT,
    @pCompNo				INT,
    @pCageCodeIn			varchar(18),			
    @pUserLineGrp			VARCHAR(5),
	@pLocationGrp			varchar(20),
	@pXMLCustChipTran		XML
)

AS
BEGIN
	SET XACT_ABORT ON; 
	SET NOCOUNT ON;
	declare @sRtnCode int
	declare @sErrMessage varchar(1000)
    
    declare @sStartRID bigint
	declare @sRID bigint
	declare @sRecCount int
	declare @sTranType varchar(2)
	declare @sCustomerRowID bigint
	declare @sCurrCode varchar(5)
	declare @sStatus varchar(20)
	declare @sMessage nvarchar(50)
	declare @sCompNo int
	declare @sCashChip numeric(18,4)
	declare @sCurDateTime datetime2(7)
	
	SELECT @sRtnCode = -1, @sErrMessage = 'INIT';
	set @sStatus=''
  
  --  EDMX  
  /*
    SELECT
	    RowID		= CAST(0 AS	BIGINT),
    	wStatus		= CAST('OK' AS VARCHAR(20)),
		wMessage	= CAST('' AS NVARCHAR(50))
	return
	*/
    DECLARE 
    	@sDocHandleCustomerChipTran	INT,
		@sBeginTranCount			INT
        
        
    CREATE TABLE #sCustChipTranRtn (
	    RowID			BIGINT,
    	wStatus			VARCHAR(20),       
		wMessage		NVARCHAR(50)
    )
	CREATE TABLE #sCustomerChipsByCage (
	    RowID			BIGINT,
    	wCompNo			INT,
		wCompCName		NVARCHAR(30),
		wCageCName		NVARCHAR(30),
		wCageCodeIn		VARCHAR(14),
		wCustomerRid	BIGINT,
		wBAmount		NUMERIC(18,4),
		wStoreCardCodeIn VARCHAR(14),
		wLineGrp		VARCHAR(10),
		wHasRight		VARCHAR(1)
	)	
	Create table #sCustChipTran (
		RowID			BIGINT identity(1,1) primary key, 
		wCompNo			INT, 
		wCageCodeIn		VARCHAR(10), 
		wDate			DATETIME, 
        wCurDateTime	DATETIME2(7), 
		wShift			VARCHAR(1), 
		wOrgDate		DATETIME, 
        wCounter		VARCHAR(2), 
		wTranType		VARCHAR(2), 
		wAgentCodeIn	varchar(18), 
		wCurrCode		VARCHAR(5),
		wFxRate			NUMERIC(12,6),
        wRefNo			NVARCHAR(15), 
		wChipCode		VARCHAR(10), 
        wCashChip		NUMERIC(18, 4), 
		wNNChip			NUMERIC(18, 4), 
		wCashChip_ToNew NUMERIC(18, 4), 
        wNNChip_ToNew	NUMERIC(18, 4), 
		wStoreType		VARCHAR(10), 
		wType			VARCHAR(10), 
        wRemark			NVARCHAR(500), 
		wStatus			VARCHAR(2), 
		wLastSettleDate DATETIME, 
        wTotSetAmt_Cash NUMERIC(18, 4), 
		wTotSetAmt_NN	NUMERIC(18, 4), 
		wPeriodCodeIn	VARCHAR(14), 
        wPrtPage		INT, 
		wPrtRow			INT, 
		wLinkRefNo		NVARCHAR(15),
		wMonthlyRowID	BIGINT, 
		wGuid			VARCHAR(30), 
        wUpdBy			BIGINT, 
		wUpdDt			DATETIME, 
		wGrpTotAmt_Cash NUMERIC(18, 4), 
        wIsInternal		VARCHAR(1),
		wIsTransfer		VARCHAR(1), 
		wIsInterest		VARCHAR(1), 
        wInterestYearMth	VARCHAR(6),
		wAuthBy				BIGINT, 
		wIOURefNo			NVARCHAR(15), 
        wGuidType			VARCHAR(15), 
		wCustomerRid		BIGINT, 
        wSettleInstantTranNo VARCHAR(20)
	)    

    BEGIN TRY
	
		-- Keep the Last Trancount
		set @sBeginTranCount=@@trancount
		IF @sBeginTranCount = 0
    		BEGIN transaction custchip;
		ELSE
    		SAVE transaction custchip;

		IF (@pXMLCustChipTran is not null) and cast(@pXMLCustChipTran as nvarchar(max))<>'' BEGIN
			EXEC sp_xml_preparedocument @sDocHandleCustomerChipTran OUTPUT, @pXMLCustChipTran
			
			SELECT
    			*
			INTO
    			#sCustomerChipTx		
			FROM OPENXML (@sDocHandleCustomerChipTran, '/ArrayOfCustomerChipTranLst/CustomerChipTranLst', 2)
				WITH (
					RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(10), wDate DATETIME, 
					wCurDateTime DATETIME2(7), wShift VARCHAR(1), wOrgDate DATETIME, 
					wCounter VARCHAR(2), wTranType VARCHAR(2), wAgentCodeIn varchar(18), 
					wCurrCode VARCHAR(5),wFxRate NUMERIC(18,4),
					wRefNo NVARCHAR(15), wChipCode VARCHAR(10), 
					wCashChip NUMERIC(18, 4), wNNChip NUMERIC(18, 4), wCashChip_ToNew NUMERIC(18, 4), 
					wNNChip_ToNew NUMERIC(18, 4), wStoreType VARCHAR(10), wType VARCHAR(10), 
					wRemark NVARCHAR(500), wStatus VARCHAR(2), wLastSettleDate DATETIME, 
					wTotSetAmt_Cash NUMERIC(18, 4), wTotSetAmt_NN NUMERIC(18, 4), wPeriodCodeIn VARCHAR(14), 
					wPrtPage INT, wPrtRow INT, wLinkRefNo NVARCHAR(15),wMonthlyRowID BIGINT, wGuid VARCHAR(30), 
					wUpdBy BIGINT, wUpdDt DATETIME, wGrpTotAmt_Cash NUMERIC(18, 4), 
					wIsInternal VARCHAR(1),wIsTransfer VARCHAR(1), wIsInterest VARCHAR(1), 
					wInterestYearMth VARCHAR(6), wAuthBy BIGINT, wIOURefNo NVARCHAR(15), 
					wGuidType VARCHAR(15), wCustomerRid BIGINT, 
					wSettleInstantTranNo VARCHAR(20),
					wTelbCustomerID VARCHAR(30)
				)
			
			
			EXEC sp_xml_removedocument @sDocHandleCustomerChipTran
		END
	
		if isnull((Select count(*) from #sCustomerChipTx), 0)>0 
		begin
			select Top 1 @sTranType=wTranType, 
						 @sCustomerRowID=wCustomerRid, 
						 @sCurrCode =wCurrCode, 
						 @sCompNo=wCompNo,
						 @sCashChip=wCashChip,
						 @sCurDateTime=wCurDateTime
			from #sCustomerChipTx 
		end	
		if @sTranType='CR'
		begin
	
			declare @sCustomerBal numeric(18,4)
			declare @sCustomerCageBal numeric(18,4)
			declare @sCustomerAmountRemain numeric(18,4)
			declare @sDebAmount numeric(18,4)
			declare @sCurDateTimeLastSecond datetime2(7)
			
			set @sCurDateTimeLastSecond =dateadd(second, -1, @sCurDateTime)

			declare @sCuCompNo INT 
			declare @sCuCompCName NVARCHAR(30)
			declare @sCuCageCName NVARCHAR(30)
			declare @sCuCageCodeIn varchar(14) 
			declare @sCuCustomerRid BIGINT
			declare @sCuBAmount numeric(18,4)
			declare @sCuStoreCardCodeIn varchar(14)
			
			

			Select @sCustomerBal =sum(wTelBChip), @sCustomerCageBal =sum(case when wCompNo=@sCompNo then wTelBChip else 0 end)
			from mCustomerBal where wCurrCode =@sCurrCode and wCustomerRID=@sCustomerRowID
			
			
			if (@sCustomerBal < @sCashChip) 
			begin
				set @sStatus ='OVERDRAW'
				set @sMessage ='('+ dbo.fnFormatNumberToWording(@sCustomerBal, 'HKG') + ')'
				insert into #sCustChipTranRtn (RowID, wStatus, wMessage )
							Select 0, @sStatus, @sMessage
				goto EndProHandle
			end            
			else if (@sCustomerCageBal < @sCashChip) 
			begin
				
				set @sCustomerAmountRemain = @sCashChip - @sCustomerCageBal;
				insert into #sCustomerChipsByCage ( RowID,	wCompNo	,wCompCName, wCageCName, wCageCodeIn, wCustomerRid,
													wBAmount, wStoreCardCodeIn,	wLineGrp, wHasRight)
						   exec dbo.spqGetCustomerChipsByCage @sCustomerRowID, @pLocationGrp, @sCurrCode
				
				
				DECLARE cuTran CURSOR local static read_only		
				FOR 
					SELECT wCompNo , wCompCName,	wCageCName, wCageCodeIn, wCustomerRid, wBAmount, wStoreCardCodeIn
					from #sCustomerChipsByCage  
					where wCompNo!=@sCompNo and wHasRight='Y' and wBAmount>0
				OPEN cuTran
				FETCH NEXT FROM cuTran INTO @sCuCompNo , @sCuCompCName,	@sCuCageCName, @sCuCageCodeIn, @sCuCustomerRid, @sCuBAmount, @sCuStoreCardCodeIn
				WHILE (@@FETCH_STATUS = 0)
				BEGIN
				

					set @sDebAmount = @sCustomerAmountRemain
					if (@sCustomerAmountRemain > 0)
					begin
						if (@sCustomerAmountRemain > @sCuBAmount)
						begin
							set @sCustomerAmountRemain = @sCustomerAmountRemain - @sCuBAmount
							set @sDebAmount = @sCuBAmount
						end
						else if (@sCustomerAmountRemain <= @sCuBAmount)
						begin
							set @sDebAmount = @sCustomerAmountRemain
							set @sCustomerAmountRemain = 0;
						end
					end
					insert into #sCustChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter,
												wTranType, wAgentCodeIn, wCurrCode, wFxRate, wRefNo, wChipCode, wCashChip,
												wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark,
						                        wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage,
												wPrtRow, wLinkRefNo, wMonthlyRowID, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
												wIsInternal, wIsTransfer, wIsInterest, wInterestYearMth, wAuthBy,
												wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo
												)
					Select 
						@sCuCompNo as wCompNo, 
						@sCuCageCodeIn as CageCodeIn, 
						s.wDate, @sCurDateTimeLastSecond as wCurDateTime, 
						s.wShift, s.wOrgDate,
						s.wCounter, 'CR' as wTranType,
						s.wAgentCodeIn, s.wCurrCode,
						s.wFxRate, s.wRefNo, s.wChipCode,
						@sDebAmount as wCashChip, s.wNNChip,
						s.wCashChip_ToNew, s.wNNChip_ToNew,
						s.wStoreType, s.wType, s.wRemark +N'轉帳到' +c.wCageCName as wRemark,
						s.wStatus, s.wLastSettleDate, s.wTotSetAmt_Cash, 
						s.wTotSetAmt_NN, s.wPeriodCodeIn,
						s.wPrtPage, s.wPrtRow, s.wLinkRefNo,
						s.wMonthlyRowID, s.wGuid, s.wUpdBy,
						s.wUpdDt, s.wGrpTotAmt_Cash, 'Y' as wIsInternal,
						s.wIsTransfer, s.wIsInterest,
						s.wInterestYearMth, s.wAuthBy, s.wIOURefNo, 
						s.wGuidType, @sCustomerRowID as wCustomerRid, s.wSettleInstantTranNo
					from #sCustomerChipTx s
					left join #sCustomerChipsByCage c on s.wCompNo =c.wCompNo and c.wCompNo =@pCompNo 					
					union    
					Select 
						@sCuCompNo as wCompNo, 
						@sCuCageCodeIn as CageCodeIn, 
						s.wDate, @sCurDateTimeLastSecond as wCurDateTime, 
						s.wShift, s.wOrgDate,
						s.wCounter, 'CS' as wTranType,
						@sCuStoreCardCodeIn wAgentCodeIn, s.wCurrCode,
						s.wFxRate, s.wRefNo, s.wChipCode,
						@sDebAmount as wCashChip, s.wNNChip,
						s.wCashChip_ToNew, s.wNNChip_ToNew,  					
						s.wStoreType, s.wType, 
						-- e.g. 從[星際]轉入(AA1-0009)
						s.wRemark +N'從['+@sCuCompCName+N']轉入(' + s.wTelbCustomerID+')' as wRemark,
						s.wStatus, s.wLastSettleDate, s.wTotSetAmt_Cash, 
						s.wTotSetAmt_NN, s.wPeriodCodeIn,
						s.wPrtPage, s.wPrtRow, s.wLinkRefNo,
						s.wMonthlyRowID, s.wGuid, s.wUpdBy,
						s.wUpdDt, s.wGrpTotAmt_Cash, 'N' as wIsInternal,
						s.wIsTransfer, s.wIsInterest,
						s.wInterestYearMth, s.wAuthBy, s.wIOURefNo, 
						s.wGuidType, 0 as wCustomerRid, s.wSettleInstantTranNo
					from #sCustomerChipTx s
					left join #sCustomerChipsByCage c on s.wCompNo =c.wCompNo and c.wCompNo =@pCompNo 					
					union    
					Select 
						@sCuCompNo as wCompNo, 
						@sCuCageCodeIn as CageCodeIn, 
						s.wDate, @sCurDateTimeLastSecond as wCurDateTime, 
						s.wShift, s.wOrgDate,
						s.wCounter, 'CS' as wTranType,
						s.wAgentCodeIn, s.wCurrCode,
						s.wFxRate, s.wRefNo, s.wChipCode,
						@sDebAmount as wCashChip, s.wNNChip,
						s.wCashChip_ToNew, s.wNNChip_ToNew,  				
						s.wStoreType, s.wType, 
						--從[星際]轉入
						s.wRemark +N'從['+@sCuCompCName+N']轉入' as wRemark,
						s.wStatus, s.wLastSettleDate, s.wTotSetAmt_Cash, 
						s.wTotSetAmt_NN, s.wPeriodCodeIn,
						s.wPrtPage, s.wPrtRow, s.wLinkRefNo,
						s.wMonthlyRowID, s.wGuid, s.wUpdBy,
						s.wUpdDt, s.wGrpTotAmt_Cash, 'Y' as wIsInternal,
						s.wIsTransfer, s.wIsInterest,
						s.wInterestYearMth, s.wAuthBy, s.wIOURefNo, 
						s.wGuidType, s.wCustomerRid, s.wSettleInstantTranNo
					from #sCustomerChipTx s
					left join #sCustomerChipsByCage c on s.wCompNo =c.wCompNo and c.wCompNo =@pCompNo 					
					union    
					Select 
						@sCuCompNo as wCompNo, 
						@sCuCageCodeIn as CageCodeIn, 
						s.wDate, @sCurDateTimeLastSecond as wCurDateTime, 
						s.wShift, s.wOrgDate,
						s.wCounter, 'CR' as wTranType,
						@sCuStoreCardCodeIn as wAgentCodeIn, s.wCurrCode,
						s.wFxRate, s.wRefNo, s.wChipCode,
						@sDebAmount as wCashChip, s.wNNChip,
						s.wCashChip_ToNew, s.wNNChip_ToNew,  				
						s.wStoreType, s.wType, 
						--轉帳到[星際](AA1-0009)
						s.wRemark +N'轉帳到['+@sCuCompCName+'](' + s.wTelbCustomerID+')' as wRemark,
						s.wStatus, s.wLastSettleDate, s.wTotSetAmt_Cash, 
						s.wTotSetAmt_NN, s.wPeriodCodeIn,
						s.wPrtPage, s.wPrtRow, s.wLinkRefNo,
						s.wMonthlyRowID, s.wGuid, s.wUpdBy,
						s.wUpdDt, s.wGrpTotAmt_Cash, 'N' as wIsInternal,
						s.wIsTransfer, s.wIsInterest,
						s.wInterestYearMth, s.wAuthBy, s.wIOURefNo, 
						s.wGuidType, 0 as wCustomerRid, s.wSettleInstantTranNo
					from #sCustomerChipTx s
					left join #sCustomerChipsByCage c on s.wCompNo =c.wCompNo and c.wCompNo =@pCompNo 
					FETCH NEXT FROM cuTran INTO @sCuCompNo , @sCuCompCName,	@sCuCageCName, @sCuCageCodeIn, @sCuCustomerRid, @sCuBAmount, @sCuStoreCardCodeIn 
				END	
				CLOSE cuTran
				DEALLOCATE cuTran           
				if isnull((select count(*) from #sCustChipTran), 0)=0
				begin
					set @sStatus='NOT_ENOUGH_LOCATION'
					insert into #sCustChipTranRtn (RowID, wStatus, wMessage )
							Select 0, @sStatus, 'NOT ENOUGH BY LOCAION GROUP'
					goto EndProHandle
				end
				--select * from #sCustChipTran
				declare @sTmpStr nvarchar(4000)				
				declare @sErrMsg nvarchar(max)
				declare @sTmpP1XML XML
				Set @sTmpStr =(Select RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter,
												wTranType, wAgentCodeIn, wCurrCode, wFxRate, wRefNo, wChipCode, wCashChip,
												wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark,
						                        wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage,
												wPrtRow, wLinkRefNo, wMonthlyRowID, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
												wIsInternal, wIsTransfer, wIsInterest, wInterestYearMth, wAuthBy,
												wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo
								from #sCustChipTran as Record order by wCompNo FOR XML AUTO)
								 
				set @sTmpStr= N'<DataSet>'+@sTmpStr+'</DataSet>'
				
				set @sTmpP1XML=convert(xml,@sTmpStr)
				
				set @sRtnCode=0
				set @sErrMsg=''

				exec dbo.spaCustomerChipMovementCentre  @pRtnCode=@sRtnCode output, 
												@pErrMessage=@sErrMsg output, 											 
												@pSessionInfo='', 
												@pIsReturnUpdatedData='N',
												@pMainCompNo=@pMainCompNo, 
                                                @pCompNo = @pCompNo,
                                                @pCageCodeIn = @pCageCodeIn,
												@pUserLineGrp = @pUserLineGrp, 
												@pXMLCustomerChipTran=@sTmpP1XML
												
			
				if (@sRtnCode<>0 or @sErrMsg<>'')
				begin				
					set @sStatus='MOVEMENT_FAIL'
					set @sMessage =N'內部轉帳發生問題:' + @sErrMsg
					insert into #sCustChipTranRtn (RowID, wStatus, wMessage )
							Select 0, @sStatus, @sMessage
					
				end
				
			END
		end

		if @sStatus=''
		begin
			Select @sRecCount = count(*)+1 from #sCustomerChipTx;	
			EXEC spaGetRowID @pCompNo, 'eCustomerChipTran', @sRecCount, @rtn = @sRID output ;

			SET @sStartRID = @sRID - (@sRecCount-1)
			insert into eCustomerChipTran (RowID, wCompNo, wCageCodeIn, wDate, 
				wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, 
				wCurrCode, wFxRate, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, 
				wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, 
				wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
				wPrtPage, wPrtRow, wLinkRefNo, wMonthlyRowID, wGuid, 
				wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsTransfer, wIsInterest, 
				wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)
			Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)) as RowID, 
				wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, 
				wCounter, wTranType, wAgentCodeIn, wCurrCode, wFxRate,
				wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, 
				wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, 
				wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wMonthlyRowID, wGuid, 
				wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsTransfer, wIsInterest, 
				wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo
			from  #sCustomerChipTx 
		end	
		if @sStatus=''
		begin
			set @sStatus='OK'
			insert into #sCustChipTranRtn (RowID, wStatus, wMessage )
							Select @sStartRID +1, @sStatus, ''

		end 

EndProHandle:
	IF (@sBeginTranCount = 0)
		--ROLLBACK transaction custchip
		COMMIT transaction custchip
		Select * from #sCustChipTranRtn
    END TRY
    BEGIN CATCH
ERRORFIND:
		DECLARE @error int, @message nvarchar(4000), @xstate int;
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
			select ERROR_MESSAGE()
		IF @sBeginTranCount = 0 BEGIN
        	IF @xstate = 1 OR @xstate = -1 BEGIN
            	-- CREATED Tran but cannot commit
            	ROLLBACK;
            END
            ELSE BEGIN
            	-- NO tran at all
            	RAISERROR (@message, 11, 1);
            END
        END
        ELSE BEGIN
        	-- Using outer layer tran
        	IF @@TRANCOUNT > @sBeginTranCount BEGIN
        		ROLLBACK TRANSACTION chipMovement;
            END
           	RAISERROR (@message, 11, 1);
        END

		DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
        DECLARE @sRtnCodeLog INT;
        DECLARE @sErrMessageLog NVARCHAR(MAX)
		SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
    	SELECT @sProc = OBJECT_NAME(@@PROCID)
		SET @sRtnCode = -1
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        SET @sErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
        
	    EXEC sp_xml_removedocument @sDocHandleCustomerChipTran
		insert into #sCustChipTranRtn (RowID, wStatus, wMessage )
							Select 0, 'FAIL', LEFT(@sErrMessage, 50)
		Select * from #sCustChipTranRtn

    END CATCH
	
	

	IF OBJECT_ID('tempdb..#sCustChipTranRtn') IS NOT NULL
		DROP TABLE #sCustChipTranRtn
	IF OBJECT_ID('tempdb..#sCustomerChipsByCage') IS NOT NULL
		DROP TABLE #sCustomerChipsByCage
	IF OBJECT_ID('tempdb..#sCustChipTran') IS NOT NULL
		DROP TABLE #sCustChipTran
END
GO
