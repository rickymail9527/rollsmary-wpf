SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCounterChipTranV2_Offline]
(
	/*
		版面:轉碼-->櫃數表-->本更存卡數/本更電投存卡數 popup等
		exec dbo.spqGetCounterChipTranV2 10, '10/28/2014', '2', 'B', '',''
		exec dbo.spqGetCounterChipTranV2 10, '02/06/2013', '2', 'B', 'V',''
		exec [spq].[GetCounterChipTranV2]  10, '', '10/03/2015', '2', 'B', '',''
	*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14), 
	@pDate DATETIME,
	@pShift VARCHAR(2),
	@pType VARCHAR(1),		--- 'B' - 存Card (if 'B', then include埋 凍M)
	@pLineGrp NVARCHAR(10),
	@pCurrCode VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON	

	/*
	declare @sChipTran table
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,    
		wCageCodeIn varchar(14),    
		wDate datetime,
		wShift CHAR(1),
		wCurDateTime datetime,
		wTranType VARCHAR(2),
		wAgentCodeIn varchar(14),
		wDepositor NVARCHAR(30),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType VARCHAR(1),
		wTypeDesc NVARCHAR(10),
		wRemark NVARCHAR(500),
		wCompCName NVARCHAR(30),
		wCageCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wUserName NVARCHAR(30)
    )
	Select * from @sChipTran;return;
	*/

	CREATE TABLE #sChipTran
    (	
        wRowId INT IDENTITY(1,1) PRIMARY KEY,
        wCompNo INT,     
		wCageCodeIn varchar(14),
		wDate DATETIME,
		wShift CHAR(1),
		wCurDateTime DATETIME2,
		wTranType VARCHAR(2),
		wAgentCodeIn varchar(14),
		wDepositor NVARCHAR(30),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType VARCHAR(1),
		wTypeDesc NVARCHAR(10),
		wRemark NVARCHAR(1500),
		wCompCName NVARCHAR(30),
		wCageCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wUserName NVARCHAR(30)
    )
	CREATE TABLE #TmpExcludeLineGrp(
		wLineGrp NVARCHAR(10)
	)
	
	
	
	--------------------------------------------------------------------------------------	
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)
	--------------------------------------------------------------------------------------	
	SET @pDate = convert(DATE, @pDate);
	--- Find Period of Parameter Date
	IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WHERE wCompNo =@pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate) > 0)
		BEGIN
			SELECT @sYearMth = wYear + wMonth FROM RollsMary_Offline.dbo.mSettlePeriod 
				WHERE wCompNo =@pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate	    
		END
	ELSE
		BEGIN
			SELECT @sYearMth = wYear + wMonth FROM RollsMary.dbo.mSettlePeriod 
				WHERE wCompNo =@pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate	            
		END
	--- Find Exclude LineGrp
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM RollsMary.dbo.mCompanyLineGrp g 
										WHERE g.wLineGrp = '' AND g.wCompNo = @pCompNo AND g.wCageCodeIn = @pCageCodeIn AND
										(g.wEffectYearMth <= @sYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @sYearMth))),'')
	IF RTRIM(@sCounterExcludeLineGrp) <> ''
	BEGIN
		INSERT INTO #TmpExcludeLineGrp(wLineGrp)
			SELECT item FROM RollsMary.dbo.fnSplit(@sCounterExcludeLineGrp,',')
	END
