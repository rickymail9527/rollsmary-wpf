SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_ChipTran_Dtl] 
	/*
		版面：信貸V4-->結存-->popup (明細)

		exec [spq].[GetCreditControl_ChipTran_Dtl] '1000049272',null,null,'',null,0,null,'HKD',null,null,'B',null,null,'N',null,1,20
		REMARK: 26/11/2019  
		GetCreditControl_BAmountByCurrCode新增了集團的record, 
		GetCreditControl_ChipTran_Dtl會因而作出改動
		睇集團的話會用cteChip計左amount先決定睇埋邊個 COMPNO, CURRCODE
		
		26/11/2019
	*/
	@pAgentCodeIn VARCHAR(14),
	@pAgentCName NVARCHAR(30),
	@pLineGrp VARCHAR(50),
	@pLocation VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pCurrCode CHAR(3),
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pType CHAR(1),
	@pTranType VARCHAR(2),
	@pStatus CHAR(1),
	@pIsInternal CHAR(1),
	@pSort VARCHAR(20),
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
	SET NOCOUNT ON;


--DECLARE
--	@pAgentCodeIn VARCHAR(14) =  N'1000010317' ,
--	@pAgentCName NVARCHAR(30) = N'' ,
--	@pLineGrp VARCHAR(50) = N'' ,
--	@pLocation VARCHAR(50) = N'' ,
--	@pLocationGrp VARCHAR(15) = N'' ,
--	@pCompNo INT = 0,
--	@pCageCodeIn VARCHAR(14) = N'' ,
--	@pCurrCode CHAR(3) = N'HKD' ,
--	@pFmDate DATETIME2 = NULL,
--	@pToDate DATETIME2 = NULL,
--	@pType CHAR(1) = N'B' ,
--	@pTranType VARCHAR(2) = N'' ,
--	@pStatus CHAR(1) = N'' ,
--	@pIsInternal CHAR(1) = N'N' ,
--	@pSort VARCHAR(20) = N'' ,
--	@pPageNum INT = 1,
--	@pPageSize INT = 99999



	--   DECLARE @sRtnLst TABLE
 --   (
		   --RowID BIGINT
           --CompLocation varchar(50) ,
           --CompLocationGrp varchar(15),
           --CompNo int,
           --CageCodeIn varchar(14),
           --RecDate DATE,
           --CurDateTime DATETIME2(7),
           --RecShift char(1),
           --OrgDate DATETIME2(7),
           --RecCounter varchar(2),
           --TranType varchar(2),
           --AgentCodeIn varchar(14),
           --Depositor varchar(50),
           --RefNo varchar(15),
           --ChipCode varchar(10),
           --CashChip numberic(18,4),
           --NNChip numberic(18,4),
           --CashChip_ToNew numberic(18,4), --null
           --NNChip_ToNew numberic(18,4), --null
           --StoreType varchar(10),
           --RecType char(1),
           --Remark nvarchar(1500),
		   --SysRemark nvarchar(1500),
           --RecStatus char(1),
           --LastSettleDate date,
           --TotSetAmt_Cash  numberic(18,4), --null
           --TotSetAmt_NN  numberic(18,4), --null
           --GrpTotAmt_Cash  numberic(18,4), --null
           --LocGrpTotAmt_Cash  numberic(18,4), --null
           --PeriodCodeIn varchar(14),
           --PrtPage int,
           --PrtRow int,
           --LinkRefNo varvhar(15),
           --MonthlyRowID bigint,
           --RecGuid varchar(30),
           --UpdBy bigint,
           --UpdDt datetime2(7),
           --IsInternal char(1),
           --IsTransfer char(1),
           --InterestYearMth varvhar(6),
           --IsInterest char(1),
           --AuthBy bigint,
           --CompCName nvarchar(30),
           --CageCName nvarchar(30),
           --CurrCode varchar(3),
           --CurrCName nvarchar(20),
           --FxRate numeric(12,6),
           --Token varchar(40),
           --IOURefNo varchar(15),
           --TotalAmount numeric(18,4),
           --AgentCode nvarchar(20),
           --AgentCode_Old nvarchar(20) ,
           --AgentCode_Src nvarchar(20) ,
           --AgentCName nvarchar(50),
           --AgentEName nvarchar(40),
           --UpLvlAgentCodeIn varchar(14),
           --AllLevelAgentCodeIn varchar(14),
           --LineGrp nvarchar(10),
           --ViewGrp nvarchar(10),
           --Tel nvarchar(150),
           --UpdByCName nvarchar(30),
           --CashPendingAmount numberic(18,4),
           --NNPendingAmount  numberic(18,4),
           --AgentCode_Display nvarchar(30),
           --TotalPendingAmount  numberic(18,4),
           --TotalSetAmt  numberic(18,4),
           --NewRefNo varchar(10),
           --AuthCName nvarchar(30),
           --CustomerRowID bigint,
           --RecordCount int
	--)
	--SELECT * FROM @sRtnLst
	--RETURN;



	DECLARE
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn ,
	@sAgentCName NVARCHAR(30) = @pAgentCName ,
	@sLineGrp VARCHAR(50) = @pLineGrp ,
	@sLocation VARCHAR(50) = @pLocation ,
	@sLocationGrp VARCHAR(15) = @pLocationGrp ,
	@sCompNo INT = @pCompNo ,
	@sCageCodeIn VARCHAR(14) = @pCageCodeIn ,
	@sCurrCode CHAR(3) = @pCurrCode ,
	@sFmDate DATETIME2 = @pFmDate ,
	@sToDate DATETIME2 = @pToDate ,
	@sType CHAR(1) = @pType ,
	@sTranType VARCHAR(2) = @pTranType ,
	@sStatus CHAR(1) = @pStatus ,
	@sIsInternal CHAR(1) = @pIsInternal ,
	@sSort VARCHAR(20) = @pSort ,
	@sPageNum INT = @pPageNum ,
	@sPageSize INT = @pPageSize 

	DECLARE @dFirstRow AS INT,
		@dLastRow AS INT;

	SET @sPageSize = ISNULL(@sPageSize, 0);
	SET @sPageNum = ISNULL(@sPageNum, 1);
	SET @sLocationGrp = ISNULL(@sLocationGrp, '')
	SET @sLineGrp = ISNULL(@pLineGrp, '')
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn, '')
	SET @sAgentCName = ISNULL(@sAgentCName, '')
	SET @sCurrCode = ISNULL(@sCurrCode, '')
	SET @sStatus = ISNULL(@sStatus, '')
	SET @sTranType = ISNULL(@sTranType, '')
	SET @sCageCodeIn = ISNULL(@sCageCodeIn, '')
	
	--SET @pFmDate = ISNULL(@pFmDate, '1900-01-01')
	--SET @pToDate = ISNULL(@pToDate, '2099-12-31')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFmDate, '1900-01-01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1);

	SET @sTable = 'eChipTran';
	SET @sDateTime = ISNULL(@sFmDate, '1900-01-01') ;
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT;

	IF @sPageSize <= 0
		SET @sPageSize = 0;

	SELECT @dFirstRow = (@sPageNum - 1) * @sPageSize + 1,
		@dLastRow = @sPageNum * @sPageSize;

	
	;WITH cteComp
	AS (
		SELECT cm.wCompNo, 
		cm.wLocation, 
		cm.wLocationGrp, 
		cm.wCName, 
		cg.wCageCodeIn,
		cg.wCName AS wCageCName
		--'' AS wCurrCode --非集團會以chipTran 的CURRCODE計, 所以俾''
		 FROM Rollsmary.dbo.mCompany cm(NOLOCK)
		 INNER JOIN Rollsmary.dbo.mCage cg 
		ON cg.wCompNo = cg.wCompNo 
		WHERE cg.wStatus = 'A'
			AND (
				ISNULL(@sLocationGrp, '') = ''
				OR wLocationGrp = @sLocationGrp
				)
			AND (
				@sCompNo = 0
				OR cm.wCompNo = @sCompNo
				)
			AND (
				@sCageCodeIn = ''
				OR cg.wCageCodeIn = @sCageCodeIn
				)
			AND (
				wLocation = @sLocation
				OR ISNULL(@sLocation, '') = ''
				)
			--AND @sCompNo != 0
			--UNION
			--SELECT cc.wCompNo, cc.wLocation, @sLocationGrp, cc.wCName , cc.wCageCodeIn,cc.wCageCName, cc.wCurrCode FROM cteChip cc
			--WHERE (cc.wBAmount <> 0 OR cc.wBChip_Win <> 0 OR cc.wBChip_Store <> 0 )
			--AND @sCompNo = 0
		)
		,cteAgent
	AS (
		SELECT wAgentCodeIn,
			wAgentCode,
			wAgentCode_Old,
			wAgentCode_Src,
			wAgentCode_Display,
			wCName,
			wEName,
			wUpLvlAgentCodeIn,
			wAllLevelAgentCodeIn,
			wLineGrp,
			wViewGrp,
			wTel
		FROM RollsMary.dbo.mAgent(NOLOCK)
		WHERE (
				@sLineGrp = ''
				OR wLineGrp = @sLineGrp
				OR wViewGrp = @sLineGrp --2017-05-18 R#30577 加上wViewGrp處理
				)
			AND (
				@sAgentCodeIn = ''
				OR wAgentCodeIn = @sAgentCodeIn
				)
			AND (
				@sAgentCName = ''
				OR wCName LIKE @sAgentCName + '%'
				)
		),
	cteAllChipTran 
	AS (
		SELECT RowID,
			wCompNo,
			wAgentCodeIn,
			wAuthBy,
			wCustomerRid,
			wCurrCode,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wIsInternal,
			wIsTransfer,
			wOrgDate,
			wCounter,
			wTranType,
			wRefNo,
			wChipCode,
			wCashChip,
			wNNChip,
			wCashChip_ToNew,
			wNNChip_ToNew,
			wStoreType,
			wType,
			wRemark,
			wSysRemark,
			wStatus,
			wLastSettleDate,
			wTotSetAmt_Cash,
			wTotSetAmt_NN,
			wGrpTotAmt_Cash,
			wLocGrpTotAmt_Cash,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wMonthlyRowID,
			wGuid,
			wUpdBy,
			wUpdDt,
			wInterestYearMth,
			wIsInterest,
			wFxRate,
			wToken,
			wIOURefNo 
		FROM RollsMary.dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,
			wCompNo,
			wAgentCodeIn,
			wAuthBy,
			wCustomerRid,
			wCurrCode,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wIsInternal,
			wIsTransfer,
			wOrgDate,
			wCounter,
			wTranType,
			wRefNo,
			wChipCode,
			wCashChip,
			wNNChip,
			wCashChip_ToNew,
			wNNChip_ToNew,
			wStoreType,
			wType,
			wRemark,
			wSysRemark,
			wStatus,
			wLastSettleDate,
			wTotSetAmt_Cash,
			wTotSetAmt_NN,
			wGrpTotAmt_Cash,
			wLocGrpTotAmt_Cash,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wMonthlyRowID,
			wGuid,
			wUpdBy,
			wUpdDt,
			wInterestYearMth,
			wIsInterest,
			wFxRate,
			wToken,
			wIOURefNo 
		FROM RollsMary.arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
		),
	cteChipTran
	AS (
		SELECT ct.RowID,
			ct.wCompNo,
			ct.wAgentCodeIn,
			ct.wAuthBy,
			ct.wCustomerRid,
			ct.wCurrCode,
			ct.wCageCodeIn,
			ct.wDate,
			ct.wCurDateTime,
			ct.wShift,
			ct.wIsInternal,
			ct.wIsTransfer,
			ct.wOrgDate,
			ct.wCounter,
			ct.wTranType,
			ct.wRefNo,
			ct.wChipCode,
			ct.wCashChip,
			ct.wNNChip,
			ct.wCashChip_ToNew,
			ct.wNNChip_ToNew,
			ct.wStoreType,
			ct.wType,
			ct.wRemark,
			ct.wSysRemark,
			ct.wStatus,
			ct.wLastSettleDate,
			ct.wTotSetAmt_Cash,
			ct.wTotSetAmt_NN,
			ct.wGrpTotAmt_Cash,
			ct.wLocGrpTotAmt_Cash,
			ct.wPeriodCodeIn,
			ct.wPrtPage,
			ct.wPrtRow,
			ct.wLinkRefNo,
			ct.wMonthlyRowID,
			ct.wGuid,
			ct.wUpdBy,
			ct.wUpdDt,
			ct.wInterestYearMth,
			ct.wIsInterest,
			ct.wFxRate,
			ct.wToken,
			ct.wIOURefNo,
			c.wLocation AS wCompLocation,
			c.wLocationGrp AS wCompLocationGrp,
			c.wCName AS wCompCName,
			c.wCageCName
		FROM cteAllChipTran ct(NOLOCK)
		--INNER JOIN cteComp c
		--	ON (ct.wCompNo = c.wCompNo
		--	AND ct.wCageCodeIn = c.wCageCodeIn
		--	AND @sCompNo != 0)
		--	OR ((@sCompNo = 0 AND @sCurrCode = ct.wCurrCode)) --只有集團先要對currcode
		INNER JOIN cteComp c
			ON ct.wCompNo = c.wCompNo
			AND ct.wCageCodeIn = c.wCageCodeIn
		WHERE (
				@sCurrCode = ''
				OR ct.wCurrCode = @sCurrCode
				)
			AND (
				(@sFmDate IS NULL AND @sToDate IS NULL)
				OR ct.wCurDateTime BETWEEN @sFmDate AND @sToDate
				)
			AND (
				@sAgentCodeIn = ''
				OR wAgentCodeIn = @sAgentCodeIn
				)
			AND (
				@sStatus = ''
				OR ct.wStatus = @sStatus
				)
			AND (
				@sTranType = ''
				OR ct.wTranType = @sTranType
				)
			AND ct.wType = @sType
			AND (@sIsInternal = 'Y' OR ct.wIsInternal = @sIsInternal)
		), cteData 
	AS (
		SELECT ct.RowID,
			ct.wCompLocation AS CompLocation,
			ct.wCompLocationGrp AS CompLocationGrp,
			ct.wCompNo AS CompNo,
			ct.wCageCodeIn AS CageCodeIn,
			ct.wDate AS RecDate,
			ct.wCurDateTime AS CurDateTime,
			ct.wShift AS RecShift,
			ct.wOrgDate AS OrgDate,
			ct.wCounter AS RecCounter,
			ct.wTranType AS TranType,
			ct.wAgentCodeIn AS AgentCodeIn,
			ISNULL(mc.wCustCName, N'') AS Depositor,
			ISNULL(ct.wRefNo , '')AS RefNo,
			ct.wChipCode AS ChipCode,
			ct.wCashChip AS CashChip,
			ct.wNNChip AS NNChip,
			ct.wCashChip_ToNew AS CashChip_ToNew, -- null
			ct.wNNChip_ToNew AS NNChip_ToNew, -- null
			ISNULL(ct.wStoreType, '') AS StoreType,
			ISNULL(ct.wType , '')AS RecType,
			ISNULL(ct.wRemark, '') AS Remark,
			ISNULL(ct.wSysRemark, '') AS SysRemark,
			ISNULL(ct.wStatus, '') AS RecStatus,
			ct.wLastSettleDate AS LastSettleDate,
			ct.wTotSetAmt_Cash AS TotSetAmt_Cash, -- null
			ct.wTotSetAmt_NN AS TotSetAmt_NN, -- null
			ct.wGrpTotAmt_Cash AS GrpTotAmt_Cash, -- null
			ct.wLocGrpTotAmt_Cash AS LocGrpTotAmt_Cash, -- null
			ISNULL(ct.wPeriodCodeIn, '') AS PeriodCodeIn,
			ISNULL(ct.wPrtPage, 0) AS PrtPage,
			ISNULL(ct.wPrtRow, 0) AS PrtRow,
			ISNULL(ct.wLinkRefNo, '') AS LinkRefNo,
			ISNULL(ct.wMonthlyRowID, 0) AS MonthlyRowID,
			ISNULL(ct.wGuid, '') AS RecGuid,
			ISNULL(ct.wUpdBy , 0) AS UpdBy,
			ct.wUpdDt AS UpdDt, --null
			ct.wIsInternal AS IsInternal,
			ct.wIsTransfer AS IsTransfer,
			ISNULL(ct.wInterestYearMth , '')AS InterestYearMth,
			ct.wIsInterest AS IsInterest,
			ISNULL(ct.wAuthBy, 0) AS AuthBy,
			ct.wCompCName AS CompCName,
			ct.wCageCName AS CageCName,
			ct.wCurrCode AS CurrCode,
			ISNULL(cu.wCName, '') AS CurrCName,
			ct.wFxRate AS FxRate,
			ISNULL(ct.wToken, '') AS Token,
			ISNULL(ct.wIOURefNo, '') AS IOURefNo,
			ct.wCashChip + ct.wNNChip AS TotalAmount,
			a.wAgentCode AS AgentCode,
			a.wAgentCode_Old AS AgentCode_Old,
			a.wAgentCode_Src AS AgentCode_Src,
			a.wCName AS AgentCName,
			a.wEName AS AgentEName,
			a.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn,
			a.wAllLevelAgentCodeIn AS AllLevelAgentCodeIn,
			ISNULL(a.wLineGrp, '') AS LineGrp,
			ISNULL(a.wViewGrp, '') AS ViewGrp,
			a.wTel AS Tel,
			ISNULL(u.wCName , '') AS UpdByCName,
			ct.wCashChip - ct.wTotSetAmt_Cash AS CashPendingAmount,
			ct.wNNChip - ct.wTotSetAmt_NN AS NNPendingAmount,
			a.wAgentCode_Display AS AgentCode_Display,
			CASE WHEN ct.wType = 'I'
					AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash
						) END AS TotalPendingAmount,
			ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN AS TotalSetAmt,
			ISNULL(CAST(NULL AS VARCHAR(10)), '') AS NewRefNo,
			ISNULL(uu.wCName, '') AS AuthCName,
			ct.wCustomerRid AS CustomerRowID
		FROM cteChipTran ct
		INNER JOIN cteAgent a(NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH (NOLOCK)
			ON ct.wUpdBy = u.RowID
		LEFT OUTER JOIN RollsMary.dbo.mUsr AS uu WITH (NOLOCK)
			ON ct.wAuthBy = uu.RowID
		LEFT OUTER JOIN RollsMary.dbo.mCustomer AS mc
			ON ct.wCustomerRid = mc.RowID
		LEFT OUTER JOIN RollsMary.dbo.mCurrency AS cu
			ON ct.wCurrCode = cu.wCurrCode
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS RecordCount
		FROM cteData cd
		)

		

	SELECT cd.RowID ,
           cd.CompLocation ,
           cd.CompLocationGrp ,
           cd.CompNo ,
           cd.CageCodeIn ,
           cd.RecDate ,
           cd.CurDateTime ,
           cd.RecShift ,
           cd.OrgDate ,
           cd.RecCounter ,
           cd.TranType ,
           cd.AgentCodeIn ,
           cd.Depositor ,
           cd.RefNo ,
           cd.ChipCode ,
           cd.CashChip ,
           cd.NNChip ,
           cd.CashChip_ToNew ,
           cd.NNChip_ToNew ,
           cd.StoreType ,
           cd.RecType ,
           cd.Remark ,
		   cd.SysRemark,
           cd.RecStatus ,
           cd.LastSettleDate ,
           cd.TotSetAmt_Cash ,
           cd.TotSetAmt_NN ,
           cd.GrpTotAmt_Cash ,
           cd.LocGrpTotAmt_Cash ,
           cd.PeriodCodeIn ,
           cd.PrtPage ,
           cd.PrtRow ,
           cd.LinkRefNo ,
           cd.MonthlyRowID ,
           cd.RecGuid ,
           cd.UpdBy ,
           cd.UpdDt ,
           cd.IsInternal ,
           cd.IsTransfer ,
           cd.InterestYearMth ,
           cd.IsInterest ,
           cd.AuthBy ,
           cd.CompCName ,
           cd.CageCName ,
           cd.CurrCode ,
           cd.CurrCName ,
           cd.FxRate ,
           cd.Token ,
           cd.IOURefNo ,
           cd.TotalAmount ,
           cd.AgentCode ,
           cd.AgentCode_Old ,
           cd.AgentCode_Src ,
           cd.AgentCName ,
           cd.AgentEName ,
           cd.UpLvlAgentCodeIn ,
           cd.AllLevelAgentCodeIn ,
           cd.LineGrp ,
           cd.ViewGrp ,
           cd.Tel ,
           cd.UpdByCName ,
           cd.CashPendingAmount ,
           cd.NNPendingAmount ,
           cd.AgentCode_Display ,
           cd.TotalPendingAmount ,
           cd.TotalSetAmt ,
           cd.NewRefNo ,
           cd.AuthCName ,
           cd.CustomerRowID ,
           cc.RecordCount
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.CurDateTime DESC,
		RecShift DESC OFFSET @sPageSize * (@sPageNum - 1) ROWS

	FETCH NEXT @sPageSize ROWS ONLY
		OPTION (RECOMPILE)

	
END

GO
