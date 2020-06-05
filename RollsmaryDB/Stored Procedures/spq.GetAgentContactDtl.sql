SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentContactDtl] (
	/*
		MD 殺數報表用->最近5次接觸
		exec [spq].[GetAgentContactDtl] '1000010180', 10
	*/
	@pAgentCodeIn VARCHAR(14) ,
	@pRecordCnt INT = 5,
	@pLang VARCHAR(10) = 'zh-tw'
)
AS
BEGIN
		;WITH  cteContactCat AS (
		SELECT 
			mlu.wCode, mlu.wTitle
			FROM crm.dbo.mLookUp mlu
			WHERE 
				mlu.wType = 'CONTACT_CATEGORY'
				AND mlu.wLangCd = @pLang
		), cteContactTran AS (
		SELECT 
			ROW_NUMBER() OVER (ORDER BY ect.wDateFrom DESC, ect.RowID DESC) AS wRowNum,
			ect.RowID, 
			ect.wDateFrom, 
			ect.wContactTypeName, 
			cc.wTitle AS wType,
			ect.wUpdBy
		FROM CRM.dbo.eContactTran ect	
		LEFT JOIN crm.dbo.eContactTranParticipant ectp
			ON ectp.wContactTranRid = ect.RowID
		LEFT JOIN cteContactCat cc
			--ON cc.wCode = ect.wCategoryCd   R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 相關的sp要改為Like 20180509
			ON ect.wCategoryCd LIKE '%' + cc.wCode +'%' 
		WHERE ectp.wAgentCodeIn = @pAgentCodeIn
			AND ectp.wParticipated = 'Y'
	)
	-- R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 相關的sp要改為Like 20180509
	,cteContactTranLst AS (
		SELECT DISTINCT ct.RowID,ct.wDateFrom, ct.wContactTypeName, ct.wUpdBy,
		STUFF((SELECT ', ' +t.wType  FROM 
		(SELECT DISTINCT wType FROM cteContactTran AS r ) AS t FOR XML PATH(''))
					, 1, 2, '') AS wType
		FROM cteContactTran AS ct
	),cteContactTranNumLst AS (
		SELECT ROW_NUMBER() OVER (ORDER BY ctl.wDateFrom DESC, ctl.RowID DESC) AS wRowNum,ctl.RowID,
			ctl.wDateFrom, ctl.wContactTypeName, ctl.wUpdBy,ctl.wType
		FROM cteContactTranLst AS ctl		
	),cteTask AS (
	SELECT ets.wRelatedRid, 
		STUFF(
				(SELECT 
					DISTINCT subEts.wContent + ' '
					FROM crm.dbo.eTaskSheet subEts
					--INNER JOIN cteContactTran cct-- R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 相關的sp要改為Like 20180509
					INNER JOIN cteContactTranNumLst cct
						ON cct.RowID = subEts.wRelatedRid
					WHERE subEts.wRelatedType = 'eContactTran' AND subEts.wRelatedRid = ets.wRelatedRid --OP#17487 顯示數據有問題,加上subEts.wRelatedRid = ets.wRelatedRid
					FOR XML PATH (''))
					, 1, 0, '')  AS wContent
	FROM crm.dbo.eTaskSheet ets
	--INNER JOIN cteContactTran cct		-- R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 相關的sp要改為Like 20180509
	INNER JOIN cteContactTranNumLst cct
		ON cct.RowID = ets.wRelatedRid
	WHERE ets.wRelatedType = 'eContactTran'
	GROUP BY ets.wRelatedRid
	)
	SELECT 
		cc.RowID, 
		cc.wDateFrom AS wContentDate,
		ISNULL(cc.wType,'') AS wType,
		cc.wContactTypeName, 
		ISNULL(ct.wContent, '') AS wContent, 
		ISNULL(mu.wCName, '') AS wFollowCName, 
		ectu.wUsrRid AS wFollowUser
	--FROM cteContactTran cc		-- R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 相關的sp要改為Like 20180509
	FROM cteContactTranNumLst cc
	LEFT JOIN cteTask ct
		ON cc.RowID = ct.wRelatedRid
	LEFT JOIN CRM.dbo.eContactTranUsr ectu
		ON ectu.wContactTranRid = cc.RowID
	LEFT JOIN dbo.mUsr mu
		ON mu.RowID = ectu.wUsrRid
	WHERE 
		cc.wRowNum <= @pRecordCnt
END


GO
