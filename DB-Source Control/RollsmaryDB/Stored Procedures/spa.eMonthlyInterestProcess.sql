SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--Create By Thomas 2013-11-12
CREATE PROCEDURE [spa].[eMonthlyInterestProcess]
	/*
		版面: 月息派發管理 (Save)

	*/
	@pMonthlyInterest xml,
	@pRtnCode int output
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  

    
    BEGIN TRY
	--RowID = -1 Insert Other is Update
		Create table #sMonthlyInterest
		(
			RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wShift VARCHAR(1), 
			wAgentCodeIn varchar(14), wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30), 
			wCapitalTranRid BIGINT, wCustomerRid BIGINT,wCurrCode varchar(3) , wRefNo varchar(15), wDepositDateTime DATETIME2, 
			wYearMth VARCHAR(6),wTtlCapitalAmount NUMERIC,wTtlRolling NUMERIC,wIsPartialPoint CHAR(1),wOrgPoint NUMERIC,wPoint NUMERIC,wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,
			wInterestDate DATETIME2, wCapitalAmount NUMERIC, wRate NUMERIC(7,4), wInterestAmount NUMERIC, 
			wTtlPenalty NUMERIC, wOrgChargePenalty NUMERIC,wChargePenalty NUMERIC, wRealPenalty NUMERIC, wRealInterestAmount NUMERIC, 
			wConfrimInterestAmount NUMERIC, wConfrimPenalty NUMERIC, wPeriodCodeIn varchar(14), 
			wCurDateTime DATETIME2,wPenaltyID BIGINT, wRemark NVARCHAR(1000), wStatus VARCHAR(1), 
			wGuid VARCHAR(30),wCrtBy BIGINT, 
			wUpdBy BIGINT, wUpdDt DATETIME2,
			wBFExpAmount NUMERIC, wRealBFExpAmount NUMERIC, wChargeBFExpAmount NUMERIC, wConfrimBFExpAmount NUMERIC,
			wBFExpCardAmount NUMERIC,wRealBFExpCardAmount NUMERIC,wChargeBFExpCardAmount NUMERIC,wConfrimBFExpCardAmount NUMERIC
		);
		
		DECLARE @vDocHandle INT
		DECLARE @pPenaltyRID BIGINT
		DECLARE @pStatus NVARCHAR(1)
		EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pMonthlyInterest	
		
		SELECT * 
		INTO #stmpMonthlyInterest
			FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
			WITH (
				--RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wShift VARCHAR(1), 
				--wAgentCodeIn varchar(14), wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30), 
				--wCapitalTranRid BIGINT, wCustomerRid BIGINT, wCurrCode varchar(3),wRefNo varchar(15), wDepositDateTime DATETIME2, 
				--wYearMth CHAR(6),wTtlCapitalAmount NUMERIC,wTtlRolling NUMERIC,wIsPartialPoint CHAR(1),wPoint NUMERIC,wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,
				--wInterestDate DATETIME2, wCapitalAmount NUMERIC, wRate NUMERIC(7,4), wInterestAmount NUMERIC, 
				--wTtlPenalty NUMERIC, wChargePenalty NUMERIC, wRealPenalty NUMERIC, wRealInterestAmount NUMERIC, 
				--wConfrimInterestAmount NUMERIC, wConfrimPenalty NUMERIC, wPeriodCodeIn varchar(14), 
				--wCurDateTime DATETIME2,wPenaltyID BIGINT, wRemark NVARCHAR(1000), wStatus NVARCHAR(1), wCrtBy BIGINT, 
				--wUpdBy BIGINT, wUpdDt DATETIME2
				RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wShift VARCHAR(1), 
				wAgentCodeIn varchar(14), wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30), 
				wCapitalTranRid BIGINT, wCustomerRid BIGINT,wCurrCode varchar(3) , wRefNo varchar(15), wDepositDateTime DATETIME2, 
				wYearMth VARCHAR(6),wTtlCapitalAmount NUMERIC,wTtlRolling NUMERIC,wIsPartialPoint CHAR(1),wOrgPoint NUMERIC,wPoint NUMERIC,wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,
				wInterestDate DATETIME2, wCapitalAmount NUMERIC, wRate NUMERIC(7,4), wInterestAmount NUMERIC, 
				wTtlPenalty NUMERIC, wOrgChargePenalty NUMERIC,wChargePenalty NUMERIC, wRealPenalty NUMERIC, wRealInterestAmount NUMERIC, 
				wConfrimInterestAmount NUMERIC, wConfrimPenalty NUMERIC, wPeriodCodeIn varchar(14), 
				wCurDateTime DATETIME2,wPenaltyID BIGINT, wRemark NVARCHAR(1000), wStatus VARCHAR(1), 
				wGuid VARCHAR(30),wCrtBy BIGINT, 
				wUpdBy BIGINT, wUpdDt DATETIME2,
				wBFExpAmount NUMERIC, wRealBFExpAmount NUMERIC, wChargeBFExpAmount NUMERIC, wConfrimBFExpAmount NUMERIC,
				wBFExpCardAmount NUMERIC,wRealBFExpCardAmount NUMERIC,wChargeBFExpCardAmount NUMERIC,wConfrimBFExpCardAmount NUMERIC
				)		
			Declare @sYearMth varchar(6)
			SELECT @sYearMth = wYearMth FROM #stmpMonthlyInterest

			IF (ISNULL(@sYearMth,'') = '' ) BEGIN
			IF (SELECT COUNT(*) FROM eMonthlyInterest WHERE (wStatus='A' or wStatus='S') and wCapitalTranRID = (SELECT wCapitalTranRID FROM #stmpMonthlyInterest WHERE RowID=-1) AND wInterestDate = (SELECT wInterestDate FROM #stmpMonthlyInterest WHERE RowID=-1))!=0 BEGIN
				set @pRtnCode = -1
				PRINT 'A'
				RETURN -1 

			END
			END 
			ELSE BEGIN
			IF (SELECT COUNT(*) FROM eMonthlyInterest WHERE (wStatus='A' or wStatus='S') and wCapitalTranRID = (SELECT wCapitalTranRID FROM #stmpMonthlyInterest WHERE RowID=-1) AND wYearMth = (SELECT wYearMth FROM #stmpMonthlyInterest WHERE RowID=-1))!=0 BEGIN
				set @pRtnCode = -1
				PRINT 'B'
				RETURN -1
			END
			END
			DECLARE @sFxRate NUMERIC(12,6)
			DECLARE @sCurrCode varchar(3)
			
			SET @sYearMth = convert(varchar(6), getdate(), 112);
			SELECT TOP 1 @sCurrCode = wCurrCode FROM #stmpMonthlyInterest 

			SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)

			DECLARE @pRowID BIGINT
			
			SELECT @pRowID=RowID,@pStatus=wStatus FROM #stmpMonthlyInterest
			INSERT INTO eMonthlyInterest
				(
				wCompNo, wCageCodeIn, wShift, wAgentCodeIn, 
				wCapitalTranRid, wCustomerRid, wCurrCode,wFxRate,wRefNo, wDepositDateTime, 
				wYearMth,wTtlCapitalAmount ,wTtlRolling, wOrgPoint,wPoint ,wOrgInterestAmount,wConfrimPoint,wIsPartialPoint,
				wInterestDate, wCapitalAmount,wRate, wInterestAmount, wTtlPenalty, 
				wOrgChargePenalty,wChargePenalty, wRealPenalty, wRealInterestAmount, 
				wConfrimInterestAmount, wConfrimPenalty, wPeriodCodeIn, 
				wCurDateTime, wRemark, wStatus, wCrtBy, wUpdBy, wUpdDt,wGuid, 
				wBFExpAmount, wRealBFExpAmount, wChargeBFExpAmount, wConfrimBFExpAmount,
				wBFExpCardAmount,wRealBFExpCardAmount,wChargeBFExpCardAmount,wConfrimBFExpCardAmount)
			SELECT 
				wCompNo, wCageCodeIn, wShift, wAgentCodeIn, 
				wCapitalTranRid, wCustomerRid,wCurrCode,@sFxRate, wRefNo, wDepositDateTime, 
				wYearMth,wTtlCapitalAmount ,wTtlRolling, wOrgPoint,wPoint, wOrgInterestAmount,wConfrimPoint,wIsPartialPoint,
				wInterestDate, wCapitalAmount,wRate, wInterestAmount, wTtlPenalty, 
				wOrgChargePenalty,wChargePenalty, wRealPenalty, wRealInterestAmount, 
				wConfrimInterestAmount, wConfrimPenalty, wPeriodCodeIn, 
				wCurDateTime, wRemark, wStatus, wCrtBy, wUpdBy, wUpdDt,wGuid,
				wBFExpAmount, wRealBFExpAmount, wChargeBFExpAmount, wConfrimBFExpAmount,
				wBFExpCardAmount,wRealBFExpCardAmount,wChargeBFExpCardAmount,wConfrimBFExpCardAmount
			FROM #stmpMonthlyInterest where RowID=-1

			UPDATE 
				emi 
			SET 
				emi.wCompNo = tmi.wCompNo,
				emi.wPeriodCodeIn = tmi.wPeriodCodeIn,
				emi.wFxRate = wFxRate,
				emi.wDepositDateTime = tmi.wDepositDateTime, 
				emi.wRate = tmi.wRate,
				emi.wInterestDate = tmi.wInterestDate, 
				emi.wYearMth = tmi.wYearMth,
				emi.wOrgPoint = tmi.wOrgPoint,
				emi.wPoint = tmi.wPoint,
				emi.wOrgInterestAmount = tmi.wOrgInterestAmount,
				emi.wConfrimPoint = tmi.wConfrimPoint,
				emi.wCapitalAmount = tmi.wCapitalAmount, 
				emi.wInterestAmount = tmi.wInterestAmount, 
				emi.wTtlPenalty = tmi.wTtlPenalty, 
				emi.wTtlRolling = tmi.wTtlRolling,
				emi.wTtlCapitalAmount = tmi.wTtlCapitalAmount,
				emi.wIsPartialPoint = tmi.wIsPartialPoint,
				emi.wOrgChargePenalty = tmi.wOrgChargePenalty,
				emi.wChargePenalty = tmi.wChargePenalty, 
				emi.wRealPenalty = tmi.wRealPenalty, 
				emi.wRealInterestAmount = tmi.wRealInterestAmount,
				emi.wConfrimInterestAmount=tmi.wConfrimInterestAmount, 
				emi.wConfrimPenalty=tmi.wConfrimPenalty, 
				emi.wRemark=tmi.wRemark, 
				emi.wStatus=tmi.wStatus, 
				emi.wUpdBy=tmi.wUpdBy, 
				emi.wUpdDt=tmi.wUpdDt,
				emi.wGuid=CASE WHEN tmi.wStatus = 'T' THEN emi.wGuid ELSE tmi.wGuid END,
				emi.wBFExpAmount = tmi.wBFExpAmount,
				emi.wRealBFExpAmount = tmi.wRealBFExpAmount,
				emi.wChargeBFExpAmount = tmi.wChargeBFExpAmount,
				emi.wConfrimBFExpAmount = tmi.wConfrimBFExpAmount,
				emi.wBFExpCardAmount = tmi.wBFExpCardAmount,
				emi.wRealBFExpCardAmount = tmi.wRealBFExpCardAmount,
				emi.wChargeBFExpCardAmount = tmi.wChargeBFExpCardAmount,
				emi.wConfrimBFExpCardAmount = tmi.wConfrimBFExpCardAmount
				
			FROM 
				eMonthlyInterest as emi inner join #stmpMonthlyInterest as tmi on emi.RowID=tmi.RowID 
			WHERE tmi.RowID!=-1
				
				

			EXEC sp_xml_removedocument @vDocHandle
			
			IF (@pRowID !=-1) BEGIN
				SELECT TOP 1 emi.RowID, emi.wCompNo, emi.wCageCodeIn, wShift, emi.wAgentCodeIn, 
						ma.wAgentCode_Display, ma.wCName as  wAgentCName, wCapitalTranRid, 
						wCustomerRid,wCurrCode, wRefNo, wDepositDateTime, 
						wYearMth,wTtlRolling,emi.wTtlCapitalAmount,wOrgPoint,wPoint,wOrgInterestAmount,wConfrimPoint,emi.wIsPartialPoint,wInterestDate, 
						wCapitalAmount, wRate, wInterestAmount, wTtlPenalty, 
						wOrgChargePenalty,wChargePenalty, wRealPenalty, wRealInterestAmount, 
						wConfrimInterestAmount, wConfrimPenalty, wPeriodCodeIn, 
						wCurDateTime, emi.wPenaltyID,emi.wRemark, @pStatus as wStatus, emi.wCrtBy, emi.wUpdBy, emi.wUpdDt,wGuid,
						emi.wBFExpAmount, emi.wRealBFExpAmount, emi.wChargeBFExpAmount, emi.wConfrimBFExpAmount,
						emi.wBFExpCardAmount,emi.wRealBFExpCardAmount,emi.wChargeBFExpCardAmount,emi.wConfrimBFExpCardAmount
				FROM eMonthlyInterest as emi left join mAgent as ma on emi.wAgentCodeIn=ma.wAgentCodeIn
				WHERE emi.RowID=@pRowID
			END
			ELSE BEGIN 
				SELECT TOP 1 emi.RowID, emi.wCompNo, emi.wCageCodeIn, wShift, emi.wAgentCodeIn, 
						ma.wAgentCode_Display, ma.wCName as  wAgentCName, wCapitalTranRid, 
						wCustomerRid,wCurrCode, wRefNo, wDepositDateTime,
						wYearMth,wTtlRolling,emi.wTtlCapitalAmount,wOrgPoint,wPoint,wOrgInterestAmount,wConfrimPoint,wIsPartialPoint,wInterestDate, 
						wCapitalAmount, wRate, wInterestAmount, wTtlPenalty, 
						wOrgChargePenalty,wChargePenalty, wRealPenalty, wRealInterestAmount, 
						wConfrimInterestAmount, wConfrimPenalty, wPeriodCodeIn, 
						wCurDateTime, emi.wPenaltyID,emi.wRemark, @pStatus as wStatus, emi.wCrtBy, emi.wUpdBy, emi.wUpdDt,wGuid,
						emi.wBFExpAmount, emi.wRealBFExpAmount, emi.wChargeBFExpAmount, emi.wConfrimBFExpAmount,
						emi.wBFExpCardAmount,emi.wRealBFExpCardAmount,emi.wChargeBFExpCardAmount,emi.wConfrimBFExpCardAmount
				FROM eMonthlyInterest as emi left join mAgent as ma on emi.wAgentCodeIn=ma.wAgentCodeIn
				ORDER BY emi.RowID DESC
			END 

		Drop Table #sMonthlyInterest
		SET @pRtnCode = 0
		RETURN 0        
	END TRY

	BEGIN CATCH
		If @@trancount <> 0 rollback tran
		DECLARE @vLogInfo NVARCHAR(max)
		SET @vLogInfo = '<SessionInfo: >'	
						+ (Select * from #stmpMonthlyInterest FOR XML AUTO)
	--	set @pRtnCode = -1
		EXEC spa.WriteErrorLog 10, 10, N'eMonthlyInterest', @vLogInfo, @pRtnCode OUTPUT
		EXEC sp_xml_removedocument @vDocHandle
		set @pRtnCode = -1
		--Select　RowID, wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType,wRecordState　From #tmpIOUPenaltyDtl
		Drop Table #sMonthlyInterest
		RETURN -1
	END CATCH
	
END



GO
