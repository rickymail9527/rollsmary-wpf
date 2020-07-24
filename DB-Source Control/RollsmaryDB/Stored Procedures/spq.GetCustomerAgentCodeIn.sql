SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerAgentCodeIn]
	@pAgentCodeIn	AS varchar(14),
	@pCustCName     AS nvarchar(30),
	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
    SET NOCOUNT ON;
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pCustCName = ISNULL(@pCustCName,'');
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;
	WITH cteVwCustomer
	    AS (
		    SELECT mc.RowID,
			mc.wCompNo,
			mc.wCageCodeIn,
			ma.wAgentCode,
			mc.wAgentCodeIn,
			ma.wCName AS wAgentCName,
			ma.wEName AS wAgentEName,
			mc.wCustCName,
			mc.wCustEName,
			mc.wIDNo,
			mc.wNickName,
			mc.wFeatureRemark,
			mc.wAddress,
			mc.wOccupation,
			mc.wPost,
			mc.wSex,
			mc.wBirthDate,
			mc.wBirthNationality,
			mc.wIDType,
			mc.wIDNationality,
			CASE WHEN (mcp.wIDCopy IS NULL OR  mcp.wIDCopy = '') THEN 'N' ELSE 'Y' END AS wHavephoto,
			mu.wCName,
			mc.wStatus,
			mc.wLikeRemark,
			mc.wUpdBy,
			mc.wUpdDt,
			ma.wLineGrp,
			ma.wViewGrp,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			mcp.wIDCopy,
			mc.wGroup,
			mc.wImportRid,
			mc.wTelbCurrCode,
			wTelbWrittenLang,
			mc.wIsTelbet,
			mc.wTelbCustomerID,
			mc.wTelbPw,
			mc.wTelbSMS,
			mc.wTelbCreditType,
			mc.wTelbCredit,
			mc.wTelbExpireDate,
			'N' AS wIsSetCustomerID,
			'N' AS wIsSetPassword,
			a.wTelBChip
		FROM dbo.mCustomer AS mc
		LEFT JOIN (
			SELECT mcb.wCustomerRID,
				SUM(mcb.wTelBChip) AS wTelBChip
			FROM dbo.mCustomerBal mcb
			WHERE mcb.wCurrCode = 'CNY'
			GROUP BY mcb.wCustomerRID
			) a
			ON mc.RowID = a.wCustomerRID
		LEFT OUTER JOIN dbo.mCustomerPhoto AS mcp
			ON mc.RowID = mcp.wRefRid
		LEFT OUTER JOIN dbo.mAgent AS ma
			ON mc.wAgentCodeIn = ma.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS mu
			ON mc.wUpdBy = mu.RowID
		)
		,cteData
		AS(
		    SELECT *
			FROM cteVwCustomer
			WHERE(@pAgentCodeIn='' OR wAgentCodeIn=@pAgentCodeIn) AND
			     (@pCustCName='' OR wCustCName LIKE '%'+@pCustCName+'%') AND
				 (wStatus='A')
		)
		,cteCnt
		AS (
		    SELECT count(cd.RowID) AS wRecordCount 
		    FROM cteData cd
			
		)
		SELECT *
		    FROM cteData cd
			     ,cteCnt cc
		    ORDER BY wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

		    FETCH NEXT @pPageSize ROWS ONLY;
RETURN 0
GO
