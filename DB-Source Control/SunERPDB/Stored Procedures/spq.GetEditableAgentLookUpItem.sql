SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEditableAgentLookUpItem]
(
	@pRecTypes		VARCHAR(1000), 
	@pAgentCodeIn	VARCHAR(14),
	@pTitleKeywords NVARCHAR(50), 
	@pRecStatus	CHAR(1), 
	@pSort			AS VARCHAR(20),
	@pPageNum		AS INT = 1,
	@pPageSize		AS INT = 15
)
AS
BEGIN
	DECLARE @sRecTypes VARCHAR(1000) = ISNULL(@pRecTypes, '')
	DECLARE @sRecTypeTable TABLE (
		RecType VARCHAR(30) NOT NULL
	)
	INSERT INTO
		@sRecTypeTable
	SELECT item FROM dbo.fnSplit(@sRecTypes,'|') WHERE item <> ''

	DECLARE @sAgentCodeIn VARCHAR(14) = ISNULL(@pAgentCodeIn, '')
	DECLARE @sTitleKeywords NVARCHAR(1000) = ISNULL(@pTitleKeywords, '')
	IF @sTitleKeywords <> ''
		SET @sTitleKeywords = '%' + @sTitleKeywords + '%'

	DECLARE @sRecStatus CHAR(1) = ISNULL(@pRecStatus, '')
	--default sorting
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( SELECT TOP 1
                                wDefaultSort
                        FROM     [RollsMary].[dbo].[mFunctionSort]
                        WHERE    wFunctionCd = 'SUNERP_EDITABLE_LOOKUP_ITEM_LST'
                        )
    END;
	DECLARE @sPageSize INT = ISNULL(@pPageSize, 0);
	DECLARE @sPageNum INT = ISNULL(@pPageNum, 1);
	WITH cteData
	AS (
		SELECT 
			lui.RowID,
			lui.RecType,
			lui.RecCode,
			ISNULL(ma.wAgentCode_Old, '') AS AgentCode_Old,
			lui.SeqNo,
			lui.Title,
			lui.RecDesc,
			lui.RecStatus,
			lui.UpdBy,
			ISNULL(u.wCName, '') AS UpdByName,
			lui.UpdDT,
			lui.UserLineGrp,
			lui.ParentCode,
			lui.CanEdit,
			lui.CanSelect
		FROM 
			dbo.LookUpItem lui
		INNER JOIN 
			@sRecTypeTable recTypes
		ON
			lui.RecType = recTypes.RecType
		LEFT JOIN
			RollsMary.dbo.mAgent ma
		ON
			lui.RecCode = ma.wAgentCodeIn
		LEFT JOIN
			RollsMary.dbo.mUsr u
		ON
			lui.UpdBy = u.RowID
		WHERE
			(@sRecTypes = '' OR recTypes.RecType IS NOT NULL)
		AND 
			lui.CanEdit = 'Y'
		AND
			(@sAgentCodeIn = '' OR lui.RecCode = @sAgentCodeIn)
		AND
			(@sTitleKeywords = '' OR lui.Title LIKE @sTitleKeywords)
		AND
			(@sRecStatus = '' OR lui.RecStatus = @sRecStatus)
	),cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount 
		FROM cteData cd
	)
	SELECT *
		FROM cteData cd
			,cteCnt cc
	ORDER BY  -- Sort More than one, First Sort = 1, Next Sort > 1   
			CASE WHEN CHARINDEX('|RecType_DESC|', @pSort) = 1
                 THEN RecType
            END DESC ,
            CASE WHEN CHARINDEX('|RecType|', @pSort) = 1
                 THEN RecType
            END,
			CASE WHEN CHARINDEX('|RecCode_DESC|', @pSort) = 1
                 THEN RecCode
            END DESC ,
            CASE WHEN CHARINDEX('|RecCode|', @pSort) = 1
                 THEN RecCode
            END,
			CASE WHEN CHARINDEX('|AgentCode_Old_DESC|', @pSort) = 1
                 THEN AgentCode_Old
            END DESC ,
            CASE WHEN CHARINDEX('|AgentCode_Old|', @pSort) = 1
                 THEN AgentCode_Old
            END,
			CASE WHEN CHARINDEX('|SeqNo_DESC|', @pSort) = 1
                 THEN SeqNo
            END DESC ,
            CASE WHEN CHARINDEX('|SeqNo|', @pSort) = 1
                 THEN SeqNo
            END,
			CASE WHEN CHARINDEX('|Title_DESC|', @pSort) = 1
                 THEN Title
            END DESC ,
            CASE WHEN CHARINDEX('|Title|', @pSort) = 1
                 THEN Title
            END,
			CASE WHEN CHARINDEX('|RecDesc_DESC|', @pSort) = 1
                 THEN RecDesc
            END DESC ,
            CASE WHEN CHARINDEX('|RecDesc|', @pSort) = 1
                 THEN RecDesc
            END,
			CASE WHEN CHARINDEX('|RecStatus_DESC|', @pSort) = 1
                 THEN RecStatus
            END DESC ,
            CASE WHEN CHARINDEX('|RecStatus|', @pSort) = 1
                 THEN RecStatus
            END,
			CASE WHEN CHARINDEX('|UpdByName_DESC|', @pSort) = 1
                 THEN UpdByName
            END DESC ,
            CASE WHEN CHARINDEX('|UpdByName|', @pSort) = 1
                 THEN UpdByName
			END,
			CASE WHEN CHARINDEX('|UpdDT_DESC|', @pSort) = 1
                 THEN UpdDT
            END DESC ,
            CASE WHEN CHARINDEX('|UpdDT|', @pSort) = 1
                 THEN UpdDT
            END,--More than one
			CASE WHEN CHARINDEX('|RecType_DESC|', @pSort) > 1
                 THEN RecType
            END DESC ,
            CASE WHEN CHARINDEX('|RecType|', @pSort) > 1
                 THEN RecType
            END,
			CASE WHEN CHARINDEX('|RecCode_DESC|', @pSort) > 1
                 THEN RecCode
            END DESC ,
            CASE WHEN CHARINDEX('|RecCode|', @pSort) > 1
                 THEN RecCode
            END,
			CASE WHEN CHARINDEX('|AgentCode_Old_DESC|', @pSort) > 1
                 THEN AgentCode_Old
            END DESC ,
            CASE WHEN CHARINDEX('|AgentCode_Old|', @pSort) > 1
                 THEN AgentCode_Old
            END,
			CASE WHEN CHARINDEX('|SeqNo_DESC|', @pSort) > 1
                 THEN SeqNo
            END DESC ,
            CASE WHEN CHARINDEX('|SeqNo|', @pSort) > 1
                 THEN SeqNo
            END,
			CASE WHEN CHARINDEX('|Title_DESC|', @pSort) > 1
                 THEN Title
            END DESC ,
            CASE WHEN CHARINDEX('|Title|', @pSort) > 1
                 THEN Title
            END,
			CASE WHEN CHARINDEX('|RecDesc_DESC|', @pSort) > 1
                 THEN RecDesc
            END DESC ,
            CASE WHEN CHARINDEX('|RecDesc|', @pSort) > 1
                 THEN RecDesc
            END,
			CASE WHEN CHARINDEX('|RecStatus_DESC|', @pSort) > 1
                 THEN RecStatus
            END DESC ,
            CASE WHEN CHARINDEX('|RecStatus|', @pSort) > 1
                 THEN RecStatus
            END,
			CASE WHEN CHARINDEX('|UpdByName_DESC|', @pSort) > 1
                 THEN UpdByName
            END DESC ,
            CASE WHEN CHARINDEX('|UpdByName|', @pSort) > 1
                 THEN UpdByName
			END,
			CASE WHEN CHARINDEX('|UpdDT_DESC|', @pSort) > 1
                 THEN UpdDT
            END DESC ,
            CASE WHEN CHARINDEX('|UpdDT|', @pSort) > 1
                 THEN UpdDT
            END
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
