SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	存碼細數報表
*/
CREATE PROCEDURE [dbo].[spqGetRptChipTranDtl]
(
	--exec dbo.spqGetRptChipTranDtl 0, '', '10/01/2013', '05/30/2015', 'TB', '', '', 'N', ''

	@pCompNo		AS INT,
	@pAgentCodeIn 	AS varchar(14),	-- must be input
	@pFDate			AS DATETIME,
	@pTDate			AS DATETIME,
	@pIBType		AS VARCHAR(5),
	@pLineGrp 		AS nvarchar(10),
	@pRefNo 		AS varchar(15),
	@pIsInternal	AS  VARCHAR(1) = 'N', --'Y' or 'N'
	@pLocation		AS VARCHAR(50),
	@pCustomerRID   AS INT = 0
)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
    
    CREATE TABLE #taChipTran
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			VARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wAgentCodeIn 		varchar(14) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wDepositor			NVARCHAR(50) NULL DEFAULT '',
		wTranType 			varchar(2)	NULL DEFAULT '',
		wType				VARCHAR(2)	NULL DEFAULT '',
		wCSAmt				NUMERIC(18,4)	NULL,
		wCRAmt				NUMERIC(18,4)	NULL,
		wTranAmt			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wBalAmt				NUMERIC(18,4)	NULL DEFAULT 0,
		wRefNo 				varchar(15) NULL DEFAULT '',
		wUpUserRid			BIGINT NULL DEFAULT '',
		wRemark				NVARCHAR(500) NULL DEFAULT '',
		wCnt				INT NOT NULL,
		wCurrCode			VARCHAR(3),
		wTelbCustomerID     VARCHAR(25)
    )
	

	/*
	-- For edmx
	DECLARE @taChipTran TABLE
    (
    	wRowId				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			NVARCHAR(1) NOT NULL,
		wCompName			NVARCHAR(10) NOT NULL,
		wAgentCodeIn varchar(14) NOT NULL,
		wAgentCode          NVARCHAR(20) NOT NULL,
		wAgentName			NVARCHAR(30) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wDepositor			NVARCHAR(50) NULL DEFAULT '',
		wCSAmt				NUMERIC(18,4)	NULL,
		wCRAmt				NUMERIC(18,4)	NULL,
		wBalAmt				NUMERIC(18,4)	NULL DEFAULT 0,
		wRefNo varchar(15) NULL DEFAULT '',
		wUpUserName			NVARCHAR(30) NOT NULL,
		wRemark				NVARCHAR(500) NULL DEFAULT '',
		wCurrCode			NVARCHAR(10),
		wTelbCustomerID     VARCHAR(25)
    )

	select * from @taChipTran					
	return;
	*/
	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo

	declare @sBFAmt NUMERIC(18,4)
	declare @cuRowId bigint, @cuTranAmt NUMERIC(18,4), @cuBalAmt NUMERIC(18,4)

	declare @exAgentList table (rAgentCodeIn varchar(14))
	INSERT INTO @exAgentList(rAgentCodeIn)	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn)

	create table #exLineGrpCompList (wCompNo int)
	IF (@pLineGrp != '') BEGIN
		INSERT INTO #exLineGrpCompList(wCompNo)			
			Select wCompNo from mCompanyLineGrp Where wLineGrp=@pLineGrp And wExpireYearMth=''
	END

	-- SHR_MODE ----------------------------------------------------------------
    CREATE TABLE #sAgentCodeIn (
    	wAgentCodeIn varchar(14)
    )
    
    IF ISNULL(@pAgentCodeIn, '') != '' BEGIN
	    DECLARE @sYearMth varchar(6)        
        SELECT @sYearMth = CAST(YEAR(@pTDate) AS VARCHAR(4)) + CASE WHEN MONTH(@pTDate) < 10 THEN '0' ELSE '' END + CAST(MONTH(@pTDate) AS VARCHAR(2))     
		IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
    		INSERT INTO #sAgentCodeIn SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'', 'Y')
	   	END
    END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------

	IF (@pIBType = 'I' or @pIBType = 'B') BEGIN
		INSERT INTO 
			#taChipTran(wRptType,wCompNo, wAgentCodeIn, wTranDate, wDepositor, wTranType, wType, wCSAmt, wCRAmt, wTranAmt, wBalAmt, wRefNo, wUpUserRid, wRemark, wCnt,wCurrCode, wTelbCustomerID)
		SELECT	'D', ct.wCompNo, ct.wAgentCodeIn, ct.wCurDateTime,isnull(mc.wCustCName,'') as wDepositor, ct.wTranType, ct.wType, 
					(CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE NULL END) as wCSAmt, 
					(CASE WHEN ct.wTranType = 'CR' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE NULL END) as wCRAmt, 
					(CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE isnull(ct.wCashChip + ct.wNNChip, 0) * -1 END) as wTranAmt, 
					(CASE WHEN @pLineGrp='Q' THEN ct.wTotSetAmt_Cash ELSE ct.wGrpTotAmt_Cash END) AS wBalAmt,
					(CASE WHEN ct.wType = 'I' THEN isnull(wRefNo, '') ELSE '' END) as wRefNo, ct.wUpdBy, isnull(ct.wRemark,''), 1, ct.wCurrCode, ''
				FROM eChipTran ct 
						inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
						LEFT JOIN mCustomer mc on ct.wCustomerRid=mc.RowID
				WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
					--AND a.wType IN ('AGENT','STORE','STOREC')
					AND	ct.wCurDateTime between @pFDate and @pTDate
					AND	ct.wType = @pIBType
					AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn = @pAgentCodeIn OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND	(@pLineGrp = '' 
						OR 
						(a.wLineGrp = @pLineGrp And ct.wCompNo In (Select wCompNo FROM #exLineGrpCompList))
						)
					AND (@pRefNo = '' OR ct.wRefNo = @pRefNo)
					AND NOT (@pLineGrp = '' AND ct.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
					AND ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
					
	END
	ELSE IF (@pIBType = 'TB') BEGIN
		INSERT INTO 
			#taChipTran(wRptType,wCompNo, wAgentCodeIn, wTranDate, wDepositor, wTranType, wType, wCSAmt, wCRAmt, wTranAmt, wBalAmt, wRefNo, wUpUserRid, wRemark, wCnt,wCurrCode, wTelbCustomerID)
		SELECT	'D', ct.wCompNo, ct.wAgentCodeIn, ct.wCurDateTime,isnull(mc.wCustCName,'') as wDepositor, ct.wTranType, ct.wType, 
					(CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE NULL END) as wCSAmt, 
					(CASE WHEN ct.wTranType = 'CR' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE NULL END) as wCRAmt, 
					(CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE isnull(ct.wCashChip + ct.wNNChip, 0) * -1 END) as wTranAmt, 
					--ct.wGrpTotAmt_Cash AS wBalAmt,
					(CASE WHEN @pLineGrp='Q' THEN ct.wTotSetAmt_Cash ELSE ct.wGrpTotAmt_Cash END) AS wBalAmt,
					(CASE WHEN ct.wType = 'I' THEN isnull(wRefNo, '') ELSE '' END) as wRefNo, ct.wUpdBy, isnull(ct.wRemark,''), 1, ct.wCurrCode, mc.wTelbCustomerID
				FROM eCustomerChipTran ct 
						inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
						LEFT JOIN mCustomer mc on ct.wCustomerRid=mc.RowID
				WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
					--AND a.wType IN ('AGENT','STORE','STOREC')
					AND	ct.wCurDateTime between @pFDate and @pTDate
					AND	ct.wType = @pIBType
					--AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn = @pAgentCodeIn OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND (@pCustomerRID = 0 OR ct.wCustomerRid = @pCustomerRID)
					AND	(@pLineGrp = ''
						OR 
						(a.wLineGrp = @pLineGrp And ct.wCompNo In (Select wCompNo FROM #exLineGrpCompList))
						)
					AND (@pRefNo = '' OR ct.wRefNo = @pRefNo)
					AND NOT (@pLineGrp = '' AND ct.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
					AND ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
	END
    ELSE IF (@pIBType = 'M' OR @pIBType = 'Y' OR @pIBType = 'S' OR @pIBType = 'F' OR @pIBType = 'O' OR @pIBType = 'H' ) BEGIN
		INSERT INTO 
			#taChipTran(wRptType,wCompNo, wAgentCodeIn, wTranDate, wDepositor, wTranType, wType, wCSAmt, wCRAmt, wTranAmt, wBalAmt, wRefNo, wUpUserRid, wRemark, wCnt, wCurrCode, wTelbCustomerID)
		SELECT	'D', ct.wCompNo, ct.wAgentCodeIn, ct.wCurDateTime,isnull(mc.wCustCName,'') as wDepositor, ct.wTranType, ct.wType, 
					(CASE WHEN ct.wTranType = 'CS' THEN ISNULL(ct.wAmount, 0) ELSE NULL END) as wCSAmt, 
					(CASE WHEN ct.wTranType = 'CR' THEN ISNULL(ct.wAmount, 0) ELSE NULL END) as wCRAmt, 
					(CASE WHEN ct.wTranType = 'CS' THEN ISNULL(ct.wAmount, 0) ELSE ISNULL(ct.wAmount, 0) * -1 END) as wTranAmt, 
					--ct.wGrpTotAmt AS wBalAmt,
					(CASE WHEN @pLineGrp='Q' THEN ct.wGrpTotAmt ELSE ct.wTotSetAmt END) AS wBalAmt,
					(CASE WHEN ct.wType = 'M' THEN isnull(wRefNo, '') 
						  WHEN ct.wType = 'F' THEN isnull(wIOURefNo, '') ELSE '' END) as wRefNo, ct.wUpdBy, isnull(ct.wRemark,''), 1, ct.wCurrCode, ''
				FROM eCapitalTran ct 
						inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
						LEFT JOIN mCustomer mc on ct.wCustomerRid=mc.RowID
				WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
					--AND a.wType IN ('AGENT','STORE','STOREC')
					AND	ct.wCurDateTime between @pFDate and @pTDate
					AND	ct.wType = @pIBType
					AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn = @pAgentCodeIn OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND	(@pLineGrp = ''
						OR 
						(a.wLineGrp = @pLineGrp And ct.wCompNo In (Select wCompNo FROM #exLineGrpCompList))
						)
					AND (@pRefNo = '' OR ct.wRefNo = @pRefNo)
					AND NOT (@pLineGrp = '' AND ct.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
					AND ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
    END
	/* -- 計算前額, 每個交易既結餘, 已無需要
	if @pRefNo = '' begin
		INSERT INTO #taChipTran(wRptType, wCompNo, wAgentCodeIn, wTranDate, wTranAmt, wBalAmt, wUpUserRid, wCnt)
		SELECT 'B', 0, ct.wAgentCodeIn, @pFDate,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE isnull(ct.wCashChip + ct.wNNChip, 0) *-1 END)) as wTranAmt,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE isnull(ct.wCashChip + ct.wNNChip, 0) *-1 END)) as wBalAmt,
				1000000000 as wUpUserRid, 0
			FROM eChipTran ct 
				inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				--AND a.wType IN ('AGENT','STORE','STOREC')
				AND	ct.wCurDateTime < @pFDate
				AND	ct.wType = @pIBType
				AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn = @pAgentCodeIn OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
				AND NOT (@pLineGrp = '' AND ct.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
				AND ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
			GROUP BY ct.wAgentCodeIn

		Set @cuBalAmt = isNUll((Select top 1 wBalAmt from #taChipTran where wRptType='B'),0)

		DECLARE cuTran CURSOR local static read_only		
		FOR 
			SELECT wRowID, wTranAmt FROM #taChipTran where wRptType='D' order by wRefNo, wTranDate

		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @cuRowId, @cuTranAmt
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			set @cuBalAmt = @cuBalAmt + @cuTranAmt
			Update #taChipTran set wBalAmt = @cuBalAmt where wRowId = @cuRowId

			FETCH NEXT FROM cuTran INTO @cuRowId, @cuTranAmt
		END
		CLOSE cuTran
		DEALLOCATE cuTran

		INSERT INTO #taChipTran(wRptType, wCompNo, wAgentCodeIn, wTranDate, wBalAmt, wUpUserRid, wCnt)
		SELECT 'S', 0, wAgentCodeIn, @pTDate, sum(wTranAmt), 1000000000 as wUpUserRid, sum(wCnt)
			FROM #taChipTran
			GROUP BY  wAgentCodeIn 
	end
*/
	SELECT 
    	t.wRowId, t.wRptType,isnull(comp.wShortName,'') as wCompName, t.wAgentCodeIn, a.wAgentCode, a.wCName as wAgentName, t.wTranDate, t.wRefNo,
		wCSAmt = (t.wCSAmt/@sAmtUnit), 
        wCRAmt =-1 * (t.wCRAmt/@sAmtUnit), 
        (t.wBalAmt/@sAmtUnit) as wBalAmt, 
		t.wDepositor, isnull(u.wCName,'') as wUpUserName, t.wRemark,t.wCurrCode, t.wTelbCustomerID
	FROM #taChipTran t
		inner join mAgent a on t.wAgentCodeIn = a.wAgentCodeIn
		left join mCompany comp on t.wCompNo = comp.wCompNo 
		left join mUsr u on t.wUpUserRid = u.RowID
	--WHERE (@pRefNo <> '' or t.wAgentCodeIn IN (Select wAgentCodeIn from @taChipTran where wRptType='S' and wBalAmt<>0 and wCnt<>0))
	WHERE (@pLocation='' or comp.wLocation=@pLocation)
	Order by a.wAgentCode, wRptType, wRefNo, wTranDate


	IF OBJECT_ID('tempdb..#taChipTran') IS NOT NULL
		DROP TABLE #taChipTran
	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn
	
END





GO
