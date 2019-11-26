SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthEndRptForeignRolling_V2]
    (
      /*	
		exec spqGetMthEndRptForeignRolling_V2 '201405', '1000010180','aust01'
		
	*/@pYearMth VARCHAR(6) ,
      @pAgentCodeIn VARCHAR(14) ,
      @pLocationGrp VARCHAR(15) = ''
	)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sYear VARCHAR(4);
        DECLARE @sMonth VARCHAR(2);

        SELECT  @sYear = LEFT(@pYearMth, 4);
        SELECT  @sMonth = RIGHT(@pYearMth, 2);

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
        DECLARE @sTable VARCHAR(50) ,
            @sDateTime VARCHAR(20) ,
            @sUseArchRollTran VARCHAR(1);

        SET @sTable = 'eRollTran';
        SET @sDateTime = CONCAT(@pYearMth, '01');
        EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
            @pDateTime = @sDateTime, -- varchar(20)
            @pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;
        WITH    cteAllRollTran
                  AS ( SELECT   RowID ,
                                wAgentCodeIn ,
                                wTranNo ,
                                wCompNo ,
                                wShowType
                       FROM     arch.vwRollTran WITH ( NOLOCK )
                       WHERE    @sUseArchRollTran = 'Y'
                       UNION ALL
                       SELECT   RowID ,
                                wAgentCodeIn ,
                                wTranNo ,
                                wCompNo ,
                                wShowType
                       FROM     dbo.eRollTran WITH ( NOLOCK )
                     ),
                cteAllRollTranDtl
                  AS ( SELECT   RowID ,
                                wAgentCodeIn ,
                                wCurrCode ,
                                wTranNo ,
                                wYear ,
                                wMonth
                       FROM     arch.vwRollTranDtl WITH ( NOLOCK )
                       WHERE    @sUseArchRollTran = 'Y'
                       UNION ALL
                       SELECT   RowID ,
                                wAgentCodeIn ,
                                wCurrCode ,
                                wTranNo ,
                                wYear ,
                                wMonth
                       FROM     dbo.eRollTranDtl WITH ( NOLOCK )
                     ),
                cteAllRollTranDtlRatio
                  AS ( SELECT   wRollTypeCode ,
                                wReferRID ,
                                wRollRatio
                       FROM     dbo.eRollTranDtlRatio AS ertdr
                       UNION ALL
                       SELECT   wRollTypeCode ,
                                wReferRID ,
                                wRollRatio
                       FROM     arch.vwRollTranDtlRatio AS vrtdr
                       WHERE    @sUseArchRollTran = 'Y'
                     )
            SELECT  ertd.wAgentCodeIn ,
		-- IOU = IOU + CIOU
                    ( CASE WHEN ertdr.wRollTypeCode IN ( 'I', 'CI' ) THEN 'I'
                           ELSE ertdr.wRollTypeCode
                      END ) AS wRollTypeCode ,
                    ertd.wCurrCode ,
                    SUM(ertdr.wRollRatio) AS wRollRatio
            FROM    cteAllRollTran ert
                    INNER JOIN cteAllRollTranDtl ertd ON ert.wTranNo = ertd.wTranNo
                    INNER JOIN cteAllRollTranDtlRatio ertdr ON ertd.RowID = ertdr.wReferRID
                    INNER JOIN dbo.mAgentLevel mal ON ert.wAgentCodeIn = mal.wAgentCodeIn
                                                      AND ( wEffectYearMth <= @pYearMth
                                                            AND ( wExpireYearMth = ''
                                                              OR wExpireYearMth >= @pYearMth
                                                              )
                                                          )
                                                      AND mal.wLvlAgentCodeIn = @pAgentCodeIn
                    INNER JOIN dbo.mCompany mc ON ert.wCompNo = mc.wCompNo
            WHERE   ( ( mc.wLocationGrp IN ( 'philip01', 'philip02' )
                        AND @pLocationGrp = 'philip02'
                      )
                      OR ( mc.wLocationGrp = @pLocationGrp
                           AND @pLocationGrp <> 'philip02'
                         )
                    )
                    AND ertd.wYear = @sYear
                    AND ertd.wMonth = @sMonth
                    AND ISNULL(ert.wShowType, '') IN ( '', 'E' )
		--AND ertdr.wRollTypeCode != 'CI'
            GROUP BY ertd.wAgentCodeIn ,
                    ( CASE WHEN ertdr.wRollTypeCode IN ( 'I', 'CI' ) THEN 'I'
                           ELSE ertdr.wRollTypeCode
                      END ) ,
                    ertd.wCurrCode;
    END;
GO
