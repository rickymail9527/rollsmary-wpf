SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBlackListList]
    (
	/*
	 	版面: 戶口-->黑名單管理  OP#33185 
		2019-09-03 17:58:30  名稱,譯音,證件類別,證件號碼查詢時改爲Like & 整理SP  Format ***s***
		2020-02-18 OP#36299 FEATURE 黑名單管理優化
		2020-03-09 OP#37134 加@pRecStatus 狀態過濾
		2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
		2020-07-07_15:11:38 查出生日期至某天時， 生日NULL的也要Show出來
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
	  @pProhibitEndDate  DATETIME,
	  @pRecStatus VARCHAR(1),  
      @pPageSize INT = 999,
      @pPageNum INT = 1

	  /*
	  	EXEC spq.GetBlackListList @pBlackListName=N'', -- nvarchar(50)
					@pBlackListTransliterate=N'', -- nvarchar(50)
					@pNationality='', -- varchar(3)
					@pBeginBirthDate= null, -- datetime
					@pEndBirthDate=null, -- datetime
					@pIDTypeName=N'', -- nvarchar(30)
					@pIDNo=N'', -- varchar(100)
					@pBlackListType=N'', -- nvarchar(10)
					@pProhibitBeginDate= null, -- datetime
					@pProhibitEndDate= null, -- datetime
					@pRecStatus = '',
					@pPageSize=10, -- int
					@pPageNum=1 -- int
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
			SELECT bl.RowID, bl.CrtTimestamp, bl.BlackListName, bl.BlackListTransliterate, bl.Nationality, 
					bl.BirthDate, bl.IDTypeName, bl.IDNo, bl.BlackListType, bl.BlackListCompNo,mc.wCName, bl.ProhibitEndDate, 
					bl.Remark, bl.RecStatus, bl.UpdBy, bl.UpdDT, u.wCName AS wUpdCName
                  FROM dbo.BlackList AS bl
				  --<!----OP#40521 [黑名單] 黑名單優化-->
				  --LEFT OUTER JOIN RollsMary.dbo.mUsr AS u ON u.RowID = bl.UpdBy
				  --LEFT OUTER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = bl.BlackListCompNo
				  LEFT JOIN RollsMary.dbo.mUsr AS u ON u.RowID = bl.UpdBy
				  LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = bl.BlackListCompNo
                  WHERE (@pBlackListName = ''  OR  bl.BlackListName LIKE '%' + @pBlackListName + '%')
                        AND (@pBlackListTransliterate = '' OR  bl.BlackListTransliterate LIKE '%' + @pBlackListTransliterate + '%')
						AND ( @pNationality = '' OR @pNationality = bl.Nationality)
                        AND ( @pIDTypeName = '' OR  bl.IDTypeName LIKE '%' + @pIDTypeName + '%')
                        AND ( @pIDNo = '' OR bl.IDNo LIKE '%' + @pIDNo + '%' )
						AND ( @pBlackListType = '' OR @pBlackListType = bl.BlackListType )
						--2020-07-07_15:11:38 查出生日期至某天時， 生日NULL的也要Show出來
                        AND (( @pBeginBirthDate IS NULL OR bl.BirthDate >= @pBeginBirthDate)  AND ( @pEndBirthDate IS NULL OR bl.BirthDate IS NULL OR bl.BirthDate <= @pEndBirthDate))
						AND ((@pProhibitBeginDate IS NULL OR bl.ProhibitEndDate >= @pProhibitBeginDate) AND (@pProhibitEndDate IS NULL OR bl.ProhibitEndDate <= @pProhibitEndDate))
						AND (ISNULL(@pRecStatus,'') = '' OR bl.RecStatus = @pRecStatus) 
		  ),
          tCount AS (
			SELECT   wRecordCount = COUNT(*)
			FROM  tResult
           )
          SELECT  tResult.*,
                    wRecordCount
            FROM    tResult,
                    tCount
            ORDER BY tResult.RowID
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		   FETCH NEXT @pPageSize ROWS ONLY;
    END;

GO
