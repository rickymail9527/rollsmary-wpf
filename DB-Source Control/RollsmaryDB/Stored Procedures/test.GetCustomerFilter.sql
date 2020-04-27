SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetCustomerFilter]
(
	@pAgentCodeIn   AS varchar(14),
	@pCustCName     AS nvarchar(30),
	@pStatus        AS varchar(2),
	@pIDNo			AS varchar(30),
	@pGroup			AS varchar(10),
	@pUserLineGrp		AS varchar(15),
	--@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int,
	@pMsg			AS varchar(100) OUTPUT
)
AS
BEGIN 
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT 
			mc.RowID,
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
			CASE WHEN mcp.wIDCopy IS NULL THEN 'N' ELSE 'Y' END AS wHavephoto,
			mu.wCName,
			mc.wStatus,
			mc.wLikeRemark,
			mc.wUpdBy,
			mc.wUpdDt,
			ma.wLineGrp,
			ma.wViewGrp,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			ma.wAgentCode_Src,
			null as wIDCopy,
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
			'N' AS wIsSetShadowPw,
			a.wTelBChip,
			mc.wTelbBPlayRatio,
			mc.wTelbCustomerNumID,
			mc.wTelbShadowLoginID,
			mc.wTelbShadowLoginPw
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
		INNER JOIN dbo.mAgent AS ma
			ON mc.wAgentCodeIn = ma.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS mu
			ON mc.wUpdBy = mu.RowID
		WHERE ((@pGroup = 'NORMAL' AND ISNULL(mc.wGroup,'') NOT IN ('OP','ST','Rove')) OR (@pGroup<>'NORMAL' AND (ISNULL(@pGroup,'')='' OR mc.wGroup = @pGroup)))
			AND (ISNULL(@pAgentCodeIn,'') = '' OR mc.wAgentCodeIn = @pAgentCodeIn)
			AND (ISNULL(@pStatus,'') = '' OR mc.wStatus = @pStatus)
			AND (ISNULL(@pCustCName,'') = '' OR mc.wCustCName LIKE ('%' + @pCustCName + '%'))
			AND (ISNULL(@pIDNo,'') = '' OR mc.wIDNo LIKE ('%' + @pIDNo + '%'))
			AND ISNULL(mc.wIsTelbet, 'N') <> 'Y'
			AND (ISNULL(@pUserLineGrp,'') = '' OR ma.wLineGrp = @pUserLineGrp OR ma.wViewGrp = @pUserLineGrp)
	),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
	)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wCustCName 
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
