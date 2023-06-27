SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetSMSSunPeopleEasyBetAssignPoint] (
/*
版面: api: telebetAssignPoint call 完發SMS
Remark: R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(買點)
Exec  [telb].[SCMv3_GetSMSSunPeopleEasyBetAssignPoint]   10000000010555

*/
	@pRowID BIGINT --SUNERP.dbo.TelebetWalletTran.RowID
)AS
BEGIN
	SET NOCOUNT ON;

/*
聯盟E城
好E投買點     
馬尼拉晨麗2太陽城  
(AA) 001組 9999
陳大文 - 陳總 
身份級別：[非凡] [批額代理] 
客戶分類 : 無  
買入金額 : 0.0002萬 CNY 
買入點數 : 0.002萬 
累計點數 : 0.308萬 CNY 
開始時間：2018-12-13 07:46 UTC+8 
跟進組別/人員 : 
市場拓展部 - 菲-A-蔣永發 - 關文俊 (主) 
*/
	DECLARE @sAgentCodeIn  VARCHAR(14),
		    @sUUID  VARCHAR(30),
			@sAdmissionID BIGINT,  
			@sTableAmt DECIMAL(18,4),--臺面數,即好E投累計點數額
			@sCurrCode  VARCHAR(3),
			@sWalletTotalBalStr NVARCHAR(200) = N'', --好E投累計點數額: 1,234 萬 HKD
			@sStartDt DATETIME2(7),
			@sAgentIdentity VARCHAR(20),
			@sAgentFollowStr NVARCHAR(500) = N'',
			@sTelbTranVer INT

	DECLARE @sRtnTable TABLE(
		RowID  BIGINT,        --telb.eTelebetAgentWalletTran.RowID
		AgentCodeIn VARCHAR(14) NOT NULL,
		LineGrpCompCName NVARCHAR(40), 
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AgentNickName NVARCHAR(40),
		AccountType VARCHAR(10),
		CRMAgentIdentity VARCHAR(20),
		CRAmount NUMERIC(18,4),
		CRCurrCode VARCHAR(3),
		Point NUMERIC(18,4),
		WalletTotalBalStr NVARCHAR(200),
		StartDt DATETIME2(7),
		AgentFollowStr NVARCHAR(500),
		TelbTranVer INT 
	);

	SELECT @sAgentCodeIn = AgentCodeIn, @sUUID = UUID
	FROM SUNERP.dbo.TelebetWalletTran
	WHERE RowID = @pRowID;

	SELECT @sAgentIdentity = wAgentIdentity
	FROM RollsMary.dbo.fnGetAgentIdentity(@sAgentCodeIn)

	SELECT @sAdmissionID = tt.AdmissionID
	FROM SUNERP.dbo.TelebetTranDtl AS ttd 
	INNER JOIN SUNERP.dbo.TelebetTran AS tt ON ttd.AdmissionID = tt.AdmissionID 
	INNER JOIN RollsMary.dbo.mCustomer AS c ON tt.CustomerRID = c.RowID 
	LEFT JOIN RollsMary.dbo.mAgent AS m ON m.wAgentCodeIn = @sAgentCodeIn
	WHERE ttd.UUID = @sUUID;

	--更新 2018-07-11 12:00 USER CONFIRM 是SHOW 客人的枱面數
	--貨幣跟eTelebetTran,  不用顯示多貨幣.
	--未離場用這種方法拿已經是最新的
	SELECT @sTableAmt = tghb.CustCurTableBal / 10000
	FROM SUNERP.dbo.TelebetGameHistBal tghb
	WHERE tghb.AdmissionID = @sAdmissionID
		
    SELECT @sCurrCode = CurrCode, 
		@sTelbTranVer = TelbTranVer
	FROM SUNERP.dbo.TelebetTran WHERE AdmissionID = @sAdmissionID;
	IF ISNULL(@sCurrCode,'') = ''
	BEGIN
		SELECT @sCurrCode = CurrCode FROM SUNERP.dbo.TelebetWalletTran WHERE RowID = @pRowID; 
	END	

	SET @sWalletTotalBalStr = CONCAT(FORMAT(ISNULL(@sTableAmt,0),N'#,##0.#### 萬 '),@sCurrCode)	 

	SELECT @sStartDt = MIN(ttd.CrtTimestamp)
	FROM SUNERP.dbo.TelebetTranDtl ttd WITH(NOLOCK)
	WHERE ttd.AdmissionID = @sAdmissionID AND
		  ttd.ActionType IN('FUND_IN','FUND_IN_REQUEST','TRANSFER_FUND_IN')

	;WITH cteAgentFollowStr AS(
		SELECT ROW_NUMBER() OVER(ORDER BY md.wCName,mt.wName,mu.wCName) AS wRowNum,CONCAT(md.wCName,' - ',mt.wName, ' - ',mu.wCName,IIF(mfd.wIsMainInCharge='Y',N'(主)',N'')) AS wAgentFollowStr
		FROM RollsMary.dbo.mAgentFollow mf
		INNER JOIN RollsMary.dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID
		INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = mfd.wUsrRid
		INNER JOIN RollsMary.dbo.mTeam mt ON mt.RowID = mf.wTeamRid
		INNER JOIN RollsMary.dbo.mDepartment md ON md.RowID = mt.wDeptRID
		WHERE mf.wAgentCodeIn = @sAgentCodeIn AND
				mf.wStatus = 'A' AND
				mfd.wStatus = 'A' AND
				mfd.wYearMth = '' AND
				mf.wYearMth = '' AND
				mfd.wIsMainInCharge = 'Y' --只顯示主跟進人
	)
	SELECT @sAgentFollowStr = CONCAT(@sAgentFollowStr,IIF(ISNULL(@sAgentFollowStr,'') = '','',CONCAT(CHAR(13),CHAR(10))),cafs.wAgentFollowStr)
	FROM cteAgentFollowStr cafs
	ORDER BY cafs.wRowNum
	
	INSERT INTO @sRtnTable ( RowID,
	                         AgentCodeIn,
	                         LineGrpCompCName,
	                         AgentCode_Display,
	                         AgentCName,
							 AgentNickName,
							 AccountType,
							 CRMAgentIdentity,
	                         CRAmount,
	                         CRCurrCode,
	                         Point,
	                         WalletTotalBalStr,
	                         StartDt,
							 AgentFollowStr,
							 TelbTranVer)
	SELECT  twt.RowID,
			twt.AgentCodeIn,
			clg.wLineGrpCompCName,
			ma.wAgentCode_Display,
			ma.wCName,
			ma.wNickName,
			ma.wAccountType,
			@sAgentIdentity,
			twt.Amount * (1-twt.Ratio/100),
			twt.CurrCode,
			twt.Amount,
			@sWalletTotalBalStr,
			@sStartDt,
			@sAgentFollowStr,
			@sTelbTranVer
	FROM SUNERP.dbo.TelebetWalletTran twt 
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = twt.AgentCodeIn 
	LEFT JOIN RollsMary.dbo.mCompanyLineGrp clg ON clg.wCompNo = twt.CompNo AND clg.wCageCodeIn = twt.CageCodeIn AND clg.wExpireYearMth = '' AND clg.wLineGrp = ''  
	WHERE twt.RowID = @pRowID

	SELECT *  FROM @sRtnTable;

END
GO
