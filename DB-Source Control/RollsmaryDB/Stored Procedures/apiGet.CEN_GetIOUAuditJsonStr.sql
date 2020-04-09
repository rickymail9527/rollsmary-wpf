SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CEN_GetIOUAuditJsonStr]
AS
    BEGIN
		
        DECLARE @_Xml AS XML ,
            @_tmpJsonStr AS NVARCHAR(MAX),
			@_JunketCode AS VARCHAR(36);

		SET @_JunketCode = (SELECT wValue From mSysTable Where wItemCode = 'CENTROID_JUNKET_CODE');
            
        SET @_Xml = ( SELECT    agent.wRefNo AS marker_refno ,
                                agent.wCurrCode AS currency ,
                                agent.wAmount AS amount ,
                                agent.wOutstanding AS outstanding ,
                                tran_cnt = ISNULL(cntIOU.tranCnt, cntSIOU.tranCnt)
                      FROM      dbo.mAgentIOU agent
                                LEFT JOIN ( SELECT ioucnt.wRefNo ,
                                                    COUNT(1) AS tranCnt
                                             FROM   dbo.eIOUTran ioucnt
                                             GROUP BY ioucnt.wRefNo
                                           ) cntIOU ON cntIOU.wRefNo = agent.wRefNo AND agent.wMType IN ('IOU')
                                LEFT JOIN (SELECT ioucnt.wRefNo ,
                                                    COUNT(1) AS tranCnt
                                             FROM   dbo.eSpecialIOUTran ioucnt
                                             GROUP BY ioucnt.wRefNo                              
                                ) cntSIOU ON cntSIOU.wRefNo = agent.wRefNo AND agent.wMType NOT IN ('IOU')
                      WHERE     
                      	agent.wMType != 'CH'
                      AND
                      	agent.wAmount > 0
                    FOR
                      XML PATH('marker')
                    );
        SELECT  @_tmpJsonStr = dbo.fn_XmlToJson(@_Xml);
        SET @_Xml = ( SELECT    @_JunketCode AS junket_code ,
                                '<!--Marker-->' AS marker
                    FOR
                      XML PATH('daily_marker_audit')
                    );
        SELECT  @_tmpJsonStr = REPLACE(dbo.fn_XmlToJson(@_Xml),
                                       '"<!--Marker-->"',
                                       '[' + @_tmpJsonStr + ']');
        SELECT  @_tmpJsonStr AS wJsonStr;
    END;
GO
GRANT EXECUTE ON  [apiGet].[CEN_GetIOUAuditJsonStr] TO [ITUserSU]
GO
