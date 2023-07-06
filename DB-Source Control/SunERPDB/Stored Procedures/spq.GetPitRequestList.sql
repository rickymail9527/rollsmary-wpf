SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitRequestList]

/*
			exec [spq].[GetPitRequestList] 0, '', '' ,'', NULL, NULL, 'W', ''
	*/

	@pCompNo			INT=25,
	@pCageCodeIn		VARCHAR(14)='2500000001',
	@pAgentCodeIn		VARCHAR(14)='',
	@pTicketNumber		VARCHAR(10)='',
	@pStartDT			DATETIME2(7)=NULL,
	@pEndDT				DATETIME2(7)=NULL,
	@pRecStatus			VARCHAR(20)='',  -- 可接受多於一個recstatus
	@pReferNo			VARCHAR(30)='',
	@pSourceType		VARCHAR(15)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	  

	DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn,
	@sTicketNumber		VARCHAR(10) = @pTicketNumber,
	@sStartDT			DATETIME2(7) = @pStartDT,
	@sEndDT				DATETIME2(7) = @pEndDT,
	@sRecStatus			VARCHAR(20) = @pRecStatus,  -- 可接受多於一個recstatus
	@sReferNo			VARCHAR(30) = @pReferNo,
	@sSourceType		VARCHAR(15) = @pSourceType

		/*	
	DECLARE @sResult TABLE
	(
		RowID					BIGINT,	
		TicketNumber			VARCHAR(10),
		TickType				VARCHAR(5),
		ReferTable				VARCHAR(30),
		ReferRID				BIGINT,
		AgentCodeIn				VARCHAR(14),
		AuthAgentCodeIn			VARCHAR(14),
		AgentCode				NVARCHAR(20),
		AgentCodeInDisplay		NVARCHAR(30),
		AuthAgentCodeInDisplay  NVARCHAR(30),
		AgentCName				NVARCHAR(50),
		CustType				VARCHAR(10),
		CustName				VARCHAR(10),
		CustReferRID			BIGINT,
		CustTel					VARCHAR(20),
		IsIVR					CHAR(1),
		TicketRecStatus			CHAR(1),
		RecStatus				CHAR(1),
		TranType				VARCHAR(20),
		CurrCode				VARCHAR(3),
		ReferNo					VARCHAR(30),
		ATARefNo				VARCHAR(30), -- added on 28//11/2019
		Amt						NUMERIC(18,4),
		RequestRemark			NVARCHAR(2000),
		ResponseRemark			NVARCHAR(2000),
		RollTranNo				VARCHAR(14),
		RollType				VARCHAR(20),
		FollowBy				BIGINT,
		FollowByStaffName		NVARCHAR(30),
		UpdBy					BIGINT,
		UpdByStaffName			NVARCHAR(30),
		UUID					varchar(30),
		SettleUUID				varchar(30),
		UpdDT					DATETIME2(7),
		AUCOMM					CHAR(1),	
		AUIOU					CHAR(1),
		AUSTORE					CHAR(1),
		AUOTHER					CHAR(1),
		LabelCashSecretPlay		CHAR(1),
		LabelCreditSecretPlay	CHAR(1),
		ShowType				varchar(5),				                  
		SeqNo					INT,
		IVRPwd                  varchar(500),
		CardCode                NVARCHAR(5),  
		BTARefNo				VARCHAR(30),
		ToAgentCodeIn           VARCHAR(14),
		ToAgentCodeInDisplay    NVARCHAR(30),
		SourceType				VARCHAR(15),
		IsTransferCentre        CHAR(1),
		TransferCentreGUID      VARCHAR(30),
		ToAgentCode             NVARCHAR(20),
		ToAgentCName            NVARCHAR(50),
		PitTranRequestDtlRID BIGINT,
		IsEdited VARCHAR(1)
	)
	select * from @sResult return
		--   */

	

	CREATE TABLE #sPitTranRequest
	(
		RowID						BIGINT,
		TicketNumber				VARCHAR(10),
		TickType					VARCHAR(5),
		ReferTable					VARCHAR(30),
		ReferRID					BIGINT,
		AgentCodeIn					VARCHAR(14),
		AuthAgentCodeIn				VARCHAR(14),
		AgentCode					NVARCHAR(20),
		AgentCodeInDisplay			NVARCHAR(30),
		AuthAgentCodeInDisplay		NVARCHAR(30),
		AgentCName					NVARCHAR(50),
		CustType					VARCHAR(10),
		CustReferRID				BIGINT,
		CustName					NVARCHAR(50),
		CustTel						VARCHAR(20),
		TranType					VARCHAR(20),
		TicketRecStatus				CHAR(1),
		RecStatus					CHAR(1),
		RequestRemark				NVARCHAR(2000),
		ResponseRemark				NVARCHAR(2000),
		IsIVR						CHAR(1),
		FollowBy					BIGINT,
		FollowByStaffName			NVARCHAR(30),
		UUID						VARCHAR(30),
		SettleUUID					VARCHAR(30),
		UpdBy						BIGINT,
		UpdByStaffName				NVARCHAR(30),
		UpdDT						DATETIME2(7),
		AUCOMM						CHAR(1),	
		AUIOU						CHAR(1),
		AUSTORE						CHAR(1),
		AUOTHER						CHAR(1),
		LabelCashSecretPlay			CHAR(1),
		LabelCreditSecretPlay		CHAR(1),
		SeqNo						INT,
		IVRPwd						VARCHAR(500),
		SourceType					VARCHAR(15)
	);

	CREATE TABLE #sPitTranRequestDtl(
	    RowID BIGINT,
		PitTranRequestRID BIGINT,
		RollTranNo VARCHAR(14),
		RollType VARCHAR(20),
		ReferNo VARCHAR(30),
		CurrCode VARCHAR(3),
		Amt NUMERIC(18,4),
		SettleUUID VARCHAR(30),
		ShowType varchar(5),
		UpdBy BIGINT,
		UpdByStaffName NVARCHAR(30),
		ToAgentCodeIn  VARCHAR(14),
		ToAgentCodeInDisplay  NVARCHAR(30),
	    ToAgentCode  NVARCHAR(20),
		ToAgentCName  NVARCHAR(50),
		IsEdited varchar(1)
	)

	CREATE TABLE #sStatusSort
	(
		RecStatus		CHAR(1),		
		StatusSort		INT
	)

	CREATE TABLE #sShowDataList 
	(
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		TicketNumber	VARCHAR(10),
		StatusSort		INT
	)

	CREATE TABLE #sAuthAccess(
		AgentCodeIn VARCHAR(14),
		AUCOMM	CHAR(1),	
		AUIOU	CHAR(1),
		AUSTORE	CHAR(1),
		AUOTHER	CHAR(1),
	)

	IF (@sStartDT IS NOT NULL AND @sEndDT IS NULL)BEGIN
		SET @sEndDT = dbo.fnUTC8Now()
	END

	INSERT INTO #sStatusSort (RecStatus, StatusSort)	
	VALUES 
		('W', 1),
		('I', 2),
		('C', 6),
		('P', 5),
		('T', 3),
		('R', 4)

	INSERT INTO #sShowDataList	( CompNo, CageCodeIn, TicketNumber, StatusSort )
	SELECT 
		ptr.CompNo,
		ptr.CageCodeIn,
		ptr.TicketNumber,
		MAX(sss.StatusSort)
	FROM dbo.PitTranRequest ptr
	INNER JOIN dbo.PitTranRequestDtl ptrd
		ON ptrd.PitTranRequestRID = ptr.RowID
	INNER JOIN #sStatusSort sss
		ON sss.RecStatus = ptr.RecStatus
	WHERE
		(ptr.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '') 
		AND (ptr.CompNo = @sCompNo OR @sCompNo = 0) 
		AND (ptr.CageCodeIn = @sCageCodeIn OR @sCageCodeIn = '') 
		AND (ptr.TicketNumber = @sTicketNumber OR @sTicketNumber = '') 
		AND (ptr.RecStatus IN (SELECT item FROM dbo.fnSplit(@sRecStatus, ',')) OR @sRecStatus = '')
		AND ((@sEndDT IS NULL AND @sStartDT IS NULL) 
			OR (ptr.UpdDT BETWEEN @sStartDT AND @sEndDT ))
		AND (@sReferNo = '' OR ptrd.ReferNo = @sReferNo)
		AND ptrd.RollType NOT IN ('BPLAY','TRANSFER')
		AND (@sSourceType = '' OR @sSourceType = ptr.SourceType)
	GROUP BY 
		ptr.CompNo,
		ptr.CageCodeIn,
		ptr.TicketNumber


	
	INSERT INTO #sPitTranRequest
	(
	    RowID,
	    TicketNumber,
		TickType,
	    ReferTable,
	    ReferRID,
	    AgentCodeIn,
		AuthAgentCodeIn,
	    AgentCode,
	    AgentCodeInDisplay,
		AuthAgentCodeInDisplay,
	    AgentCName,
	    CustType,
	    CustReferRID,
	    CustName,
	    CustTel,
	    TranType,
	    TicketRecStatus,
	    RecStatus,
	    RequestRemark,
	    ResponseRemark,
	    IsIVR,
	    FollowBy,
	    FollowByStaffName,
	    UUID,
	    SettleUUID,
		UpdBy,
		UpdByStaffName,
	    UpdDT,
	    AUCOMM,
		AUIOU,
	    AUSTORE,
	    AUOTHER,
		LabelCashSecretPlay,
		LabelCreditSecretPlay,
	    SeqNo,
		IVRPwd,
		SourceType
	)
	SELECT 
		ptr.RowID,
	    ptr.TicketNumber,
		ptr.TickType,
		ptr.ReferTable,
		ptr.ReferRID,
	    ptr.AgentCodeIn,
		'',
		ma.wAgentCode AS AgentCode,
	    ma.wAgentCode_Display AS AgentCodeInDisplay,
		'',
		ma.wCName AS AgentCName,
		ptr.CustType,
		ptr.CustReferRID,
	    ptr.CustName,
	    ptr.CustTel,
	    ptr.TranType,
		sss.RecStatus,
	    ptr.RecStatus,
	    ptr.RequestRemark,
	    ptr.ResponseRemark,
	    ptr.IsIVR,
	    ptr.FollowBy,
		mu.wCName AS FollowByStaffName,
		ptr.UUID,
		ptr.SettleUUID,
		ptr.UpdBy,
		mu2.wCName AS UpdByStaffName,
		ptr.UpdDT,
		'N',
		'N',
		'N',	
		'N',
		CASE WHEN ma.wType IN ('AGENT', 'STORE') AND ISNULL(mae.wLabelCashSecretPlay, 'N') = 'Y' THEN 'Y' ELSE 'N' END,
		CASE WHEN ma.wType IN ('AGENT', 'STORE') AND ISNULL(mae.wLabelCreditSecretPlay, 'N') = 'Y' THEN 'Y' ELSE 'N' END,
		ptr.SeqNo,
		ptr.IVRPwd,
		ptr.SourceType
	FROM SUNERP.dbo.PitTranRequest ptr
	INNER JOIN #sShowDataList ssdl
		ON ssdl.TicketNumber = ptr.TicketNumber
		AND ssdl.CompNo = ptr.CompNo
		AND ssdl.CageCodeIn = ptr.CageCodeIn
	INNER JOIN #sStatusSort sss
		ON sss.StatusSort = ssdl.StatusSort
	INNER JOIN RollsMary.dbo.mAgent ma 
		ON ma.wAgentCodeIn = ptr.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu 
		ON mu.RowID = ptr.FollowBy
	LEFT JOIN RollsMary.dbo.mAgentExt mae 
		ON mae.wAgentCodeIn = ptr.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu2 
		ON mu2.RowID = ptr.UpdBy

		-- 拎戶主, 幕老, 伙記名
	UPDATE sptr
	SET sptr.CustName = ma.wCName,sptr.AuthAgentCodeIn = IIF(CustType = 'OWNER', ma.wUpLvlAgentCodeIn, ma.wAgentCodeIn),sptr.AuthAgentCodeInDisplay = ma.wAgentCode_Display
	FROM #sPitTranRequest sptr
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = sptr.CustReferRID
	WHERE 
		sptr.CustType IN ( 'OWNER', 'BOSS', 'AUTH' );

	   -- check Agent上線係埋偷食，如果偷食,要update埋
    ;WITH cteLvAgentSecretPlay AS(
	    SELECT aglv.wLvlAgentCodeIn AS LvlAgentCodeIn,
		       mae.wLabelCashSecretPlay AS LvlLabelCashSecretPlay,
			   mae.wLabelCreditSecretPlay AS LvlLabelCreditSecretPlay,
			   aglv.wAgentCodeIn AS AgentCodeIn
		FROM  RollsMary.dbo.mAgentLevel aglv 		 
		INNER JOIN #sPitTranRequest ptr ON aglv.wAgentCodeIn = ptr.AgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentExt AS mae ON aglv.wLvlAgentCodeIn = mae.wAgentCodeIn
		WHERE aglv.wAgentLevel > 2 AND aglv.wLvlAgentCodeIn != aglv.wAgentCodeIn AND aglv.wExpireYearMth = ''
		GROUP BY aglv.wLvlAgentCodeIn,mae.wLabelCashSecretPlay,mae.wLabelCreditSecretPlay,aglv.wAgentCodeIn
	),cteUpdateAgentSecretPlay AS (
	     SELECT clsp.AgentCodeIn,IIF(SUM(CASE WHEN  clsp.LvlLabelCashSecretPlay = 'Y' THEN 1 ELSE 0 END)>0,'Y','N') AS LabelCashSecretPlay,IIF(SUM(CASE WHEN  clsp.LvlLabelCreditSecretPlay = 'Y' THEN 1 ELSE 0 END)>0,'Y','N') AS LabelCreditSecretPlay
         FROM cteLvAgentSecretPlay clsp
		 GROUP BY clsp.AgentCodeIn
	)
	UPDATE sptr
	SET sptr.LabelCashSecretPlay= CASE WHEN sptr.LabelCashSecretPlay = 'Y' THEN sptr.LabelCashSecretPlay ELSE cuasp.LabelCashSecretPlay END,
	    sptr.LabelCreditSecretPlay= CASE WHEN sptr.LabelCreditSecretPlay = 'Y' THEN sptr.LabelCreditSecretPlay ELSE cuasp.LabelCreditSecretPlay END
	FROM #sPitTranRequest sptr
	INNER JOIN cteUpdateAgentSecretPlay cuasp
	ON cuasp.AgentCodeIn = sptr.AgentCodeIn

		--拎場面客人名
	--UPDATE sptr
	--SET sptr.CustName = c.CustName
	--FROM #sPitTranRequest sptr
	--INNER JOIN dbo.Customer c
	--	ON c.RowID = sptr.CustReferRID
	--WHERE 
	--	sptr.CustType IN ( 'CUST' );


	;WITH cteAuthAccess AS (
		SELECT wAgentCodeIn, wAuTypeCode, wValue FROM RollsMary.dbo.mAgentAuthAccess maa
		INNER JOIN #sPitTranRequest sptr ON sptr.AuthAgentCodeIn = maa.wAgentCodeIn
		WHERE maa.wAuTypeCode IN ('AU_COMM','AU_STORE', 'AU_IOU', 'AUOTHER')
	)
	INSERT INTO #sAuthAccess
	(
	    AgentCodeIn,
	    AUCOMM,
	    AUIOU,
	    AUSTORE,
	    AUOTHER
	)
	SELECT
		wAgentCodeIn,
		Max(CASE WHEN wAuTypeCode = 'AU_COMM' THEN wValue END) AS 'AU_COMM',
		Max(CASE WHEN wAuTypeCode = 'AU_IOU' THEN wValue END) AS 'AU_IOU',
		Max(CASE WHEN wAuTypeCode = 'AU_STORE' THEN wValue END) AS 'AU_STORE',
		Max(CASE WHEN wAuTypeCode = 'AUOTHER' THEN wValue END) AS 'AUOTHER'		
	FROM cteAuthAccess group by wAgentCodeIn
	
	UPDATE sptr
	SET sptr.AUCOMM = ISNULL(saa.AUCOMM, 'N'),
		sptr.AUIOU = ISNULL(saa.AUIOU, 'N'),
		sptr.AUSTORE = ISNULL(saa.AUSTORE, 'N'),
		sptr.AUOTHER = ISNULL(saa.AUOTHER, 'N')
	FROM #sPitTranRequest sptr
	INNER JOIN #sAuthAccess saa ON saa.AgentCodeIn = sptr.AuthAgentCodeIn

	UPDATE sptr
	SET sptr.AUCOMM = 'Y',
		sptr.AUIOU = 'Y',
		sptr.AUSTORE = 'Y',
		sptr.AUOTHER = 'Y'
	FROM #sPitTranRequest sptr WHERE sptr.CustType = 'OWNER'

	INSERT INTO #sPitTranRequestDtl
	(
		RowID,
		PitTranRequestRID,
		RollTranNo,
		RollType,
		ReferNo,
		CurrCode,
		Amt,
		SettleUUID,
		ShowType,
		UpdBy,
		UpdByStaffName,
		ToAgentCodeIn,
		ToAgentCodeInDisplay,
		ToAgentCode,
		ToAgentCName,
		IsEdited
	)
	SELECT 
	    ptrd.RowID,
		ptrd.PitTranRequestRID,
		ptrd.RollTranNo,
		ptrd.RollType,
		ptrd.ReferNo,
		ptrd.CurrCode,
		ptrd.Amt,
		ptrd.SettleUUID,
		ptrd.ShowType,
		ptrd.UpdBy,
		mu.wCName,
		ptrd.ToAgentCodeIn,
		ISNULL(ma.wAgentCode_Display,'') AS ToAgentCodeInDisplay,
		ISNULL(ma.wAgentCode,'') AS ToAgentCode,							   
		ISNULL(ma.wCName,'') AS ToAgentCName,
		ptrd.IsEdited
	FROM SUNERP.dbo.PitTranRequestDtl ptrd
	INNER JOIN #sPitTranRequest ptr ON ptr.RowID = ptrd.PitTranRequestRID
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = ptrd.UpdBy
	LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ptrd.ToAgentCodeIn
	WHERE 
		ptrd.RollType NOT IN ('BPLAY','TRANSFER')
	
	;WITH cteCHIPIR AS (
	    SELECT DISTINCT(PitTranRequestRID) AS PitTranRequestRID
		FROM dbo.PitTranRequestdtl
		WHERE ReferNo <> '' AND RollType = 'CHIPI'
	),
    cteTmpATARefNo AS (
		--SELECT
		--ptrd.ReferNo,
		--ISNULL(erc.wRefNo, '') AS ATARefNo
		--FROM
		--#sPitTranRequestDtl ptrd
		--LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd
		--ON ercd.wRefNo = ptrd.ReferNo
		--AND ercd.wType = 'ECHIP_I' 
		--AND ercd.wStatus = 'O'
		--INNER JOIN RollsMary.dbo.eRollingCentre erc
		--	ON erc.wBatchGuid = ercd.wBatchGuid
		--WHERE
		--ptrd.RollType = 'CHIPI' 		
	    SELECT
			ptrd.PitTranRequestRID,
			ptrd.RowID,
			ptrd.RollTranNo,
			 '' AS ReferNo,
			ISNULL(erc.wRefNo, '') AS ATARefNo,
			ercd.wRefNo AS RollingCenterDtlRefNo
		FROM #sPitTranRequestDtl ptrd
		LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd
			ON ptrd.RollTranNo = ercd.wRefNo
			AND ercd.wType = 'ROLLING'
			AND ercd.wStatus = 'O'
		INNER JOIN RollsMary.dbo.eRollingCentre erc
			ON erc.wBatchGuid = ercd.wBatchGuid
		WHERE ptrd.RollTranNo <>''
		GROUP BY ptrd.RowID,ptrd.PitTranRequestRID,ptrd.RollTranNo,erc.wRefNo,ercd.wRefNo	
		UNION ALL						 		
		SELECT
			ptrd2.PitTranRequestRID,
			ptrd2.RowID,
			'' AS RollTranNo,
			ptrd.ReferNo AS ReferNo,
			ISNULL(erc.wRefNo, '') AS ATARefNo,
			ercd.wRefNo AS RollingCenterDtlRefNo
		FROM #sPitTranRequestDtl  ptrd
		LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd
			ON ercd.wRefNo = ptrd.ReferNo
			AND ercd.wType = 'ECHIP_I' 
		--AND ercd.wStatus = 'O'
		INNER JOIN RollsMary.dbo.eRollingCentre erc
			ON erc.wBatchGuid = ercd.wBatchGuid
		INNER JOIN #sPitTranRequestDtl ptrd2 ON ptrd.PitTranRequestRID = ptrd2.PitTranRequestRID
		WHERE ptrd.ReferNo <> '' AND ptrd.RollType = 'CHIPI'
		GROUP BY ptrd2.RowID,ptrd2.PitTranRequestRID,ptrd.ReferNo,erc.wRefNo,ercd.wRefNo	   		
		UNION ALL										
		SELECT
			ptrd.PitTranRequestRID,
			ptrd.RowID,
			ptrd.RollTranNo,
			'' AS ReferNo,
			ISNULL(erc.wRefNo, '') AS ATARefNo,
			ptrd.RollTranNo AS RollingCenterDtlRefNo
		FROM #sPitTranRequestDtl  ptrd
		INNER JOIN RollsMary.dbo.eRollingCentreDtl ercd
			ON ercd.wRefRid = ptrd.PitTranRequestRID
			AND ercd.wType = 'PITREQUEST' 
		INNER JOIN RollsMary.dbo.eRollingCentre erc
			ON erc.wBatchGuid = ercd.wBatchGuid
		WHERE ptrd.ReferNo='' AND ercd.wStatus = 'C'
		AND ptrd.PitTranRequestRID NOT IN (SELECT PitTranRequestRID FROM cteCHIPIR)
		GROUP BY ptrd.RowID,ptrd.PitTranRequestRID,ptrd.ReferNo,erc.wRefNo,ercd.wRefNo,ptrd.RollTranNo
	),cteBTARefNo AS (
	    SELECT
			ptrd.PitTranRequestRID,
			ptrd.RowID,
			ptrd.RollTranNo,
			etdbp.wBPlayTranRefNo AS BTARefNo,
			et.wCardCode AS CardCode
		FROM #sPitTranRequestDtl ptrd
		INNER JOIN RollsMary.dbo.eRollTranDtlBPlay etdbp
			ON ptrd.RollTranNo = etdbp.wTranNo
		LEFT JOIN RollsMary.dbo.eRollTran et ON ptrd.RollTranNo = et.wTranNo 
		WHERE ptrd.RollTranNo <>'' AND ptrd.ShowType IN ('B','BX')
		GROUP BY ptrd.RowID,ptrd.PitTranRequestRID,ptrd.RollTranNo,etdbp.wBPlayTranRefNo,et.wCardCode 		
		UNION ALL
		SELECT
			ptrd.PitTranRequestRID,
			ptrd.RowID,
			'' AS RollTranNo,
			ptrd2.ReferNo AS BTARefNo,
			'' AS CardCode
		FROM #sPitTranRequestDtl ptrd
		inner JOIN dbo.PitTranRequestDtl ptrd2 ON ptrd.PitTranRequestRID = ptrd2.PitTranRequestRID AND ptrd2.ReferNo <>'' AND ptrd2.RollType = 'BPLAY'
		--LEFT JOIN RollsMary.dbo.eRollTranDtlBPlay etdbp ON ptrd.ReferNo = etdbp.wBPlayTranRefNo
		GROUP BY ptrd.RowID,ptrd.PitTranRequestRID,ptrd2.ReferNo		
		UNION ALL
        SELECT
			ptrd.PitTranRequestRID,
			ptrd.RowID,
			ptrd.RollTranNo AS RollTranNo,
			ebpt.wRefNo AS BTARefNo,
			'' AS CardCode
		FROM #sPitTranRequestDtl ptrd
		INNER JOIN Rollsmary.dbo.eChipTran ect ON ect.wRefNo=ptrd.ReferNo 
		INNER JOIN Rollsmary.dbo.eChipTranMapping ectm ON ectm.wChipTranRid=ect.RowID AND ectm.wType='BPLAY_B'
		INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo=ectm.wRefNo
		WHERE ISNULL(ptrd.ReferNo,'')!=''  		
	),
	cteATARefNo AS (
		SELECT 
			DISTINCT
			c.PitTranRequestRID,
            c.RowID,
            c.RollTranNo,
            c.ReferNo,
            c.ATARefNo,
            c.RollingCenterDtlRefNo
		FROM cteTmpATARefNo c
	),
	cteIsTransferCentre AS(
	    SELECT
		ptrd.PitTranRequestRID,
		COUNT(ptrd.PitTranRequestRID) AS CountGUID,
		MAX(ptrd2.ReferNo) AS ReferNo
		FROM #sPitTranRequestDtl ptrd
		inner JOIN dbo.PitTranRequestDtl ptrd2 ON ptrd.PitTranRequestRID = ptrd2.PitTranRequestRID AND ptrd2.ReferNo <>'' AND ptrd2.RollType = 'TRANSFER'
		GROUP BY ptrd.PitTranRequestRID
	)
	SELECT 
		ptr.RowID,
		ptr.TicketNumber,
		ptr.TickType,
		ptr.ReferTable,
		ptr.ReferRID,
		ptr.AgentCodeIn,
		CASE WHEN  ptr.AuthAgentCodeIn<>'' THEN ptr.AuthAgentCodeIn ELSE ptr.AgentCodeIn END AS AuthAgentCodeIn,
		ptr.AgentCode,
		ptr.AgentCodeInDisplay,
		CASE WHEN  ptr.AuthAgentCodeInDisplay<>'' THEN ptr.AuthAgentCodeInDisplay ELSE ptr.AgentCodeInDisplay END AS AuthAgentCodeInDisplay,
		ptr.AgentCName,
		ptr.CustType,
		ptr.CustReferRID,
		ptr.CustName,
		ptr.CustTel,
		ptr.TranType,
		ptr.TicketRecStatus,
		ptr.RecStatus,
		ptr.RequestRemark,
		ptr.ResponseRemark,
		ptr.IsIVR,
		ptr.FollowBy, 
		ptr.FollowByStaffName AS UpdByStaffName,
		ptrd.RollTranNo,
		ptrd.RollType,
		ptrd.ReferNo,
		ISNULL(carn.ATARefNo, '') AS ATARefNo,
		ptrd.CurrCode,
		ptrd.Amt,
		ptr.UpdBy,
		ptr.UpdByStaffName AS FollowByStaffName,
		ptr.UUID,
		ptr.SettleUUID,
		ptr.UpdDT,
		ptr.AUCOMM,
		ptr.AUIOU,
		ptr.AUSTORE,
		ptr.AUOTHER,
		ptr.LabelCashSecretPlay,
		ptr.LabelCreditSecretPlay,
		ptrd.ShowType,
		ptr.SeqNo,
		ptr.IVRPwd,
		ISNULL(CASE WHEN ISNULL(ert.wCardCode, '')<>'' THEN ert.wCardCode ELSE cbrn.CardCode END,'') AS CardCode,
		ISNULL(cbrn.BTARefNo, '') AS BTARefNo,
		ptrd.ToAgentCodeIn,
		ptrd.ToAgentCodeInDisplay,
		ptr.SourceType,
		CASE WHEN ISNULL(citc.PitTranRequestRID,0)=0 THEN 'N' ELSE 'Y' END AS IsTransferCentre,
		CASE WHEN citc.CountGUID=1 THEN citc.ReferNo ELSE '' END AS TransferCentreGUID,
		ptrd.ToAgentCode,
		ptrd.ToAgentCName,
		ptrd.RowID AS 	PitTranRequestDtlRID ,
		ptrd.IsEdited
	FROM #sPitTranRequest ptr
	INNER JOIN #sPitTranRequestDtl ptrd ON ptrd.PitTranRequestRID = ptr.RowID
	LEFT JOIN cteATARefNo carn ON carn.RollTranNo = ptrd.RollTranNo AND carn.PitTranRequestRID = ptrd.PitTranRequestRID AND ptrd.RowID = carn.RowID
	LEFT JOIN Rollsmary.dbo.eRollTran ert ON ert.wTranNo = carn.RollingCenterDtlRefNo
	LEFT JOIN cteBTARefNo cbrn ON cbrn.RollTranNo = ptrd.RollTranNo AND cbrn.PitTranRequestRID = ptrd.PitTranRequestRID AND ptrd.RowID = cbrn.RowID
	LEFT JOIN cteIsTransferCentre citc ON citc.PitTranRequestRID = ptrd.PitTranRequestRID
	ORDER BY case when (ptrd.IsEdited = 'N') then 1 else 2 END, 
			 CASE when (ptr.TickType = 'B') then 1 else 2 END,  
			 ptr.TicketNumber,ptr.SeqNo 


   	IF OBJECT_ID('tempdb..#sPitTranRequestDtl') IS NOT NULL 
		DROP TABLE #sPitTranRequestDtl

	IF OBJECT_ID('tempdb..#sPitTranRequest') IS NOT NULL 
		DROP TABLE #sPitTranRequest

	IF OBJECT_ID('tempdb..#sStatusSort') IS NOT NULL
		DROP TABLE #sStatusSort

	IF OBJECT_ID('tempdb..#sShowDataList') IS NOT NULL
		DROP TABLE #sShowDataList

	IF OBJECT_ID('tempdb..#sAuthAccess') IS NOT NULL 
		DROP TABLE #sAuthAccess


 
END

GO
