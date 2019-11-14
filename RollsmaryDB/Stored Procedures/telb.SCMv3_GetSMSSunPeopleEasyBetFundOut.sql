SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_GetSMSSunPeopleEasyBetFundOut] (   
/*
版面:  call api: telebetFundOut 或者 api telebetExit後call sp: [telb].[SCMv3_ActionEasybetExchange] 後發SMS   
Remark: R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(退點) 
exec  [telb].[SCMv3_GetSMSSunPeopleEasyBetFundOut] 10000000010555
*/
	@pRowID BIGINT --telb.eTelebetAgentWalletTran.RowID
)AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sAgentCodeIn  VARCHAR(14),
		@sUUID  VARCHAR(30),
		@sAdmissionID BIGINT, 
		@sTableAmt DECIMAL(18,4),--臺面數,即好E投累計點數額
		@sCurrCode  VARCHAR(3),
		@sTelbCust_Display NVARCHAR(30),
		@sTelbCustCName  NVARCHAR(30),
		@sWalletTotalBalStr NVARCHAR(200) = N'', --好E投累計點數：4,234 萬 CNY 
		@sStartDt DATETIME2(7),
		@sPlayExitDt DATETIME2(7),
		@sAgentIdentity VARCHAR(20),
		@sAgentFollowStr NVARCHAR(500) = N''


	DECLARE @sRtnTable TABLE(
		RowID  BIGINT,        --telb.eTelebetAgentWalletTran.RowID
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wLineGrpCompCName NVARCHAR(40),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wAgentNickName NVARCHAR(40),
		wAccountType VARCHAR(10),
		wCRMAgentIdentity VARCHAR(20),
		wFundOutAmount          NUMERIC(18,4),
		wFundOutCurrCode          VARCHAR(3),
		wFundOutPoint			 NUMERIC(18,4),
		wWalletTotalBalStr NVARCHAR(200),
		wStartDt DATETIME2(7),
		wPlayExitDt DATETIME2(7),
		wAgentFollowStr NVARCHAR(500)
	);
	

	SELECT @sAgentCodeIn = AgentCodeIn, @sUUID = UUID
	FROM SUNERP.dbo.TelebetWalletTran
	WHERE RowID = @pRowID;

	SELECT @sAgentIdentity = wAgentIdentity
	FROM dbo.fnGetAgentIdentity(@sAgentCodeIn)

	SELECT @sAdmissionID = tt.AdmissionID
	FROM SUNERP.dbo.TelebetTranDtl AS ttd 
	INNER JOIN SUNERP.dbo.TelebetTran AS tt ON ttd.AdmissionID = tt.AdmissionID 
	INNER JOIN dbo.mCustomer AS c ON tt.CustomerRID = c.RowID 
	LEFT JOIN dbo.mAgent AS m ON m.wAgentCodeIn = @sAgentCodeIn
	WHERE ttd.UUID = @sUUID;

	
	--更新 2018-07-11 12:00 USER CONFIRM 是SHOW 客人的枱面數
	--貨幣跟eTelebetTran,  不用顯示多貨幣.
	--未離場用這種方法拿已經是最新的
	SELECT @sTableAmt = tghb.CustCurTableBal / 10000
	FROM SUNERP.dbo.TelebetGameHistBal tghb
	WHERE tghb.AdmissionID = @sAdmissionID
		
    SELECT @sCurrCode = CurrCode FROM SUNERP.dbo.TelebetTran WHERE AdmissionID = @sAdmissionID;
	IF ISNULL(@sCurrCode,'') = ''
	BEGIN
		SELECT @sCurrCode = CurrCode FROM SUNERP.dbo.TelebetWalletTran WHERE RowID = @pRowID; 
	END	

	SET @sWalletTotalBalStr = CONCAT(FORMAT(ISNULL(@sTableAmt,0),N'#,##0.#### 萬 '),@sCurrCode)	 

	SELECT @sStartDt = MIN(ttd.CrtTimestamp)
	FROM SUNERP.dbo.TelebetTranDtl ttd WITH(NOLOCK)
	WHERE ttd.AdmissionID = @sAdmissionID AND
		  ttd.ActionType IN('FUND_IN','FUND_IN_REQUEST','TRANSFER_FUND_IN')

	SELECT @sPlayExitDt = ttd.CrtTimestamp
	FROM SUNERP.dbo.TelebetTranDtl ttd WITH(NOLOCK)
	WHERE ttd.AdmissionID = @sAdmissionID AND
		  ttd.ActionType = 'PLAY_EXIT'

	;WITH cteAgentFollowStr AS(
		SELECT ROW_NUMBER() OVER(ORDER BY md.wCName,mt.wName,mu.wCName) AS wRowNum,CONCAT(md.wCName,' - ',mt.wName, ' - ',mu.wCName,IIF(mfd.wIsMainInCharge='Y',N'(主)',N'')) AS wAgentFollowStr
		FROM dbo.mAgentFollow mf
		INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID
		INNER JOIN dbo.mUsr mu ON mu.RowID = mfd.wUsrRid
		INNER JOIN dbo.mTeam mt ON mt.RowID = mf.wTeamRid
		INNER JOIN dbo.mDepartment md ON md.RowID = mt.wDeptRID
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
	                         wAgentCodeIn,
	                         wLineGrpCompCName,
	                         wAgentCode_Display,
	                         wAgentCName,
	                         wAgentNickName,
	                         wAccountType,
							 wCRMAgentIdentity,
	                         wFundOutAmount,
	                         wFundOutCurrCode,
	                         wFundOutPoint,
	                         wWalletTotalBalStr,
	                         wStartDt,
	                         wPlayExitDt,
	                         wAgentFollowStr )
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
			@sPlayExitDt,
			@sAgentFollowStr
	FROM SUNERP.dbo.TelebetWalletTran twt 
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = twt.AgentCodeIn 
	LEFT JOIN dbo.mCompanyLineGrp clg ON clg.wCompNo = twt.CompNo AND clg.wCageCodeIn = twt.CageCodeIn AND clg.wExpireYearMth = '' AND clg.wLineGrp = ''  
	WHERE twt.RowID = @pRowID


	SELECT *  FROM @sRtnTable;

END
GO
