SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerAgentCodeIn]
	@pAgentCodeIn	AS varchar(14),
	@pCustCName     AS nvarchar(30),
	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS INT

	--EXEC  [spq].[GetCustomerAgentCodeIn]   '1000050316','','',1,999
	--2020-06-30,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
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
			--CASE WHEN (mcp.wIDCopy IS NULL OR  mcp.wIDCopy = '') THEN 'N' ELSE 'Y' END AS wHavephoto,
			CASE WHEN (e.wFileData IS NULL OR  e.wFileData = '') THEN 'N' ELSE 'Y' END AS wHavephoto,
			mu.wCName,
			mc.wStatus,
			mc.wLikeRemark,
			mc.wUpdBy,
			mc.wUpdDt,
			ma.wLineGrp,
			ma.wViewGrp,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			--mcp.wIDCopy,
			e.wFileData AS wIDCopy,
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
		OUTER APPLY (
			SELECT TOP 1 ed.wFileData,
				ed.wRefRID
			FROM RollsMary_Doc.dbo.eDocument AS ed
			WHERE ed.wType ='ID'
				AND  ed.wRefTable ='mCustomer'
				AND  ed.wSizeType = 'M'
				AND  ed.wStatus = 'A'
				AND  mc.RowID = ed.wRefRID 
			ORDER BY ed.wUpdDt DESC 
			) AS e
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
