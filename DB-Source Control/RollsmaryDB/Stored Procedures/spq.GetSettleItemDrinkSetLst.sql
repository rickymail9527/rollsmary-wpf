SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetSettleItemDrinkSetLst]
    (
      @pCompNo INT ,
      @pAgentCodeIn VARCHAR(14) ,
      @pCurrCode VARCHAR(3) ,
      @pLineGrp NVARCHAR(10) , --2017-05-15 R#30577 加上wLineGrp處理
      @pIsDefault VARCHAR(1) = 'N' ,
      @pPageNum AS INT = 1 ,
      @pPageSize AS INT = 20

	/*
		版面: 股東組食津設定表
	*/
	/*
		exec [spq].[GetSettleItemDrinkSetLst] 0, '', '', '','Y', 1, 1000
	*/
	)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	--For dbml
		/*
        DECLARE @sRtn TABLE
            (
             RowID BIGINT ,
              wCompNo INT ,
              wCompCName NVARCHAR(30) ,
              wLocation VARCHAR(50) ,
              wCurrCode VARCHAR(3) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Display NVARCHAR(30) ,
              wShareGrp NVARCHAR(20) ,
              wRefRowID_C BIGINT ,
              wDefaultCommRate_C NUMERIC(18, 4) ,
              wDefaultPoint_C NUMERIC(18, 4) ,
              wRefRowID_S BIGINT ,
              wDefaultCommRate_S NUMERIC(18, 4) ,
              wDefaultPoint_S NUMERIC(18, 4) ,
              wRefRowID_I BIGINT ,
              wDefaultCommRate_I NUMERIC(18, 4) ,
              wDefaultPoint_I NUMERIC(18, 4) ,
              wRefRowID_CI BIGINT ,
              wDefaultCommRate_CI NUMERIC(18, 4) ,
              wDefaultPoint_CI NUMERIC(18, 4) ,
              wRefRowID_MI BIGINT ,
              wDefaultCommRate_MI NUMERIC(18, 4) ,
              wDefaultPoint_MI NUMERIC(18, 4) ,
              wStatus CHAR(1) ,
              wIsDivestment CHAR(1) ,
              wUpdBy BIGINT ,
              wUpdByCName NVARCHAR(30) ,
              wUpdDt DATETIME ,
              wRecordCount INT
            );
        SELECT  *
        FROM    @sRtn;

        RETURN;
		
		*/

        CREATE TABLE #rtnList
            (
              RowID BIGINT ,
              wCompNo INT ,
              wCompCName NVARCHAR(30) ,
              wLocation VARCHAR(50) ,
              wCurrCode VARCHAR(3) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Display NVARCHAR(30) ,
              wShareGrp NVARCHAR(20) ,
              wRefRowID_C BIGINT ,
              wDefaultCommRate_C NUMERIC(18, 4) ,
              wDefaultPoint_C NUMERIC(18, 4) ,
              wRefRowID_S BIGINT ,
              wDefaultCommRate_S NUMERIC(18, 4) ,
              wDefaultPoint_S NUMERIC(18, 4) ,
              wRefRowID_I BIGINT ,
              wDefaultCommRate_I NUMERIC(18, 4) ,
              wDefaultPoint_I NUMERIC(18, 4) ,
              wRefRowID_CI BIGINT ,
              wDefaultCommRate_CI NUMERIC(18, 4) ,
              wDefaultPoint_CI NUMERIC(18, 4) ,
              wRefRowID_MI BIGINT ,
              wDefaultCommRate_MI NUMERIC(18, 4) ,
              wDefaultPoint_MI NUMERIC(18, 4) ,
              wStatus CHAR(1) ,
              wIsDivestment CHAR(1) ,
              wUpdBy BIGINT ,
              wUpdByCName NVARCHAR(30) ,
              wUpdDt DATETIME ,
              wRecordCount INT
            );
        IF @pIsDefault = 'Y'
            BEGIN		    
		
                WITH    cteAllSettleItemSys_DrinkSet
                          AS ( SELECT   s.wCompNo ,
                                        s.wCurrCode ,
                                        s.wAgentCodeIn ,
                                        s.wShareGrp ,			
								-- 現金
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'C' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_C ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'C' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_C ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'C' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_C ,
								-- 股東
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'S' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_S ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'S' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_S ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'S' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_S ,
								-- IOU
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'I' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_I ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'I' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_I ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'I' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_I ,
								-- 公司IOU
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'CI' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_CI ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'CI' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_CI ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'CI' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_CI ,
								-- 月息
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'MI' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_MI ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'MI' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_MI ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'MI' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_MI ,
                                        MAX(s.wStatus) AS wStatus ,
                                        MAX(s.wIsDivestment) AS wIsDivestment ,
                                        MAX(s.wCrtDt) AS wCrtDt ,
                                        MAX(s.wUpdBy) AS wUpdBy ,
                                        MAX(s.wUpdDt) AS wUpdDt ,
                                        MAX(s.wTerminationDate) AS wTerminationDate
                               FROM     eSettleItemDrinkSet s
                               WHERE    s.wStatus = 'O'
                                        AND s.wCompNo = 0
                                        AND s.wAgentCodeIn = ''
                                        AND s.wCurrCode = ''
                               GROUP BY s.wCompNo ,
                                        s.wCurrCode ,
                                        s.wAgentCodeIn ,
                                        s.wShareGrp
                             )
                    INSERT  INTO #rtnList
                            ( RowID ,
                              wCompNo ,
                              wCompCName ,
                              wLocation ,
                              wCurrCode ,
                              wAgentCodeIn ,
                              wAgentCode_Display ,
                              wShareGrp ,
                              wRefRowID_C ,
                              wDefaultCommRate_C ,
                              wDefaultPoint_C ,
                              wRefRowID_S ,
                              wDefaultCommRate_S ,
                              wDefaultPoint_S ,
                              wRefRowID_I ,
                              wDefaultCommRate_I ,
                              wDefaultPoint_I ,
                              wRefRowID_CI ,
                              wDefaultCommRate_CI ,
                              wDefaultPoint_CI ,
                              wRefRowID_MI ,
                              wDefaultCommRate_MI ,
                              wDefaultPoint_MI ,
                              wStatus ,
                              wIsDivestment ,
                              wUpdBy ,
                              wUpdByCName ,
                              wUpdDt ,
                              wRecordCount
		                    )
                            SELECT  0 AS RowID ,
                                    s.wCompNo ,
                                    CAST('' AS NVARCHAR(30)) AS wCompCName ,
                                    CAST('' AS VARCHAR(30)) AS wLocation ,
                                    s.wCurrCode ,
                                    s.wAgentCodeIn ,
                                    CAST('' AS NVARCHAR(30)) AS wAgentCode_Display ,
                                    s.wShareGrp ,
                                    s.wRefRowID_C ,
                                    s.wDefaultCommRate_C ,
                                    s.wDefaultPoint_C ,
                                    s.wRefRowID_S ,
                                    s.wDefaultCommRate_S ,
                                    s.wDefaultPoint_S ,
                                    s.wRefRowID_I ,
                                    s.wDefaultCommRate_I ,
                                    s.wDefaultPoint_I ,
                                    s.wRefRowID_CI ,
                                    s.wDefaultCommRate_CI ,
                                    s.wDefaultPoint_CI ,
                                    s.wRefRowID_MI ,
                                    s.wDefaultCommRate_MI ,
                                    s.wDefaultPoint_MI ,
                                    s.wStatus ,
                                    s.wIsDivestment ,
                                    s.wUpdBy ,
                                    CAST('' AS NVARCHAR(30)) AS wUpdByCName ,
                                    s.wUpdDt ,
                                    CAST(0 AS INT) AS wRecordCount
                            FROM    cteAllSettleItemSys_DrinkSet s;
			
            END; 
        ELSE
            BEGIN 

                WITH    cteAllSettleItemDrinkSet
                          AS ( SELECT   esids.RowID ,
                                        esids.wCompNo ,
                                        esids.wCurrCode ,
                                        esids.wAgentCodeIn ,
                                        esids.wShareGrp ,
                                        esids.wRollTypeCode ,
                                        esids.wDefaultPoint ,
                                        esids.wDefaultCommRate ,
                                        esids.wStatus ,
                                        esids.wIsDivestment ,
                                        esids.wCrtDt ,
                                        esids.wUpdBy ,
                                        esids.wUpdDt ,
                                        esids.wTerminationDate
                               FROM     dbo.eSettleItemDrinkSet AS esids
                               UNION ALL
                               SELECT   vsids.RowID ,
                                        vsids.wCompNo ,
                                        vsids.wCurrCode ,
                                        vsids.wAgentCodeIn ,
                                        vsids.wShareGrp ,
                                        vsids.wRollTypeCode ,
                                        vsids.wDefaultPoint ,
                                        vsids.wDefaultCommRate ,
                                        vsids.wStatus ,
                                        vsids.wIsDivestment ,
                                        vsids.wCrtDt ,
                                        vsids.wUpdBy ,
                                        vsids.wUpdDt ,
                                        vsids.wTerminationDate
                               FROM     arch.vwSettleItemDrinkSet AS vsids
                             ),
                        cteAllSettleItemDrinkSetByRollType
                          AS ( SELECT   MAX(s.RowID) AS RowID ,
                                        s.wCompNo ,
                                        s.wCurrCode ,
                                        s.wAgentCodeIn ,
                                        s.wShareGrp ,			
								-- 現金
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'C' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_C ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'C' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_C ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'C' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_C ,
								-- 股東
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'S' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_S ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'S' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_S ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'S' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_S ,
								-- IOU
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'I' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_I ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'I' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_I ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'I' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_I ,
								-- 公司IOU
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'CI' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_CI ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'CI' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_CI ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'CI' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_CI ,
								-- 月息
                                        ISNULL(MAX(( CASE WHEN s.wRollTypeCode = 'MI' THEN s.RowID
                                                          ELSE 0
                                                     END )), 0) AS wRefRowID_MI ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'MI' THEN s.wDefaultCommRate
                                                   ELSE 0
                                              END )) AS wDefaultCommRate_MI ,
                                        MAX(( CASE WHEN s.wRollTypeCode = 'MI' THEN s.wDefaultPoint
                                                   ELSE 0
                                              END )) AS wDefaultPoint_MI ,
                                        MAX(s.wStatus) AS wStatus ,
                                        MAX(s.wIsDivestment) AS wIsDivestment ,
                                        MAX(s.wCrtDt) AS wCrtDt ,
                                        MAX(s.wUpdBy) AS wUpdBy ,
                                        MAX(s.wUpdDt) AS wUpdDt ,
                                        MAX(s.wTerminationDate) AS wTerminationDate
                               FROM     cteAllSettleItemDrinkSet s
                               WHERE    s.wStatus = 'O'
                               GROUP BY s.wCompNo ,
                                        s.wCurrCode ,
                                        s.wAgentCodeIn ,
                                        s.wShareGrp
                             ),
                        cteSettleItemDrinkSetLst
                          AS ( SELECT   esids.RowID ,
                                        esids.wCompNo ,
                                        ISNULL(mc.wCName, N'集團') AS wCompCName ,
                                        mc.wLocation ,
                                        esids.wCurrCode ,
                                        esids.wAgentCodeIn ,
                                        ma.wAgentCode_Display ,
                                        esids.wShareGrp ,
                                        esids.wRefRowID_C ,
                                        esids.wDefaultCommRate_C ,
                                        esids.wDefaultPoint_C ,
                                        esids.wRefRowID_S ,
                                        esids.wDefaultCommRate_S ,
                                        esids.wDefaultPoint_S ,
                                        esids.wRefRowID_I ,
                                        esids.wDefaultCommRate_I ,
                                        esids.wDefaultPoint_I ,
                                        esids.wRefRowID_CI ,
                                        esids.wDefaultCommRate_CI ,
                                        esids.wDefaultPoint_CI ,
                                        esids.wRefRowID_MI ,
                                        esids.wDefaultCommRate_MI ,
                                        esids.wDefaultPoint_MI ,
                                        esids.wStatus ,
                                        esids.wIsDivestment ,
                                        esids.wUpdBy ,
                                        mu.wCName AS wUpdByCName ,
                                        esids.wCrtDt ,
                                        esids.wTerminationDate ,
                                        esids.wUpdDt
                               FROM     cteAllSettleItemDrinkSetByRollType esids
                                        INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = esids.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany mc ON mc.wCompNo = esids.wCompNo
                                        LEFT JOIN dbo.mUsr mu ON mu.RowID = esids.wUpdBy
                               WHERE    esids.wAgentCodeIn <> ''
                                        AND ( esids.wCompNo = @pCompNo
                                              OR @pCompNo = 0
                                            )
                                        AND ( esids.wAgentCodeIn = @pAgentCodeIn
                                              OR @pAgentCodeIn = ''
                                            )
                                        AND ( esids.wCurrCode = @pCurrCode
                                              OR @pCurrCode = ''
                                            )
                                        AND esids.wStatus = 'O'
                                        AND ( @pLineGrp = ''
                                              OR @pLineGrp IN ( ma.wLineGrp, ma.wViewGrp )
                                            ) --2017-05-15 R#30577 加上wLineGrp處理
                             ),
                        cteCount
                          AS ( SELECT   COUNT(1) AS wRecordCount
                               FROM     cteSettleItemDrinkSetLst
                             )
                    INSERT  INTO #rtnList
                            ( RowID ,
                              wCompNo ,
                              wCompCName ,
                              wLocation ,
                              wCurrCode ,
                              wAgentCodeIn ,
                              wAgentCode_Display ,
                              wShareGrp ,
                              wRefRowID_C ,
                              wDefaultCommRate_C ,
                              wDefaultPoint_C ,
                              wRefRowID_S ,
                              wDefaultCommRate_S ,
                              wDefaultPoint_S ,
                              wRefRowID_I ,
                              wDefaultCommRate_I ,
                              wDefaultPoint_I ,
                              wRefRowID_CI ,
                              wDefaultCommRate_CI ,
                              wDefaultPoint_CI ,
                              wRefRowID_MI ,
                              wDefaultCommRate_MI ,
                              wDefaultPoint_MI ,
                              wStatus ,
                              wIsDivestment ,
                              wUpdBy ,
                              wUpdByCName ,
                              wUpdDt ,
                              wRecordCount
			                )
                            SELECT  cacl.RowID ,
                                    cacl.wCompNo ,
                                    cacl.wCompCName ,
                                    cacl.wLocation ,
                                    cacl.wCurrCode ,
                                    cacl.wAgentCodeIn ,
                                    cacl.wAgentCode_Display ,
                                    cacl.wShareGrp ,
                                    cacl.wRefRowID_C ,
                                    cacl.wDefaultCommRate_C ,
                                    cacl.wDefaultPoint_C ,
                                    cacl.wRefRowID_S ,
                                    cacl.wDefaultCommRate_S ,
                                    cacl.wDefaultPoint_S ,
                                    cacl.wRefRowID_I ,
                                    cacl.wDefaultCommRate_I ,
                                    cacl.wDefaultPoint_I ,
                                    cacl.wRefRowID_CI ,
                                    cacl.wDefaultCommRate_CI ,
                                    cacl.wDefaultPoint_CI ,
                                    cacl.wRefRowID_MI ,
                                    cacl.wDefaultCommRate_MI ,
                                    cacl.wDefaultPoint_MI ,
                                    cacl.wStatus ,
                                    cacl.wIsDivestment ,
                                    cacl.wUpdBy ,
                                    cacl.wUpdByCName ,
                                    cacl.wUpdDt ,
                                    cc.wRecordCount
                            FROM    cteSettleItemDrinkSetLst AS cacl ,
                                    cteCount AS cc
                            ORDER BY cacl.RowID
                                    OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
				FETCH NEXT @pPageSize ROWS ONLY
                    OPTION  ( RECOMPILE );
            END;
			 
		-- Return 
        SELECT  *
        FROM    #rtnList rl
		ORDER BY rl.wAgentCode_Display;

        IF OBJECT_ID('tempdb..#rtnList') IS NOT NULL
            DROP TABLE #rtnList;		
    END;

GO
