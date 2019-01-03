SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetAgentByAgentCode]
(
	/*
		exec spqGetAgentByAgentCode '', 'AAV616', '', 0, 0
		exec spqGetAgentByAgentCode '', '0011', '', 0, 0
		exec spqGetAgentByAgentCode '', '001組 1', '', 0, 0
		exec spqGetAgentByAgentCode '', '001組 1671Y', '', 0, 0,'Y'
		exec spqGetAgentByAgentCode '', '001組 1', '', 0, 0,''
		
		exec spqGetAgentByAgentCode '', 'AA0910', '', 0, 0,''
		exec test.spqGetCustRatioByAgentCode '', '', '9000029170', 0, 0,'','macau', '201506'
	*/
	@pLineGrp AS		VARCHAR(10),
    @pAgentCode AS		NVARCHAR(15),
    @pAgentCodeIn AS	VARCHAR(15),
    @pCompNo AS			INT = 0,
    @pUserRid AS		BIGINT = 0,
	@pIncludeTerminate	VARCHAR='',
	@pLocation			NVARCHAR(15)='macau',
	@pYearMth	as		VARCHAR(6)=''

)
AS
BEGIN
SET NOCOUNT ON
	---
	--IF (SELECT CHARINDEX(@pLineGrp +'|', (Select wValue from mSysTable Where wItemCode = 'VIEWGRP_HAVE_SCRIGHT'))) >0 BEGIN
	--	SET @pLineGrp = '';
	--END
	---
	IF (@pAgentCode != '' AND @pAgentCodeIn = '')
	BEGIN
		-- PRINT @pAgentCode;		
		SELECT TOP 1 @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent WITH (NOLOCK)
				WHERE (@pIncludeTerminate!='' OR wStatus='A') AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) 
						And wType Not In ('AUTH')
	END	
	PRINT @pAgentCodeIn;
	PRINT @pYearMth;

	DECLARE
		@sUserDept AS	VARCHAR(15) = ''
    
	SELECT @sUserDept = wDept FROM mUsr WHERE RowID = @pUserRid

	;WITH cteChipBBal AS (
		SELECT 
    		SUM(ab.wStoreCashChip) AS wStoreCashChip, 
            SUM(ab.wMthInterestAmt) AS wMthInterestAmt
		FROM
    		dbo.mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	dbo.mCompany mc WITH (NOLOCK) ON ab.wCompNo = mc.wCompNo
		WHERE
    		ab.wAgentCodeIn = @pAgentCodeIn 
		AND
			ab.wCurrCode  = (SELECT TOP 1 wCurrCode FROM mCompany WHERE wLocation = @pLocation)
		AND
			mc.wLocation = @pLocation
	),
	cteAgentRemark AS (
		SELECT
    		SUM(CASE WHEN wImportance >= 5 THEN 1 ELSE 0 END) AS wHighImportance,
			SUM(CASE WHEN wImportance < 5 THEN 1 ELSE 0 END) AS wLowImportance
		FROM
    		dbo.mAgentRemarkHis arh WITH (NOLOCK)
		WHERE
    		wAgentCodeIn = @pAgentCodeIn
		AND
    		ISNULL(arh.wExpireDatetime, '9999-12-31') >= GETDATE()
		AND
    		ISNULL(wForCompNo, @pCompNo) = @pCompNo
		AND
    		(wLocation = '' OR ',' + wLocation + ',' LIKE '%,' + @sUserDept + ',%')
	),
    cteMLookup AS (
    	SELECT 
        	* 
        FROM 
        	dbo.mLookup lu WITH (NOLOCK)
        WHERE 
        	wType IN ('AGENTLEVEL', 'AGENTTYPE')
        AND 
        	(lu.wUserLineGrp IS NULL OR lu.wUserLineGrp = @pLineGrp) 
        AND 
        	lu.wActive = 'Y'
    ),
	cteCreateTran AS (
		SELECT 
			ct.wAgentCodeIn,
        	SUM(CASE WHEN wCurrCode = 'HKD' THEN wCreditDay ELSE 0 END) AS wCreditDay,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCreditAmt ELSE 0 END) AS wCreditAmt,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN wForeignCapitalAmt * ct.wFxRate ELSE 0 END) AS wCapitalAmt,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wPercent ELSE 0 END) AS wPercent
        FROM 
        	dbo.eCreditTran ct WITH (NOLOCK)
        WHERE 
        	ct.wStatus='O'
		GROUP BY 
			ct.wAgentCodeIn
	),
	cteCustAgentTypeDtl as (
		SELECT p.wYear ,p.wMonth , a.wAgentCodeIn ,
				cast(sum((case when e.wAgentType ='AGENT' then 1 else 0 end)) as numeric(18,4)) as wCnt_Agent,
				cast(sum((case when e.wAgentType ='GAMBLERS' then 1 else 0 end)) as numeric(18,4)) as wCnt_Gambler	
			FROM dbo.eCustWinLossTran e WITH (NOLOCK)
			inner join dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo=e.wCompNo and e.wDate between  p.wStartDate and p.wEndDate 
			inner join dbo.mCustomer c WITH (NOLOCK) on c.RowID =e.wCustomerRid 
			inner join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn =c.wAgentCodeIn
			where p.wYear+p.wMonth=@pYearMth 
				and @pYearMth<>''
				and a.wAgentCodeIn=@pAgentCodeIn 						  
			group by p.wYear ,p.wMonth , a.wAgentCodeIn
	),
	cteCustAgentType as (		
		Select wAgentCodeIn, cast((case when wCnt_Agent+wCnt_Gambler=0 then 
						0 
						else
							round(((wCnt_Agent /
							(wCnt_Agent+wCnt_Gambler)) *100 ),0,0)
						end	) as numeric(18,4)) as wRatio_Agent,
				cast((case when wCnt_Agent+wCnt_Gambler=0 then 
						0 
						else
							100 - round(((wCnt_Agent /
							(wCnt_Agent+wCnt_Gambler)) *100),0,0)
						end	) as numeric(18,4)) as wRatio_Gambler
		from cteCustAgentTypeDtl
	)
	SELECT 
		a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, a.wAgentCode, a.wAgentCodeIn, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wShareGrp,
		a.wRelateAgentCodeIn, a.wUpLvlAgentCodeIn, a.wAgentLevel, 
		a.wCName, a.wEName, a.wSex, a.wLang1, a.wAccountType, a.wCreateDate, a.wLineGrp, a.wStatus, a.wCurAgentCodeIn, a.wType, a.wWrittenLang,
		a.wStoreLock, a.wStoreNegative, wStoreNegativeAmt = ISNULL(a.wStoreNegativeAmt, 0), 
        a.wSmsSingleRoom, wAgentType = luAT.wTitle,
		a.wIDNo, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wTelSMS_Exp, 
        a.wIVRPwd, a.wNoIVR,
        wLevelType = luAL.wTitle,
		ct.wCreditDay, CONVERT(NUMERIC(18,4), ct.wCreditAmt) AS wCreditAmt, ct.wCapitalAmt, ct.wPercent,
		ac.wCardNo as wCardNo,
		ab.wStoreCashChip AS wGrpTotAmt_Cash, ab.wMthInterestAmt AS wMthInterestAmt, 
		arh.*,
		a.wEliteMember AS wEliteMember,
		isnull(cust.wRatio_Agent, 0) as wRatio_Agent,
		isnull(cust.wRatio_Gambler, 0) as wRatio_Gambler 
	FROM
		dbo.mAgent a WITH (NOLOCK)
	LEFT JOIN
		cteCreateTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
	LEFT JOIN
		dbo.mAgentCard ac WITH (NOLOCK) ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType ='30'
    LEFT JOIN
    	cteMLookup luAL ON luAL.wType = 'AGENTLEVEL' AND luAL.wCode = a.wLevelType
    LEFT JOIN
    	cteMLookup luAT ON luAT.wType = 'AGENTTYPE' AND luAT.wCode = a.wLevelType
	LEFT JOIN
		cteCustAgentType cust on cust.wAgentCodeIn=a.wAgentCodeIn 
	CROSS JOIN
		cteChipBBal AS ab
	CROSS JOIN
		cteAgentRemark arh
	WHERE
		(@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
	AND
		a.wAgentCodeIn = @pAgentCodeIn
	AND
		(@pIncludeTerminate!='' OR a.wStatus='A')
	AND
		a.wType IN ('AGENT','STORE','STOREC')
	
END


GO
