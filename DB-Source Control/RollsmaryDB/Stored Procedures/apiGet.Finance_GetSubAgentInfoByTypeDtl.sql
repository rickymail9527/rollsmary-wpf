SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetSubAgentInfoByTypeDtl]
    (
      /*
		Finance App
		4.3 Get Sub Agent Info By Type Dtl 下線管理-下線收益

		exec [apiGet].[Finance_GetSubAgentInfoByTypeDtl] '10000000015857', '', '', 0, 'A','', ''
		exec [apiGet].[Finance_GetSubAgentInfoByTypeDtl] '7000034177', '', '', 0, 'A','', ''
      */
      @pAgentCodeIn VARCHAR(14) ,
      @pDnAgentCodeIn VARCHAR(14) = '' ,
      @pYearMth VARCHAR(6) = '' ,		--	不輸入表示當月
      @pCompNo INT = 0 ,				--  0 for All companies
      @pSelectType VARCHAR(1) = 'A' ,	--	All / Subsidiary / Peronal (A/S/P)
      @pCurrCode VARCHAR(3) = '' ,		--	不輸入顯示所有    
      @pLocationGrp VARCHAR(15) = '',
	  @pAppType VARCHAR(20)=''
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SET XACT_ABORT ON;  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

        DECLARE @sYear_Tmp VARCHAR(4);
        DECLARE @sMonth_Tmp VARCHAR(2);
      
        SET @pDnAgentCodeIn = ISNULL(@pDnAgentCodeIn, '');
        SET @pYearMth = ISNULL(@pYearMth, '');
        SET @pCompNo = ISNULL(@pCompNo, 0);
        SET @pSelectType = ISNULL(@pSelectType, 'A');
        SET @pCurrCode = ISNULL(@pCurrCode, '');
        SET @pLocationGrp = ISNULL(@pLocationGrp, '');



		-- FOR DBML
		
     --   DECLARE @sRtnList AS  TABLE
     --       (
     --         RowID INT ,
     --         wCompNo INT ,
     --         wCompCName NVARCHAR(60) ,
     --         wAgentCode NVARCHAR(20) ,
	    --      wAgentCode_Display NVARCHAR(30) ,
     --         wAgentCodeIn VARCHAR(14) ,
     --         wAgentCName NVARCHAR(50) ,
     --         wCurrCode VARCHAR(3) ,
     --         wRolling NUMERIC(22, 4) ,
     --         wComm NUMERIC(18, 4) ,
     --         wDrinkShare NUMERIC(18, 4) ,
     --         wDrinkNonShare NUMERIC(18, 4),
			  --wTotDrinkShare NUMERIC(18, 4),
			  --wTotDrinkNonShare NUMERIC(18, 4)
     --       );
     --   SELECT  *
     --   FROM    @sRtnList srl;
     --   RETURN;
		
		 
        CREATE TABLE #sRtnLst
            (
              RowID INT ,
              wCompNo INT ,
              wCompCName NVARCHAR(60) ,
              wAgentCode NVARCHAR(20) ,
			  wAgentCode_Display NVARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCName NVARCHAR(50) ,
              wCurrCode VARCHAR(3) ,
              wRolling NUMERIC(22, 4) ,
              wComm NUMERIC(18, 4) ,
              wDrinkShare NUMERIC(18, 4) ,
              wDrinkNonShare NUMERIC(18, 4)
            );


        CREATE TABLE #sLocalCommRtnList
            (
              wSeqNo INT ,
              wCompNo INT ,
              wCompCName NVARCHAR(30) ,
              wAgentCode NVARCHAR(20) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCName NVARCHAR(50) ,
              wLvlAgentCode VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wLvlAgentCName NVARCHAR(50) ,
              wCurrCode VARCHAR(6) ,
              wRolling NUMERIC(22, 4) DEFAULT 0 ,
              wComm NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShare NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShare NUMERIC(18, 4) DEFAULT 0 ,
              wType NVARCHAR(2)
            );

		
        IF ISNULL(@pYearMth, '') = ''
            BEGIN           
                SELECT  @sYear_Tmp = MAX(wYear) ,
                        @sMonth_Tmp = MAX(wMonth)
                FROM    dbo.mSettlePeriod sp WITH ( NOLOCK )
                WHERE   wCompNo = 90
                        AND GETDATE() BETWEEN sp.wStartDateTime
                                      AND     sp.wEndDateTime;
                SET @pYearMth = @sYear_Tmp + @sMonth_Tmp;
            END; 



        INSERT  INTO #sLocalCommRtnList
                ( wSeqNo ,
                  wCompNo ,
                  wCompCName ,
                  wAgentCode ,
                  wAgentCodeIn ,
                  wAgentCName ,
                  wLvlAgentCode ,
                  wLvlAgentCodeIn ,
                  wLvlAgentCName ,
                  wCurrCode ,
                  wRolling ,
                  wComm ,
                  wDrinkShare ,
                  wDrinkNonShare ,
                  wType 
                )
                EXEC spq.GetAgentCommDrinkDtl_AgentLine 0, @pYearMth, @pAgentCodeIn, @pDnAgentCodeIn, '', '', '', '';

        INSERT  #sRtnLst
                ( RowID ,
                  wCompNo ,
                  wCompCName ,
                  wAgentCode ,
				  wAgentCode_Display ,
                  wAgentCodeIn ,
                  wAgentCName ,
                  wCurrCode ,
                  wRolling ,
                  wComm ,
                  wDrinkShare ,
                  wDrinkNonShare
                )
                SELECT  RowID = ROW_NUMBER() OVER ( ORDER BY wRolling DESC ) ,
                        slcrl.wCompNo ,
                        slcrl.wCompCName ,
                        slcrl.wAgentCode ,
						ma.wAgentCode_Display,
                        slcrl.wAgentCodeIn ,
                        slcrl.wAgentCName ,
                        slcrl.wCurrCode ,
                        slcrl.wRolling ,
                        slcrl.wComm ,
                        ISNULL(slcrl.wDrinkShare, 0) ,
                        ISNULL(slcrl.wDrinkNonShare, 0)
                FROM    #sLocalCommRtnList slcrl
                        INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = slcrl.wCompNo
						LEFT JOIN (SELECT wAgentCode_Display, wAgentCodeIn FROM RollsMary.dbo.mAgent) AS ma ON ma.wAgentCodeIn = slcrl.wAgentCodeIn
                WHERE   ( @pCompNo = 0
                          OR slcrl.wCompNo = @pCompNo
                        )
                        AND ( @pLocationGrp = ''
                              OR mc.wLocationGrp = @pLocationGrp
                            )
                        AND ( @pCurrCode = ''
                              OR slcrl.wCurrCode = @pCurrCode
                            )
                        AND ( @pSelectType = 'A'
                              OR ( @pSelectType = 'P'
                                   AND slcrl.wAgentCodeIn = @pAgentCodeIn
                                 )
                              OR ( @pSelectType = 'S'
                                   AND slcrl.wAgentCodeIn != @pAgentCodeIn
                                 )
                            );

        SELECT  RowID ,
                wCompNo ,
                wCompCName ,
                wAgentCode ,
				wAgentCode_Display,
                wAgentCodeIn ,
                wAgentCName ,
                wCurrCode ,
                wRolling ,
                wComm ,
                wDrinkShare ,
                wDrinkNonShare,
				(SELECT SUM(wDrinkShare) FROM #sRtnLst srl2) AS wTotDrinkShare,
				(SELECT SUM(wDrinkNonShare) FROM #sRtnLst srl2) AS wTotDrinkNonShare
        FROM    #sRtnLst srl
        ORDER BY srl.RowID;

        IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL
            DROP TABLE #sLocalCommRtnList;
        IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
            DROP TABLE #sRtnLst;

    END; 
GO
