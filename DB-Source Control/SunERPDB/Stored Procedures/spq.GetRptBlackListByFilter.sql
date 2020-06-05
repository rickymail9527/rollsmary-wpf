SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptBlackListByFilter]
    (
	/*
	 	版面: 戶口-->黑名單管理->匯出報表 
		2020-02-19 OP#36299 FEATURE 黑名單管理優化
		2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
	*/
      @pBlackListName NVARCHAR(50),
      @pBlackListTransliterate NVARCHAR(50) ,
	  @pNationality VARCHAR(3),
      @pBeginBirthDate AS DATETIME,
      @pEndBirthDate AS DATETIME,
      @pIDTypeName NVARCHAR(30) ,
      @pIDNo VARCHAR(100) ,
	  @pBlackListType NVARCHAR(10),
	  @pProhibitBeginDate  DATETIME,
	  @pProhibitEndDate  DATETIME

	  /*
	  	EXEC spq.GetRptBlackListByFilter @pBlackListName=N'', -- nvarchar(50)
					@pBlackListTransliterate=N'', -- nvarchar(50)
					@pNationality='', -- varchar(3)
					@pBeginBirthDate= null, -- datetime
					@pEndBirthDate=null, -- datetime
					@pIDTypeName=N'', -- nvarchar(30)
					@pIDNo='', -- varchar(100)
					@pBlackListType=N'', -- nvarchar(10)
					@pProhibitBeginDate= null, -- datetime
					@pProhibitEndDate= null -- datetime
	  */
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
		--NULL處理
		SET @pBlackListName = ISNULL(@pBlackListName, '');
		SET @pBlackListTransliterate = ISNULL(@pBlackListTransliterate, '');
		SET @pNationality =  ISNULL(@pNationality, '');
		SET @pIDTypeName = ISNULL(@pIDTypeName, '');
		SET @pIDNo = ISNULL(@pIDNo, '');
		SET @pBlackListType = ISNULL(@pBlackListType, '');
			   
		;WITH tResult AS (
			SELECT bl.RowID, bl.CrtTimestamp, bl.BlackListName, bl.BlackListTransliterate, bl.Nationality, mct.wCName AS wCountryName,
					bl.BirthDate, bl.IDTypeName, bl.IDNo, bl.BlackListType, bl.BlackListCompNo,mc.wCName, bl.ProhibitEndDate, 
					bl.Remark, bl.RecStatus, bl.UpdBy, bl.UpdDT, u.wCName AS wUpdCName
                  FROM dbo.BlackList AS bl
                  LEFT OUTER JOIN RollsMary.dbo.mUsr AS u ON u.RowID = bl.UpdBy
				  LEFT JOIN  RollsMary.dbo.mCountry mct ON mct.wCountryCode = bl.Nationality
				  LEFT OUTER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = bl.BlackListCompNo
                  WHERE (@pBlackListName = ''  OR  bl.BlackListName LIKE '%' + @pBlackListName + '%')
                        AND (@pBlackListTransliterate = '' OR  bl.BlackListTransliterate LIKE '%' + @pBlackListTransliterate + '%')
						AND ( @pNationality = '' OR @pNationality = bl.Nationality)
                        AND ( @pIDTypeName = '' OR  bl.IDTypeName LIKE '%' + @pIDTypeName + '%')
                        AND ( @pIDNo = '' OR bl.IDNo LIKE '%' + @pIDNo + '%' )
						AND ( @pBlackListType = '' OR @pBlackListType = bl.BlackListType )
                        AND (( @pBeginBirthDate IS NULL OR bl.BirthDate >= @pBeginBirthDate)  AND ( @pEndBirthDate IS NULL OR bl.BirthDate <= @pEndBirthDate))
						AND ((@pProhibitBeginDate IS NULL OR bl.ProhibitEndDate >= @pProhibitBeginDate) AND (@pProhibitEndDate IS NULL OR bl.ProhibitEndDate <= @pProhibitEndDate))
		  ),
          tCount AS (
			SELECT   wRecordCount = COUNT(*)
			FROM  tResult
           )
          SELECT  tResult.*,
                    wRecordCount
            FROM    tResult,
                    tCount
            ORDER BY tResult.RowID;
    END;

GO
