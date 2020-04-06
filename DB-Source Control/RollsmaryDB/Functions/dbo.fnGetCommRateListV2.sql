SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCommRateListV2]
    (
      /*
		Select * from dbo.fnGetCommRateList(0, '201304', '1000010180', '', '', 'Y')	
		Select * from dbo.fnGetCommRateList(0, '201301', '1000010180', '', '01', 'Y')	
		Select * from dbo.fnGetCommRateList(0, '201304', '1000010180', '', '', 'NT')	
		Select * from dbo.fnGetCommRateList(0, '201301', '1000010180', '1000010180', '', 'N')	
		Select * from dbo.fnGetCommRateList(0, '201301', '1000010180', '', 'mac01', 'N')
		Select * from dbo.fnGetCommRateList(0, '201410', '', '', 'philip02', 'N')
		Select * from dbo.fnGetCommRateList(0, '201304', '', '', '', 'Y')
		Select * from dbo.fnGetCommRateList(0, '201505', '', '', 'mac01', 'N')
		exec spqGetCommRate 0, '201208', '1000010180', '', '', 'Y'
		exec spqGetCommRate 0, '201301', '', '', 'mac01', 'N'
		exec spqGetCommRate 0, '201304', '', '', 'mac01', 'N'
	*/@pCompNo INT ,
      @pYearMth VARCHAR(6) ,
      @pAgentCodeIn VARCHAR(14) ,
      @pDnAgentCodeIn VARCHAR(14) ,	   -- 如果有入下線, 就指定睇一個下線既數,
      @pLocationGrp VARCHAR(15) = '' , -- ''- for all locationGrp
      @pGetAll VARCHAR(2)
    )
RETURNS @sRateList TABLE
    (
      wCageCodeIn VARCHAR(16) ,
      wCompNo INT ,
      wRollTypeCode VARCHAR(5) ,
      wPlayType VARCHAR(10) ,
      wChipCode VARCHAR(10) ,
      wCurrCode VARCHAR(3) ,
      wAgentCodeIn VARCHAR(14) ,
      wLvlAgentCodeIn VARCHAR(14) ,
      wCommRate NUMERIC(18, 6) DEFAULT 0 ,
      wDrinkRate NUMERIC(18, 6) DEFAULT 0
    )
