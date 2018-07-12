SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRptRove]

	/*
		exec dbo.spqGetRptRove '2015-02-03', 10, 1000048649, 1000094115
		exec dbo.spqGetRptRove '2015-02-03', 10, 1000031235, 1000094318
		exec dbo.spqGetRptRove '2015/2/10 12:52:28', 15, 1000031235, 1500029854
		exec dbo.spqGetRptRove '2015/2/5 12:52:28', 15, 1000031235, 0
		--multi
		exec dbo.spqGetRptRove '2015/2/10 12:52:28', 15, '', 0
	*/

(	
	@pDate			AS DATETIME2(7),
	@pCompNo		AS INT,
	@pAgentCodeIn 	AS varchar(14),
	@pCustomerRid	AS BIGINT 
) 
AS
BEGIN

	DECLARE 
			@dRoomName		nvarchar(100),
			@dRoomNum		varchar(100),
			@dPromoterName	nvarchar(100),
			@dLicenseNum	nvarchar(100),
			@dLocation		nvarchar(100);
			--@dIsSVPCust				bit;

	DECLARE @sDate			DATETIME2(7)

	CREATE TABLE #taResult
    (	
		recType				CHAR(1),
    	wDate				DATE,
		-- Company
		wCompNo				INT,
		wCompCName			NVARCHAR(40),
		wCompEName			NVARCHAR(40),
		wRoomName			nvarchar(100),
		wRoomNum			varchar(10),
		wPromoterName		nvarchar(100),
		wLicenseNum			nvarchar(100),
		wLocation			nvarchar(100),
		wCompTel			NVARCHAR(100),
		-- Agent
		wAgentCodeIn 		varchar(14),
		wAgentCode			NVARCHAR(30),
		wAgentCode_Old		NVARCHAR(30),
		wAgentCode_Display	NVARCHAR(40),
		wAgentCLastName		NVARCHAR(40),
		wAgentCFirstName	NVARCHAR(40),
		wAgentELastName		NVARCHAR(40),
		wAgentEFirstName	NVARCHAR(40),
		wAgentTel			NVARCHAR(100),
		-- Customer
		wCustomerRid		BIGINT,
		wCustCName			NVARCHAR(40),
		wCustEName			NVARCHAR(40),
		wCustSex			VARCHAR(1),
		wCustBirthDate		DATE,
		wCustBirthPlaceCode	VARCHAR(3),
		wCustBirthPlaceCName NVARCHAR(40),
		wCustBirthPlaceEName NVARCHAR(40),
		wCustIDType			VARCHAR(10),
		wCustIDNo			VARCHAR(30),
		wCustIDIssueCtyCode VARCHAR(3),
		wCustIDIssuedCty	NVARCHAR(20),
		wCustIDExpiryDate	DATE,
		wCustOccupation		NVARCHAR(50),
		wCustPost			NVARCHAR(50),
		wCustNationalityCode	VARCHAR(3),
		wCustNationalityCName NVARCHAR(30),
		wCustNationalityEName NVARCHAR(40),
		wCustAddress		NVARCHAR(200) ,
		-- Rove Detail
		wType				VARCHAR(10),
		wAmount				NUMERIC(22,4),
		wCapitalRemark		NVARCHAR(40),
		wStartDateTime		DATETIME2(7),
		wEndDateTime		DATETIME2(7),
		wWinLoss			NUMERIC(22,4),
		wIOUReturn			NUMERIC(22,4),
		wCashChip			NUMERIC(22,4),
		wCashOut			NUMERIC(22,4),
		wCashChipOut		NUMERIC(22,4),
		wStaffNo			NVARCHAR(30),
		wVIPNo				NVARCHAR(30),
		wStatus				VARCHAR(1),
		--
		wUpdDt				DATETIME2(7),
		wUpdBy				BIGINT,
		wUpdByCName			NVARCHAR(30)
    )

	SET @sDate =  CONVERT(date, @pDate)
	--SET @dIsSVPCust = 0;

	--SVP  (pCompNo == 50 || pCompNo == 28 || pCompNo == 80 || pCompNo == 23)
	IF @pCompNo IN(50,28,80,23)
	BEGIN
		--50 威尼斯, 28 金沙城,  23 四季, 80 金沙,
		--IF @pCustomerRid IS NOT NULL AND @pCustomerRid > 0 
		--BEGIN
		--	SET @dIsSVPCust = 1;
		--END
		SET @dRoomName = CASE WHEN @pCompNo = 50 THEN N'威尼斯人太陽城貴賓會' WHEN @pCompNo = 28 THEN N'金沙城太陽城貴賓廳' WHEN @pCompNo =  23 THEN N'太陽城吉利貴賓廳' WHEN @pCompNo = 80 THEN N'勵揚太陽城貴賓會' ELSE '' END;
		SET @dPromoterName = CASE WHEN @pCompNo IN(50,28,80) THEN N'太陽城博彩中介一人有限公司' WHEN @pCompNo = 23 THEN N'吉利娛樂一人有限公司'  ELSE '' END;
		SET @dLicenseNum = CASE WHEN @pCompNo IN(50,28,80) THEN 'E281' WHEN @pCompNo = 23 THEN 'E152'  ELSE '' END;

	END
	--SJM
	ELSE IF @pCompNo IN(15,40,26,25)
	BEGIN
		SET @dRoomName = CASE WHEN @pCompNo = 15 THEN N'八方貴賓會' WHEN @pCompNo = 40 THEN N'實盈貴賓會' WHEN @pCompNo IN(26,25) THEN N'凱旋門勵揚太陽城貴賓會' ELSE '' END;
		SET @dRoomNum = CASE WHEN @pCompNo = 15 THEN 'HJ193' WHEN @pCompNo = 40 THEN 'HJ209' WHEN @pCompNo IN(26,25) THEN 'HJ249' ELSE '' END;
		SET @dLicenseNum = CASE WHEN @pCompNo = 15 THEN 'E153' WHEN @pCompNo = 40 THEN 'E023' WHEN @pCompNo IN(26,25) THEN 'I111' ELSE '' END;
		SET @dLocation = CASE WHEN @pCompNo = 15 THEN N'八方貴賓會' WHEN @pCompNo = 40 THEN N'實盈貴賓會' WHEN @pCompNo IN(26,25) THEN N'凱旋門勵揚太陽城貴賓會' ELSE '' END;
	END
	--MGM  //16 MGM, 19 MGM33,
	ELSE IF @pCompNo IN(16, 19)
	BEGIN
		SET @dLocation = CASE WHEN @pCompNo = 16 THEN 'VIP Room 29 to 31' WHEN @pCompNo = 19 THEN 'L33 Villa 5 & 6' ELSE '' END;
		SET @dRoomName = CASE WHEN @pCompNo = 16 THEN 'Suncity VIP Club' WHEN @pCompNo = 19 THEN 'Suncity Asia VIP Club' ELSE '' END; 
		SET @dPromoterName = 'Suncity Gaming  Promotion Company Limited';
		SET @dLicenseNum = 'E281';
	END
	--COD
	ELSE IF @pCompNo IN(90,27)
	BEGIN
		SET @dRoomName = 'City of Dreams';
		SET @dPromoterName = 'Melco Crown Gaming (Macau) Limited';
		SET @dLocation = N'新濠太陽城';
	END
	--GALAXY
	ELSE IF @pCompNo IN(21, 24,10, 20, 17)
	BEGIN
	   --24 銀河2
	 --  	IF @pCustomerRid IS NOT NULL AND @pCustomerRid > 0 
		--BEGIN
		--	SET @dIsSVPCust = 1;
		--END	   
		SET @dRoomName = CASE WHEN @pCompNo IN(21,10, 20,17) THEN  'Sun City VIP Club' WHEN @pCompNo = 24 THEN 'Cali Suncity VIP Club' ELSE '' END;
		SET @dPromoterName = CASE WHEN @pCompNo IN(21,10, 20,17) THEN 'Sun City Gaming Promotion Company Limited' WHEN @pCompNo = 24 THEN 'Cali Gaming Promotion Company Limited' ELSE '' END;
		SET @dLicenseNum = CASE WHEN @pCompNo IN(21,10, 20,17) THEN 'E281' WHEN @pCompNo = 24 THEN 'E314' ELSE '' END;
	END
	--70 永利2, 22 永利鉅星 (+60	永利1 ,18	永利3) 
	ELSE IF @pCompNo IN(70,22,60,18)
	BEGIN
		SET @dRoomName = CASE WHEN @pCompNo = 70 THEN N'多金貴賓會' WHEN @pCompNo = 22 THEN N'鉅星國際貴賓會' WHEN @pCompNo IN(60,18) THEN N'多金貴賓會' ELSE '' END;
		SET @dLicenseNum = CASE WHEN @pCompNo = 70 THEN 'E089' WHEN @pCompNo = 22 THEN 'E353' WHEN @pCompNo IN(60,18) THEN 'E089' ELSE '' END;
	END
	
	INSERT INTO #taResult
    SELECT --TOP 1
			'H' AS recType,
			CONVERT(date, rt.wCurDateTime) AS wDate,
			--
			rt.wCompNo AS wCompNo,
			MAX(c.wCName) AS wCompCName,
			MAX(c.wEName) AS wCompEName,
			@dRoomName AS wRoomName,
			@dRoomNum AS wRoomNum,
			@dPromoterName AS wPromotionName,
			@dLicenseNum AS wLicenseNum,
			@dLocation AS wLocation,
			MAX(c.wTel) AS wCompTel,
			--
			rt.wAgentCodeIn AS wAgentCodeIn,
			MAX(a.wAgentCode) AS wAgentCode,
			MAX(a.wAgentCode_Old) AS wAgentCode_Old,
			MAX(a.wAgentCode_Display) as wAgentCode_Display,
			MAX(a.wCLastName) AS wCLastName,
			MAX(a.wCFirstName) AS wCFirstName,
			MAX(a.wELastName) AS wELastName,
			MAX(a.wEFirstName) AS wEFirstName,
			MAX(a.wTel) AS wAgentTel,
			--
			--(CASE WHEN ISNULL(@pCustomerRid, -1) = -1 THEN NULL ELSE @pCustomerRid END) AS wCustomerRid,
			rt.wCustomerRid AS wCustomerRid,
			MAX(mc.wCustCName) AS wCustCName,
			MAX(mc.wCustEName) AS wCustEName,
			MAX(mc.wSex) AS wCustSex,
			MAX(mc.wBirthDate) AS wBirthDate,
			--mc.wBirthNationality AS wBirthPlaceCode,
			--bp.wCName AS wBirthPlaceCName,
			--bp.wEName AS wBirthPlaceEName,
			NULL AS wBirthPlaceCode,
			NULL AS wBirthPlaceCName,
			NULL AS wBirthPlaceEName,
			MAX(mc.wIDType) AS wCustIDType,
			MAX(mc.wIDNo) AS wCustIDNo,
			MAX(mc.wIDNationality) AS wCustIDIssueCtyCode,
			MAX(idn.wCName) AS wCustIDIssuedCty,
			--mc.wIDExpiryDate AS wCustIDExpiryDate,
			'1970-01-01' AS wCustIDExpiryDate,
			MAX(mc.wOccupation) AS wCustOccupation,
			MAX(mc.wPost) AS wCustPost,
			MAX(mc.wBirthNationality) AS wCustNationalityCode,
			MAX(nat.wCName) AS wCustNationalityCName,
			MAX(nat.wEName) AS wCustNationalityEName,
			MAX(mc.wAddress) AS wCustAddress,
			---
			NULL AS wType,
			NULL AS wAmount,
			NULL AS wCapitalRemark,
			NULL AS wStartDateTime,
			NULL AS wEndDateTime,
			NULL AS wWinLoss,
			NULL AS wIOUReturn,
			NULL AS wCashChip,
			NULL AS wCashOut,
			NULL AS wCashChipOut,
			NULL AS wStaffNo,
			NULL AS wVIPNo,
			---
			MAX(rt.wStatus) AS wStatus,
			MAX(rt.wUpdDt) As wUpdDt,
			MAX(rt.wUpdBy) AS wUpdBy,
			MAX(u.wCName) AS wUpdByCName
	FROM    dbo.eRoveTran rt 
			LEFT OUTER JOIN dbo.mAgentRove AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn
            LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK) ON rt.wCompNo = c.wCompNo
            INNER JOIN dbo.mCustomer AS mc WITH (NOLOCK) ON rt.wCustomerRid = mc.RowID and mc.wStatus = 'A'
			LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK) ON rt.wUpdBy = u.RowID
			LEFT OUTER JOIN dbo.mCountry AS bp WITH (NOLOCK) ON mc.wBirthNationality = bp.wCountryCode
			LEFT OUTER JOIN dbo.mCountry AS nat WITH (NOLOCK) ON mc.wBirthNationality = nat.wCountryCode
			LEFT OUTER JOIN dbo.mCountry AS idn WITH (NOLOCK) ON mc.wIDNationality = idn.wCountryCode
	WHERE 
		CONVERT(date, rt.wCurDateTime) = @sDate 
			AND (@pAgentCodeIn = '' OR rt.wAgentCodeIn = @pAgentCodeIn )
			AND (ISNULL(@pCustomerRid, 0) = 0 OR rt.wCustomerRid = @pCustomerRid)
			AND rt.wCompNo = @pCompNo
	GROUP BY
		CONVERT(date, rt.wCurDateTime), rt.wCompNo, rt.wAgentCodeIn, rt.wCustomerRid
	ORDER BY
			CONVERT(date, rt.wCurDateTime), rt.wCompNo, rt.wAgentCodeIn, wCustomerRid
	
	--SELECT * FROM #taResult; return

	INSERT INTO #taResult
		(recType, wDate, wCompNo, wAgentCodeIn, wAgentCode_Display, wCustomerRid, wCustCName, wType, wAmount, wStartDateTime,
		wEndDateTime, wWinLoss, wIOUReturn, wCashChip, wCashOut, wCashChipOut, wStaffNo, wVIPNo)
	SELECT 'D' AS recType,
			CONVERT(date, rt.wCurDateTime) AS wDate,
			rt.wCompNo AS wCompNo,
			rt.wAgentCodeIn AS wAgentCodeIn,
			MAX(a.wAgentCode_Display) as wAgentCode_Display,
			--(CASE WHEN ISNULL(@pCustomerRid, -1) = -1 THEN NULL ELSE @pCustomerRid END) AS wCustomerRid,
			rt.wCustomerRid as wCustomerRid,
			MAX(mc.wCustCName) AS wCustCName,
			rt.wType AS wType,
			SUM(rt.wAmount) AS wAmount,
			MAX(rt.wStartDateTime) AS wStartDateTime,
			MAX(rt.wEndDateTime) AS wEndDateTime,
			SUM(rt.wWinLoss) AS wWinLoss,
			SUM(rt.wIOUReturn) AS wIOUReturn,
			SUM(rt.wCashChip) AS wCashChip,
			SUM(rt.wCashOut) AS wCashOut,
			SUM(rt.wCashChipOut) AS wCashChipOut,
			MAX(rt.wStaffNo) AS wStaffNo,
			MAX(rt.wVIPNo) AS wVIPNo
	FROM 
		dbo.eRoveTran rt 
			LEFT OUTER JOIN dbo.mAgentRove AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn
            LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK) ON rt.wCompNo = c.wCompNo
            INNER JOIN dbo.mCustomer AS mc WITH (NOLOCK) ON rt.wCustomerRid = mc.RowID and mc.wStatus = 'A'
		--#taResult AS tmp
		--INNER JOIN dbo.eRoveTran AS rt WITH (NOLOCK) ON rt.wAgentCodeIn = tmp.wAgentCodeIn 
		--INNER JOIN dbo.mCustomer AS mc WITH (NOLOCK) ON rt.wCustomerRid = mc.RowID and mc.wStatus = 'A'
	WHERE 
		CONVERT(date, wCurDateTime) = @sDate 
		AND (@pAgentCodeIn = '' OR rt.wAgentCodeIn = @pAgentCodeIn )
		AND (ISNULL(@pCustomerRid, 0) = 0 OR rt.wCustomerRid = @pCustomerRid)
		AND rt.wCompNo = @pCompNo
	GROUP BY
		CONVERT(date, wCurDateTime), rt.wCompNo, rt.wAgentCodeIn, rt.wCustomerRid, rt.wType

	-- SELECT * FROM #taResult;

	SELECT * from #taResult ORDER BY wDate, wCompNo, wAgentCodeIn, wCustomerRid, recType DESC

	IF OBJECT_ID('tempdb..#taResult') IS NOT NULL
		DROP TABLE #taResult


