SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetAgentSummary]
(
	/*
		exec test.spqGetAgentSummary '1000000001', '1000010180'
		exec test.spqGetAgentSummary '1000000001', '1000010181'
		exec dbo.spqGetAgentSummary '1000000001', '1000048634','macau'
		exec dbo.spqGetAgentSummary '1000000001', '1000010181','australia'		
		exec dbo.spqGetAgentSummary '1000000001', '1000010180','macau'
		exec dbo.spqGetAgentSummary '1000000001', '1000048656','macau'
		exec dbo.spqGetAgentSummary '1000000001', '1000048649','macau'
	*/
    @pCageCodeIn			VARCHAR(14),
    @pAgentCodeIn			VARCHAR(14),
	@pLocation				VARCHAR(15) = 'macau'
)
AS
BEGIN
	SET NOCOUNT ON
  -- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int, @sLocationGrp varchar(15)
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
    
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    )
        
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)	
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo
		
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where v.wLvlAgentCodeIn = @pAgentCodeIn	And v.wExpireYearMth=''
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
	Declare @sIOUPenalty NUMERIC(18,4), @sIOUPenaltyForeignHKD NUMERIC(18,4)  
	Declare @sIOUYPenalty NUMERIC(18,4), @sIOUYPenaltyForeignHKD NUMERIC(18,4)  
	Declare @sIOUFPenalty NUMERIC(18,4), @sIOUFPenaltyForeignHKD NUMERIC(18,4)  

	-- Remark: if location is macau, then need to include foreign Penalty (in HKD)
	IF @sSHRInterfaceOn ='Y' BEGIN
		Select 
				@sIOUPenalty = sum(CASE WHEN wMType ='IOU' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUYPenalty = sum(CASE WHEN wMType ='Y' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUFPenalty = sum(CASE WHEN wMType ='F' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUPenaltyForeignHKD = sum(CASE WHEN wMType ='IOU' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUYPenaltyForeignHKD = sum(CASE WHEN wMType ='Y' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUFPenaltyForeignHKD = sum(CASE WHEN wMType ='F' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END) 
			From eIOUPenalty ip
				inner join #sTmpLevelList v on v.wAgentCodeIn=ip.wAgentCodeIn
				left join mCompany mc on ip.wCompNo = mc.wCompNo
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O'
				  And (@pLocation In ('', 'macau') or mc.wLocation =@pLocation)
	END
	ELSE BEGIN
		Select 
				@sIOUPenalty = sum(CASE WHEN wMType ='IOU' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUYPenalty = sum(CASE WHEN wMType ='Y' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUFPenalty = sum(CASE WHEN wMType ='F' And mc.wLocation=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUPenaltyForeignHKD = sum(CASE WHEN wMType ='IOU' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUYPenaltyForeignHKD = sum(CASE WHEN wMType ='Y' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END),
				@sIOUFPenaltyForeignHKD = sum(CASE WHEN wMType ='F' And mc.wLocation!=@pLocation THEN (isnull(ip.wCurPenaltyHKD,0)- isnull(ip.wTotSettleAmtHKD,0)) ELSE 0 END)   
			From eIOUPenalty ip 
				left join mCompany mc on ip.wCompNo = mc.wCompNo
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O' And ip.wAgentCodeIn = @pAgentCodeIn
				  And (@pLocation In ('', 'macau') or mc.wLocation =@pLocation)
	END
	DECLARE @sCountAuth INT
	DECLARE @sAgentCode NVARCHAR(20)
	SELECT @sAgentCode = wAgentCode FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn
	SELECT @sCountAuth = COUNT(*) FROM mAgent WHERE wAgentCode = @sAgentCode AND wType ='AUTH' AND wStatus  ='A'

    --INSERT INTO @temp SELECT wAgentCodeIn FROM mAgentLevel WHERE wLvlAgentCodeIn = @pAgentCodeIn;
    ;WITH cteAgentBal AS (
		SELECT 
        	wAgentCodeIn, 
        	wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)), 
            wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)) 
		FROM 
        	mAgentBal ab WITH (NOLOCK)
        LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ab.wCurrCode = cp.wCurr 
		INNER JOIN 
			dbo.mCompany mc ON ab.wCompNo = mc.wCompNo   
			--And (@pLocation In ('', 'macau') or mc.wLocation =@pLocation)
        WHERE 
        	wAgentCodeIn = @pAgentCodeIn 
		GROUP BY 
        	wAgentCodeIn
	), cteCreditTran AS (
		SELECT ect.wAgentCodeIn,
			   SUM(ect.wCapitalAmt + (isnull(ect.wForeignCapitalAmt, 0) * isnull(cp.wFxRate, 1))) as wCapitalAmt
		FROM dbo.eCreditTran ect
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
			) cp
			ON ect.wCurrCode = cp.wCurr
		WHERE ect.wAgentCodeIn = @pAgentCodeIn
			AND ect.wStatus = 'O'
		GROUP BY ect.wAgentCodeIn
	)
    SELECT
		a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, a.wAgentCode, a.wAgentCode_Src, a.wAgentCode_Old,a.wAgentCode_Display, a.wSubCode, a.wAgentCodeIn, 
		a.wCName, a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, 
		a.wTelSMS, a.wTelSMS_Roll, a.wIDType, a.wIDNo, a.wNationality, lu.wTitle as wProvince, a.wCounty, a.wLang1, a.wLang2, a.wRemark, a.wWebPassword, a.wAgentLevel, 
		a.wUpLvlAgentCodeIn, --a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wAllLevelAgentCodeIn, 
--		a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, 
        a.wRelateAgentCodeIn, a.wAccountType, a.wCreateDate, a.wTerminateDate, a.wStatus, a.wType, 
        a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, a.wIsShareGrp, a.wShareLevel, a.wLineGrp, a.wUpdBy, a.wUpdDt, 
        upLv.wAgentCode AS wUpLvAgentCode, upLv.wCName AS wUpLvAgentCName,
        aI.wAgentCode AS wIAgentCode, aI.wCName AS wIAgentCName,
        aI2.wAgentCode AS wI2AgentCode, aI2.wCName AS wI2AgentCName,     
		ISNULL(@sCountAuth,0)   AS wCountAuth,
        c.wCName AS wCageCName,
        comp.wCName AS wCompCName,
        al.wCName AS wLang1CName,
        ac.wCardNo,
        country.wCName AS wCountryCName,
        lu.wTitle AS wProvinceName,
        wAgentType = luAgentType.wTitle,
        wLevelType = luLevelType.wTitle,
		wAccountTypeName = luAccountType.wTitle + ISNULL(luAccountTypeName.wTitle,''),
		ISNULL(ab.wStoreCashChip,0) As wStoreCashChip,
		ISNULL(ab.wHoldChipAmt,0) As wHoldChipAmt,
		ISNULL(cr.wCapitalAmt,0) As wCapitalAmt,		
		ISNULL(@sIOUPenalty,0)+ISNULL(@sIOUPenaltyForeignHKD,0) as wIOUPenalty,
		ISNULL(@sIOUYPenalty,0)+ISNULL(@sIOUYPenaltyForeignHKD,0) as wIOUYPenalty,
		ISNULL(@sIOUFPenalty,0)+ISNULL(@sIOUFPenaltyForeignHKD,0) as wIOUFPenalty,
		(ISNULL(a.wIDExpireDate, a.wPassptExpiry)) as wIDExpireDate, a.wIsDirectCreditAcc as wIsDirectCreditAcc,
		a.wExpTerminate as wExpTerminate, a.wExpAutoTransfer as wExpAutoTransfer,
		(CASE WHEN ass.wMainResponseStaff is null AND ass.wBdGroup is null AND ass.wMarketResponseStaff is null AND ass.wOverseaResponseStaff is null
			THEN '' ELSE
			ISNULL(ass.wMainResponseStaff, '') + ' | ' + ISNULL(ass.wBdGroup, '') + ' | ' + ISNULL(ass.wMarketResponseStaff, '') + ' | ' + ISNULL(ass.wOverseaResponseStaff, '')
		END) as wFollowGroup,
        ae.wStopM, ae.wStopSettleTran
    FROM
        (SELECT * FROM mAgent WHERE wAgentCodeIn=@pAgentCodeIn) AS a
	LEFT JOIN
		mAgent aI ON a.wIntroducerCodeIn = aI.wAgentCodeIn
	LEFT JOIN
		mAgent aI2 ON a.wIntroducerCodeIn2 = aI2.wAgentCodeIn
    LEFT JOIN
    	mAgent upLv ON a.wUpLvlAgentCodeIn = upLv.wAgentCodeIn
    LEFT JOIN
    	mCage c ON a.wCageCodeIn = c.wCageCodeIn
	LEFT JOIN
    	mCompany comp ON a.wCompNo = comp.wCompNo
    LEFT JOIN
    	mAgentLang al ON a.wLang1 = al.wLangCode
    LEFT JOIN
    	mAgentCard ac ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wType=30 AND ac.wStatus='A'
    LEFT JOIN
    	mCountry country ON a.wNationality = country.wCountryCode
    LEFT JOIN
    	mLookUp lu ON a.wProvince = lu.wCode AND lu.wType='PROVI' AND lu.wActive = 'Y'
    LEFT JOIN
    	mLookUp luAgentType ON a.wAgentType = luAgentType.wCode AND luAgentType.wType='AGENTTYPE' AND luAgentType.wActive = 'Y'
    LEFT JOIN
    	mLookUp luLevelType ON a.wLevelType = luLevelType.wCode AND luLevelType.wType='AGENTLEVEL' AND luLevelType.wActive = 'Y'
	LEFT JOIN
    	mLookUp luAccountType ON a.wAccountType = luAccountType.wCode AND luAccountType.wType='AGENT_ACCT_TYPE' AND luAccountType.wActive = 'Y'
	LEFT JOIN
    	mLookUp luAccountTypeName ON a.wAccountType = luAccountTypeName.wCode AND luAccountTypeName.wType='ACCT_TYPE_AMT' AND luAccountTypeName.wActive = 'Y'
	LEFT JOIN
		cteAgentBal ab on ab.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
		cteCreditTran cr on cr.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		mAgentAssistance ass on ass.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	mAgentExt ae ON a.wAgentCodeIn = ae.wAgentCodeIn

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	
END
GO
