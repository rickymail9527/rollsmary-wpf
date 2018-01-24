
CREATE PROCEDURE [spq].[GetHotelRoom_Master]
    (
      @pHotelName NVARCHAR(100) ,
      @pRoomEName NVARCHAR(100) ,
      @pCode VARCHAR(30) ,
      @pName NVARCHAR(200) ,
      @pStatus CHAR(1) ,
      @pSort VARCHAR(200) ,
      @pLangCd VARCHAR(10) ,
      @pPageSize INT ,
      @pPageNum INT
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;						


        SET @pHotelName = ISNULL(@pHotelName, '');
        SET @pRoomEName = ISNULL(@pRoomEName, '');
        SET @pCode = ISNULL(@pCode, '');
        SET @pName = ISNULL(@pName, '');
        SET @pStatus = ISNULL(@pStatus, ' ');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = ISNULL(@pLangCd, 'en-gb');
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);
	
    -- Insert statements for procedure here
        WITH    tResult
                  AS ( SELECT   mhr.RowID ,
                                mh.wName AS wHotelName ,
                                mh.wEname AS wHotelEname ,
                                mhr.wHotelRid ,
                                mhr.wCode AS wRoomCode ,
                                mhr.wName ,
                                mhr.wEname ,
                                mhr.wJname ,
                                mhr.wThname ,
                                mhr.wKname ,
                                mhr.wRemarks ,
                                mhr.wSeqNo ,
                                mhr.wStatus ,
                                mhr.wCrtDt ,
                                mhr.wCrtBy ,
                                mhr.wUpdDt ,
                                mhr.wUpdBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                CASE WHEN @pLangCd = 'en-GB' THEN ( CASE WHEN LEN(mhr.wEname) > 0 THEN mhr.wEname
                                                                         ELSE mhr.wName
                                                                    END )
                                     WHEN @pLangCd = 'ja-JP' THEN ( CASE WHEN LEN(mhr.wJname) > 0 THEN mhr.wJname
                                                                         ELSE mhr.wName
                                                                    END )
                                     WHEN @pLangCd = 'ko-KR' THEN ( CASE WHEN LEN(mhr.wKname) > 0 THEN mhr.wKname
                                                                         ELSE mhr.wName
                                                                    END )
                                     WHEN @pLangCd = 'th-TH' THEN ( CASE WHEN LEN(mhr.wThname) > 0 THEN mhr.wThname
                                                                         ELSE mhr.wName
                                                                    END )
                                     ELSE mhr.wName
                                END AS wRoomName
                       FROM     dbo.mHotelRoom mhr
                                INNER JOIN mHotel mh ON mh.RowID = mhr.wHotelRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mhr.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mhr.wCrtBy
                       WHERE    ( @pHotelName = ''
                                  OR mh.wName LIKE '%' + @pHotelName + '%'
                                )
                                AND ( @pRoomEName = ''
                                      OR mhr.wEname LIKE '%' + @pRoomEName + '%'
                                    )
                                AND ( @pCode = ''
                                      OR @pCode = mhr.wCode
                                    )
                                AND ( @pName = ''
                                      OR @pName = mhr.wName
                                      OR @pName = mhr.wJname
                                      OR @pName = mhr.wKname
                                      OR @pName = mhr.wThname
                                    )
                                AND ( @pStatus = ' '
                                      OR @pStatus = mhr.wStatus
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt
                     END DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;

    END;