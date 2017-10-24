
CREATE PROCEDURE [spq].[GetRoveList] (
	/*
		版面：戶口 --> 巨額報表管理
		exec [spq].[GetRoveList] '',10,'N',NULL,NULL,N'','','',0,N'',20,1
	*/
	@pAgentCodeIn VARCHAR(14),
	@pCompNo INT,
	@pIsBlacklist CHAR(1) = ' ',
	@pFDate DATE,
	@pTDate DATE,
	@pCustCName NVARCHAR(30),
	@pCountry VARCHAR(20),
	@pSourceOfFund VARCHAR(10),
	@pRowID BIGINT = 0,
	@pLineGrp NVARCHAR(10), --2017-05-12 R#30577 加上wLineGrp處理
    @pPageSize INT = 20,
    @pPageNum INT = 1
	)
AS
BEGIN
	


	--SET NOCOUNT ON added to prevent extra result sets from
	--interfering with SELECT statements.
	SET NOCOUNT ON;

	----dbml
	--DECLARE @RtnResult TABLE (
	--	RowID BIGINT NOT NULL,
	--	wCompNo INT NOT NULL,
	--	wAgentCodeIn VARCHAR(14) NOT NULL,
	--	wAgentCode_Display NVARCHAR(60) NOT NULL,
	--	wTranNo VARCHAR(14) NOT NULL,
	--	wCustomerRid BIGINT,
	--	wCurDateTime DATETIME2(7) NOT NULL,
	--	wUpdBy BIGINT NOT NULL,
	--	wUpdByName NVARCHAR(60) NOT NULL,
	--	wUpdDt DATETIME2(7) NOT NULL,
	--	wAuthBy BIGINT,
	--	wStatus CHAR(1) NOT NULL,
	--	wStatusStr NVARCHAR(3) NOT NULL,
	--	wIsVoid CHAR(1) NOT NULL,
	--	wIsBlacklist CHAR(1) NOT NULL,
	--	wDate DATE NOT NULL,
	--	wCompName NVARCHAR(50) NOT NULL,
	--	wRoomName NVARCHAR(50) NOT NULL,
	--	wMembershipNo VARCHAR(50) NOT NULL,
	--	wAgentCName NVARCHAR(30) NOT NULL,
	--	wAgentEName NVARCHAR(40) NOT NULL,
	--	wAgentLastName NVARCHAR(30) NOT NULL,
	--	wAgentFirstName NVARCHAR(30) NOT NULL,
	--	wAgentIDNo VARCHAR(50) NOT NULL,
	--	wAgentLicenseNo VARCHAR(50) NOT NULL,
	--	wGender CHAR(1) NOT NULL,
	--	wCustCName NVARCHAR(30) NOT NULL,
	--	wCustEName NVARCHAR(40) NOT NULL,
	--	wCustLastName NVARCHAR(30) NOT NULL,
	--	wCustFirstName NVARCHAR(30) NOT NULL,
	--	wCustIDType VARCHAR(10) NOT NULL,
	--	wCustIDNationality VARCHAR(30) NOT NULL,
	--	wCustIDExpiryDate DATE,
	--	wCustIDNo VARCHAR(30) NOT NULL,
	--	wOccupation NVARCHAR(30) NOT NULL,
	--	wAddress NVARCHAR(200) NOT NULL,
	--	wCountry VARCHAR(20) NOT NULL,
	--	wSourceOfFund VARCHAR(10) NOT NULL,
	--	wOtherSourceOfFund VARCHAR(50) NOT NULL,
	--	wBirthDate DATE,
	--	wBirthPlace VARCHAR(20) NOT NULL,
	--	wRemark NVARCHAR(200) NOT NULL,
	--	wStaffNo VARCHAR(30) NOT NULL,
	--	wReviewedBy NVARCHAR(40),
	--	wReviewedByStaffNo VARCHAR(30) NOT NULL,
	--	wReviewedByStaffTitle NVARCHAR(40) NOT NULL,
	--	wReviewDate DATE,
	--	wReportNo VARCHAR(30),
	--	wRecordCount INT,
	--	wIsSamePerson Char(1)
	--	);
	--SELECT *
	--FROM @RtnResult;
	--RETURN;


	--INSERT statements
	--FOR PROCEDURE here
	WITH tResult
	AS (
		SELECT ert.RowID,
			ert.wCompNo,
			ert.wAgentCodeIn,
			ma.wAgentCode_Display,
			ert.wTranNo,
			ert.wCustomerRid,
			ert.wCurDateTime,
			ert.wUpdBy,
			mu.wCName AS wUpdByName,
			ert.wUpdDt,
			ert.wAuthBy,
			ert.wStatus,
			CASE WHEN ert.wStatus = 'C' THEN N'已列印' ELSE N'未列印' END as wStatusStr,
			ert.wIsVoid,
			ert.wIsBlacklist,
			ert.wDate,
			ert.wCompName,
			ert.wRoomName,
			ert.wMembershipNo,
			ert.wAgentCName,
			ert.wAgentEName,
			ert.wAgentLastName,
			ert.wAgentFirstName,
			ert.wAgentIDNo,
			ert.wAgentLicenseNo,
			ert.wGender,
			ert.wCustCName,
			ert.wCustEName,
			ert.wCustLastName,
			ert.wCustFirstName,
			ert.wCustIDType,
			ert.wCustIDNationality,
			ert.wCustIDExpiryDate,
			ert.wCustIDNo,
			ert.wOccupation,
			ert.wAddress,
			ert.wCountry,
			ert.wSourceOfFund,
			ert.wOtherSourceOfFund,
			ert.wBirthDate,
			ert.wBirthPlace,
			ert.wRemark,
			ert.wStaffNo,
			ert.wReviewedBy,
			ert.wReviewedByStaffNo,
			ert.wReviewedByStaffTitle,
			ert.wReviewDate,
			ert.wReportNo,
			ert.wIsSamePerson
		FROM eRoveTran ert
		LEFT JOIN mAgent ma
			ON ma.wAgentCodeIn = ert.wAgentCodeIn
		LEFT JOIN mUsr mu
			ON mu.RowID = ert.wUpdBy
		WHERE (
				@pAgentCodeIn = ''
				OR @pAgentCodeIn = ert.wAgentCodeIn
				)
			AND (
				@pCompNo = ''
				OR @pCompNo = '0'
				OR @pCompNo = ert.wCompNo
				)
			AND (
				ISNULL(@pIsBlacklist,' ') = ' '
				OR @pIsBlacklist = ISNULL(wIsBlacklist, 'N')
				)
			AND (
				@pFDate IS NULL
				OR @pFDate <= wDate
				)
			AND (
				@pTDate IS NULL
				OR @pTDate >= wDate
				)
			AND (
				ISNULL(@pCustCName,'') = ''
				OR wCustCName LIKE N'%' + @pCustCName + N'%'
				)
			AND (
				ISNULL(@pCountry,'') = ''
				OR ert.wCountry LIKE '%' + @pCountry + '%'
				)
			AND (
				ISNULL(@pSourceOfFund,'') = ''
				OR wSourceOfFund = @pSourceOfFund
				)
			AND wIsVoid = 'N'
			AND (
				ISNULL(@pRowID,0) =0
				OR ert.RowID = @pRowID
			)
			AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-12 R#30577 加上wLineGrp處理
		),
	tCount
	AS (
		SELECT wRecordCount = COUNT(*)
		FROM tResult
		)
	SELECT tResult.*,
		wRecordCount
	FROM tResult,
		tCount
	ORDER BY wUpdDt desc,tResult.RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
END;