SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[UpdIOU_CreditDay_Rate]
(
	/*
		版面: 罰息設定管理 > 應用借貸天數及息率

		-- For Whole Share Group (BB, BB1)
			-- exec spa.UpdIOU_CreditDay_Rate 10, '1000000001', '1000010095', '1000010291', '', '09/01/2012', '09/30/2012', '', '', 0, 0, 1000000001
		-- For Individual (BB1)
			-- exec spa.UpdIOU_CreditDay_Rate 10, '1000000001', '', '', '1000010291', '09/01/2012', '09/30/2012', '', '1000010299', 20, 2, 1000000001
			-- exec spa.UpdIOU_CreditDay_Rate 10, '1000000001', '', '', '1000010291', '09/01/2012', '09/30/2012', 'E11143', '', 18, 2, 1000000001
	*/
	@pCompNo			int,
	@pCageCodeIn		varchar(14),
	@pAgentCodeIn_Group	varchar(14),
	@pAgentCodeIn_Share	varchar(14),
	@pAgentCodeIn		varchar(14),
	@pFromDate			Datetime,
	@pToDate			Datetime,
	@pIOURefNo			varchar(15),	
	@pConditionType		varchar(10),
	@pAgentCodeInRoll	varchar(14),
	@pCreditDay			int,
	@pPenaltyRate		NUMERIC (18,4),
	@pUpdBy				bigint,
	@pLocationGrp		VARCHAR(15),
	@pType				varchar(10)='IOU',   -- 'IOU'=IOU, 'F'=Foregin IOU, 'Y'=Operate IOU
	@pCurrCode			varchar(3) = '',
	@pRollSource		varchar(15) = ''
)
AS
SET NOCOUNT ON 
SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
BEGIN
	-------------------------------------------------------------------------------------------------------------------------
	/* -- Get IOU Penalty Record
		Select m.wAgentCode, m1.wAgentCode, m2.wAgentCode, u.wCName, s.* from eIOUPenaltySet s 
			inner Join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn_Group Left Join mAgent m1 on m1.wAgentCodeIn=s.wAgentCodeIn_Share
			Left Join mAgent m2 on m2.wAgentCodeIn=s.wAgentCodeIn Left Join mUsr u on u.RowID=s.wUpdBy
			Where m.wAgentCode='BB' Order by m.wAgentCode, m1.wAgentCode, m2.wAgentCode
	*/
	-------------------------------------------------------------------------------------------------------------------------
	Declare @sCreditDay_Share int, @sCreditDay int
	Declare @sPenaltyRate_Share NUMERIC(18,4), @sPenaltyRate NUMERIC(18,4)
	declare @sAgentCodeIn VARCHAR(14),
			@sContentNew NVARCHAR(1000),
			@sUpdDt DATETIME2(7),
			@sLogRtnCode NVARCHAR(1000),
			@sLogErrMsg NVARCHAR(1000),
			@sToDate DATETIME2(7)
	----
	SET @sToDate = DATEADD(ms, -3, convert(varchar, DATEADD(day, 1, @pToDate), 101))
	SET @sCreditDay_Share = -1; SET @sPenaltyRate_Share = -1;
	SET @sCreditDay = -1; SET @sPenaltyRate = -1;
	SET @pConditionType = 'NORMAL';
	-------------------------------------------------------------------------------------------------------------------------	
	BEGIN TRY
		BEGIN TRAN
		IF (@pAgentCodeIn_Group != '')
		BEGIN	
			Select @sCreditDay_Share = wCreditDay_Share, @sPenaltyRate_Share = wPenaltyRate_Share,
				   @sCreditDay = wCreditDay, @sPenaltyRate = wPenaltyRate	
				From eIOUPenaltySet cs
				LEFT JOIN mCompany mc ON cs.wCompNo = mc.wCompNo
				Where cs.wType='D' And cs.wAgentCodeIn_Group = @pAgentCodeIn_Group And cs.wAgentCodeIn_Share = @pAgentCodeIn_Share
				AND mc.wLocationGrp = @pLocationGrp
			/*
			-- Find Default Setting For Share
			Select e.wCreditDay, e.wPenaltyRate, m.wAgentCode, cs.wCreditDay_Share, cs.wPenaltyRate_Share, e.* from eIOUTran e
				inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
				inner join eIOUPenaltySet cs on cs.wType='D' And cs.wAgentCodeIn_Share=e.wAgentCodeIn And cs.wAgentCodeIn_Share !=''
				Where cs.wAgentCodeIn_Group = @pAgentCodeIn_Group And cs.wAgentCodeIn_Share = @pAgentCodeIn_Share And e.wTranType In ('IO','SO','CIO')  
					  And e.wDate between @pFromDate And @pToDate And (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)
					  And (e.wCreditDay<>cs.wCreditDay_Share Or e.wPenaltyRate<>cs.wPenaltyRate_Share)
			Order by m.wAgentCode, e.wDate
			-- Find Default Setting For Share Group
			Select e.wCreditDay, e.wPenaltyRate, m.wAgentCode, cs.wCreditDay, cs.wPenaltyRate, cs.wAgentCodeIn_Share, e.* from eIOUTran e 
				inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
				inner Join (Select wAgentCodeIn, wLvlAgentCodeIn From mAgentLevel v 
							Where wIsShareGrp='Y' And wExpireYearMth='' And wLvlAgentCodeIn = @pAgentCodeIn_Group
								And v.wAgentCodeIn Not In (Select wAgentCodeIn From eIOUPenaltySet Where wType='I' And wAgentCodeIn !='')
								And v.wAgentCodeIn Not In (Select wAgentCodeIn_Share From eIOUPenaltySet Where wType='D' And wAgentCodeIn_Share !='')) v
							on v.wAgentCodeIn=e.wAgentCodeIn
				inner join eIOUPenaltySet cs on cs.wType='D' And cs.wAgentCodeIn_Group=v.wLvlAgentCodeIn And cs.wAgentCodeIn_Group !=''
				Where cs.wAgentCodeIn_Group = @pAgentCodeIn_Group And cs.wAgentCodeIn_Share = @pAgentCodeIn_Share And e.wTranType In ('IO','SO','CIO')  				  
					  And e.wDate between @pFromDate And @pToDate And (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)
					  And (e.wCreditDay<>cs.wCreditDay Or e.wPenaltyRate<>cs.wPenaltyRate)
				Order by m.wAgentCode, e.wDate
			*/			  
			-- Find Default Setting For Share
			Update e Set e.wCreditDay=cs.wCreditDay_Share, e.wPenaltyRate=cs.wPenaltyRate_Share
				From eIOUTran e
				inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
				inner join eIOUPenaltySet cs on cs.wType='D' And cs.wAgentCodeIn_Share=e.wAgentCodeIn And cs.wAgentCodeIn_Share !=''
				INNER JOIN mCompany mc ON cs.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
				Where cs.wAgentCodeIn_Group = @pAgentCodeIn_Group And cs.wAgentCodeIn_Share = @pAgentCodeIn_Share And e.wTranType In ('IO','SO','CIO','PO')  
					  And e.wCurDateTime between @pFromDate And @sToDate And (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)
					  And (e.wCreditDay<>cs.wCreditDay_Share Or e.wPenaltyRate<>cs.wPenaltyRate_Share)
					  And ((@pIOURefNo = '' And wConditionType = @pConditionType) OR @pIOURefNo !='')  -- 無refer no 先default normal condition
					  AND ((e.wCurrCode = @pCurrCode AND cs.wCurrCode = @pCurrCode) OR @pCurrCode = '') 
					  AND ((e.wRollSource = @pRollSource AND cs.wRollSource = @pRollSource) OR @pRollSource = '')
			-- Find Default Setting For Share Group
			Update e Set e.wCreditDay=cs.wCreditDay, e.wPenaltyRate=cs.wPenaltyRate
				From eIOUTran e
				inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
				inner Join (Select wAgentCodeIn, wLvlAgentCodeIn From mAgentLevel v 
							Where wIsShareGrp='Y' And wExpireYearMth='' And wLvlAgentCodeIn = @pAgentCodeIn_Group
								And v.wAgentCodeIn Not In (Select wAgentCodeIn From eIOUPenaltySet Where wType='I' And wAgentCodeIn !='')
								And v.wAgentCodeIn Not In (Select wAgentCodeIn_Share From eIOUPenaltySet Where wType='D' And wAgentCodeIn_Share !='')) v
							on v.wAgentCodeIn=e.wAgentCodeIn
				inner join eIOUPenaltySet cs on cs.wType='D' And cs.wAgentCodeIn_Group=v.wLvlAgentCodeIn And cs.wAgentCodeIn_Group !=''
				INNER JOIN mCompany mc ON cs.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
				Where cs.wAgentCodeIn_Group = @pAgentCodeIn_Group And cs.wAgentCodeIn_Share = @pAgentCodeIn_Share And e.wTranType In ('IO','SO','CIO','PO')  				  
					  And e.wCurDateTime between @pFromDate And @sToDate And (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)
					  And (e.wCreditDay<>cs.wCreditDay Or e.wPenaltyRate<>cs.wPenaltyRate)
					  And ((@pIOURefNo = '' And wConditionType = @pConditionType) OR @pIOURefNo !='')  -- 無refer no 先default normal condition
					  AND ((e.wCurrCode = @pCurrCode AND cs.wCurrCode = @pCurrCode) OR @pCurrCode = '') 
					  AND ((e.wRollSource = @pRollSource AND cs.wRollSource = @pRollSource) OR @pRollSource = '')
		END
		ELSE IF (@pAgentCodeIn != '')
		BEGIN
			SET @sCreditDay = @pCreditDay; SET @sPenaltyRate = @pPenaltyRate;
			/*
			Select e.wCreditDay, e.wPenaltyRate, m.wAgentCode, @pCreditDay, @pPenaltyRate, @pAgentCodeInRoll, e.*
				From eIOUTran e 
				inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
				Where e.wAgentCodeIn = @pAgentCodeIn And e.wTranType In ('IO','SO','CIO') And e.wDate between @pFromDate And @pToDate And 
					  (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)
				Order by m.wAgentCode, e.wDate
			*/
			IF @pType='IOU' 
			BEGIN
				Update e Set wAgentCodeInRoll = (CASE WHEN @pAgentCodeInRoll ='' THEN e.wAgentCodeInRoll ELSE @pAgentCodeInRoll END),
							 wCreditDay = @pCreditDay, wPenaltyRate = @pPenaltyRate
					From eIOUTran e 
					inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
					INNER JOIN mCompany mc ON e.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
					Where e.wAgentCodeIn = @pAgentCodeIn And e.wTranType In ('IO','SO','CIO','PO') And e.wCurDateTime between @pFromDate And @sToDate
						  And (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)
						  And ((@pIOURefNo = '' And wConditionType = @pConditionType) OR @pIOURefNo !='')  -- 無refer no 先default normal condition
						  AND (e.wCurrCode = @pCurrCode OR @pCurrCode = '') 
						  AND (e.wRollSource = @pRollSource OR @pRollSource = '')
				----
				Update r Set wAgentCodeInRoll = i.wAgentCodeInRoll,
							 wCreditDay = @pCreditDay, wPenaltyRate = @pPenaltyRate
					From eIOUTran r 
					inner join 
						(Select wAgentCodeIn, wAgentCodeInRoll, wRefNo From eIOUTran e Where e.wAgentCodeIn = @pAgentCodeIn And e.wTranType In ('IO','SO','CIO','PO') 
							And e.wCurDateTime between @pFromDate And @sToDate And (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)) i
						 on i.wAgentCodeIn = r.wAgentCodeIn And i.wRefNo = r.wRefNo 		
					INNER JOIN mCompany mc ON r.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
					Where r.wTranType In ('IR','SR','CIR','PR')	
						And ((@pIOURefNo = '' And wConditionType = @pConditionType) OR @pIOURefNo !='')  -- 無refer no 先default normal condition
						AND (r.wCurrCode = @pCurrCode OR @pCurrCode = '') 
						AND (r.wRollSource = @pRollSource OR @pRollSource = '')
			END
			ELSE
			BEGIN		--'F'=Foregin IOU, 'Y'=Operate IOU

				Update e Set wAgentCodeInRoll = (CASE WHEN @pAgentCodeInRoll ='' THEN e.wAgentCodeInRoll ELSE @pAgentCodeInRoll END),
							 wCreditDay = @pCreditDay, wPenaltyRate = @pPenaltyRate
					From eSpecialIOUTran e 
					inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
					INNER JOIN mCompany mc ON e.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
					Where e.wAgentCodeIn = @pAgentCodeIn And e.wTranType In ('IO','SO','CIO') And e.wCurDateTime between @pFromDate And @sToDate
						  And (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)
						  And ((@pIOURefNo = '' And wConditionType = @pConditionType) OR @pIOURefNo !='')  -- 無refer no 先default normal condition
						  AND e.wType=@pType
						  AND (e.wCurrCode = @pCurrCode OR @pCurrCode = '') 
						  AND (e.wRollSource = @pRollSource OR @pRollSource = '')
				----
				Update r Set wAgentCodeInRoll = i.wAgentCodeInRoll,
							 wCreditDay = @pCreditDay, wPenaltyRate = @pPenaltyRate
					From eSpecialIOUTran r 
					inner join 
						(Select wAgentCodeIn, wAgentCodeInRoll, wRefNo From eSpecialIOUTran e Where e.wAgentCodeIn = @pAgentCodeIn And e.wTranType In ('IO','SO','CIO') 
							And e.wCurDateTime between @pFromDate And @sToDate And (@pIOURefNo = '' Or e.wRefNo = @pIOURefNo)) i
						 on i.wAgentCodeIn = r.wAgentCodeIn And i.wRefNo = r.wRefNo 		
					INNER JOIN mCompany mc ON r.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
					Where r.wTranType In ('IR','SR','CIR')	
						And ((@pIOURefNo = '' And wConditionType = @pConditionType) OR @pIOURefNo !='')  -- 無refer no 先default normal condition			  
						AND r.wType=@pType
						AND (r.wCurrCode = @pCurrCode OR @pCurrCode = '') 
						AND (r.wRollSource = @pRollSource OR @pRollSource = '')
			END

		END

		-- Add Log when update
		SET @sAgentCodeIn = isnull((CASE WHEN @pAgentCodeIn_Group != '' THEN @pAgentCodeIn_Group ELSE @pAgentCodeIn END),'')
		SET @sContentNew = 'pCompNo:' + fns.ToString(@pCompNo) + ','  + 
									'pCageCodeIn:' + fns.ToString(@pCageCodeIn)  + ',' +
									'pAgentCodeIn_Group: ' + fns.ToString(@pAgentCodeIn_Group) + ',' +
									'pAgentCodeIn_Share:' + fns.ToString (@pAgentCodeIn_Share)  + ',' +
									'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn) + ',' + 
									'pFromDate:' + fns.ToString(@pFromDate) + ',' +
									'pToDate:' + fns.ToString(@sToDate) + ','  +
									'pIOURefNo:' + fns.ToString(@pIOURefNo) + ',' + 
									'pAgentCodeInRoll:' + fns.ToString(@pAgentCodeInRoll) + ',' + 
									'pCreditDay_Share:' + fns.ToString(@sCreditDay_Share) + ',' + 
									'pPenaltyRate_Share:' + fns.ToString(@sPenaltyRate_Share) + ',' + 
									'pCreditDay:' + fns.ToString(@sCreditDay) + ',' + 
									'pPenaltyRate:' + fns.ToString(@pPenaltyRate) + ',' + 
									'pUpdBy:' + fns.ToString(@pUpdBy) + ',' +
									'pLocationGrp:'+ fns.ToString(@pLocationGrp) + ',' +
									'pType:'+fns.ToString(@pType)
		SET @sUpdDt = GETDATE()
		--
		exec spa.WriteTableLog @pCompNo, @pCageCodeIn, @sAgentCodeIn, 0, 'spaUpdIOU_CreditDay_Rate', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
									   @sLogRtnCode output, @sLogErrMsg output
		---------------------------------------------------------------------------------------
		COMMIT;
	END TRY
	BEGIN CATCH
		if @@TRANCOUNT <> 0 ROLLBACK;
	END CATCH		
END



GO
