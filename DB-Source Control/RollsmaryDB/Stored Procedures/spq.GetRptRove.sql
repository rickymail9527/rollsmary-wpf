SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptRove]

	/*
		exec dbo.spqGetRptRove '2015-02-03', 10, 1000048649, 1000094115
		exec dbo.spqGetRptRove '2015-02-05', 10, 1000048649, 1000094115
		exec dbo.spqGetRptRove '2015-02-03', 10, 1000031235, 1000094318
		exec dbo.spqGetRptRove '2015/2/6 12:52:28', 15, 1000031235, -1
	*/

(	
	@pDate			AS DATETIME2(7),
	@pCompNo		AS INT,
	@pAgentCodeIn varchar(14),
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
		(recType, wDate, wCompNo, wAgentCodeIn, wCustomerRid, wType, wAmount, wStartDateTime,
		wEndDateTime, wWinLoss, wIOUReturn, wCashChip, wCashOut, wCashChipOut, wStaffNo, wVIPNo)
	SELECT 'D' AS recType,
			CONVERT(date, wCurDateTime) AS wDate,
			wCompNo AS wCompNo,
			wAgentCodeIn AS wAgentCodeIn,
			(CASE WHEN ISNULL(@pCustomerRid, -1) = -1 THEN NULL ELSE @pCustomerRid END) AS wCustomerRid,
			wType AS wType,
			SUM(wAmount) AS wAmount,
			MAX(wStartDateTime) AS wStartDateTime,
			MAX(wEndDateTime) AS wEndDateTime,
			SUM(wWinLoss) AS wWinLoss,
			SUM(wIOUReturn) AS wIOUReturn,
			SUM(wCashChip) AS wCashChip,
			SUM(wCashOut) AS wCashOut,
			SUM(wCashChipOut) AS wCashChipOut,
			MAX(wStaffNo) AS wStaffNo,
			MAX(wVIPNo) AS wVIPNo
	FROM eRoveTran
	WHERE 
		CONVERT(date, wCurDateTime) = @sDate 
		AND wAgentCodeIn = @pAgentCodeIn 
		AND (ISNULL(@pCustomerRid, -1) = -1 OR wCustomerRid = @pCustomerRid)
		AND wCompNo = @pCompNo
	GROUP BY
		CONVERT(date, wCurDateTime), wCompNo, wAgentCodeIn, wCustomerRid, wType

	-- SELECT * FROM #taResult;

	INSERT INTO #taResult
    SELECT TOP 1
			'H' AS recType,
			@sDate AS wDate,
			--
			@pCompNo AS wCompNo,
			c.wCName AS wCompCName,
			c.wEName AS wCompEName,
			@dRoomName AS wRoomName,
			@dRoomNum AS wRoomNum,
			@dPromoterName AS wPromotionName,
			@dLicenseNum AS wLicenseNum,
			@dLocation AS wLocation,
			c.wTel AS wCompTel,
			--
			rt.wAgentCodeIn AS wAgentCodeIn,
			a.wAgentCode AS wAgentCode,
			a.wAgentCode_Old AS wAgentCode_Old,
			a.wAgentCode_Display as wAgentCode_Display,
			a.wCLastName AS wCLastName,
			a.wCFirstName AS wCFirstName,
			a.wELastName AS wELastName,
			a.wEFirstName AS wEFirstName,
			a.wTel AS wAgentTel,
			--
			(CASE WHEN ISNULL(@pCustomerRid, -1) = -1 THEN NULL ELSE @pCustomerRid END) AS wCustomerRid,
			mc.wCustCName AS wCustCName,
			mc.wCustEName AS wCustEName,
			mc.wSex AS wCustSex,
			mc.wBirthDate AS wBirthDate,
			--mc.wBirthNationality AS wBirthPlaceCode,
			--bp.wCName AS wBirthPlaceCName,
			--bp.wEName AS wBirthPlaceEName,
			NULL AS wBirthPlaceCode,
			NULL AS wBirthPlaceCName,
			NULL AS wBirthPlaceEName,
			mc.wIDType AS wCustIDType,
			mc.wIDNo AS wCustIDNo,
			mc.wIDNationality AS wCustIDIssueCtyCode,
			idn.wCName AS wCustIDIssuedCty,
			--mc.wIDExpiryDate AS wCustIDExpiryDate,
			'1970-01-01' AS wCustIDExpiryDate,
			mc.wOccupation AS wCustOccupation,
			mc.wPost AS wCustPost,
			mc.wBirthNationality AS wCustNationalityCode,
			nat.wCName AS wCustNationalityCName,
			nat.wEName AS wCustNationalityEName,
			mc.wAddress AS wCustAddress,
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
			rt.wStatus AS wStatus,
			rt.wUpdDt As wUpdDt,
			rt.wUpdBy AS wUpdBy,
			u.wCName AS wUpdByCName
	FROM    #taResult AS tmp 
			INNER JOIN dbo.eRoveTran AS rt WITH (NOLOCK) ON rt.wAgentCodeIn = tmp.wAgentCodeIn 
			LEFT OUTER JOIN dbo.mAgentRove AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn
            LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK) ON rt.wCompNo = c.wCompNo
            LEFT OUTER JOIN dbo.mCustomer AS mc WITH (NOLOCK) ON rt.wCustomerRid = mc.RowID
			LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK) ON rt.wUpdBy = u.RowID
			LEFT OUTER JOIN dbo.mCountry AS bp WITH (NOLOCK) ON mc.wBirthNationality = bp.wCountryCode
			LEFT OUTER JOIN dbo.mCountry AS nat WITH (NOLOCK) ON mc.wBirthNationality = nat.wCountryCode
			LEFT OUTER JOIN dbo.mCountry AS idn WITH (NOLOCK) ON mc.wIDNationality = idn.wCountryCode
	WHERE 
		CONVERT(date, rt.wCurDateTime) = @sDate 
			AND rt.wAgentCodeIn = @pAgentCodeIn 
			AND (ISNULL(@pCustomerRid, -1) = -1 OR rt.wCustomerRid = @pCustomerRid)
			AND rt.wCompNo = @pCompNo
	ORDER BY
			CONVERT(date, rt.wCurDateTime), rt.wCompNo, rt.wAgentCodeIn, wCustomerRid


	SELECT * from #taResult ORDER BY recType DESC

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
