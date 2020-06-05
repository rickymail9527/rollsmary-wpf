SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentDocument]
(
	--EXEC [spq].[GetCreditControlAgentDocument] '1000010180','Y','','O' , 1 , 20
	@pAgentCodeIn			VARCHAR(14),
	@pIncludeSubsidiary		CHAR(1) = 'Y',
	@pStatus				CHAR(1) = '',
	@pSizeType VARCHAR(1) = 'O',
	@pPageNum INT,
	@pPageSize INT
   
)
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	@sIncludeSubsidiary	CHAR(1) = @pIncludeSubsidiary,
	@sStatus CHAR(1) = @pStatus,
	@sSizeType CHAR(1) = @pSizeType,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	

	--DECLARE @rtn TABLE (	
	--	RowID				BIGINT NOT NULL,
	--	CompNo				INT NOT NULL,
	--	CageCodeIn			VARCHAR(14) NOT NULL,
	--	RefRID				BIGINT NOT NULL,
	--	FileDataStreamID	UNIQUEIDENTIFIER NOT NULL,
	--	-- FileData			VARBINARY(MAX), -- removed on 14/10/2019
	--	DocName			NVARCHAR(100), --附件
	--	DocExt				VARCHAR(5),
	--	Type				VARCHAR(20), --種類
	--	Category			VARCHAR(20),
	--	Des				NVARCHAR(100), -- 備註
	--	Status				NVARCHAR(10) NOT NULL, --狀態
	--	UpdBy				BIGINT,
	--	UpdDt				DATE, --日期
	--	SysRemark       nvarchar(200),
	--	AgentCodeIn		VARCHAR(14),
	--	AgentCode_Display	NVARCHAR(30),
	--	UpdByCName			NVARCHAR(30),
	--	Guid				VARCHAR(30),
	--	SizeType			char(1),
	--	RecordCount		INT
	--)
	--SELECT * FROM @rtn r RETURN

    DECLARE @tAgentCodeIn TABLE (
    	wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
    )

	IF @sIncludeSubsidiary = 'Y' BEGIN
    	-- 直接授信用Only
		WITH cteDirectCredit AS (
			SELECT wAgentCodeIn, wAgentLevel FROM RollsMary.dbo.mAgent WHERE wIsDirectCreditAcc = 'Y'
		), cteDirectCreditLevel AS (
		    SELECT 
				al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			FROM 
				RollsMary.dbo.mAgentLevel al 
			INNER JOIN
				cteDirectCredit dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			GROUP BY 
				al.wAgentCodeIn
		)

		INSERT @tAgentCodeIn (wAgentCodeIn)
		SELECT
			dcal.wAgentCodeIn--, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		FROM
			cteDirectCreditLevel dcal
		INNER JOIN
			RollsMary.dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		WHERE
			al.wExpireYearMth = '' AND al.wLvlAgentCodeIn = @sAgentCodeIn
    END
    ELSE
    	INSERT INTO @tAgentCodeIn(wAgentCodeIn) SELECT @sAgentCodeIn
			
			
	IF @sIncludeSubsidiary = 'Y' BEGIN
        ;WITH cteView 
		AS
		(
			SELECT 
    			doc.RowID ,
			    doc.wCompNo ,
			    doc.wCageCodeIn ,
			    doc.wRefTable ,
			    doc.wRefRID ,
			    doc.wFileDataStreamID ,
			    -- doc.wFileData , -- removed on 14/10/2019
			    doc.wDocName ,
			    doc.wDocExt ,
			    doc.wType ,
			    i.Title ,
			    doc.wDesc ,
			    doc.wStatus ,
			    doc.wUpdBy ,
			    doc.wUpdDt ,
			    doc.wSysRemark, 
				a.wAgentCodeIn,a.wAgentCode_Display,
				wUpdByCName = s.wCName,
				doc.wGuid,
				doc.wSizeType
			FROM RollsMary_Doc.dbo.eDocument doc
			INNER JOIN 
				dbo.LookUpItem i ON i.RecCode = doc.wType
			INNER JOIN
				(SELECT wAgentCodeIn FROM RollsMary.dbo.mAgentLevel al WHERE al.wLvlAgentCodeIn = @sAgentCodeIn AND al.wExpireYearMth = '' GROUP BY wAgentCodeIn) as fil ON doc.wRefRID = fil.wAgentCodeIn
			LEFT JOIN
				RollsMary.dbo.mUsr s ON doc.wUpdBy = s.RowID
			LEFT JOIN
				RollsMary.dbo.mAgent a ON doc.wRefRID = a.RowID
			WHERE
				i.RecType = 'CREDIT_DOC_TYPE'
			AND
			(
					(doc.wRefTable = 'mAgent' AND doc.wType IN ('CC_DOC', 'ASSET', 'CONTRACT', 'RECORD'))
				OR
					(doc.wRefTable = 'eAgentMD' AND doc.wType IN ('MD_CHEQUE','MD_CHEQUE_DOC','MD_CONTRACT','MD_PROMISSORY', 'MD_PROMISSORY_DOC'))
			)
			AND doc.wStatus != 'D'
			AND (@sStatus = '' OR doc.wStatus = @sStatus)
			AND (doc.wSizeType = @sSizeType OR doc.wGuid is null OR doc.wGuid = '')
		),tResult AS (
		SELECT ROW_NUMBER() OVER (ORDER BY RowID ASC) AS wRowNum
			,cteView.*
			FROM cteView
		), tCount AS (
			SELECT COUNT(*) AS wRecordCount FROM tResult
		)
		SELECT tResult.RowID,
			   wCompNo AS CompNo,
			   wCageCodeIn AS CageCodeIn ,
			   wRefRID AS RefRID,
			   wFileDataStreamID AS FileDataStreamID,
			   -- wFileData AS FileData, -- removed on 14/10/2019
			   ISNULL(wDocName, '''') AS DocName,
			   ISNULL(wDocExt, '''') AS DocExt,
			   wType AS Type ,
			   Title AS Category,
			   wDesc AS Des,
			   CASE WHEN wStatus = 'A' THEN N'有效' ELSE N'無效' END AS Status,
			   wUpdBy AS UpdBy,
			   CAST(wUpdDt AS DATE) AS UpdDt ,
			   wSysRemark AS SysRemark,
			   ISNULL(wUpdByCName, '''') AS UpdByCName,
			   ISNULL(wGuid, '''') AS Guid,
			   wAgentCodeIn AS AgentCodeIn,
			   wSizeType AS SizeType,
			   wRecordCount AS RecordCount
		FROM tResult,tCount
		ORDER BY
			wUpdDt DESC
		OFFSET @sPageSize * (@sPageNum - 1) ROWS

		FETCH NEXT @sPageSize ROWS ONLY
		
	END
    ELSE BEGIN
		;WITH cteView 
		AS
		(
    		SELECT 
    			doc.RowID ,
			    doc.wCompNo ,
			    doc.wCageCodeIn ,
			    doc.wRefTable ,
			    doc.wRefRID ,
			    doc.wFileDataStreamID ,
			    -- doc.wFileData  , -- removed on 14/10/2019
			    doc.wDocName ,
			    doc.wDocExt ,
			    doc.wType ,
			    i.Title ,
			    doc.wDesc ,
			    doc.wStatus ,
			    doc.wUpdBy ,
			    doc.wUpdDt ,
			    doc.wSysRemark, 
				a.wAgentCodeIn,
				a.wAgentCode_Display,
				wUpdByCName = s.wCName,
				doc.wGuid,
				doc.wSizeType
			FROM RollsMary_Doc.dbo.eDocument doc
			INNER JOIN 
				dbo.LookUpItem i ON i.RecCode = doc.wType
			LEFT JOIN
    			RollsMary.dbo.mUsr s ON doc.wUpdBy = s.RowID
			LEFT JOIN
    			RollsMary.dbo.mAgent a ON doc.wRefRID = a.RowID
			WHERE
				i.RecType = 'CREDIT_DOC_TYPE'
			AND
				doc.wRefRID = @sAgentCodeIn
			AND
    			(
					(doc.wRefTable = 'mAgent' AND doc.wType IN ('CC_DOC', 'ASSET', 'CONTRACT', 'RECORD'))
				OR
					(doc.wRefTable = 'eAgentMD' AND doc.wType IN ('MD_CHEQUE','MD_CHEQUE_DOC','MD_CONTRACT','MD_PROMISSORY', 'MD_PROMISSORY_DOC'))
				)
			AND doc.wStatus != 'D'
			AND (@sStatus = '' OR doc.wStatus = @sStatus)
			AND (doc.wSizeType = @sSizeType OR doc.wGuid is null OR doc.wGuid = '' )
		),tResult AS (
		SELECT ROW_NUMBER() OVER (ORDER BY RowID ASC) AS wRowNum
			,cteView.*
			FROM cteView
		), tCount AS (
			SELECT COUNT(*) AS wRecordCount FROM tResult
		)
		SELECT tResult.RowID,
			   wCompNo AS CompNo,
			   wCageCodeIn AS CageCodeIn ,
			   wRefTable AS RefTable,
			   wRefRID AS RefRID,
			   wFileDataStreamID AS FileDataStreamID,
			   -- wFileData AS FileData, -- removed on 14/10/2019
			   ISNULL(wDocName, '''') AS DocName,
			   ISNULL(wDocExt, '''') AS DocExt,
			   wType AS Type ,
			   Title AS Category,
			   wDesc AS Des,
			   CASE WHEN wStatus = 'A' THEN N'有效' ELSE N'無效' END AS Status,
			   wUpdBy AS UpdBy,
			   CAST(wUpdDt AS DATE) AS UpdDt ,
			   wSysRemark AS SysRemark,
			   ISNULL(wUpdByCName, '''') AS UpdByCName,
			   ISNULL(wGuid, '''') AS Guid,
			   wAgentCodeIn AS AgentCodeIn,
			   wSizeType AS SizeType,
			   wRecordCount AS RecordCount
		FROM tResult,tCount
		ORDER BY
    		wUpdDt DESC
		OFFSET @sPageSize * (@sPageNum - 1) ROWS

		FETCH NEXT @sPageSize ROWS ONLY
		
	END

END


GO