--select * from #TmpExcludeLineGrp
	-------------------------------------------------------------------------------------------------
	--- 存卡

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1),
			@sUseArcheCapitalTran VARCHAR(1)

	SET @sTable = 'eChipTran';
	SET @sDateTime = @pDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT; 	

	SET @sTable = 'eCapitalTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCapitalTran OUTPUT; 	

	;WITH cteAllWriteChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wCashChip, wNNChip, wType, wRemark, wUpdBy, wCustomerRid, wCurrCode
		FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wCashChip, wNNChip, wType, wRemark, wUpdBy, wCustomerRid, wCurrCode
		FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
	), cteAllReadChipTran AS (
		SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wDate, ect.wShift, ect.wCurDateTime, ect.wTranType, ect.wAgentCodeIn, ect.wCashChip, ect.wNNChip, ect.wType, ect.wRemark, ect.wUpdBy, ect.wCustomerRid, ect.wCurrCode
		FROM RollsMary.dbo.eChipTran AS ect WITH (nolock)
		LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
		WHERE wct.RowID IS NULL
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wDate, vct.wShift, vct.wCurDateTime, vct.wTranType, vct.wAgentCodeIn, vct.wCashChip, vct.wNNChip, vct.wType, vct.wRemark, vct.wUpdBy, vct.wCustomerRid, vct.wCurrCode
		FROM RollsMary.arch.vwChipTran AS vct WITH (nolock) 
		LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = vct.RowID
		WHERE wct.RowID IS NULL
		AND @sUseArcheChipTran = 'Y'
	), cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wCashChip, wNNChip, wType, wRemark, wUpdBy, wCustomerRid, wCurrCode
		FROM cteAllWriteChipTran
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wCashChip, wNNChip, wType, wRemark, wUpdBy, wCustomerRid, wCurrCode
		FROM cteAllReadChipTran
	)
	INSERT INTO #sChipTran (wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wCustomerRowID, wCashChip, wNNChip, wType, 
							wTypeDesc, wRemark, wCompCName, wCageCName, wAgentCode_Display, wAgentCName, wUserName)
		SELECT ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wShift, ct.wCurDateTime, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wCustomerRid AS wCustomerRowID,
			   ct.wCashChip, ct.wNNChip, ct.wType, (CASE WHEN ct.wTranType='CS' THEN N'存入' ELSE N'提取' END) as wTypeDesc, ct.wRemark,
			    m.wCName as wCompCName, cg.wCName as wCageCName, a.wAgentCode_Display, a.wCName as wAgentCName, u.wCName as wUserName
			From cteAllChipTran ct WITH (NOLOCK)
			LEFT JOIN
				RollsMary.dbo.mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			LEFT JOIN
				RollsMary.dbo.mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
			LEFT JOIN
				RollsMary.dbo.mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				RollsMary.dbo.mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
			LEFT JOIN 
				RollsMary.dbo.mCustomer mc on ct.wCustomerRid=mc.RowID
			Left JOIN #TmpExcludeLineGrp grp on grp.wLineGrp IN (a.wLineGrp,a.wViewGrp) --2017-5-29  R#30577 加上wViewGrp處理
			Where 
				(@pType = '' Or ct.wType = @pType)
				And (@pCompNo = 0 Or ct.wCompNo = @pCompNo)
				And (@pCageCodeIn = '' Or ct.wCageCodeIn = @pCageCodeIn)
				And (ct.wDate = @pDate) 
				And (@pShift = '' Or ct.wShift = @pShift)
				And (@pLineGrp ='' Or @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-5-29  R#30577 加上wViewGrp處理
				And grp.wLineGrp is NULL
				AND (ct.wCurrCode = @pCurrCode OR @pCurrCode = '')
	--- 凍M
	IF @pType = 'B' BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT RowID,wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn,wAmount, wType, wRemark, wUpdBy, wCustomerRid, wCurrCode
			FROM RollsMary.dbo.eCapitalTran AS ect WITH (NOLOCK)
			UNION ALL
			SELECT RowID,wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn,wAmount, wType, wRemark, wUpdBy, wCustomerRid, wCurrCode
			FROM RollsMary.arch.vwCapitalTran AS vct WITH (NOLOCK) WHERE @sUseArcheCapitalTran = 'Y'
		)
		INSERT INTO #sChipTran (wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wCustomerRowID, wCashChip, wNNChip, wType, 
								wTypeDesc, wRemark, wCompCName, wCageCName, wAgentCode_Display, wAgentCName, wUserName)
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wShift, ct.wCurDateTime, ct.wTranType, ct.wAgentCodeIn, ISNULL(mc.wCustCName,'') AS wDepositor, ct.wCustomerRid AS wCustomerRowID,
				   ct.wAmount, 0 AS wNNChip, ct.wType, (CASE WHEN ct.wType = 'F' THEN '凍卡-' ELSE '' END)+(CASE WHEN ct.wTranType='CS' THEN N'存入' ELSE N'提取' END) AS wTypeDesc, 
				   ct.wRemark, m.wCName AS wCompCName, cg.wCName AS wCageCName, a.wAgentCode_Display, a.wCName AS wAgentCName, u.wCName AS wUserName
				FROM cteAllCapitalTran ct WITH (NOLOCK)
				LEFT JOIN
					RollsMary.dbo.mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
				LEFT JOIN
					RollsMary.dbo.mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
				LEFT JOIN
					RollsMary.dbo.mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN
					RollsMary.dbo.mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
				LEFT JOIN 
					RollsMary.dbo.mCustomer mc ON ct.wCustomerRid=mc.RowID
				LEFT JOIN #TmpExcludeLineGrp grp ON grp.wLineGrp IN (a.wLineGrp,a.wViewGrp) --2017-5-29  R#30577 加上wViewGrp處理
				WHERE 
					ct.wType = 'F'
					AND (@pCompNo = 0 OR ct.wCompNo = @pCompNo)
					AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
					AND (ct.wDate = @pDate) 
					AND (@pShift = '' OR ct.wShift = @pShift)
					AND (@pLineGrp ='' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-5-29  R#30577 加上wViewGrp處理
					AND grp.wLineGrp IS NULL
					AND (ct.wCurrCode = @pCurrCode OR @pCurrCode = '')
	END
	------------------------------------------------------------------------------------------
	SELECT wRowId,wCompNo,wDate,wShift,wCurDateTime,wTranType,wAgentCodeIn,wDepositor,wCustomerRowID,wCashChip,
			wNNChip,wType,wTypeDesc,wRemark,wCompCName,wAgentCode_Display,wAgentCName,wUserName
		FROM #sChipTran
	ORDER BY wCurDateTime DESC

	IF OBJECT_ID('tempdb..#sChipTran') IS NOT NULL
		DROP TABLE #sChipTran
	IF OBJECT_ID('tempdb..#TmpExcludeLineGrp') IS NOT NULL
		DROP TABLE #TmpExcludeLineGrp

END




GO
