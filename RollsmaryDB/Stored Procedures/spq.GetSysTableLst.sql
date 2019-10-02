SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetSysTableLst](
	@pCompNo        AS INT,
	@pType          AS VARCHAR(10),
	@pDesc          AS NVARCHAR(100),
	@pItemCode      AS VARCHAR(50),
	@pValue         AS NVARCHAR(3000),
	@pIsEditByUser  AS SMALLINT,
	@pSort			AS VARCHAR(20),
	@pPageNum		AS INT,
	@pPageSize		AS INT
)
AS
	SET NOCOUNT ON;
	SET @pCompNo = ISNULL(@pCompNo,-1);
	SET @pType = ISNULL(@pType,'');
	SET @pDesc = ISNULL(@pDesc,'');
	SET @pItemCode = ISNULL(@pItemCode,'');
	SET @pValue = ISNULL(@pValue,'');
	SET @pIsEditByUser = ISNULL(@pIsEditByUser,-1);
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
		--default sorting
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( SELECT TOP 1
                                wDefaultSort
                        FROM     mFunctionSort
                        WHERE    wFunctionCd = 'SYSTABLE_LST'
                        )
    END;
	IF @pPageSize <= 0
		SET @pPageSize = 0;
	WITH cteData
	AS (
		SELECT 
		t.RowID, t.wItemCode, t.wDesc, t.wValue, t.wType, t.wCompNo,t.wIsEditByUser,
		(case when t.wCompNo = 0 then N'集團' else  m.wCName end ) as CompName, t.wLocationGrp
		FROM
			mSysTable t 
		left join 
			mCompany m on t.wCompNo = m.wCompNo
		WHERE (@pCompNo=-1 OR t.wCompNo = @pCompNo ) AND
			  (@pType = '' OR t.wType = @pType) AND 
			  (@pDesc = '' OR t.wDesc LIKE '%'+@pDesc+'%') AND 
			  (@pItemCode = '' OR t.wItemCode LIKE '%'+@pItemCode+'%') AND 
			  (@pValue = '' OR t.wValue LIKE '%'+@pValue+'%') AND
			  (@pIsEditByUser=-1 OR t.wIsEditByUser=@pIsEditByUser)
	),cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount 
		FROM cteData cd
	)
	SELECT *
		FROM cteData cd
			    ,cteCnt cc
		ORDER BY  -- Sort More than one, First Sort = 1, Next Sort > 1   
			CASE WHEN CHARINDEX('|CompName_DESC|', @pSort) = 1
                 THEN CompName
            END DESC ,
            CASE WHEN CHARINDEX('|CompName|', @pSort) = 1
                 THEN CompName
            END,
			CASE WHEN CHARINDEX('|wType_DESC|', @pSort) = 1
                 THEN wType
            END DESC ,
            CASE WHEN CHARINDEX('|wType|', @pSort) = 1
                 THEN wType
            END,
			CASE WHEN CHARINDEX('|wItemCode_DESC|', @pSort) = 1
                 THEN wItemCode
            END DESC ,
            CASE WHEN CHARINDEX('|wItemCode|', @pSort) = 1
                 THEN wItemCode
            END,--More than one
			CASE WHEN CHARINDEX('|CompName_DESC|', @pSort) > 1
                 THEN CompName
            END DESC ,
            CASE WHEN CHARINDEX('|CompName|', @pSort) > 1
                 THEN CompName
            END,
			CASE WHEN CHARINDEX('|wType_DESC|', @pSort) > 1
                 THEN wType
            END DESC ,
            CASE WHEN CHARINDEX('|wType|', @pSort) > 1
                 THEN wType
            END,
			CASE WHEN CHARINDEX('|wItemCode_DESC|', @pSort) > 1
                 THEN wItemCode
            END DESC ,
            CASE WHEN CHARINDEX('|wItemCode|', @pSort) > 1
                 THEN wItemCode
            END
		OFFSET @pPageSize * (@pPageNum - 1) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;
RETURN 0
GO
