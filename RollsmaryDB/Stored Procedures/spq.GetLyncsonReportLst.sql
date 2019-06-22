SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetLyncsonReportLst]
(
    
	@pType VARCHAR(100) ,
	@pCity VARCHAR(100) ,
	@pLyncsonRID BIGINT,
	@pProvince VARCHAR(100) ,
	@pPersonID VARCHAR(100) ,
	@pName VARCHAR(100) ,
	@pAgentCodeIn VARCHAR(100) ,
	@pStatus VARCHAR(100) ,
	@pSort VARCHAR(200) ,
    @pPageSize INT ,
    @pPageNum INT ,
    @pLangCd VARCHAR(10)
)
AS
    BEGIN
        SET NOCOUNT ON;

		IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
          
        SET @pType = ISNULL(@pType, '');
        SET @pCity = ISNULL(@pCity, '');
		SET @pLyncsonRID = ISNULL(@pLyncsonRID, 0);		
        SET @pProvince = ISNULL(@pProvince, '');
        SET @pPersonID = ISNULL(@pPersonID, '');		
		SET @pName = ISNULL(@pName, '');		
        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
        SET @pStatus = ISNULL(@pStatus, '');
        SET @pSort = IIF(NULLIF(@pSort, '') IS NULL, '||', @pSort);
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 100);
        SET @pPageNum = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);

		WITH tResult 
		AS (
			SELECT lr.[RowID]
				  ,lr.[wDocumentRID]
				  ,lr.[wLyncsonRID]
				  ,lr.[wType]
				  ,lr.[wCity]
				  ,lr.[wProvince]
				  ,lr.[wPersonID]
				  ,lr.[wName]
				  ,lr.[wAgentCodeIn]
				  ,lr.[wEstReadyDate]
				  ,lr.[wStatus]
				  ,lr.[wCrtDt]
				  ,lr.[wCrtBy]
				  ,lr.[wUpdDt]
				  ,lr.[wUpdBy]
				  ,Agent.[wAgentCode_Display] ,
					CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
							ELSE usr.wCName
					END AS wUpdByCName ,
                                  
					CASE WHEN @pLangCd = 'en-gb' THEN Agent.wEName
							ELSE Agent.wCName
					END AS wAgentCodeByName 
			  FROM [dbo].[eLyncsonReport] lr
			   LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = lr.wUpdBy
			   LEFT JOIN [RollsMary].[dbo].[mAgent] Agent ON Agent.wAgentCodeIn = lr.wAgentCodeIn
			WHERE 
	
			(lr.[wType] = @pType OR @pType = '' )
			AND (lr.[wLyncsonRID] = @pLyncsonRID OR @pLyncsonRID = 0 )
			AND (lr.[wCity] = @pCity OR @pCity = '' )
			AND (lr.[wProvince] = @pProvince OR @pProvince = '' )
			AND (lr.[wPersonID] = @pPersonID OR @pPersonID = '' )
			AND (lr.[wName] = @pName OR @pName = '' )
			AND (lr.[wAgentCodeIn] = @pAgentCodeIn OR @pAgentCodeIn = '' )
			AND (lr.[wStatus] = @pStatus OR @pStatus = '' )
		)
		,
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )

		  SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
		WHERE
			RowID IN (
            SELECT TOP (@pPageSize) RowID FROM
            (
                SELECT TOP (@pPageSize * @pPageNum) wSortRid = ROW_NUMBER() OVER(ORDER BY wCrtDt DESC), RowID FROM tResult
            ) AS tmp WHERE wSortRid > @pPageSize * (@pPageNum - 1)
        )
		ORDER BY wCrtDt DESC OPTION	(RECOMPILE);

		--AND 
    END;



GO
