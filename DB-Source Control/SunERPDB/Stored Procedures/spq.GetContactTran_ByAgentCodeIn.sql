SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetContactTran_ByAgentCodeIn]
/*
	Description:
	************
	This SP is used to get records from CRM.dbo.eContactTran and CRM.dbo.eContactTranParticipant
	(批額資料 - 約見紀錄 - 約會/接觸)

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetContactTran_ByAgentCodeIn] '1000010317', 1, 20

	*/

	@pAgentCodeIn   AS VARCHAR(14),
	@pPageNum		AS INT,
	@pPageSize		AS INT
    
AS
BEGIN
    SET NOCOUNT ON;


	DECLARE 
	@sAgentCodeIn varchar(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		RefNo				VARCHAR(30),
		CategoryType		NVARCHAR(50),
		ContactTitle		NVARCHAR(100),
		StartDateTime		DATETIME2(7),
		EndDateTime			DATETIME2(7),
		ContactLocation		NVARCHAR(50),
		Remark				NVARCHAR(4000),
		RecordCount			INT

	)
	*/





	;WITH cteContactTranWithCatgCd AS (
	SELECT ct.RowID, value as CategoryCd
	FROM CRM.dbo.eContactTran ct
		CROSS APPLY STRING_SPLIT(wCategoryCd, ',')  
	INNER JOIN CRM.dbo.eContactTranParticipant ectp
		ON ectp.wContactTranRid = ct.RowID
		WHERE ectp.wAgentCodeIn = @sAgentCodeIn
	GROUP BY value,ct.RowID
	
	),
	cteContactTranwithCatgTitle AS (
	SELECT cct.RowID, ISNULL(lu.wTitle, '') AS wTitle FROM cteContactTranWithCatgCd cct
	LEFT JOIN CRM.dbo.mLookUp AS lu ON lu.wCode IN (cct.CategoryCd) AND lu.wType = 'CONTACT_CATEGORY' AND lu.wLangCd = 'zh-TW'
	)
	,
	cteContactTranwithCatgTitle2 AS (
		SELECT distinct
   cct.RowID,
   STUFF((SELECT ',' + cct1.wTitle 
          FROM cteContactTranwithCatgTitle cct1
          WHERE cct1.RowID = cct.RowID
          ORDER BY wTitle
          FOR XML PATH('')), 1, 1, '') CategoryType
FROM cteContactTranwithCatgTitle cct
GROUP BY cct.RowID, cct.wTitle

	)
	,cteContactTran AS (
		SELECT
		ct.RowID,
		ct.wRefNo AS RefNo,
		ISNULL(cct2.CategoryType, '') AS CategoryType,
		ISNULL(ct.wContactTypeName, '') AS ContactTitle,
		ct.wDateFrom AS StartDateTime,
		ct.wDateTo AS EndDateTime,
		ct.wLocation AS ContactLocation,
		ct.wRemark AS Remark,
		CASE ct.wContactStatus WHEN 'FINISHED' THEN N'已完成' WHEN 'INPROGRESS' THEN N'進行中' ELSE N'未開始' END AS BookingStatus
	FROM CRM.dbo.eContactTran ct
	INNER JOIN cteContactTranwithCatgTitle2 cct2
		ON cct2.RowID = ct.RowID
	WHERE
		ct.wContactStatus IN ('FINISHED', 'INPROGRESS', 'PENDING')
	),
	tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteContactTran
	)


	SELECT
		cct.RowID,
		cct.RefNo,
		cct.CategoryType,
		cct.ContactTitle,
		cct.StartDateTime,
		cct.EndDateTime,
		cct.ContactLocation,
		cct.Remark,
		cct.BookingStatus,
		cnt.RecordCount
	FROM cteContactTran cct, tCount cnt
	ORDER BY cct.RefNo, cct.StartDateTime DESC
	OFFSET (@sPageNum -1) *@sPageSize ROWS
		FETCH NEXT @sPageSize ROWS ONLY;



END
GO
