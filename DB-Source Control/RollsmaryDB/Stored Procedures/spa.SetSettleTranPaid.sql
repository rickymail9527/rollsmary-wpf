SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSettleTranPaid]
	(
	    @pXML_SettleTran		XML,
		@pXML_IOUTran			XML,		
		@pTryRun				CHAR(1),
		@pIsTransfer			CHAR(1),				-- Y | N
	    @pMainCompNo			INT,
		@pMainCageCodeIn		VARCHAR(14),
	    @pSettleTranGuid		varchar(30),
		@pStoreCard				VARCHAR(5),				--Format 15-XX
		@pSettleMth				VARCHAR(6),				--Format 201504
		@pDepositor				NVARCHAR(50),			--出佣人
		@pCustomerRid			BIGINT,
		@pRemark				NVARCHAR(400),
		@pUpdBy					BIGINT,
		@pAuthBy				BIGINT,
		@pCentralUpdBy			BIGINT,
		@pIVRAuthBy				VARCHAR(14),
		@pIVRAuthDt				DATETIME2,
		@pIsSettleCurExp		VARCHAR(1)='N',
		@pTransferGuid			VARCHAR(30),
	    @pNonceToken			VARCHAR(64), 
	    @pErrCode				INT = 0 OUTPUT,
	    @pErrMsg				NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		SET TRANSACTION ISOLATION LEVEL REPEATABLE READ
		/*
			
			2015-09-29 出佣FLOW

			1. 先回各 出佣 Location 的IOU
			2. 剩餘數 可揀選存 本地(存相同貨幣) / 指定地方(存HKD)
			3. 如揀指定地方 而同時需要回M 則 直接轉換成該M 貨幣回數, 餘數轉HKD 存入指定地方		

			-- 2015-09-29 只做出佣
		
		*/

		-- For edmx
		DECLARE @Result AS TABLE(		
			TranID					INT
			,DtlID					INT
			,wTranSeq				INT
			,wTranSubSeq			INT
			,wTransferTranType		VARCHAR(6)
			,wTranType				VARCHAR(6)
			,wTransferType			VARCHAR(20)
			,wType					VARCHAR(10)	
			,wStoreType				VARCHAR(10)	
			,wRefNo					VARCHAR(20)
			,RowID					BIGINT
			,wTranAgentCodeIn		VARCHAR(14)
			,wTranAgentCode			NVARCHAR(20)
			,wTranAgentCode_Display	NVARCHAR(30)
			,wRelateAgentCodeIn		VARCHAR(14) 
			,wRelateAgentCode		NVARCHAR(20)
			,wCompNo				INT
			,wCompCName				NVARCHAR(20)
			,wLocationGrp			VARCHAR(15)	
			,wCageCodeIn			VARCHAR(14)
			,wCageCName				NVARCHAR(30)
			,wCounter				VARCHAR(2)	
			,wCurrCode				VARCHAR(3)		
			,wCurDateTime			DATETIME2
  			,wRemark				NVARCHAR(1500)
			,wSysRemark				NVARCHAR(1500)      
			,wIsInternalTran		CHAR(1)
			,wAmount				NUMERIC(18,4)
			,wAmountHKD				NUMERIC(18,4)
			,wFxRate				NUMERIC(12,6)
			,wFxRateToHKD			NUMERIC(12,6)
			,wPenalty				NUMERIC(18,4)
			,wPenaltyHKD			NUMERIC(18,4)
			,wAction				CHAR(1)
			,wCustomerRID			BIGINT
			,wCustomer				NVARCHAR(50)
			,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action
		)
		--SELECT * FROM  @Result	RETURN
	        
		-- Result Set Same as SetTransferCentre
		--DECLARE @Result AS TABLE(
		CREATE TABLE #sResult (
			TranID					INT
			,DtlID					INT
			,wTranSeq				INT
			,wTranSubSeq			INT
			,wTransferTranType		VARCHAR(6)
			,wTranType				VARCHAR(6)
			,wTransferType			VARCHAR(20)
			,wType					VARCHAR(10)	
			,wStoreType				VARCHAR(10)	
			,wRefNo					VARCHAR(20)
			,RowID					BIGINT
			,wTranAgentCodeIn		VARCHAR(14)
			,wTranAgentCode			NVARCHAR(20)
			,wTranAgentCode_Display	NVARCHAR(30)
			,wRelateAgentCodeIn		VARCHAR(14) 
			,wRelateAgentCode		NVARCHAR(20)
			,wCompNo				INT
			,wCompCName				NVARCHAR(20)
			,wLocationGrp			VARCHAR(15)	
			,wCageCodeIn			VARCHAR(14)
			,wCageCName				NVARCHAR(30)
			,wCounter				VARCHAR(2)	
			,wCurrCode				VARCHAR(3)		
			,wCurDateTime			DATETIME2
  			,wRemark				NVARCHAR(1500)
			,wSysRemark				NVARCHAR(1500)      
			,wIsInternalTran		CHAR(1)
			,wAmount				NUMERIC(18,4)
			,wAmountHKD				NUMERIC(18,4)
			,wFxRate				NUMERIC(12,6)
			,wFxRateToHKD			NUMERIC(12,6)
			,wPenalty				NUMERIC(18,4)
			,wPenaltyHKD			NUMERIC(18,4)
			,wAction				CHAR(1)
			,wCustomerRID			BIGINT
			,wCustomer				NVARCHAR(50)
			,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action
		)
		--SELECT * FROM  @Result	RETURN
	    CREATE table #sSetExpRtn (
			RowID bigint
	    );

		DECLARE @sYearMth varchar(6)
		DECLARE @sAgentCodeIn varchar(14)
		DECLARE @sStoreType VARCHAR(10) = 'WIN_C'
		Declare @sIsEnableMthPaidSettleExp varchar(1)
		Declare @sDate datetime2(7), @sShift int
		declare @sCurDateTime datetime2(7)
		DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)
		DECLARE @sChipTranDefaultRemark			NVARCHAR(100) = N'佣金存入'
			
		Select @sIsEnableMthPaidSettleExp =wValue from dbo.mSysTable with (nolock) where wItemCode ='IS_ENABLE_MTHPAID_SETTLE_EXP'
		set @sIsEnableMthPaidSettleExp=isnull(@sIsEnableMthPaidSettleExp,'N')



		-- Get the Current Year and Month	
		select  @sYearMth= wYear +wMonth 
			from mSettlePeriod where wCompNo=@pMainCompNo and
				(Select Top 1 wDate 
					from eCompShift where wCompNo=@pMainCompNo and wEndDateTime is null order by wDate desc) between wStartDate and wEndDate

	
		Select Top 1 @sDate=wDate, @sShift=wShift from eCompShift where wCompNo=@pMainCompNo and wEndDateTime is null and wComplete=0 order by wDate desc

		set @sCurDateTime=dbo.fnUTC8Now()

		DECLARE
	    	@sBeginTranCount			INT = 0,
			@sLoopStart					INT = 1,
			@sXMLStr					NVARCHAR(MAX),
			@sGuid						VARCHAR(30)	= @pTransferGuid,
			@sMainCompName				NVARCHAR(30) = (SELECT wCName FROM dbo.mCompany WHERE wCompNo = @pMainCompNo),
	        @sDocHandle_SettleTran		INT,
			@sDocHandle_IOUTran			INT,
			@sDocHandle_CurrRate		INT  

		EXEC sp_xml_preparedocument @sDocHandle_SettleTran	OUTPUT, @pXML_SettleTran
		EXEC sp_xml_preparedocument @sDocHandle_IOUTran		OUTPUT, @pXML_IOUTran

		SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY wCompNo),
			   wTranType=cast('COMM' as varchar(10)), * 
			   INTO
    		#sSettleTran
		FROM OPENXML (@sDocHandle_SettleTran, 'DataSet/SettleTran', 1)
		WITH (
			wAgentCodeIn		VARCHAR(14),
			wOrgAgentCodeIn		VARCHAR(14),          
			wLocationGrp		VARCHAR(15),
			wCompNo				INT,
			wCageCodeIn			VARCHAR(14),
			wCurrCode			VARCHAR(3),
			wAmount				NUMERIC(18,4),
			wRewards			NUMERIC(18,4),
			wToLocationGrp		VARCHAR(15),
			wToCompNo			INT,
			wToCageCodeIn		VARCHAR(14),
			wToCurrCode			VARCHAR(3),
			wRateType			CHAR(1),				-- M | D 
			wSettleFxRate		NUMERIC(12,6)				
		);

		SELECT * INTO
    		#sIOUTran
		FROM OPENXML (@sDocHandle_IOUTran, 'DataSet/IOUTran', 1)
		WITH (
			wRefNo				VARCHAR(15),
			wAmount				NUMERIC(18,4),
			wRateType			CHAR(1)				-- M | D 
		);		
		Create table #sCommList (
			wRID				BIGINT IDENTITY(1,1) NOT NULL,
			wRowNum				int,
			wAgentCodeIn		VARCHAR(14),
			wOrgAgentCodeIn		VARCHAR(14),          
			wLocationGrp		VARCHAR(15),
			wCompNo				INT,
			wCageCodeIn			VARCHAR(14),
			wCurrCode			VARCHAR(3),
			wAmount				NUMERIC(18,4),
			wToLocationGrp		VARCHAR(15),
			wToCompNo			INT,
			wToCageCodeIn		VARCHAR(14),
			wToCurrCode			VARCHAR(3),
			wRateType			CHAR(1),
			wSettleAmount		NUMERIC(18,4) default(0),
			wSettleSeqNo		INT default(99)
		);
		Create table #sCommDtlList (
			wRefRID				int,
			wSettleCompNo		INT,
			wSettleCurrCode		VARCHAR(3),
			wSettleAmount		NUMERIC(18,4)
		);

		Create table #sExpList (
			wRID				BIGINT IDENTITY(1,1) NOT NULL, 
			wAgentCodeIn		VARCHAR(14),
			wCompNo				INT,
			wCageCodeIn			VARCHAR(14),
			wCardCodeIn			VARCHAR(14),
			wCurrCode			VARCHAR(3),
			wAmount				NUMERIC(18,4),
			wExpGroup			VARCHAR(10),
			wSettleTypeGrp		VARCHAR(20),
			wSettleSeqNo		INT default(99),
			wSettleAmount		NUMERIC(18,4) default(0),
			wSettleFxRate		NUMERIC(12,6) DEFAULT 0
		);
		
		Create table #sCurrList (
			wCurr				VARCHAR(3),
			wCName				NVARCHAR(20),
			wEName				VARCHAR(20),
			wFxRate				NUMERIC(12,6) DEFAULT 0,
			wFxRateDivide		NUMERIC(12,6) DEFAULT 0,
			wToCurr				VARCHAR(3)
		)

		------------------------------------------------
		--- 找本月消費
		--------------------------------------------------
		select Top 1 @sAgentCodeIn=e.wOrgAgentCodeIn from #sSettleTran e

		IF(
			SELECT COUNT(1) FROM dbo.mAgentIdentity mai
			WHERE mai.wType IN (
				'CF_NON_STANDARD','CF_INACTIVE'
			)
			AND mai.wValue = 'Y'
			AND mai.wAgentCodeIn = @sAgentCodeIn 
		) > 0
		BEGIN
			SET @sStoreType = 'WIN_C'
		END
		ELSE 
		BEGIN
			SET @sStoreType = 'WIN_C_N'
		END


		--OP#43512 [Cage] 出新舊佣金判斷 
		--1. 如當月有$1新錢 (包括存卡新存款/開工帶黎新錢), 當月月結佣金出新佣金
		--2. B數如果現金/現金碼入場 都係新佣金
		IF @sStoreType = 'WIN_C'
		BEGIN

			SELECT * 
			INTO #sTmpSettlePeriod
			FROM  dbo.mSettlePeriod msp
			WHERE msp.wCompNo = 95
			AND msp.wYear + msp.wMonth = @pSettleMth

			--IF EXISTS (SELECT 1 
			--	FROM dbo.eChipTran ect 
			--	INNER JOIN #sTmpSettlePeriod msp
			--	ON ect.wCurDateTime BETWEEN msp.wStartDate AND msp.wEndDate
			--	AND msp.wCompNo = 95			
			--	WHERE ect.wAgentCodeIn = @sAgentCodeIn 
			--	AND ect.wStoreType = 'STORE_C_N' 
			--	AND ect.wTranType = 'CS' )
			--BEGIN
			--	SET @sStoreType = 'WIN_C_N'
			--END
			--ELSE 
			IF EXISTS(SELECT 1 
				FROM dbo.eRollingCentre erc
				INNER JOIN dbo.eRollingCentreDtl ercd 
				ON erc.wBatchGuid = ercd.wBatchGuid
				INNER JOIN #sTmpSettlePeriod msp
				ON ercd.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
				WHERE erc.wAgentCodeIn = @sAgentCodeIn
				AND ercd.wType IN ('CASH','ECHIP_B')
				AND ((wSourceType IN ('CASH','CASH_CHIP') AND ercd.wTranType = 'CS')
				OR (wSourceType IN ('STORE_C_N','STORE_CC_N','STORE_CH_N','WIN_R_N','WIN_C_N','WIN_N') AND ercd.wTranType = 'CR')) )
			BEGIN 
				SET @sStoreType = 'WIN_C_N'
			END 
			ELSE IF EXISTS(
				SELECT 1 FROM dbo.eBPlayTran ebpt
				INNER JOIN dbo.eBPlayTranDtl ebptd
				ON ebptd.wBPlayTranRID = ebpt.RowID
				INNER JOIN #sTmpSettlePeriod msp
				ON ebpt.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
				WHERE ebpt.wAgentCodeIn = @sAgentCodeIn
				AND ebptd.wCapitalType = 'C'
			)
			BEGIN
				SET @sStoreType = 'WIN_C_N'
			END

		END


		if @sIsEnableMthPaidSettleExp='Y' and isnull(@pIsSettleCurExp,'N')='Y'
		BEGIN

			insert into #sCommList (wRowNum, wAgentCodeIn, wOrgAgentCodeIn, wLocationGrp, wCompNo, wCageCodeIn, wCurrCode, wAmount, wToLocationGrp, wToCompNo, wToCageCodeIn, wToCurrCode, wRateType, wSettleAmount)
				Select wRowNum, wAgentCodeIn, wOrgAgentCodeIn, wLocationGrp, wCompNo, wCageCodeIn, wCurrCode, wAmount, wToLocationGrp, wToCompNo, wToCageCodeIn, wToCurrCode, wRateType, 0 
					from #sSettleTran

			--select * from #sCommList
			insert into #sExpList (wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wCardCodeIn, wAmount, wExpGroup, wSettleTypeGrp)
				SELECT 
					e.wAgentCodeIn
					,e.wCompNo
					,e.wCageCodeIn
					,e.wCurCode as wCurrCode
					,e.wCardCodeIn
					,sum(e.wAmount) as wAmount
					,(CASE WHEN e.wExpGroup = 'UO' THEN 'UO'+ e.wExpType 
					      WHEN e.wExpGroup ='CRM' THEN 'CRM' ELSE '' END) as wExpGroup
					,(case when isnull(e.wExpGroup,'') ='UO' and e.wExpType ='E' then 'CARD'				   
						   when isnull(e.wExpGroup,'') ='CRM'and c.wDrinkGrp =1 then 'CRM_NONSHARE'
						   when isnull(e.wExpGroup,'') ='CRM'and c.wDrinkGrp =0 then 'CRM_SHARE'
						   when isnull(e.wExpGroup,'') !='CRM' and c.wDrinkGrp =1 then 'NONSHARE'					
						   else 'SHARE'
						end) as wSettleTypeGrp
				FROM 
					dbo.eExpTran e with (nolock)
				INNER JOIN 
					dbo.mSettlePeriod m  with (nolock) on m.wPeriodCodeIn =e.wPeriodCodeIn
				inner join
					dbo.mCompany c on c.wCompNo =e.wCompNo
				WHERE 
					m.wYear +m.wMonth =@sYearMth 
					and e.wAgentCodeIn =@sAgentCodeIn
					and isnull(e.wDeductType, '') !='X' 
				group by
					wAgentCodeIn, e.wCompNo, e.wCageCodeIn, e.wCurCode, e.wCardCodeIn,
					(CASE WHEN e.wExpGroup = 'UO' THEN 'UO'+ e.wExpType 
					      WHEN e.wExpGroup ='CRM' THEN 'CRM' ELSE '' END),
					(case when isnull(e.wExpGroup,'') ='UO' and e.wExpType ='E' then 'CARD'				   
						   when isnull(e.wExpGroup,'') ='CRM'and c.wDrinkGrp =1 then 'CRM_NONSHARE'
						   when isnull(e.wExpGroup,'') ='CRM'and c.wDrinkGrp =0 then 'CRM_SHARE'
						   when isnull(e.wExpGroup,'') !='CRM' and c.wDrinkGrp =1 then 'NONSHARE'					   
						   else 'SHARE'
						end)
				having
					sum(e.wAmount)<>0
		
			/* 扣完同幣值,再按以下次序扣
			1. PHP
			2. AUD
			3. CNY
			4. HKD	
			*/
			update #sCommList set wSettleSeqNo =(case when wCurrCode='PHP'			then	1
													  when wCurrCode='AUD'			then	2
													  when wCurrCode='CNY'			then	3
													  when wCurrCode='HKD'			then	4
													  else 99 end)
		
		
			update #sExpList set wSettleSeqNo =(case when wSettleTypeGrp='CARD'			then	1
													 when wSettleTypeGrp='CRM_SHARE'	then	2												 
													 when wSettleTypeGrp='SHARE'		then	3
													 when wSettleTypeGrp='CRM_NONSHARE' then	4												 
													 when wSettleTypeGrp='NONSHARE'		then	5
													 else 99 end)
			/*
			;with cteSettleTran as (
				Select
					wCurrCode 
				from 
					#sSettleTran 
				group by
					wCurrCode
			)
			select ex.* from 
			#sExpList ex
			inner join 
				cteSettleTran e on e.wCurrCode=ex.wCurrCode
			*/
			insert into #sCurrList (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
				Select * from dbo.fnGetCurrListByDate('', '',  cast (dbo.fnUTC8Now() as date))

		
					
			DECLARE @sStoreExpCard		VARCHAR(14)	-- 消1
			DECLARE @sStoreManilaExpCard VARCHAR(14) -- 馬消1
			declare @sCommRid bigint, 
					 @sCommCompNo int, 
					 @sCommAgentCodeIn varchar(14), 
					 @sComm numeric(18,4), 
					 @sGCurrCode varchar(3),
					 @sCommRemain numeric(18,4),
					 @sExpRid bigint, 
					 @sExpCompNo int, 
					 @sExpAgentCodeIn varchar(14), 
					 @sExpAmount numeric(18,4), 
					 @sGExpCurrCode varchar(3),
					 @sGDeductRatio numeric(12,6),
					 @slocPointRatio numeric(12,6),
					 @sGFxRate numeric(12,6)
		
				
			Set @slocPointRatio=1
			Select @sStoreExpCard=wValue from mSettleInstantSet where wCompNo=0 and wType='EXP_CARD1' and wItemCode='SYS'			
			Select @sStoreManilaExpCard=wValue from mSettleInstantSet where wCompNo=0 and wType='EXP_CARD_MANILA' and wItemCode='SYS'
		

			--------------------------------------------------------------------------------		
			-- Process Deduct Current Month Expense (Use Comm)
			-- Step 1.1. 先按同幣值扣 
			------------------------------------------------------------
		
				DECLARE dk_cursor CURSOR FOR
					with cteExp as (
						SELECT wAgentCodeIn, wCurrCode
							From 
								#sExpList e
							Where 
								(wAmount - wSettleAmount) > 0							
							Group by 
								wAgentCodeIn, wCurrCode
					)
					SELECT 
						b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wAmount - b.wSettleAmount) , b.wCurrCode
					From 
						#sCommList b 
					inner join 
						cteExp e on e.wAgentCodeIn = b.wAgentCodeIn and b.wCurrCode=b.wCurrCode
					Where 
						(b.wAmount- b.wSettleAmount) >0									
				OPEN dk_cursor;
				FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm, @sGCurrCode
				WHILE @@FETCH_STATUS = 0
				BEGIN
					Set @sCommRemain = @sComm;		
					DECLARE exp_cursor CURSOR FOR
						SELECT 
							wRID, e.wCompNo, wAgentCodeIn, (wAmount -wSettleAmount), e.wCurrCode
						From 
							#sExpList e 
						Where wAgentCodeIn = @sCommAgentCodeIn 
							and (wAmount -wSettleAmount) > 0
							and e.wCurrCode=@sGCurrCode
						order by
							e.wSettleSeqNo

					OPEN exp_cursor;
					FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpAmount, @sGExpCurrCode
					WHILE @@FETCH_STATUS = 0
					BEGIN				
						IF (@sCommRemain = 0) BREAK;
						Select Top 1 @sGFxRate =wFxRate from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode	
						set @sGDeductRatio=@slocPointRatio
						
						IF (@sCommRemain > 0 And @sExpAmount > 0) 
						BEGIN
							IF (@sCommRemain >= ((@sExpAmount *@sGFxRate)/@sGDeductRatio))
							BEGIN
								Update #sExpList Set wSettleAmount = wSettleAmount+ @sExpAmount, wSettleFxRate = @sGFxRate Where wRID = @sExpRid;	
								Update #sCommList Set wSettleAmount = wSettleAmount + ((@sExpAmount *@sGFxRate)/@sGDeductRatio) Where wRID = @sCommRid;
								insert into #sCommDtlList (wRefRID, wSettleCompNo, wSettleCurrCode, wSettleAmount)
										Select @sCommRid, @sExpCompNo,  @sGCurrCode, ((@sExpAmount *@sGFxRate)/@sGDeductRatio)
								SET @sCommRemain = @sCommRemain - ((@sExpAmount *@sGFxRate)/@sGDeductRatio)
							END
							ELSE
							BEGIN				
								Update #sExpList Set wSettleAmount = wSettleAmount + ((@sCommRemain / @sGFxRate) * @sGDeductRatio), wSettleFxRate = @sGFxRate Where wRID = @sExpRid;
								Update #sCommList Set wSettleAmount = wSettleAmount + @sCommRemain Where wRID = @sCommRid;							
								insert into #sCommDtlList (wRefRID, wSettleCompNo, wSettleCurrCode, wSettleAmount)
										Select @sCommRid, @sExpCompNo,  @sGCurrCode, @sCommRemain
								SET @sCommRemain = 0;
							END				
						END						
						FETCH NEXT FROM exp_cursor INTO  @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpAmount, @sGExpCurrCode
					END;
					CLOSE exp_cursor;
					DEALLOCATE exp_cursor;		
					------
					FETCH NEXT FROM dk_cursor INTO  @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm, @sGCurrCode
				END;
				CLOSE dk_cursor;
				DEALLOCATE dk_cursor;

			--------------------------------------------------------------------------------		
			-- Process Deduct Current Month Expense (Use Comm)
			-- Step 1.2. 扣完同幣值,再按以下次序扣
			------------------------------------------------------------
		
				DECLARE dk_cursor CURSOR FOR
					with cteExp as (
						SELECT wAgentCodeIn, wCurrCode
							From 
								#sExpList e
							Where 
								(wAmount - wSettleAmount) > 0							
							Group by 
								wAgentCodeIn, wCurrCode
					)
					SELECT 
						b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wAmount - b.wSettleAmount) , b.wCurrCode
					From 
						#sCommList b 
					inner join 
						cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
					Where 
						(b.wAmount- b.wSettleAmount) >0	
					order by
						b.wSettleSeqNo

				OPEN dk_cursor;
				FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm, @sGCurrCode
				WHILE @@FETCH_STATUS = 0
				BEGIN
					Set @sCommRemain = @sComm;
					DECLARE exp_cursor CURSOR FOR
						SELECT 
							wRID, e.wCompNo, wAgentCodeIn, (wAmount -wSettleAmount), e.wCurrCode
						From 
							#sExpList e 
						Where wAgentCodeIn = @sCommAgentCodeIn 
							And (wAmount -wSettleAmount) > 0						
						order by
							e.wSettleSeqNo

					OPEN exp_cursor;
					FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpAmount, @sGExpCurrCode
					WHILE @@FETCH_STATUS = 0
					BEGIN				
						IF (@sCommRemain = 0) BREAK;
						Select Top 1 @sGFxRate =wFxRate from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode	
						set @sGDeductRatio=@slocPointRatio
						
						IF (@sCommRemain > 0 And @sExpAmount > 0) 
						BEGIN
							IF (@sCommRemain >= ((@sExpAmount *@sGFxRate)/@sGDeductRatio))
							BEGIN
								Update #sExpList Set wSettleAmount = wSettleAmount+ @sExpAmount, wSettleFxRate = @sGFxRate Where wRID = @sExpRid;	
								Update #sCommList Set wSettleAmount = wSettleAmount + ((@sExpAmount *@sGFxRate)/@sGDeductRatio) Where wRID = @sCommRid;
								insert into #sCommDtlList (wRefRID, wSettleCompNo, wSettleCurrCode, wSettleAmount)
										Select @sCommRid, @sExpCompNo,  @sGCurrCode, ((@sExpAmount *@sGFxRate)/@sGDeductRatio)
								SET @sCommRemain = @sCommRemain - ((@sExpAmount *@sGFxRate)/@sGDeductRatio)
							END
							ELSE
							BEGIN				
								Update #sExpList Set wSettleAmount = wSettleAmount + ((@sCommRemain / @sGFxRate) * @sGDeductRatio), wSettleFxRate = @sGFxRate Where wRID = @sExpRid;
								Update #sCommList Set wSettleAmount = wSettleAmount + @sCommRemain Where wRID = @sCommRid;							
								insert into #sCommDtlList (wRefRID, wSettleCompNo, wSettleCurrCode, wSettleAmount)
										Select @sCommRid, @sExpCompNo,  @sGCurrCode, @sCommRemain
								SET @sCommRemain = 0;					
							END				
						END						
						FETCH NEXT FROM exp_cursor INTO  @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpAmount, @sGExpCurrCode
					END;
					CLOSE exp_cursor;
					DEALLOCATE exp_cursor;		
					------
					FETCH NEXT FROM dk_cursor INTO  @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm, @sGCurrCode
				END;
				CLOSE dk_cursor;
				DEALLOCATE dk_cursor;
			
				-- Checking
				--if exists (Select wRID from #sExpList where (wAmount -wSettleAmount) >0)
				--begin
				--	set @pErrMsg ='Not enough Commission to settle Expense'
				--	RAISERROR (@pErrMsg, 16, 1);
				--end

				--select '#sCommDtlList', * from #sCommDtlList 

				;with cteDtl as (
					Select wRefRID,  
						wSettleCompNo,
						sum(wSettleAmount) as wSettleAmount
					from 
						#sCommDtlList
					group by
						wRefRID, wSettleCompNo
				),
				ctehdr as (
					Select 
						wRefRID, 
						ceiling(wSettleAmount) as wSettleAmount
					from 
						cteDtl
				),
				ctehdrGrp as (
					Select 
						wRefRID, 
						sum(wSettleAmount) as wSettleAmount
					from 
						ctehdr
					group by
						wRefRID
				)
				update s set 
					s.wSettleAmount=g.wSettleAmount
				from 				
					#sCommList s
				inner join
					ctehdrGrp g on g.wRefRID=s.wRID				
				where
					g.wSettleAmount<>0

			
				--select '#sCommList', * from #sCommList


				update e set 
						e.wAmount=(e.wAmount - s.wSettleAmount)
				from 
					#sSettleTran e 
				inner join 
					#sCommList s on	s.wRowNum=e.wRowNum										
				where
					s.wSettleAmount<>0

				--Select '#sSettleTran', * from #sSettleTran
				--insert
				--SELECT '#sExpList', * FROM #sExpList
				--SELECT '#sCommList', * FROM #sCommList
				--SELECT '#sCommDtlList', * FROM #sCommDtlList scdl

				declare @sLastRowID int
				Select @sLastRowID=max(wRowNum) from #sSettleTran
			
				;WITH cteCompCage AS (
					SELECT 
						mc.wCompNo,
						MIN(mc2.wCageCodeIn) AS wCageCodeIn,
						mc.wLocationGrp
					FROM dbo.mCompany mc
					INNER JOIN dbo.mCage mc2
						ON mc2.wCompNo = mc.wCompNo
					GROUP BY 
						mc.wCompNo,
						mc.wLocationGrp
				)
				insert into #sSettleTran (wRowNum, wTranType, wAgentCodeIn, wOrgAgentCodeIn, 
										wLocationGrp, wCompNo, wCageCodeIn, wCurrCode, wAmount, wToLocationGrp, 
										wToCompNo, wToCageCodeIn, wToCurrCode, wRateType, wSettleFxRate)
					select 
						@sLastRowID+ (ROW_NUMBER() OVER(ORDER BY wRID)), 						
							'EXPENSE',
							(CASE WHEN m.wLocationGrp in ('philip01', 'philip02') then @sStoreManilaExpCard else @sStoreExpCard end),						
							 wAgentCodeIn as wOrgAgentCodeIn, 
							m.wLocationGrp, e.wCompNo, m.wCageCodeIn, 
							-- e.wCurrCode, ceiling(e.wSettleAmount), -- Old
							scdl.wSettleCurrCode, ceiling(scdl.wSettleAmount),
							m.wLocationGrp as wToLocationGrp, 
							e.wCompNo as wToCompNo, m.wCageCodeIn AS wToCageCodeIn, 
							--e.wCurrCode as wToCurrCode, -- Old
							scdl.wSettleCurrCode as wToCurrCode, 
							'' as wRateType, e.wSettleFxRate
					 from 
						#sExpList e
					 inner join 
						cteCompCage m on m.wCompNo=e.wCompNo
					 INNER JOIN 
						#sCommDtlList scdl ON scdl.wSettleCompNo = e.wCompNo
					 where 
						e.wSettleAmount <>0		
		END
        --SELECT '#sSettleTran', * from #sSettleTran
		
		--------------------------------------------------------
		--SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'M' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrList('','',@pSettleMth,'','') 
		--INSERT INTO #sCurrRate
		SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) 
						    
		--SELECT * FROM #sCurrRate

		SET @pErrCode = 0;

	    BEGIN TRY
  
  	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
  
				-- Check Settle Tran
				SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 102 ELSE 0 END
						,@pErrMsg = CASE WHEN COUNT(*) = 0 THEN 'Already Paid!' ELSE '' END
				FROM dbo.eSettleTran st   
				WHERE wGuid = @pSettleTranGuid
				AND wStatus = 'O'                        
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END   
					
				IF	(@pTryRun = 'N')
				BEGIN
					-----------------------------------------------------------------------------------------------------------------------------------------------   
                  
					DECLARE @sUpdDt DATETIME2 =  dbo.fnUTC8Now() 

					-- Check and Add Customer
					IF ( ISNULL(@pDepositor,'') = '') 
					BEGIN
						SET @pErrCode = 501
						RAISERROR ('NO Customer in Record', 16, 1);
					END
					ELSE
					BEGIN  
                   		IF (@pCustomerRid = 0)
						BEGIN

							SET @sXMLStr = ''
   						
							SELECT @sXMLStr = (
							SELECT TOP 1
							0 as RowID
							,@pMainCompNo AS wCompNo
							,(SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = @pMainCompNo) AS wCageCodeIn
							,wAgentCodeIn AS wAgentCodeIn
							,@pDepositor AS wCustCName
							--,wCustEName
							--,wNickName
							--,wFeatureRemark
							--,wLikeRemark
							--,wAddress
							--,wOccupation
							--,wPost
							--,wSex
							--,wBirthDate
							--,wBirthNationality
							--,wIDType
							--,wIDNationality
							,'A' AS wStatus
							,'SETTLTRAN' AS wType
							,@pUpdBy AS wUpdBy
							,dbo.fnUTC8Now() AS wUpdDt
							,''AS wIDNo
							--,wEliteCodeIn
							,'ST' AS wGroup
							--,wImportRid
							,'N' AS wIsTelbet
							--,wTelbCustomerID
							--,wTelbPw
							--,wTelbSMS
							--,wTelbCreditType
							--,wTelbCredit
							--,wTelbExpireDate
							--,wTelbCurrCode
							--,wTelbWrittenLang
							FROM #sSettleTran
							FOR XML RAW('Record'), ROOT('DataSet'))

							EXEC [spa].[SetCustomer] @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@pCustomerRid OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
						END 

						IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
						END														
								
					END
    
					-----------------------------------------------------------------------------------------------------------------------------------------------
					--Update Settle Tran
					UPDATE st					
					SET wStatus = 'C'
						,wGuidSettle = @sGuid

						,wPaidBy = @pUpdBy
						,wUpdBy = @pUpdBy
						,wAuthBy = @pAuthBy
						,wCentralUpdBy = @pCentralUpdBy

						,wPaidDt = @sUpdDt
						,wUpdDt = @sUpdDt

						,wCustomerRid = @pCustomerRid
						,wRecBy = @pDepositor

						,wRemark = @pRemark							
						
						,wPaidDate = cs.wDate
						,wPaidShift = cs.wShift
						,wPaidCompNo = @pMainCompNo
						,wPaidCageCodeIn = @pMainCageCodeIn

						,wIVRAuthBy = @pIVRAuthBy
						,wIVRAuthDt = @pIVRAuthDt

					FROM dbo.eSettleTran st
					INNER JOIN mSettlePeriod sp ON sp.wCompNo = @pMainCompNo AND sp.wCageCodeIn = @pMainCageCodeIn
					INNER JOIN eCompShift cs ON cs.wCompNo=sp.wCompNo AND cs.wCageCodeIn = sp.wCageCodeIn and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate
					WHERE wGuid = @pSettleTranGuid
					AND wStatus = 'O'
				END
            
				------------------------------------------------------------------------------------------------------------------------------

				--Get Store Card
				DECLARE @sStoreCardAgentCodeIn VARCHAR(14)
				select @sStoreCardAgentCodeIn = wAgentCodeIn from magent where wAgentCode = @pStoreCard and wtype='store' 


				-- Check Store Card 
				SELECT @pErrCode = CASE WHEN ISNULL(@sStoreCardAgentCodeIn,'') = '' THEN 101 ELSE 0 END
						,@pErrMsg = CASE WHEN ISNULL(@sStoreCardAgentCodeIn,'') = '' THEN 'Store Card not Ready' ELSE '' END
				
				IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
				END   
				

				--Get Max Balance Store CompNo in every location grp
				SELECT grp.wLocationGrp
					,ab.wCompNo
					,ab.wCageCodeIn
					,ab.wCurrCode
				INTO #sStoreCardComp
				FROM (
					SELECT ab.wAgentCodeIn
						,mc.wLocationGrp
						,ab.wCurrCode
						,MAX(ab.wStoreCashChip) AS wStoreCashChip
					FROM dbo.mAgentBal ab
					INNER JOIN dbo.mCompany mc
						ON ab.wCompNo = mc.wCompNo
					WHERE wAgentCodeIn = @sStoreCardAgentCodeIn
					GROUP BY ab.wAgentCodeIn
						,mc.wLocationGrp
						,ab.wCurrCode
					) grp
				INNER JOIN (
					SELECT ab.*
						,mc.wLocationGrp
					FROM dbo.mAgentBal ab
					INNER JOIN dbo.mCompany mc
						ON ab.wCompNo = mc.wCompNo
					) ab
					ON grp.wAgentCodeIn = ab.wAgentCodeIn
						AND grp.wStoreCashChip = ab.wStoreCashChip
						AND grp.wCurrCode = ab.wCurrCode
						AND grp.wLocationGrp = ab.wLocationGrp

				-------------------------------------------------------------------------------------------------------------------------------
				

				-- 直接出佣
				IF (@pIsTransfer = 'Y')
				BEGIN
  					SET @sLoopStart = 1;

					WHILE(@sLoopStart <= (SELECT COUNT(*) FROM #sSettleTran))
					BEGIN
			
						IF ((SELECT wAmount FROM #sSettleTran st WHERE wRowNum = @sLoopStart) > 0)
						BEGIN

							SET @sXMLStr = '';																																																																												
					
							SET @sXMLStr = (SELECT
							(SELECT 
							wMainCompNo	= @pMainCompNo
							,wMainCageCodeIn = @pMainCageCodeIn
							,wMainCounter = '1'
							,wCompNo
							,wCageCodeIn
							,wCounter = '1'
							,wUpdBy	= @pUpdBy	
							,wAuthBy = 0
							,wDepositor	= @pDepositor
							,wCustomerRid = 0
							,wIDNo = ''
							,wFuncCd = 'spa.SetSettleTranPaid'	
							,wAgentCodeIn
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModel'), TYPE) ,

							(SELECT 
							RunData = 'Y'					
							,TranID = 1
							,DtlID = 1
							,wTranSeq = '1'
							,RowID = 0
							,wAgentCodeIn = @sStoreCardAgentCodeIn
							,wTransferTranType = 'FROM'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							,wCageCodeIn = ISNULL(scc.wCageCodeIn,st.wCageCodeIn)
							,wCounter = '1'
							,wAmount = st.wAmount
							,wCurrCode = st.wCurrCode
							,wFxRate = CASE WHEN st.wCurrCode = st.wToCurrCode THEN 1 ELSE cr.wFxRate END
							,wFxRateToHKD = CASE WHEN st.wCurrCode = 'HKD' THEN 1 ELSE crHKD.wFxRate END
							,wRemark = @sChipTranDefaultRemark
							,wSysRemark =(case when st.wTranType='EXPENSE' THEN 
											CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ', orgag.wAgentCode_Display,  N' 找', right(@sYearMth,2), N'月', Tomc.wCName , N'總消費 ', FORMAT(st.wAmount,'#,##0.######'), mCurr.wCName, CASE WHEN ISNULL(st.wSettleFxRate, 1) = 1 THEN '' ELSE N' 匯率 ' + FORMAT(st.wSettleFxRate,'##0.#######') END) 
										  else 
											CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ' , orgag.wAgentCode_Display , ' ' , orgag.wCName + ' ' , mlu.wTitle , N' 實出佣 ' , FORMAT(st.wAmount / 10000,'#,##0.######'), N' 萬 ' , mCurr.wCName , N' 至 ' , Tomc.wCName, ' ', @pRemark) 
										  end)
							FROM #sSettleTran st
							INNER JOIN dbo.mAgent ag
							ON st.wAgentCodeIn = ag.wAgentCodeIn

							INNER JOIN dbo.mAgent orgag
							ON orgag.wAgentCodeIn = ISNULL(st.wOrgAgentCodeIn,st.wAgentCodeIn)
					
							LEFT JOIN #sStoreCardComp scc 
							ON st.wLocationGrp = scc.wLocationGrp 
							AND st.wCurrCode = scc.wCurrCode

							LEFT JOIN #sCurrRate cr
							ON st.wCurrCode = cr.wCurrCode
							AND st.wToCurrCode = cr.wToCurrCode
							--AND st.wRateType = cr.wRateType

							LEFT JOIN #sCurrRate crHKD
							ON st.wCurrCode = crHKD.wCurrCode
							AND 'HKD' = crHKD.wToCurrCode
							--AND st.wRateType = crHKD.wRateType

							INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							LEFT JOIN dbo.mLookUp mlu
							ON mlu.wType = 'COUNTRY'
							AND mc.wLocation = mlu.wCode

							INNER JOIN dbo.mCurrency mCurr
							ON mCurr.wCurrCode = st.wCurrCode

							INNER JOIN dbo.mCompany Tomc
							ON Tomc.wCompNo = st.wToCompNo

							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModelDtl'), TYPE), 

							(SELECT 
							RunData = 'Y'					
							,TranID = 1
							,DtlID = 2
							,wTranSeq = '1'
							,RowID = 0
							,wAgentCodeIn = st.wAgentCodeIn
							,wTransferTranType = 'TO'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = st.wToCompNo
							,wCageCodeIn = st.wToCageCodeIn
							,wCounter = '1'
							,wAmount = st.wAmount * CASE WHEN st.wCurrCode = st.wToCurrCode THEN 1 ELSE cr.wFxRate END
							,wCurrCode = st.wToCurrCode
							,wFxRate = 1
							,wFxRateToHKD = CASE WHEN st.wToCurrCode = 'HKD' THEN 1 ELSE crHKD.wFxRate END
							,wRemark = @sChipTranDefaultRemark
							,wSysRemark = (case when st.wTranType='EXPENSE' then 
											CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ', orgag.wAgentCode_Display,  N' 找', right(@sYearMth,2), N'月', Tomc.wCName , N'總消費 ', FORMAT(st.wAmount,'#,##0.######'), mCurr.wCName, CASE WHEN ISNULL(st.wSettleFxRate, 1) = 1 THEN '' ELSE N' 匯率 ' + FORMAT(st.wSettleFxRate,'##0.#######') END) 
										   else	
											CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ' , orgag.wAgentCode_Display , ' ' , orgag.wCName + ' ' , mlu.wTitle , N' 實出佣 ' , FORMAT(st.wAmount / 10000,'#,##0.######'), N' 萬 ' , mCurr.wCName , N' 至 ' , Tomc.wCName, ' ', @pRemark)
										   end)
							FROM #sSettleTran st
							INNER JOIN dbo.mAgent ag
							ON st.wAgentCodeIn = ag.wAgentCodeIn

							INNER JOIN dbo.mAgent orgag
							ON orgag.wAgentCodeIn = ISNULL(st.wOrgAgentCodeIn,st.wAgentCodeIn)

							LEFT JOIN #sStoreCardComp scc 
							ON st.wLocationGrp = scc.wLocationGrp 
							AND st.wCurrCode = scc.wCurrCode

							LEFT JOIN #sCurrRate cr
							ON st.wCurrCode = cr.wCurrCode
							AND st.wToCurrCode = cr.wToCurrCode
							--AND st.wRateType = cr.wRateType

							LEFT JOIN #sCurrRate crHKD
							ON st.wToCurrCode = crHKD.wCurrCode
							AND 'HKD' = crHKD.wToCurrCode
							--AND st.wRateType = crHKD.wRateType

							INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							LEFT JOIN dbo.mLookUp mlu
							ON mlu.wType = 'COUNTRY'
							AND mc.wLocation = mlu.wCode

							INNER JOIN dbo.mCurrency mCurr
							ON mCurr.wCurrCode = st.wCurrCode

							INNER JOIN dbo.mCompany Tomc
							ON Tomc.wCompNo = st.wToCompNo


							WHERE wRowNum = @sLoopStart AND st.wAmount > 0
							FOR XML RAW('TransferModelDtl'), TYPE), 


							(SELECT 
							DtlID = 1
							,wStoreType = 'WIN_C_N'
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('ChipTranDtl'), TYPE), 

							(SELECT 
							DtlID = 2
							,wStoreType = @sStoreType
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('ChipTranDtl'), TYPE)
										
							FOR XML PATH('DataSet'))

							INSERT INTO #sResult
							exec [spa].[SetTransferCentre] @sXMLStr,@pTryRun,'', 'Y',@sGUID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
  
							IF @pErrCode > 0 BEGIN
								RAISERROR (@pErrMsg, 16, 1);
							END 
						END 

						SET @sLoopStart = @sLoopStart + 1

					END  

					SET @sLoopStart = 1;

					WHILE(@sLoopStart <= (SELECT COUNT(*) FROM #sSettleTran))
					BEGIN
			
						IF ((SELECT st.wRewards FROM #sSettleTran st WHERE wRowNum = @sLoopStart) > 0)
						BEGIN

							SET @sXMLStr = '';																																																																												
					
							SET @sXMLStr = (SELECT
							(SELECT 
							wMainCompNo	= @pMainCompNo
							,wMainCageCodeIn = @pMainCageCodeIn
							,wMainCounter = '1'
							,wCompNo
							,wCageCodeIn
							,wCounter = '1'
							,wUpdBy	= @pUpdBy	
							,wAuthBy = 0
							,wDepositor	= @pDepositor
							,wCustomerRid = 0
							,wIDNo = ''
							,wFuncCd = 'spa.SetSettleTranPaid'	
							,wAgentCodeIn
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModel'), TYPE),


							(SELECT 
							RunData = 'Y'					
							,TranID = 1
							,DtlID = 1
							,wTranSeq = '2'
							,RowID = 0
							,wAgentCodeIn = @sStoreCardAgentCodeIn
							,wTransferTranType = 'FROM'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							,wCageCodeIn = ISNULL(scc.wCageCodeIn,st.wCageCodeIn)
							,wCounter = '1'
							,wAmount = st.wRewards
							,wCurrCode = st.wCurrCode
							,wFxRate = CASE WHEN st.wCurrCode = st.wToCurrCode THEN 1 ELSE cr.wFxRate END
							,wFxRateToHKD = CASE WHEN st.wCurrCode = 'HKD' THEN 1 ELSE crHKD.wFxRate END
							,wRemark = @sChipTranDefaultRemark
							,wSysRemark = CONCAT(@sMainCompName , N'出禮遇金[' + @pSettleMth + '] - ' , orgag.wAgentCode_Display , ' ' , orgag.wCName + ' ' , mlu.wTitle , N' 實出禮遇金 ' , FORMAT(st.wRewards / 10000,'#,##0.######'), N' 萬 ' , mCurr.wCName , N' 至 ' , Tomc.wCName, ' ', @pRemark) 										 
							FROM #sSettleTran st
							INNER JOIN dbo.mAgent ag
							ON st.wAgentCodeIn = ag.wAgentCodeIn

							INNER JOIN dbo.mAgent orgag
							ON orgag.wAgentCodeIn = ISNULL(st.wOrgAgentCodeIn,st.wAgentCodeIn)
					
							LEFT JOIN #sStoreCardComp scc 
							ON st.wLocationGrp = scc.wLocationGrp 
							AND st.wCurrCode = scc.wCurrCode

							LEFT JOIN #sCurrRate cr
							ON st.wCurrCode = cr.wCurrCode
							AND st.wToCurrCode = cr.wToCurrCode
							--AND st.wRateType = cr.wRateType

							LEFT JOIN #sCurrRate crHKD
							ON st.wCurrCode = crHKD.wCurrCode
							AND 'HKD' = crHKD.wToCurrCode
							--AND st.wRateType = crHKD.wRateType

							INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							LEFT JOIN dbo.mLookUp mlu
							ON mlu.wType = 'COUNTRY'
							AND mc.wLocation = mlu.wCode

							INNER JOIN dbo.mCurrency mCurr
							ON mCurr.wCurrCode = st.wCurrCode

							INNER JOIN dbo.mCompany Tomc
							ON Tomc.wCompNo = st.wToCompNo

							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModelDtl'), TYPE), 

							(SELECT 
							RunData = 'Y'					
							,TranID = 1
							,DtlID = 2
							,wTranSeq = '2'
							,RowID = 0
							,wAgentCodeIn = st.wAgentCodeIn
							,wTransferTranType = 'TO'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = st.wToCompNo
							,wCageCodeIn = st.wToCageCodeIn
							,wCounter = '1'
							,wAmount = st.wRewards * CASE WHEN st.wCurrCode = st.wToCurrCode THEN 1 ELSE cr.wFxRate END
							,wCurrCode = st.wToCurrCode
							,wFxRate = 1
							,wFxRateToHKD = CASE WHEN st.wToCurrCode = 'HKD' THEN 1 ELSE crHKD.wFxRate END
							,wRemark = @sChipTranDefaultRemark
							,wSysRemark = CONCAT(@sMainCompName , N'出禮遇金[' + @pSettleMth + '] - ' , orgag.wAgentCode_Display , ' ' , orgag.wCName + ' ' , mlu.wTitle , N' 實出禮遇金 ' , FORMAT(st.wRewards / 10000,'#,##0.######'), N' 萬 ' , mCurr.wCName , N' 至 ' , Tomc.wCName, ' ', @pRemark)										  
							FROM #sSettleTran st
							INNER JOIN dbo.mAgent ag
							ON st.wAgentCodeIn = ag.wAgentCodeIn

							INNER JOIN dbo.mAgent orgag
							ON orgag.wAgentCodeIn = ISNULL(st.wOrgAgentCodeIn,st.wAgentCodeIn)

							LEFT JOIN #sStoreCardComp scc 
							ON st.wLocationGrp = scc.wLocationGrp 
							AND st.wCurrCode = scc.wCurrCode

							LEFT JOIN #sCurrRate cr
							ON st.wCurrCode = cr.wCurrCode
							AND st.wToCurrCode = cr.wToCurrCode
							--AND st.wRateType = cr.wRateType

							LEFT JOIN #sCurrRate crHKD
							ON st.wToCurrCode = crHKD.wCurrCode
							AND 'HKD' = crHKD.wToCurrCode
							--AND st.wRateType = crHKD.wRateType

							INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							LEFT JOIN dbo.mLookUp mlu
							ON mlu.wType = 'COUNTRY'
							AND mc.wLocation = mlu.wCode

							INNER JOIN dbo.mCurrency mCurr
							ON mCurr.wCurrCode = st.wCurrCode

							INNER JOIN dbo.mCompany Tomc
							ON Tomc.wCompNo = st.wToCompNo


							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModelDtl'), TYPE), 


							(SELECT 
							DtlID = 1
							,wStoreType = 'WIN_C_N'
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('ChipTranDtl'), TYPE), 

							(SELECT 
							DtlID = 2
							,wStoreType = @sStoreType
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('ChipTranDtl'), TYPE)
										
							FOR XML PATH('DataSet'))

							INSERT INTO #sResult
							exec [spa].[SetTransferCentre] @sXMLStr,@pTryRun,'', 'Y',@sGUID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
  
							IF @pErrCode > 0 BEGIN
								RAISERROR (@pErrMsg, 16, 1);
							END 
						END 

						SET @sLoopStart = @sLoopStart + 1

					END  
				END        
  		 

			IF @sIsEnableMthPaidSettleExp='Y' and isnull(@pIsSettleCurExp,'N')='Y' and @pIsTransfer = 'Y' and @pTryRun='N'
			BEGIN
				/*
					--- Settle Existing Expense ( -ve Trans) 
				*/
				if (exists (Select wRID from #sExpList))
						begin
						
								SELECT @sXMLStr = (
										SELECT 
										RowID=0
										,wCompNo=s.wCompNo
										,wCageCodeIn= cast(s.wCompNo as varchar(2))+ '00000001'
										,wDate= @sDate
										,wCurDateTime=@sCurDateTime
										,wShift =@sShift
										,wAgentCodeIn=s.wAgentCodeIn
										,wCardCodeIn=s.wCardCodeIn
										,wCustName =''
										,wShopName=''
										,wCurCode=s.wCurrCode
										,wRoomNo=null
										,wRoomCfmCode=null
										,wRoomBookDt=null
										,wRoomCheckInDt=null
										,wRoomDeptDt=null
										,wNight=0
										,wUnit=1
										,wPrice=s.wSettleAmount * -1
										,wRoomExpAmt=0
										,wAmount=s.wSettleAmount * -1
										,wExpLocation=''
										,wVoucherNo=''
										,wVoucherDt=@sDate
										,wRemark= CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ', orgag.wAgentCode_Display,  N' 找', right(@sYearMth,2), N'月- 消費 ', FORMAT(s.wSettleAmount,'#,##0.######'), CASE WHEN ISNULL(s.wSettleFxRate, 1) = 1 THEN '' ELSE N' 匯率 ' + FORMAT(s.wSettleFxRate,'##0.#######') END ) 
										,wPeriodCodeIn= ISNULL(msp.wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00')
										,wExpType= (case when s.wExpGroup in ('UOE','UOI') then right(s.wExpGroup,1) else 'I' end)
										,wExpGroup= (case when s.wExpGroup in ('UOE', 'UOI') then 'UO' else s.wExpGroup end)
										,wDeductType =(case when s.wExpGroup='' then '' else 'DC' end)
										,wPrtPage =0
										,wPrtRow =0
										,wTotSetAmt =0
										,wUpdBy=@pUpdBy
										,wUpdDt=@sCurDateTime
										,wRefRid=null
										-- KEY
										,wReferId=null
										,wGuid=@sGuid
										,wExpSite=''
										,wReferUpdBy=null
										,wSettleInstantTranNo=null
										,wEliteCodeIn=null
										,wIsAdj='Y'
										,wProductCategory = ''
										,wProductDetail = ''
										,wBookingRid = -1
										,wBookingActionRid = -1
										,wIsDepositExposed = 'N'
                    					,wBookingStatus = ''
								FROM 
									#sExpList s
								inner join	
									dbo.mAgent orgag with (nolock) 
									ON orgag.wAgentCodeIn=s.wAgentCodeIn
								LEFT JOIN dbo.mSettlePeriod msp 
									ON msp.wCompNo = orgag.wCompNo 
									AND msp.wCageCodeIn = s.wCageCodeIn 
									AND msp.wYear + msp.wMonth = @sYearMth
																							
							FOR XML RAW('Record'), ROOT('DataSet'))
							
							declare @sExpErrCode int
							declare @sExpErrMsg NVARCHAR(200)
							set @sExpErrCode=0
							set @sExpErrMsg =''			

							insert into #sSetExpRtn (RowID)
								exec spa.SetExpTran  @sXMLStr, 'I', @pMainCompNo, '', @sExpErrCode, @sExpErrMsg

							--select * from #sSetExpRtn
							if @sExpErrCode>0
							begin
								set @pErrMsg=@sExpErrMsg
								RAISERROR ('Insert eExpTran ERROR', 16, 1);
							end
					end
	

			-------------------------------------------------------------------------------
			--
			-- Sync Records with CRM System
				DECLARE @zSyncRefRowID bigint		
				DECLARE Sync_cursor CURSOR FOR
					SELECT 
						RowID 
					FROM 
						dbo.eExpTran 
					WHERE 
						wExpGroup<>'UO' 
						AND wGuid = @sGUID
					ORDER by 
						RowID
				OPEN Sync_cursor;
				FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
				WHILE @@FETCH_STATUS = 0
				BEGIN					
					EXEC [spa].[SynRecToOtherParties]
						@pCompMainNo = @pMainCompNo,
						@pActionName = N'EXPENSE_INSTANT',
						@pSyncRefRowID = @zSyncRefRowID,
						@pSyncData = NULL,
						@pActionType = N'I',
						@pErrCode = @vSync_ErrCode OUTPUT,
						@pErrMsg = @vSync_ErrMsg OUTPUT						
				FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
				END;
				CLOSE Sync_cursor
				DEALLOCATE Sync_cursor;	
				
				/* Move to [spa].[SynRecToOtherParties]
					/*************************************************/
					/******* Sync to CRM API                         */
					/************************************************/				
					declare @zSyncCRMUrl nvarchar(3000)
					declare @zSyncUrl nvarchar(3000)		
					declare @zSyncRefRowID bigint				
					declare @zErrCode int
					declare @zErrMsg  nvarchar(200)
					declare	@zCRMLicKey				AS varchar(40) = '',
							@zApiName				AS varchar(50) = 'CRM_API_',
							@zDataXml				AS xml,								
							@zDataStr				AS nvarchar(max) = ''				
					declare @sSynRefRowID bigint

					set @zSyncCRMUrl =null
					set @zErrCode =0
					set @zErrMsg =''				
					set @zCRMLicKey  =null
				
					SELECT TOP 1 @zSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
					SELECT TOP 1 @zCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
				
					IF @zSyncCRMUrl IS NOT NULL	and @zCRMLicKey is not null
					BEGIN					
						SET @zSyncUrl = @zSyncCRMUrl + '/api/updateExpense'+'?key='+@zCRMLicKey	
						SET @zApiName = @zApiName + 'Expense'
						DECLARE Sync_cursor CURSOR FOR
							Select 
								RowID 
							from 
								dbo.eExpTran 
							Where 
								wExpGroup<>'UO' 
								and wGuid = @sGUID
								--and wReferId = @sGUID
							order by 
								RowID
						OPEN Sync_cursor;
						FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
						WHILE @@FETCH_STATUS = 0
						BEGIN						
							SET @zDataXml = (Select 
												cast(e.RowID as varchar(14)) as RollexId,
												e.wCompNo as CompNo,
												e.wAgentCodeIn as AgentId,
												convert(varchar(19), e.wCurDateTime,120) as ExpenseDate,
												e.wCurCode as Currency,
												e.wAmount as Amount,
												isnull(e.wRemark,'') as Description,		
												isnull(e.wVoucherNo,'') as ReferenceNo
											 FROM 
												dbo.eExpTran e										
											 where 
												e.RowID=@zSyncRefRowID  FOR XML PATH ('expense')
											)
							SET @zDataStr= dbo.fn_XmlToJson(@zDataXml)						
							EXEC [spa].[WriteApiLog] 
								@pCompNo = @pMainCompNo,
								@pApiName = @zApiName,
								@pQueryStr = @zSyncUrl,
								@pPostData = @zDataStr,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @zSyncRefRowID,
								@pStatus = 'O',
								@pActionDt = NULL,
								@pType = 'SYNC',
								@pRtnCode = @zErrCode OUTPUT,
								@pErrMsg = @zErrMsg OUTPUT
						FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
						END;
						CLOSE Sync_cursor
						DEALLOCATE Sync_cursor;	
					END				
					ELSE
						BEGIN
						DECLARE Sync_cursor CURSOR FOR
								Select RowID from dbo.eExpTran where wExpGroup<>'UO' 
									and wGuid = @sGUID 
									--and wReferId = @sGUID 
									order by RowID 

						OPEN Sync_cursor;
						FETCH NEXT FROM Sync_cursor INTO @sSynRefRowID
						WHILE @@FETCH_STATUS = 0				
						BEGIN	
							exec dbo.spaCreateApilog 'EXP', @pMainCompNo, @sSynRefRowID
						FETCH NEXT FROM Sync_cursor INTO @sSynRefRowID
						END;
						CLOSE Sync_cursor
						DEALLOCATE Sync_cursor;	
					END
				*/
			END
			---------------------------------------------------------------------------------------
		
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END  
  
			SELECT * FROM #sResult	          
			
	    END TRY
	    BEGIN CATCH
			DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000)
	        
			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
		END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
		EXEC sp_xml_removedocument @sDocHandle_SettleTran
		EXEC sp_xml_removedocument @sDocHandle_IOUTran

		IF object_id('tempdb..#sResult') IS NOT NULL
			DROP TABLE #sResult			

		IF object_id('tempdb..#sSettleTran') IS NOT NULL
			DROP TABLE #sSettleTran	
		IF object_id('tempdb..#sIOUTran') IS NOT NULL
			DROP TABLE #sIOUTran	
		IF object_id('tempdb..#sCurrRate') IS NOT NULL
			DROP TABLE #sCurrRate	
		IF object_id('tempdb..#sStoreCardComp') IS NOT NULL
			DROP TABLE #sStoreCardComp			
		IF object_id('tempdb..#sExpTran') IS NOT NULL
			DROP TABLE #sExpTran
		IF object_id('tempdb..#sCommList') IS NOT NULL
			DROP TABLE #sCommList
		IF object_id('tempdb..#sCurrList') IS NOT NULL
			DROP TABLE #sCurrList
		IF object_id('tempdb..#sCommDtlList') IS NOT NULL
			DROP TABLE #sCommDtlList	
		IF object_id('tempdb..#sSetExpRtn') IS NOT NULL
			DROP TABLE #sSetExpRtn
		IF object_id('tempdb..#sExpList') IS NOT NULL
			DROP TABLE #sExpList	
		IF object_id('tempdb..#sTmpSettlePeriod') IS NOT NULL
			DROP TABLE #sTmpSettlePeriod
	END

GO
