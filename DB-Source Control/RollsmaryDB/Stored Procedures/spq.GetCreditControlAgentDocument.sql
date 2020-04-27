SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentDocument]
(
	@pAgentCodeIn			VARCHAR(14),
	@pIncludeSubsidiary		CHAR(1) = 'N',
	@pStatus				CHAR(1) = '',
	@pSizeType varchar(1) = 'O',
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;
    
	/*
	DECLARE @rtn TABLE (	
		RowID				BIGINT NOT NULL,
		wCompNo				INT NOT NULL,
		wCageCodeIn			VARCHAR(14) NOT NULL,
		wRefTable			VARCHAR(50) NOT NULL,
		wRefRID				BIGINT NOT NULL,
		wFileDataStreamID	UNIQUEIDENTIFIER NOT NULL,
		wFileData			VARBINARY(MAX),
		wDocName			NVARCHAR(100),
		wDocExt				VARCHAR(5),
		wType				VARCHAR(20),
		wCategory			VARCHAR(20),
		wDesc				NVARCHAR(100),
		wStatus				CHAR(1) NOT NULL,
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2,
		wAgentCodeIn		VARCHAR(14),
		wAgentCode_Display	NVARCHAR(30),
		wUpdByCName			NVARCHAR(30),
		wGuid				VARCHAR(30),
		wSizeType			char(1),
		wRecordCount		INT
	)
	SELECT * FROM @rtn r RETURN
	--*/
    
    DECLARE @sNow AS DATETIME2
    SET @sNow = dbo.fnUTC8Now();
    
	DECLARE
    @sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)

	SELECT @sDbName = db_name();

	DECLARE @sAgentCodeIn TABLE (
    	wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
    )

	IF @pIncludeSubsidiary = 'Y' BEGIN
    	-- 直接授信用Only
		WITH cteDirectCredit AS (
			SELECT wAgentCodeIn, wAgentLevel FROM mAgent WHERE wIsDirectCreditAcc = 'Y'
		), cteDirectCreditLevel AS (
		    SELECT 
				al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			FROM 
				dbo.mAgentLevel al 
			INNER JOIN
				cteDirectCredit dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			GROUP BY 
				al.wAgentCodeIn
		)

		INSERT @sAgentCodeIn (wAgentCodeIn)
		SELECT
			dcal.wAgentCodeIn--, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		FROM
			cteDirectCreditLevel dcal
		INNER JOIN
			dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		WHERE
			al.wExpireYearMth = '' AND al.wLvlAgentCodeIn = @pAgentCodeIn
    END
    ELSE
    	INSERT INTO @sAgentCodeIn(wAgentCodeIn) SELECT @pAgentCodeIn

    SET @sSql ='
	DECLARE  @wLvlAgentCodeIn VARCHAR(14) = '''+ @pAgentCodeIn +''',
	         @wSizeType  varchar(1) =   '''+ @pSizeType +''',
			 @wRefTable varchar(20) =  ''mAgent'',
			 @wStatus varchar(1) = ''D'',
			 @offsetRow int = '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1),
			 @pageSize int =  '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+',
			 @empty varchar(1) = '''',
			 @wType1 varchar(20) = ''CC_DOC'',
			 @wType2 varchar(20) = ''ASSET'',
			 @wType3 varchar(20) = ''CONTRACT'',
			 @wType4 varchar(20) = ''RECORD'';
	IF '''+@pIncludeSubsidiary+''' = ''Y'' BEGIN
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
			    CAST( 0 AS VARBINARY(1)) as wFileData ,
			    doc.wDocName ,
			    doc.wDocExt ,
			    doc.wType ,
			    doc.wCategory ,
			    doc.wDesc ,
			    doc.wStatus ,
			    doc.wUpdBy ,
			    doc.wUpdDt ,
			    doc.wSysRemark, 
				a.wAgentCodeIn,a.wAgentCode_Display,
				wUpdByCName = s.wCName,
				doc.wGuid,
				doc.wSizeType
			FROM ' + @sDbName + '_Doc.dbo.eDocument doc
			INNER JOIN
				(SELECT wAgentCodeIn FROM mAgentLevel al WHERE al.wLvlAgentCodeIn = @wLvlAgentCodeIn AND al.wExpireYearMth = '''' GROUP BY wAgentCodeIn) as fil ON doc.wRefRID = fil.wAgentCodeIn
			LEFT JOIN
				mUsr s ON doc.wUpdBy = s.RowID
			LEFT JOIN
				mAgent a ON doc.wRefRID = a.RowID
			WHERE
				doc.wRefTable = @wRefTable
			AND
				doc.wType IN (@wType1,@wType2,@wType3,@wType4)
			AND doc.wStatus != @wStatus
			AND (doc.wSizeType = @wSizeType OR doc.wGuid is null OR doc.wGuid = @empty)
		),tResult AS (
		SELECT ROW_NUMBER() OVER (ORDER BY RowID ASC) AS wRowNum
			,cteView.*
			FROM cteView
		), tCount AS (
			SELECT COUNT(*) AS wRecordCount FROM tResult
		)
		SELECT *
		FROM tResult,tCount
		ORDER BY
			wUpdDt DESC
		OFFSET @offsetRow ROWS 
		FETCH NEXT @pageSize ROWS ONLY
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
			    CAST( 0 AS VARBINARY(1)) as wFileData ,
			    doc.wDocName ,
			    doc.wDocExt ,
			    doc.wType ,
			    doc.wCategory ,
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
			FROM ' + @sDbName + '_Doc.dbo.eDocument doc
			LEFT JOIN
    			mUsr s ON doc.wUpdBy = s.RowID
			LEFT JOIN
    			mAgent a ON doc.wRefRID = a.RowID
			WHERE
				doc.wRefRID = @wLvlAgentCodeIn
			AND
    			doc.wRefTable = @wRefTable
			AND
    			doc.wType IN (@wType1,@wType2,@wType3,@wType4)
			AND doc.wStatus != @wStatus
			AND (doc.wSizeType = @wSizeType OR doc.wGuid is null OR doc.wGuid =@empty )
		),tResult AS (
		SELECT ROW_NUMBER() OVER (ORDER BY RowID ASC) AS wRowNum
			,cteView.*
			FROM cteView
		), tCount AS (
			SELECT COUNT(*) AS wRecordCount FROM tResult
		)
		SELECT *
		FROM tResult,tCount
		ORDER BY
    		wUpdDt DESC
		OFFSET @offsetRow ROWS 
		FETCH NEXT @pageSize ROWS ONLY
	END'

			--AND
			--(doc.wStatus = '''+@pStatus+''' OR '''+ ISNULL(@pStatus,'') +'''= '''')

	EXECUTE(@sSql)

 --IF @pIncludeSubsidiary = 'Y' BEGIN
 --   SELECT 
 --   	doc.*, 
	--	a.wAgentCodeIn,a.wAgentCode_Display,
 --       wUpdByCName = s.wCName
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc	
	--INNER JOIN
 --   	(SELECT wAgentCodeIn FROM mAgentLevel al WHERE al.wLvlAgentCodeIn = @pAgentCodeIn AND al.wExpireYearMth = '' GROUP BY wAgentCodeIn) AS fil ON doc.wRefRID = fil.wAgentCodeIn
 --   LEFT JOIN
 --   	mUsr s ON doc.wUpdBy = s.RowID
	--LEFT JOIN
 --   	mAgent a ON doc.wRefRID = a.RowID
 --   WHERE
 --   	doc.wRefTable = 'mAgent'
 --   AND
 --   	doc.wType IN ('DOC','ASSET')
 --   AND
 --   	(doc.wStatus = @pStatus OR ISNULL(@pStatus,CHAR(0)) = CHAR(0))
 --   ORDER BY
 --   	doc.wUpdDt DESC
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--FETCH NEXT @pPageSize ROWS ONLY
	--END
	--ELSE BEGIN
	--	SELECT 
 --   	doc.*, 
	--	a.wAgentCodeIn,a.wAgentCode_Display,
 --       wUpdByCName = s.wCName
	--	FROM 
	--		RollsMary_Doc.dbo.eDocument doc	
	--	INNER JOIN
	--		@sAgentCodeIn fil ON doc.wRefRID = fil.wAgentCodeIn
	--	LEFT JOIN
	--		mUsr s ON doc.wUpdBy = s.RowID
	--	LEFT JOIN
	--		mAgent a ON doc.wRefRID = a.RowID
	--	WHERE
	--		doc.wRefRID = @pAgentCodeIn
	--	AND
	--		doc.wRefTable = 'mAgent'
	--	AND
	--		doc.wType IN ('DOC','ASSET')
	--	AND
	--		(doc.wStatus = @pStatus OR ISNULL(@pStatus,CHAR(0)) = CHAR(0))
	--	ORDER BY
	--		doc.wUpdDt DESC
	--	OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--	FETCH NEXT @pPageSize ROWS ONLY
	--END
END


GO