AS
    BEGIN
    /*
		remark: if @pWithDownline ='Y' (include Downline)
		1. if @pGetAll ='N' And @pAgentCodeIn ='', get Setting which have rolling Tran at @pYearMth Period
		2. if @pGetAll ='N' And @pAgentCodeIn !='', get Setting which have rolling Tran at @pYearMth Period and related to @pAgentCodeIn 
		3. if @pGetAll ='NT' And @pAgentCodeIn !='', get Setting which have rolling Tran at @pYearMth Period and @pAgentCodeIn 's And 下線 Tree List 
		4. if @pGetAll ='Y', get all Setting base on condition
		5. if @pGetAll ='Y' And @pAgentCodeIn !='', get all Setting base on condition and related to @pAgentCodeIn
		
		** use variable table, it become very slow don't know why
		** not allow to use Temp Table at function
		** can't use where @pCompNo =0 or wCompNo=@pCompNo, it become very slow, and need to handle split
	*/
        DECLARE @sCompList TABLE
            (
              wCageCodeIn VARCHAR(14) ,
              wCompNo INT
            );
        DECLARE @sAgentList TABLE
            (
              wCageCodeIn VARCHAR(14) ,
              wCompNo INT ,
              wAgentCodeIn VARCHAR(14) ,
              wRollTypeCode VARCHAR(2)
            );
        DECLARE @sIOUBonus TABLE
            (
              wRid BIGINT NOT NULL ,
              wRollTranNo VARCHAR(14) ,
              wHoldAgentCodeIn VARCHAR(14) ,
              wStatus VARCHAR(2) ,
              wPartialPercentage NUMERIC(16, 6) NULL
                                                DEFAULT 0 ,
              wBonusRate NUMERIC(18, 6) NULL
                                        DEFAULT 0 UNIQUE CLUSTERED ( wRollTranNo )
            );
        DECLARE @sSettleItemSetLevel_CR TABLE
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14)
            );
        DECLARE @sSettleItemSet TABLE
            (
              [RowID] [BIGINT] NOT NULL ,
              [wItemSetCodeIn] [VARCHAR](14) NOT NULL ,
              [wCageCodeIn] [VARCHAR](14) NOT NULL ,
              [wCompNo] [INT] NOT NULL ,
              [wPeriodCodeIn] [VARCHAR](14) NOT NULL ,
              [wPlayType] [VARCHAR](10) NULL ,
              [wChipCode] [VARCHAR](10) NULL ,
              [wCurrCode] [VARCHAR](3) NULL ,
              [wSettleType] [VARCHAR](10) NOT NULL ,
              [wType] [VARCHAR](5) NULL ,
              [wAgentCodeIn] [VARCHAR](14) NULL ,
              [wCompCodeIn] [VARCHAR](10) NULL ,
              [wAgentCodeIn01] [VARCHAR](14) NULL ,
              [wAgentCodeIn02] [VARCHAR](14) NULL ,
              [wAgentCodeIn03] [VARCHAR](14) NULL ,
              [wAgentCodeIn04] [VARCHAR](14) NULL ,
              [wAgentCodeIn05] [VARCHAR](14) NULL ,
              [wAgentCodeIn06] [VARCHAR](14) NULL ,
              [wAgentCodeIn07] [VARCHAR](14) NULL ,
              [wAgentCodeIn08] [VARCHAR](14) NULL ,
              [wAgentCodeIn09] [VARCHAR](14) NULL ,
              [wAgentCodeIn10] [VARCHAR](14) NULL ,
              [wIntroducerCodeIn01] [VARCHAR](14) NULL ,
              [wIntroducerCodeIn02] [VARCHAR](14) NULL ,
              [wRollTypeCode] [VARCHAR](10) NULL ,
              [wCompCommRate] [FLOAT] NULL ,
              [wCommRate01] [FLOAT] NULL ,
              [wCommRate02] [FLOAT] NULL ,
              [wCommRate03] [FLOAT] NULL ,
              [wCommRate04] [FLOAT] NULL ,
              [wCommRate05] [FLOAT] NULL ,
              [wCommRate06] [FLOAT] NULL ,
              [wCommRate07] [FLOAT] NULL ,
              [wCommRate08] [FLOAT] NULL ,
              [wCommRate09] [FLOAT] NULL ,
              [wCommRate10] [FLOAT] NULL ,
              [wIntroCommRate01] [FLOAT] NULL ,
              [wIntroCommRate02] [FLOAT] NULL ,
              [wCompDrinkRate] [FLOAT] NULL ,
              [wDrinkRate01] [FLOAT] NULL ,
              [wDrinkRate02] [FLOAT] NULL ,
              [wDrinkRate03] [FLOAT] NULL ,
              [wDrinkRate04] [FLOAT] NULL ,
              [wDrinkRate05] [FLOAT] NULL ,
              [wDrinkRate06] [FLOAT] NULL ,
              [wDrinkRate07] [FLOAT] NULL ,
              [wDrinkRate08] [FLOAT] NULL ,
              [wDrinkRate09] [FLOAT] NULL ,
              [wDrinkRate10] [FLOAT] NULL ,
              [wIntroDrinkRate01] [FLOAT] NULL ,
              [wIntroDrinkRate02] [FLOAT] NULL ,
              [wLineGrp] NVARCHAR(10) NULL ,
              [wStatus] VARCHAR(10) NULL
            );
    --------------------------------------------------------------------------------------	
        DECLARE @sBase INT ,
            @sYear VARCHAR(4) ,
            @sMonth VARCHAR(2);
        SET @sBase = 10000;
        SET @sYear = LEFT(@pYearMth, 4);
        SET @sMonth = SUBSTRING(@pYearMth, 5, 2);
    --------------------------------------------------------------------------------------
        IF ( @pCompNo = 0 )
            BEGIN
                INSERT  INTO @sCompList
                        ( wCageCodeIn ,
                          wCompNo
                        )
                        SELECT  cg.wCageCodeIn ,
                                mc.wCompNo
                        FROM    dbo.mCompany mc WITH ( NOLOCK )
                                INNER JOIN dbo.mCage cg WITH ( NOLOCK ) ON cg.wCompNo = cg.wCompNo
                                                                           AND cg.wStatus = 'A'
                        WHERE   ( @pLocationGrp = ''
                                  OR wLocationGrp = @pLocationGrp
                                );
            END;
        ELSE
            BEGIN
                INSERT  INTO @sCompList
                        ( wCageCodeIn ,
                          wCompNo
                        )
                        SELECT  cg.wCageCodeIn ,
                                cg.wCompNo
                        FROM    dbo.mCage cg WITH ( NOLOCK )
                        WHERE   cg.wCompNo = @pCompNo
                                AND cg.wStatus = 'A';
	   --SELECT @pCompNo;
            END;
    --------------------------------------------------------------------------------------	
    -- Get IOU Bonus Tran
    --Insert into @sIOUBonus
    --	Select RowID, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt From eIOUBonus
    --		Where (wStatus In ('C', 'I') and wCompleteYear = @sYear and wCompleteMonth = @sMonth) or wStatus = 'P'	
    --------------------------------------------------------------------------------------	

        DECLARE @sUseArch VARCHAR(1);
        SELECT  @sUseArch = dbo.fnGetUseArch(@pYearMth + '01');

        IF ( @pGetAll IN ( 'N', 'NT' ) )
            BEGIN
                IF ( @pAgentCodeIn = '' )
                    BEGIN
		  
                        WITH    cteAllRollTran
                                  AS ( SELECT   wAgentCodeIn ,
                                                wCageCodeIn ,
                                                wCompNo ,
                                                wTranNo ,
                                                wShowType
                                       FROM     arch.vwRollTran WITH ( NOLOCK )
                                       WHERE    @sUseArch = 'Y'
                                       UNION ALL
                                       SELECT   wAgentCodeIn ,
                                                wCageCodeIn ,
                                                wCompNo ,
                                                wTranNo ,
                                                wShowType
                                       FROM     dbo.eRollTran WITH ( NOLOCK )
                                     ),
                                cteAllRollTranDtl
                                  AS ( SELECT   wCageCodeIn ,
                                                wCompNo ,
                                                wTranNo ,
                                                RowID ,
                                                wYear ,
                                                wMonth
                                       FROM     arch.vwRollTranDtl WITH ( NOLOCK )
                                       WHERE    @sUseArch = 'Y'
                                       UNION ALL
                                       SELECT   wCageCodeIn ,
                                                wCompNo ,
                                                wTranNo ,
                                                RowID ,
                                                wYear ,
                                                wMonth
                                       FROM     dbo.eRollTranDtl WITH ( NOLOCK )
                                     ),
                                TmpAgentList
                                  AS ( SELECT   rd.wCageCodeIn ,
                                                rd.wCompNo ,
                                                t.wAgentCodeIn ,
                                                rr.wRollTypeCode
                                       FROM     @sCompList c
                                                INNER JOIN cteAllRollTranDtl rd WITH ( NOLOCK ) ON rd.wCompNo = c.wCompNo
                                                                                                   AND rd.wCageCodeIn = c.wCageCodeIn
                                                INNER JOIN cteAllRollTran t WITH ( NOLOCK ) ON t.wCageCodeIn = rd.wCageCodeIn
                                                                                               AND t.wCompNo = rd.wCompNo
                                                                                               AND t.wTranNo = rd.wTranNo
                                                INNER JOIN eRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
			  --Left Join @sIOUBonus b on b.wRollTranNo = t.wTranNo								
                                       WHERE    rd.wYear = @sYear
                                                AND rd.wMonth = @sMonth
				   --And rr.wRollRatio !=0 --And b.wRid is null
				   --AND ISNULL(t.wShowType,'') in ('','BX')	
                                                AND ( ( rr.wRollRatio != 0
                                                        AND ISNULL(t.wShowType, '') IN ( '', 'E' )
                                                      )
                                                      OR ISNULL(t.wShowType, '') IN ( 'BX', 'B', 'BG', 'BE' )
                                                    )
                                       GROUP BY rd.wCageCodeIn ,
                                                rd.wCompNo ,
                                                t.wAgentCodeIn ,
                                                rr.wRollTypeCode --Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)
                                     )
                            INSERT  INTO @sSettleItemSet
                                    SELECT  v.RowID ,
                                            v.wItemSetCodeIn ,
                                            v.wCageCodeIn ,
                                            v.wCompNo ,
                                            v.wPeriodCodeIn ,
                                            ISNULL(v.wPlayType, '') ,
                                            v.wChipCode ,
                                            v.wCurrCode ,
                                            v.wSettleType ,
                                            v.wType ,
                                            v.wAgentCodeIn ,
                                            v.wCompCodeIn ,
                                            v.wAgentCodeIn01 ,
                                            v.wAgentCodeIn02 ,
                                            v.wAgentCodeIn03 ,
                                            v.wAgentCodeIn04 ,
                                            v.wAgentCodeIn05 ,
                                            v.wAgentCodeIn06 ,
                                            v.wAgentCodeIn07 ,
                                            v.wAgentCodeIn08 ,
                                            v.wAgentCodeIn09 ,
                                            v.wAgentCodeIn10 ,
                                            v.wIntroducerCodeIn01 ,
                                            v.wIntroducerCodeIn02 ,
                                            v.wRollTypeCode ,
                                            v.wCompCommRate ,
                                            v.wCommRate01 ,
                                            v.wCommRate02 ,
                                            v.wCommRate03 ,
                                            v.wCommRate04 ,
                                            v.wCommRate05 ,
                                            v.wCommRate06 ,
                                            v.wCommRate07 ,
                                            v.wCommRate08 ,
                                            v.wCommRate09 ,
                                            v.wCommRate10 ,
                                            v.wIntroCommRate01 ,
                                            v.wIntroCommRate02 ,
                                            v.wCompDrinkRate ,
                                            v.wDrinkRate01 ,
                                            v.wDrinkRate02 ,
                                            v.wDrinkRate03 ,
                                            v.wDrinkRate04 ,
                                            v.wDrinkRate05 ,
                                            v.wDrinkRate06 ,
                                            v.wDrinkRate07 ,
                                            v.wDrinkRate08 ,
                                            v.wDrinkRate09 ,
                                            v.wDrinkRate10 ,
                                            v.wIntroDrinkRate01 ,
                                            v.wIntroDrinkRate02 ,
                                            v.wLineGrp ,
                                            v.wStatus
                                    FROM    TmpAgentList AS r
                                            INNER JOIN eSettleItemSet v ON v.wCageCodeIn = r.wCageCodeIn
                                                                           AND v.wCompNo = r.wCompNo
                                                                           AND v.wRollTypeCode = r.wRollTypeCode
                                                                           AND v.wAgentCodeIn = r.wAgentCodeIn
                                    WHERE   v.wEffectYearMth <= @pYearMth
                                            AND ( v.wExpireYearMth = ''
                                                  OR v.wExpireYearMth >= @pYearMth
                                                );
	   --	And v.wStatus='C'	
                    END;
                ELSE
                    BEGIN
		  --;With TmpSettleItemSetLevel as (
		  --	Select wAgentCodeIn, wLvlAgentCodeIn 
		  --			from eSettleItemSetLevel s
		  --		Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
		  --				And wLvlAgentCodeIn = @pAgentCodeIn
		  --				And (@pDnAgentCodeIn = '' Or wAgentCodeIn = @pDnAgentCodeIn)
		  --)

                        INSERT  INTO @sSettleItemSetLevel_CR
                                SELECT  wAgentCodeIn ,
                                        wLvlAgentCodeIn
                                FROM    eSettleItemSetLevel s
                                WHERE   s.wEffectYearMth <= @pYearMth
                                        AND ( s.wExpireYearMth = ''
                                              OR s.wExpireYearMth >= @pYearMth
                                            )
                                        AND wLvlAgentCodeIn = @pAgentCodeIn
                                        AND ( @pDnAgentCodeIn = ''
                                              OR wAgentCodeIn = @pDnAgentCodeIn
                                            );
                        WITH    cteAllRollTran
                                  AS ( SELECT   wAgentCodeIn ,
                                                wTranNo ,
                                                wCageCodeIn ,
                                                wCompNo ,
                                                wShowType
                                       FROM     arch.vwRollTran WITH ( NOLOCK )
                                       WHERE    @sUseArch = 'Y'
                                       UNION ALL
                                       SELECT   wAgentCodeIn ,
                                                wTranNo ,
                                                wCageCodeIn ,
                                                wCompNo ,
                                                wShowType
                                       FROM     dbo.eRollTran WITH ( NOLOCK )
                                     ),
                                cteAllRollTranDtl
                                  AS ( SELECT   wCageCodeIn ,
                                                wCompNo ,
                                                wAgentCodeIn ,
                                                wTranNo ,
                                                RowID ,
                                                wYear ,
                                                wMonth
                                       FROM     arch.vwRollTranDtl WITH ( NOLOCK )
                                       WHERE    @sUseArch = 'Y'
                                       UNION ALL
                                       SELECT   wCageCodeIn ,
                                                wCompNo ,
                                                wAgentCodeIn ,
                                                wTranNo ,
                                                RowID ,
                                                wYear ,
                                                wMonth
                                       FROM     dbo.eRollTranDtl WITH ( NOLOCK )
                                     ),
                                TmpAgentList
                                  AS ( SELECT   rd.wCageCodeIn ,
                                                rd.wCompNo ,
                                                t.wAgentCodeIn ,
                                                rr.wRollTypeCode
                                       FROM     @sSettleItemSetLevel_CR v
                                                INNER JOIN cteAllRollTranDtl rd WITH ( NOLOCK ) ON rd.wAgentCodeIn = v.wAgentCodeIn
                                                INNER JOIN cteAllRollTran t WITH ( NOLOCK ) ON t.wTranNo = rd.wTranNo
                                                INNER JOIN eRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
                                                INNER JOIN @sCompList c ON c.wCompNo = t.wCompNo
                                                                           AND c.wCageCodeIn = t.wCageCodeIn
			 --Left Join @sIOUBonus b on b.wRollTranNo = t.wTranNo	
                                       WHERE    rd.wYear = @sYear
                                                AND rd.wMonth = @sMonth
				  --AND rr.wRollRatio !=0
				  --AND ISNULL(t.wShowType,'') in ('','BX')
                                                AND ( ( rr.wRollRatio != 0
                                                        AND ISNULL(t.wShowType, '') IN ( '', 'E' )
                                                      )
                                                      OR ISNULL(t.wShowType, '') IN ( 'BX', 'B', 'BG' )
                                                    )
                                       GROUP BY rd.wCageCodeIn ,
                                                rd.wCompNo ,
                                                t.wAgentCodeIn ,
                                                rr.wRollTypeCode --, b.wRid Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)
                                     )
                            INSERT  INTO @sSettleItemSet
                                    SELECT  v.RowID ,
                                            v.wItemSetCodeIn ,
                                            v.wCageCodeIn ,
                                            v.wCompNo ,
                                            v.wPeriodCodeIn ,
                                            ISNULL(v.wPlayType, '') ,
                                            v.wChipCode ,
                                            v.wCurrCode ,
                                            v.wSettleType ,
                                            v.wType ,
                                            v.wAgentCodeIn ,
                                            v.wCompCodeIn ,
                                            v.wAgentCodeIn01 ,
                                            v.wAgentCodeIn02 ,
                                            v.wAgentCodeIn03 ,
                                            v.wAgentCodeIn04 ,
                                            v.wAgentCodeIn05 ,
                                            v.wAgentCodeIn06 ,
                                            v.wAgentCodeIn07 ,
                                            v.wAgentCodeIn08 ,
                                            v.wAgentCodeIn09 ,
                                            v.wAgentCodeIn10 ,
                                            v.wIntroducerCodeIn01 ,
                                            v.wIntroducerCodeIn02 ,
                                            v.wRollTypeCode ,
                                            v.wCompCommRate ,
                                            v.wCommRate01 ,
                                            v.wCommRate02 ,
                                            v.wCommRate03 ,
                                            v.wCommRate04 ,
                                            v.wCommRate05 ,
                                            v.wCommRate06 ,
                                            v.wCommRate07 ,
                                            v.wCommRate08 ,
                                            v.wCommRate09 ,
                                            v.wCommRate10 ,
                                            v.wIntroCommRate01 ,
                                            v.wIntroCommRate02 ,
                                            v.wCompDrinkRate ,
                                            v.wDrinkRate01 ,
                                            v.wDrinkRate02 ,
                                            v.wDrinkRate03 ,
                                            v.wDrinkRate04 ,
                                            v.wDrinkRate05 ,
                                            v.wDrinkRate06 ,
                                            v.wDrinkRate07 ,
                                            v.wDrinkRate08 ,
                                            v.wDrinkRate09 ,
                                            v.wDrinkRate10 ,
                                            v.wIntroDrinkRate01 ,
                                            v.wIntroDrinkRate02 ,
                                            v.wLineGrp ,
                                            v.wStatus
                                    FROM    TmpAgentList AS r
                                            INNER JOIN eSettleItemSet v ON v.wCageCodeIn = r.wCageCodeIn
                                                                           AND v.wCompNo = r.wCompNo
                                                                           AND v.wRollTypeCode = r.wRollTypeCode
                                                                           AND v.wAgentCodeIn = r.wAgentCodeIn
                                    WHERE   v.wEffectYearMth <= @pYearMth
                                            AND ( v.wExpireYearMth = ''
                                                  OR v.wExpireYearMth >= @pYearMth
                                                );
                    END;
            END;
    --------------------------------------------------------------------------------------	
    /*
	ELSE IF (@pGetAll = 'B')
	BEGIN		
		-- Get Level Setting
		;With TmpAgentList as (
			Select rt.wCompNo, rt.wAgentCodeIn
			From eRollTranDtl rd 
				inner join eRollTran rt on rt.wTranNo = rd.wTranNo
				Left Join @sIOUBonus ib on ib.wRollTranNo = rt.wTranNo
			Where rd.wYear+rd.wMonth = @pYearMth And (rt.wStatus ='O' Or ib.wRollTranNo is not null)
			Group by rt.wCompNo, rt.wAgentCodeIn				
		)
		Insert into @sSettleItemSet
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, v.wChipCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, v.wAgentCodeIn01, 
						v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, v.wIntroducerCodeIn01, 
						v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, 
						v.wCommRate06, v.wCommRate07, v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, 
						v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus
				From TmpAgentList as r
					inner Join eSettleItemSet v on v.wCompNo = r.wCompNo And v.wAgentCodeIn = r.wAgentCodeIn
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)	
	END
	*/
    --------------------------------------------------------------------------------------	
        ELSE
            BEGIN
                IF ( @pAgentCodeIn = '' )
                    BEGIN
		  -- Get All Level Setting
                        INSERT  INTO @sSettleItemSet
                                SELECT  v.RowID ,
                                        v.wItemSetCodeIn ,
                                        v.wCageCodeIn ,
                                        v.wCompNo ,
                                        v.wPeriodCodeIn ,
                                        ISNULL(v.wPlayType, '') ,
                                        v.wChipCode ,
                                        v.wCurrCode ,
                                        v.wSettleType ,
                                        v.wType ,
                                        v.wAgentCodeIn ,
                                        v.wCompCodeIn ,
                                        v.wAgentCodeIn01 ,
                                        v.wAgentCodeIn02 ,
                                        v.wAgentCodeIn03 ,
                                        v.wAgentCodeIn04 ,
                                        v.wAgentCodeIn05 ,
                                        v.wAgentCodeIn06 ,
                                        v.wAgentCodeIn07 ,
                                        v.wAgentCodeIn08 ,
                                        v.wAgentCodeIn09 ,
                                        v.wAgentCodeIn10 ,
                                        v.wIntroducerCodeIn01 ,
                                        v.wIntroducerCodeIn02 ,
                                        v.wRollTypeCode ,
                                        v.wCompCommRate ,
                                        v.wCommRate01 ,
                                        v.wCommRate02 ,
                                        v.wCommRate03 ,
                                        v.wCommRate04 ,
                                        v.wCommRate05 ,
                                        v.wCommRate06 ,
                                        v.wCommRate07 ,
                                        v.wCommRate08 ,
                                        v.wCommRate09 ,
                                        v.wCommRate10 ,
                                        v.wIntroCommRate01 ,
                                        v.wIntroCommRate02 ,
                                        v.wCompDrinkRate ,
                                        v.wDrinkRate01 ,
                                        v.wDrinkRate02 ,
                                        v.wDrinkRate03 ,
                                        v.wDrinkRate04 ,
                                        v.wDrinkRate05 ,
                                        v.wDrinkRate06 ,
                                        v.wDrinkRate07 ,
                                        v.wDrinkRate08 ,
                                        v.wDrinkRate09 ,
                                        v.wDrinkRate10 ,
                                        v.wIntroDrinkRate01 ,
                                        v.wIntroDrinkRate02 ,
                                        v.wLineGrp ,
                                        v.wStatus
                                FROM    @sCompList c
                                        INNER JOIN eSettleItemSet v ON v.wCompNo = c.wCompNo
                                                                       AND v.wCageCodeIn = c.wCageCodeIn
                                WHERE   v.wEffectYearMth <= @pYearMth
                                        AND ( v.wExpireYearMth = ''
                                              OR v.wExpireYearMth >= @pYearMth
                                            );
                    END;
                ELSE
                    BEGIN
		  -- Get All Level Setting
		  ;
                        WITH    TmpAgentList
                                  AS ( SELECT   wAgentCodeIn
                                       FROM     eSettleItemSetLevel s
                                       WHERE    s.wEffectYearMth <= @pYearMth
                                                AND ( s.wExpireYearMth = ''
                                                      OR s.wExpireYearMth >= @pYearMth
                                                    )
                                                AND wLvlAgentCodeIn = @pAgentCodeIn
                                                AND ( @pDnAgentCodeIn = ''
                                                      OR wAgentCodeIn = @pDnAgentCodeIn
                                                    )
                                       GROUP BY wAgentCodeIn
                                     )
                            INSERT  INTO @sSettleItemSet
                                    SELECT  v.RowID ,
                                            v.wItemSetCodeIn ,
                                            v.wCageCodeIn ,
                                            v.wCompNo ,
                                            v.wPeriodCodeIn ,
                                            ISNULL(v.wPlayType, '') ,
                                            v.wChipCode ,
                                            v.wCurrCode ,
                                            v.wSettleType ,
                                            v.wType ,
                                            v.wAgentCodeIn ,
                                            v.wCompCodeIn ,
                                            v.wAgentCodeIn01 ,
                                            v.wAgentCodeIn02 ,
                                            v.wAgentCodeIn03 ,
                                            v.wAgentCodeIn04 ,
                                            v.wAgentCodeIn05 ,
                                            v.wAgentCodeIn06 ,
                                            v.wAgentCodeIn07 ,
                                            v.wAgentCodeIn08 ,
                                            v.wAgentCodeIn09 ,
                                            v.wAgentCodeIn10 ,
                                            v.wIntroducerCodeIn01 ,
                                            v.wIntroducerCodeIn02 ,
                                            v.wRollTypeCode ,
                                            v.wCompCommRate ,
                                            v.wCommRate01 ,
                                            v.wCommRate02 ,
                                            v.wCommRate03 ,
                                            v.wCommRate04 ,
                                            v.wCommRate05 ,
                                            v.wCommRate06 ,
                                            v.wCommRate07 ,
                                            v.wCommRate08 ,
                                            v.wCommRate09 ,
                                            v.wCommRate10 ,
                                            v.wIntroCommRate01 ,
                                            v.wIntroCommRate02 ,
                                            v.wCompDrinkRate ,
                                            v.wDrinkRate01 ,
                                            v.wDrinkRate02 ,
                                            v.wDrinkRate03 ,
                                            v.wDrinkRate04 ,
                                            v.wDrinkRate05 ,
                                            v.wDrinkRate06 ,
                                            v.wDrinkRate07 ,
                                            v.wDrinkRate08 ,
                                            v.wDrinkRate09 ,
                                            v.wDrinkRate10 ,
                                            v.wIntroDrinkRate01 ,
                                            v.wIntroDrinkRate02 ,
                                            v.wLineGrp ,
                                            v.wStatus
                                    FROM    TmpAgentList AS r
                                            INNER JOIN eSettleItemSet v ON v.wAgentCodeIn = r.wAgentCodeIn
                                            INNER JOIN @sCompList c ON c.wCompNo = v.wCompNo
                                                                       AND c.wCageCodeIn = v.wCageCodeIn
                                    WHERE   v.wEffectYearMth <= @pYearMth
                                            AND ( v.wExpireYearMth = ''
                                                  OR v.wExpireYearMth >= @pYearMth
                                                );
                    END;
            END;
    --- Set all Rate Setting to zero if Status is 'O'
        UPDATE  @sSettleItemSet
        SET     wCompCommRate = 0 ,
                wCommRate01 = 0 ,
                wCommRate02 = 0 ,
                wCommRate03 = 0 ,
                wCommRate04 = 0 ,
                wCommRate05 = 0 ,
                wCommRate06 = 0 ,
                wCommRate07 = 0 ,
                wCommRate08 = 0 ,
                wCommRate09 = 0 ,
                wCommRate10 = 0 ,
                wIntroCommRate01 = 0 ,
                wIntroCommRate02 = 0 ,
                wCompDrinkRate = 0 ,
                wDrinkRate01 = 0 ,
                wDrinkRate02 = 0 ,
                wDrinkRate03 = 0 ,
                wDrinkRate04 = 0 ,
                wDrinkRate05 = 0 ,
                wDrinkRate06 = 0 ,
                wDrinkRate07 = 0 ,
                wDrinkRate08 = 0 ,
                wDrinkRate09 = 0 ,
                wDrinkRate10 = 0 ,
                wIntroDrinkRate01 = 0 ,
                wIntroDrinkRate02 = 0
        WHERE   wStatus = 'O';
    ------------------------------------------------------------------------------------------------------
    -- Get Default (too slow)
    --Insert into @sSettleItemSet
    --Select s.RowID, s.wItemSetCodeIn, s.wCompNo, s.wPeriodCodeIn, s.wChipCode, s.wSettleType, s.wType, s.wAgentCodeIn, s.wCompCodeIn, s.wAgentCodeIn01, 
    --			s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, s.wIntroducerCodeIn01, 
    --			s.wIntroducerCodeIn02, s.wRollTypeCode, v.wCompCommRate, v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, 
    --			v.wCommRate06, v.wCommRate07, v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, 
    --			v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, v.wIntroDrinkRate01, v.wIntroDrinkRate02, 
    --			s.wLineGrp, 'C'
    --	From @sSettleItemSet s
    --		Left Join eSettleItemSet v on v.wCompNo=s.wCompNo And v.wRollTypeCode = s.wRollTypeCode And v.wLineGrp = s.wLineGrp
    --	Where s.wStatus ='O' And
    --		  v.wType='D' And (v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))			  
    ------------------------------------------------------------------------------------------------------
    -- Level 0
        INSERT  INTO @sRateList
                SELECT  s.wCageCodeIn ,
                        s.wCompNo ,
                        s.wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        s.wAgentCodeIn ,
                        s.wCompCodeIn ,
                        ISNULL(s.wCompCommRate, 0) / @sBase ,
                        ISNULL(s.wCompDrinkRate, 0) / @sBase
                FROM    @sSettleItemSet s
                WHERE   s.wCompCodeIn != ''; --And (wCompCommRate <> 0  or wCompDrinkRate <>0)
    -- Level 1
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn01 ,
                        ISNULL(wCommRate01, 0) / @sBase ,
                        ISNULL(wDrinkRate01, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn01 != ''; --And (wCommRate01 <> 0  or wDrinkRate01 <>0)
    -- Level 2
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn02 ,
                        ISNULL(wCommRate02, 0) / @sBase ,
                        ISNULL(wDrinkRate02, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn02 != ''; --And (wCommRate02 <> 0  or wDrinkRate02 <>0)
    -- Level 3
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn03 ,
                        ISNULL(wCommRate03, 0) / @sBase ,
                        ISNULL(wDrinkRate03, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn03 != ''; --And (wCommRate03 <> 0  or wDrinkRate03 <>0)
    -- Level 4
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn04 ,
                        ISNULL(wCommRate04, 0) / @sBase ,
                        ISNULL(wDrinkRate04, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn04 != ''; --And (wCommRate04 <> 0  or wDrinkRate04 <>0)
    -- Level 5
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn05 ,
                        ISNULL(wCommRate05, 0) / @sBase ,
                        ISNULL(wDrinkRate05, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn05 != ''; --And (wCommRate05 <> 0  or wDrinkRate05 <>0)
    -- Level 6
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn06 ,
                        ISNULL(wCommRate06, 0) / @sBase ,
                        ISNULL(wDrinkRate06, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn06 != ''; --And (wCommRate06 <> 0  or wDrinkRate06 <>0)
    -- Level 7
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn07 ,
                        ISNULL(wCommRate07, 0) / @sBase ,
                        ISNULL(wDrinkRate07, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn07 != ''; --And (wCommRate07 <> 0  or wDrinkRate07 <>0)
    -- Level 8
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn08 ,
                        ISNULL(wCommRate08, 0) / @sBase ,
                        ISNULL(wDrinkRate08, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn08 != '';
    -- Level 9
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn09 ,
                        ISNULL(wCommRate09, 0) / @sBase ,
                        ISNULL(wDrinkRate09, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn09 != '';
    -- Level 10
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wAgentCodeIn10 ,
                        ISNULL(wCommRate10, 0) / @sBase ,
                        ISNULL(wDrinkRate10, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wAgentCodeIn10 != '';
    -- Introducer 01
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wIntroducerCodeIn01 ,
                        ISNULL(wIntroCommRate01, 0) / @sBase ,
                        ISNULL(wIntroDrinkRate01, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wIntroducerCodeIn01 != ''; --And (wIntroCommRate01 <> 0  or wIntroDrinkRate01 <>0)
    -- Introducer 02
        INSERT  INTO @sRateList
                SELECT  wCageCodeIn ,
                        wCompNo ,
                        wRollTypeCode ,
                        wPlayType ,
                        wChipCode ,
                        wCurrCode ,
                        wAgentCodeIn ,
                        wIntroducerCodeIn02 ,
                        ISNULL(wIntroCommRate02, 0) / @sBase ,
                        ISNULL(wIntroDrinkRate02, 0) / @sBase
                FROM    @sSettleItemSet
                WHERE   wIntroducerCodeIn02 != ''; --And (wIntroCommRate02 <> 0  or wIntroDrinkRate02 <>0)
    ---
    ------------------------------------------------------------------------------------------------------
    -- Update @sRateList set wCommRate = (isnull(wCommRate,0)/@sBase), wDrinkRate = (isnull(wDrinkRate,0)/@sBase)
        IF ( @pDnAgentCodeIn != '' )
            BEGIN
                DELETE  @sRateList
                WHERE   wAgentCodeIn != @pDnAgentCodeIn;
            END;
        IF ( @pGetAll != 'NT' )
            BEGIN
                IF ( @pAgentCodeIn != '' )
                    BEGIN
                        DELETE  @sRateList
                        WHERE   wLvlAgentCodeIn != @pAgentCodeIn;
                    END;
            END;
        ELSE
            BEGIN
                DELETE  @sRateList
                WHERE   wLvlAgentCodeIn != wAgentCodeIn;
            END;

        WITH    cteCompany
                  AS ( SELECT   mc.wCompNo ,
                                cg.wCageCodeIn ,
                                mc.wLocationGrp
                       FROM     dbo.mCompany mc
                                INNER JOIN dbo.mCage cg ON cg.wCompNo = mc.wCompNo
                       WHERE    mc.wLocationGrp NOT IN ( 'philip01', 'philip02' )
                     )
            UPDATE  fn
            SET     wPlayType = '' ,
                    wChipCode = '' ,
                    wCurrCode = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurrCode
                                     ELSE ''
                                END
            FROM    @sRateList fn
                    INNER JOIN cteCompany mc ON mc.wCompNo = fn.wCompNo
                                                AND mc.wCageCodeIn = fn.wCageCodeIn;


        DELETE  FROM @sRateList
        WHERE   wCompNo IN ( SELECT wCompNo
                             FROM   dbo.mCompany
                             WHERE  wLocationGrp IN ( 'philip01', 'philip02' ) )
                AND ISNULL(wPlayType, '') = '';
    --WHERE wLocationGrp = 'mac01'

    --Tmp Edit For 查數易
    --DELETE 
    --FROM @sRateList WHERE wCompNo IN (SELECT wCompNo FROM  dbo.mCompany
    --WHERE wLocationGrp = 'mac01') AND wCurrCode = 'CNY'

        RETURN;
    END;




GO