/*edmx*/
/*
	DECLARE @sRtn TABLE
    (	
		recType				CHAR(1),
    	wDate				DATE,
		-- Company
		wCompNo				INT,
		wCompCName			NVARCHAR(40),
		wCompEName			NVARCHAR(40),
		wRoomName			nvarchar(100),
		wRoomNum			varchar(10),
		wPromoterName		nvarchar(100),
		wLicenseNum			nvarchar(100),
		wLocation			nvarchar(100),
		wCompTel			NVARCHAR(100),
		-- Agent
		wAgentCodeIn varchar(14),
		wAgentCode			NVARCHAR(30),
		wAgentCode_Old		NVARCHAR(30),
		wAgentCode_Display	NVARCHAR(40),
		wAgentCLastName		NVARCHAR(40),
		wAgentCFirstName	NVARCHAR(40),
		wAgentELastName		NVARCHAR(40),
		wAgentEFirstName	NVARCHAR(40),
		wAgentTel			NVARCHAR(100),
		-- Customer
		wCustomerRid		BIGINT,
		wCustCName			NVARCHAR(40),
		wCustEName			NVARCHAR(40),
		wCustSex			CHAR(1),
		wCustBirthDate		DATE,
		wCustBirthPlaceCode	CHAR(3),
		wCustBirthPlaceCName NVARCHAR(40),
		wCustBirthPlaceEName NVARCHAR(40),
		wCustIDType			VARCHAR(10),
		wCustIDNo			VARCHAR(30),
		wCustIDIssueCtyCode CHAR(3),
		wCustIDIssuedCty	NVARCHAR(20),
		wCustIDExpiryDate	DATE,
		wCustOccupation		NVARCHAR(50),
		wCustPost			NVARCHAR(50),
		wCustNationalityCode	CHAR(3),
		wCustNationalityCName NVARCHAR(30),
		wCustNationalityEName NVARCHAR(40),
		wCustAddress		NVARCHAR(200) ,
		-- Rove Detail
		wType				VARCHAR(10),
		wAmount				NUMERIC(22,4),
		wCapitalRemark		NVARCHAR(40),
		wStartDateTime		DATETIME2(7),
		wEndDateTime		DATETIME2(7),
		wWinLoss			NUMERIC(22,4),
		wIOUReturn			NUMERIC(22,4),
		wCashChip			NUMERIC(22,4),
		wCashOut			NUMERIC(22,4),
		wCashChipOut		NUMERIC(22,4),
		wStaffNo			NVARCHAR(30),
		wVIPNo				NVARCHAR(30),
		wStatus				CHAR(1),
		--
		wUpdDt				DATETIME2(7),
		wUpdBy				BIGINT,
		wUpdByCName			NVARCHAR(30)
    )
	SELECT * from @sRtn

*/
END




GO
