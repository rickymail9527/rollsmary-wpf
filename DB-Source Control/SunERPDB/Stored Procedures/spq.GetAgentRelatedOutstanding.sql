SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentRelatedOutstanding]
(   @pRefNo AS       VARCHAR(30),  -- ATA / BTA
    @pAgentCodeIn AS NVARCHAR(14), -- 實名客人管理; 支援 AGENT 同 AUTH, 如果係AUTH, 會搵番 AUTH 個AGENT戶口
    @pCustomerRid AS BIGINT,       -- 實名客人管理
    @pErrCode        INT           OUTPUT,
    @pErrMsg         NVARCHAR(200) OUTPUT
)
AS

--DECLARE 

--@pRefNo AS       VARCHAR(30) = 'ATA2109030003', 
--@pAgentCodeIn AS NVARCHAR(14) = '',
--@pCustomerRid AS BIGINT = 0,      
--@pErrCode        INT          ,
--@pErrMsg         NVARCHAR(200)


BEGIN
    /*
	OP#41302, [帳房] 查看關聯M戶口功能

	SourceIdentity/RecIdentity:
		OWNER = 戶主
		BOSS = 幕老
		MDBOSS = MD幕老
		AUTH = 授權人
		PIT_CUST = 場面實名客 (客人)
		CHIP_CR = 提款人
		CHIP_CS = 存款人
		IOU = 借款人
		CENTRE = 出碼人

	RecCategory:
		RELATED_AGENT = 相關戶口; 條件: 名 + ID/DOB
		RELATED_AGENT_CUST = 相關戶口客人; 條件: 名+ID

	PS:
		RELATED_AGENT 先需要 SourceIdentity, SourceName
		RELATED_AGENT_CUST 先需要 OutstandingHKD, DayPassed

	--------------------------------------------------------------------------
	Source:
	#1.1 戶主|幕佬|授權人中的授權人
	#1.2 場面客人
	#1.3 出碼人, 借款人, 提卡, 存款人

	flag:
	#IsSameIDNo --OP#44837, 關聯欠M證件檢查優化，先清括號字符再做檢查
	#IsSameDOB

	相關戶口 RELATED_AGENT：
	#2.1 Search mAgent
	同CName && ( IsSameIDNo || IsSameDOB ) && wAgentLevel > 2 && 戶主|幕佬|授權人中的授權人 && not source
	+
	#2.2 Search eAgentRelation
	**關聯對象在外團線(V, Q, OW, S)簽碼不要顯示


	相關戶口客人 RELATED_AGENT_CUST：
	#3.1 Search 借款人
	eIOUTran.wTranType 有 'O' && mAgentIOU.wMType = 'IOU' && 同wCustCName && IsSameIDNo 
	** 客人名exclude以下情況:    2字 - [*總], [*哥], [*姐]    3/4字 - [*先生], [*小姐], [*老闆]
	+
	#3.2 關聯欠M訊息優化 add customer related agent to search customer
	場面客 搵相關實名客人 || 用ATA 出碼人搵實名客
	** 相關agent wAgentLevel > 2 && 關聯對象在外團線(V, Q, OW, S)簽碼不要顯示		

	#4.0 OP#44317 新增授權人條件, filter out same agent different role match case
	#5 最後 Result:
	{
		wRecCategory,
		wSourceAgentCodeIn,
		wSourceAgentCode,
		wSourceAgentCode_Display,
		wSourceAgentCName,
		wSourceIdentity,
		wSourceCName,
		wAgentCodeIn,
		wAgentCode,
		wAgentCode_Display,
		wRelatedCName,
		wIDNo,
		wBirthDate,
		wAgentType,               --mAgent.wAgentType, 因為有AUTH, 所以要使用戶口本身的身份
		wRecIdentity,
		wIsSameIDNo,
		wIsSameDOB,
		wIsManual,
		wOutstandingHKD,
		wDayPassed,
		wRefRid
	}
	** sourece.AgentCode NOT LIKE N'舊%'
	-----------------------------------------------------------------------------
	*/
    SET NOCOUNT ON;

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();
    /*
	DECLARE @sRtn TABLE
	(
		wRecCategory             VARCHAR(50)    DEFAULT 'RELATED_AGENT',
		wSourceAgentCodeIn       VARCHAR(14),  -- Header 右上角 Agent
		wSourceAgentCode         NVARCHAR(20), -- Header 右上角 Agent
		wSourceAgentCode_Display NVARCHAR(30), -- Header 右上角 Agent
		wSourceAgentCName        NVARCHAR(50), -- Header 右上角 Agent
		wSourceIdentity          VARCHAR(20),  -- 關聯條件身份
		wSourceCName             NVARCHAR(50),
		wAgentCodeIn             VARCHAR(14),
		wAgentCode               NVARCHAR(20),
		wAgentCode_Display       NVARCHAR(30),
		wRelatedCName            NVARCHAR(50),
		wIDNo                    VARCHAR(50),
		wBirthDate               DATE,
		wAgentType               VARCHAR(15),
		wRecIdentity             VARCHAR(15),  -- 關聯戶口身份
		wIsSameIDNo              VARCHAR(1)     DEFAULT 'N',
		wIsSameDOB               VARCHAR(1)     DEFAULT 'N',
		wIsManual                VARCHAR(1)     DEFAULT 'N',
		wOutstandingHKD          NUMERIC(18, 4) DEFAULT 0,
		wDayPassed               INT,
		wRefRid					 BIGINT
	);
	SELECT * FROM @sRtn sr
	RETURN
	--*/

    CREATE TABLE #sResult
    (
        RecCategory             VARCHAR(50)    DEFAULT 'RELATED_AGENT',
        SourceAgentCodeIn       VARCHAR(14),  -- Header 右上角 Agent
        SourceAgentCode         NVARCHAR(20), -- Header 右上角 Agent
        SourceAgentCode_Display NVARCHAR(30), -- Header 右上角 Agent
        SourceAgentCName        NVARCHAR(50), -- Header 右上角 Agent
        SourceIdentity          VARCHAR(20),  -- 關聯條件身份
        SourceCName             NVARCHAR(50),
        AgentCodeIn             VARCHAR(14),
        AgentCode               NVARCHAR(20),
        AgentCode_Display       NVARCHAR(30),
        RelatedCName            NVARCHAR(50),
        IDNo                    VARCHAR(50),
        BirthDate               DATE,
        AgentType               VARCHAR(15),
        RecIdentity             VARCHAR(15),  -- 關聯戶口身份
        IsSameIDNo              VARCHAR(1)     DEFAULT 'N',
        IsSameDOB               VARCHAR(1)     DEFAULT 'N',
        IsManual                VARCHAR(1)     DEFAULT 'N',
        OutstandingHKD          NUMERIC(18, 4) DEFAULT 0,
        DayPassed               INT,
		RefRid					BIGINT
    );


    CREATE TABLE #sTmpSourceData
    (
        CentreRefNo    VARCHAR(30),
        RefRid         BIGINT,
        RefTbl         NVARCHAR(30),
        SourceIdentity VARCHAR(20),
        CName          NVARCHAR(50),
        NickName       NVARCHAR(50),
        IDNo           VARCHAR(30),
        IDType         VARCHAR(10),
        BirthDate      DATE
    );

    BEGIN TRY

        -- ParamIn validation
        BEGIN
            IF (
                   ISNULL(@pRefNo, '') <> ''
                   AND
                   (
                       ISNULL(@pAgentCodeIn, '') <> ''
                       OR ISNULL(@pCustomerRid, 0) <> 0
                   )
               )
            BEGIN
                SET @pErrCode = 901;
                SET @pErrMsg = N'不能同時查詢"ATA / BTA"和"實名客人管理"';
                RAISERROR(@pErrMsg, 16, 1);
            END;

            IF ISNULL(@pAgentCodeIn, '') <> ''
               AND ISNULL(@pCustomerRid, 0) <> 0
               AND NOT EXISTS
            (
                SELECT 1
                FROM dbo.CustomerRelate AS cr
                WHERE cr.AgentCodeIn = @pAgentCodeIn
                      AND cr.CustomerRID = @pCustomerRid
                      AND cr.RecStatus = 'A'
            )
            BEGIN
                SET @pErrCode = 902;
                SET @pErrMsg = N'輸入的Agent和Customer沒有關聯';
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;

        -- RollingCentreDtl - ATA / BTA
        BEGIN
            SELECT erc.wRefNo AS CentreRefNo,
                   erc.wAgentCodeIn,
                   erc.wCustomerRid,
                   ercd.RowID,
                   ercd.wBatchGuid,
                   ercd.wGuid,
                   ercd.wRefRid,
                   ercd.wRefNo,
                   ercd.wType,
                   ercd.wTranType,
                   ercd.wCurrCode,
                   ercd.wAmount,
                   ercd.wTotSetAmt,
                   ercd.wSourceType,
                   ercd.wStatus
            INTO #sRollingCentreDtl
            FROM RollsMary.dbo.eRollingCentre          AS erc
            INNER JOIN RollsMary.dbo.eRollingCentreDtl AS ercd
                ON ercd.wBatchGuid = erc.wBatchGuid
            WHERE ercd.wStatus <> 'L'
                  AND
                  (
                      ercd.wType = 'ROLLING'
                      OR ercd.wType LIKE '%ECHIP%'
                      OR ercd.wType LIKE '%EIOU%'
                  )
                  AND ercd.wRefRid <> 0
                  AND erc.wRefNo <> ''
                  AND (erc.wRefNo = @pRefNo
                      --OR ISNULL(@pRefNo, '') = ''
                      );
        END;

        --SELECT *
        --FROM #sRollingCentreDtl;

        -- Related Agent, Header 右上角 Agent
        BEGIN;
            WITH cteData AS
            (
                -- ATA / BTA
				SELECT srcd.CentreRefNo,
					   ma.*
				FROM #sRollingCentreDtl         AS srcd
				INNER JOIN Rollsmary.dbo.mAgent AS ma
					ON ma.wAgentCodeIn = srcd.wAgentCodeIn
				UNION
				SELECT ebpt.wRefNo,
					   ma.*
				FROM Rollsmary.dbo.eBPlayTran   AS ebpt
				INNER JOIN Rollsmary.dbo.mAgent AS ma
					ON ma.wAgentCodeIn = ebpt.wAgentCodeIn
				WHERE ebpt.wRefNo = @pRefNo
				UNION
				-- 實名客人管理
				SELECT '' AS CentreRefNo,
					   ma.*
				FROM RollsMary.dbo.mAgent AS ma
				WHERE ma.wType = 'AGENT'
					  AND ma.wAgentCodeIn = @pAgentCodeIn
				UNION
				-- 用授權人搵番個戶口
				SELECT '' AS CentreRefNo,
					   ma.*
				FROM RollsMary.dbo.mAgent       AS ma
				INNER JOIN RollsMary.dbo.mAgent AS auth
					ON ma.wAgentCodeIn = auth.wUpLvlAgentCodeIn
				WHERE auth.wType = 'AUTH'
					  AND auth.wAgentCodeIn = @pAgentCodeIn
            )
            SELECT *
            INTO #sTmpAgent
            FROM cteData;
        END;

        --SELECT srca.CentreRefNo,
        --       srca.wAgentCodeIn,
        --       srca.wAgentCode,
        --       srca.wAgentCode_Display,
        --       srca.wCName,
        --       srca.wIDNo,
        --       srca.wBirthDate
        --FROM #sTmpAgent AS srca;

        -- #1.1 Source 戶主|幕佬|授權人中的授權人
        BEGIN;
            WITH cteAuth AS
            (
                SELECT ag.CentreRefNo,
                       auth.*
                FROM #sTmpAgent                 AS ag
                INNER JOIN RollsMary.dbo.mAgent AS auth
                    ON auth.wUpLvlAgentCodeIn = ag.wAgentCodeIn
                WHERE auth.wType = 'AUTH'
                      AND auth.wAuthIdentity IN ( /*'Owner',*/ 'MDBoss', 'Boss', 'AUTH' ) -- OP#44317 新增授權人條件
                      AND ag.wStatus <> 'T'
                      AND auth.wStatus <> 'T'
            ),
                 cteResult AS
            (
                SELECT ag.CentreRefNo,
                       ag.RowID,
                       ag.wAgentCodeIn,
                       ag.wCName,
                       ag.wNickName,
                       ISNULL(ag.wAuthIdentity, 'OWNER') AS wType,
                       ag.wIDNo,
                       ag.wIDType,
                       ag.wBirthDate
                FROM #sTmpAgent AS ag
                UNION
                SELECT bs.CentreRefNo,
                       bs.RowID,
                       bs.wAgentCodeIn,
                       bs.wCName,
                       bs.wNickName,
                       bs.wAuthIdentity,
                       bs.wIDNo,
                       bs.wIDType,
                       bs.wBirthDate
                FROM cteAuth AS bs
            )
            INSERT INTO #sTmpSourceData
            (
                CentreRefNo,
                RefRid,
                RefTbl,
                SourceIdentity,
                CName,
                NickName,
                IDNo,
                IDType,
                BirthDate
            )
            SELECT r.CentreRefNo,
                   r.RowID,
                   'mAgent',
                   r.wType,
                   r.wCName,
                   r.wNickName,
                   r.wIDNo,
                   r.wIDType,
                   r.wBirthDate
            FROM cteResult AS r;
        END;

        -- #1.2 Source 場面客人
        BEGIN
            INSERT INTO #sTmpSourceData
            (
                CentreRefNo,
                RefRid,
                RefTbl,
                SourceIdentity,
                CName,
                NickName,
                IDNo,
                IDType,
                BirthDate
            )
            -- ATA / BTA
            SELECT srcd.CentreRefNo,
                   ptc.ReferRID,
                   'Customer',
                   'PIT_CUST',
                   c.CustName,
                   c.NickName,
                   ci.IDNo,
                   ci.IDType,
                   c.BirthDate
            FROM #sRollingCentreDtl           AS srcd
            INNER JOIN SUNERP.dbo.PitTran     AS pt
                ON pt.RollTranNo = srcd.wRefNo
            INNER JOIN SUNERP.dbo.PitTranCust AS ptc
                ON ptc.PitTranRID = pt.RowID
                   AND ptc.IsCust = 'Y'
            INNER JOIN SUNERP.dbo.Customer    AS c
                ON c.RowID = ptc.ReferRID
                   AND c.RecStatus = 'A'
            LEFT JOIN SUNERP.dbo.CustomerID   AS ci
                ON ci.CustomerRID = c.RowID
                   AND ci.RecStatus = 'A'
            WHERE srcd.wType LIKE '%ROLLING%'
            UNION
            -- 實名客人管理
            SELECT '',
                   c.RowID,
                   'Customer',
                   'PIT_CUST',
                   c.CustName,
                   c.NickName,
                   ci.IDNo,
                   ci.IDType,
                   c.BirthDate
            FROM dbo.Customer               AS c
            LEFT JOIN SUNERP.dbo.CustomerID AS ci
                ON ci.CustomerRID = c.RowID
            WHERE c.RowID = @pCustomerRid;
        END;

        -- #1.3 Source 出碼人, 借款人, 提卡, 存款人
        BEGIN;
            WITH cteOldCustSource AS
            (
                SELECT srcd.CentreRefNo,
                       srcd.wCustomerRid,
                       'CENTRE' AS SourceIdentity
                FROM #sRollingCentreDtl AS srcd
                UNION
                SELECT srcd.CentreRefNo,
                       ect.wCustomerRid,
                       CONCAT('CHIP', '_', ect.wTranType) AS SourceIdentity
                FROM #sRollingCentreDtl           AS srcd
                LEFT JOIN RollsMary.dbo.eChipTran AS ect
                    ON ect.wGuid = srcd.wGuid
                WHERE srcd.wType LIKE '%ECHIP%'
                UNION
                SELECT srcd.CentreRefNo,
                       eit.wCustomerRid,
                       'IOU' AS SourceIdentity
                FROM #sRollingCentreDtl          AS srcd
                LEFT JOIN RollsMary.dbo.eIOUTran AS eit
                    ON eit.wGuid = srcd.wGuid
                WHERE srcd.wType LIKE '%EIOU%'
                UNION
                SELECT srcd.CentreRefNo,
                       esit.wCustomerRid,
                       'IOU' AS SourceIdentity
                FROM #sRollingCentreDtl                 AS srcd
                LEFT JOIN RollsMary.dbo.eSpecialIOUTran AS esit
                    ON esit.wGuid = srcd.wGuid
                WHERE srcd.wType LIKE '%EIOU%'
            )
            INSERT INTO #sTmpSourceData
            (
                CentreRefNo,
                RefRid,
                RefTbl,
                SourceIdentity,
                CName,
                NickName,
                IDNo,
                IDType,
                BirthDate
            )
            SELECT cs.CentreRefNo,
                   cs.wCustomerRid,
                   'mCustomer',
                   cs.SourceIdentity,
                   mc.wCustCName,
                   mc.wNickName,
                   mc.wIDNo,
                   mc.wIDType,
                   mc.wBirthDate
            FROM cteOldCustSource              AS cs
            INNER JOIN RollsMary.dbo.mCustomer AS mc
                ON mc.RowID = cs.wCustomerRid
            WHERE ISNULL(cs.wCustomerRid, 0) <> 0;
        END;

        --SELECT *
        --FROM #sTmpSourceData AS stsd
        --ORDER BY stsd.CName;

        /****************************************************************************
			開始 Search
		****************************************************************************/

        -- #2.1 Search mAgent
        BEGIN
            INSERT INTO #sResult
            (
                SourceIdentity,
                SourceCName,
                AgentCodeIn,
                AgentCode,
                AgentCode_Display,
                RelatedCName,
                IDNo,
                BirthDate,
                AgentType,
                RecIdentity,
                IsSameIDNo,
                IsSameDOB
            )
            SELECT DISTINCT
                   stcd.SourceIdentity,
                   stcd.CName,
                   IIF(ma.wType = 'AUTH', ma.wUpLvlAgentCodeIn, ma.wAgentCodeIn), -- 如果係AUTH, 要用番戶口果個 AgentCodeIn
                   ma.wAgentCode,
                   ma.wAgentCode_Display,
                   ma.wCName,
                   ma.wIDNo,
                   ma.wBirthDate,
                   ma.wAgentType,
                   ISNULL(ma.wAuthIdentity, 'OWNER'),
                   IIF((REPLACE(REPLACE(ma.wIDNo, '(',''),')','') = REPLACE(REPLACE(stcd.IDNo, '(',''),')','') ) AND ISNULL(stcd.IDNo, '') <> '', 'Y', 'N'),--OP#44837, 關聯欠M證件檢查優化，先清括號字符再做檢查
				   -- IIF(ma.wIDNo = stcd.IDNo AND ISNULL(stcd.IDNo, '') <> '', 'Y', 'N'),
                   IIF(ma.wBirthDate = stcd.BirthDate AND ISNULL(stcd.BirthDate, '') <> '', 'Y', 'N')
            FROM #sTmpSourceData            AS stcd
            INNER JOIN RollsMary.dbo.mAgent AS ma
                ON ma.wCName = stcd.CName
                   AND
                   (
                       (
                           --ma.wIDNo = stcd.IDNo
                           REPLACE(REPLACE(ma.wIDNo, '(',''),')','') = REPLACE(REPLACE(stcd.IDNo, '(',''),')','') --OP#44837, 關聯欠M證件檢查優化，先清括號字符再做檢查
                           AND ISNULL(stcd.IDNo, '') <> ''
                       )
                       OR
                       (
                           ma.wBirthDate = stcd.BirthDate
                           AND ISNULL(stcd.BirthDate, '') <> ''
                       )
                   )
            WHERE ma.wStatus <> 'T'
                  AND ma.wAgentLevel > 2
                  AND
                  (
                      ma.wType = 'AGENT' -- 戶主
                      OR
                      (
                          ma.wType = 'AUTH'
                          AND ma.wAuthIdentity IN ( /*'Owner',*/ 'MDBoss', 'Boss', 'AUTH' ) -- 幕佬, OP#44317 新增授權人條件
                      )
                  )
                  AND NOT EXISTS -- Filter 走同 Source 一樣既 Record
            (
                SELECT 1
                FROM #sTmpSourceData AS s
                WHERE s.RefTbl = 'mAgent'
                      AND s.RefRid = ma.RowID
            );
        END;

        -- Search SUNERP.dbo.Customer 
        --BEGIN;
        --    WITH cteCustInfo AS
        --    (
        --        SELECT c.RowID,
        --               c.CustName,
        --               ci.IDNo,
        --               ci.IDType,
        --               c.BirthDate
        --        FROM SUNERP.dbo.Customer        AS c
        --        LEFT JOIN SUNERP.dbo.CustomerID AS ci
        --            ON ci.CustomerRID = c.RowID
        --        WHERE c.RecStatus = 'A'
        --              AND ci.RecStatus = 'A'
        --    )
        --    INSERT INTO #sResult
        --    (
        --        SourceIdentity,
        --        AgentCodeIn,
        --        AgentCode,
        --        AgentCode_Display,
        --        CName,
        --        IDNo,
        --        BirthDate,
        --        AgentType,
        --        RecType,
        --        IsSameIDNo,
        --        IsSameDOB
        --    )
        --    SELECT DISTINCT
        --           stcd.SourceIdentity,
        --           '',
        --           '',
        --           '',
        --           cif.CustName,
        --           cif.IDNo,
        --           cif.BirthDate,
        --           '',
        --           'PIT_CUST',
        --           IIF(cif.IDNo = stcd.IDNo AND ISNULL(stcd.IDNo, '') <> '', 'Y', 'N'),
        --           IIF(cif.BirthDate = stcd.BirthDate AND ISNULL(stcd.BirthDate, '') <> '', 'Y', 'N')
        --    FROM #sTmpSourceData            AS stcd
        --    INNER JOIN cteCustInfo          AS cif
        --        ON cif.CustName = stcd.CName
        --           AND
        --           (
        --               (
        --                   cif.IDNo = stcd.IDNo
        --                   AND ISNULL(stcd.IDNo, '') <> ''
        --               )
        --               OR
        --               (
        --                   cif.BirthDate = stcd.BirthDate
        --                   AND ISNULL(stcd.BirthDate, '') <> ''
        --               )
        --           )
        --    INNER JOIN Rollsmary.dbo.mAgent AS ma
        --        ON ma.wAgentCodeIn = @pAgentCodeIn
        --    WHERE NOT EXISTS -- Filter 走同 Source 一樣既 Record
        --    (
        --        SELECT 1
        --        FROM #sTmpSourceData AS s
        --        WHERE s.RefTbl = 'Customer'
        --              AND s.RefRid = cif.RowID
        --    );
        --END;

        -- #2.2 Search 相關戶口 eAgentRelation
        BEGIN;
            WITH cteAllAgentRelation AS
            (
                SELECT ear.wRelation,
                       ear.wRelateAgentCodeIn,
                       ear.wAgentCodeIn,
                       ear.wStatus
                FROM #sTmpAgent                         AS ag
                INNER JOIN RollsMary.dbo.eAgentRelation AS ear
                    ON ear.wAgentCodeIn = ag.wAgentCodeIn
                WHERE ear.wStatus = 'A'
                      AND ear.wRelation IN ( 'AGENT' )
            ),
                 cteAllAgentRelation_Reverse AS
            (
                SELECT ear.wRelation,
                       ear.wRelateAgentCodeIn,
                       ear.wAgentCodeIn,
                       ear.wStatus
                FROM #sTmpAgent                         AS ag
                INNER JOIN RollsMary.dbo.eAgentRelation AS ear
                    ON ear.wRelateAgentCodeIn = ag.wAgentCodeIn
                WHERE ear.wStatus = 'A'
                      AND ear.wRelation IN ( 'AGENT' )
            ),
                 cteResult AS
            (
                SELECT 'OWNER' AS SourceIdentity,
                       rlta.wAgentCodeIn,
                       rlta.wAgentCode,
                       rlta.wAgentCode_Display,
                       rlta.wCName,
                       rlta.wIDNo,
                       rlta.wBirthDate,
                       rlta.wAgentType,
                       rlta.wAuthIdentity,
					   rlta.wLineGrp
                FROM cteAllAgentRelation        AS ar
                INNER JOIN RollsMary.dbo.mAgent AS rlta
                    ON rlta.wAgentCodeIn = ar.wRelateAgentCodeIn
                WHERE rlta.wStatus <> 'T'
                UNION
                SELECT 'OWNER' AS SourceIdentity,
                       rlta.wAgentCodeIn,
                       rlta.wAgentCode,
                       rlta.wAgentCode_Display,
                       rlta.wCName,
                       rlta.wIDNo,
                       rlta.wBirthDate,
                       rlta.wAgentType,
                       rlta.wAuthIdentity,
					   rlta.wLineGrp
                FROM cteAllAgentRelation_Reverse AS arr
                INNER JOIN RollsMary.dbo.mAgent  AS rlta
                    ON rlta.wAgentCodeIn = arr.wAgentCodeIn
                WHERE rlta.wStatus <> 'T'
                      AND rlta.wAgentLevel > 2
            )
            INSERT INTO #sResult
            (
                SourceIdentity,
                SourceCName,
                AgentCodeIn,
                AgentCode,
                AgentCode_Display,
                RelatedCName,
                IDNo,
                BirthDate,
                AgentType,
                RecIdentity,
                IsManual
            )
            SELECT r.SourceIdentity,
                   sta.wCName,
                   r.wAgentCodeIn,
                   r.wAgentCode,
                   r.wAgentCode_Display,
                   r.wCName,
                   r.wIDNo,
                   r.wBirthDate,
                   r.wAgentType,
                   ISNULL(r.wAuthIdentity, 'OWNER'),
                   'Y'
            FROM cteResult AS r,
                 #sTmpAgent AS sta
			WHERE r.wLineGrp NOT IN ('V','Q','S',N'外OW'); --OP#44317 關聯對象在外團線(V, Q, OW, S)簽碼不要顯示
		END;
		
        -- #3.1 Search 借款人
        BEGIN;
            WITH cteAllIOU AS
            (
                SELECT mai.wAgentCodeIn,
                       eit.wRefNo,
                       eit.wCustomerRid,
                       eit.wTranType,
                       mai.wOutstandingHKD,
                       CASE
                           WHEN mai.wMType IN ( 'Y', 'F' ) THEN
                               DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime), @sNow) - ISNULL(mai.wCreditDay, 0) + 1
                           ELSE
                               DATEDIFF(DAY, mai.wCurDateTime, @sNow) - ISNULL(mai.wCreditDay, 0) + 1
                       END AS wDayPassed
                FROM RollsMary.dbo.mAgentIOU      AS mai
                INNER JOIN RollsMary.dbo.eIOUTran AS eit
                    ON eit.wRefNo = mai.wRefNo
                       AND eit.wTranType LIKE '%O%'
                       AND mai.wMType = 'IOU'
                UNION
                SELECT mai.wAgentCodeIn,
                       eit.wRefNo,
                       eit.wCustomerRid,
                       eit.wTranType,
                       mai.wOutstandingHKD,
                       CASE
                           WHEN mai.wMType IN ( 'Y', 'F' ) THEN
                               DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime), @sNow) - ISNULL(mai.wCreditDay, 0) + 1
                           ELSE
                               DATEDIFF(DAY, mai.wCurDateTime, @sNow) - ISNULL(mai.wCreditDay, 0) + 1
                       END
                FROM RollsMary.dbo.mAgentIOU             AS mai
                INNER JOIN RollsMary.dbo.eSpecialIOUTran AS eit
                    ON eit.wRefNo = mai.wRefNo
                       AND eit.wTranType LIKE '%O%'
                       AND mai.wMType <> 'IOU'
            )
            INSERT INTO #sResult
            (
                RecCategory,
                SourceIdentity,
                SourceCName,
                AgentCodeIn,
                AgentCode,
                AgentCode_Display,
                RelatedCName,
                IDNo,
                BirthDate,
                AgentType,
                RecIdentity,
                IsSameIDNo,
                IsSameDOB,
                IsManual,
                OutstandingHKD,
                DayPassed,
				RefRid
            )
            SELECT 'RELATED_AGENT_CUST',
                   stcd.SourceIdentity,
                   stcd.CName,
                   ma.wAgentCodeIn,
                   ma.wAgentCode,
                   ma.wAgentCode_Display,
                   mc.wCustCName,
                   mc.wIDNo,
                   mc.wBirthDate,
                   ma.wAgentType,
                   'IOU',
                   'N',
                   'N',
                   'N',
                   SUM(iou.wOutstandingHKD) AS OutstandingHKD,
                   MAX(iou.wDayPassed)      AS DayPassed,
				   stcd.RefRid
            FROM cteAllIOU                     AS iou
            INNER JOIN RollsMary.dbo.mAgent    AS ma
                ON ma.wAgentCodeIn = iou.wAgentCodeIn
            INNER JOIN RollsMary.dbo.mCustomer AS mc
                ON mc.RowID = iou.wCustomerRid
            INNER JOIN #sTmpSourceData         AS stcd
                ON ( mc.wCustCName = stcd.CName 
					AND REPLACE(REPLACE(mc.wIDNo, '(',''),')','') = REPLACE(REPLACE(stcd.IDNo, '(',''),')','')) --OP#44837, 關聯欠M證件檢查優化，先清括號字符再做檢查
				--AND mc.wIDNo = stcd.IDNo )-- OP#44317, Double check 相關戶口客人是不是對M單（名+身份證）
            --AND
            --(
            --    (
            --        mc.wIDNo = stcd.IDNo
            --        AND ISNULL(stcd.IDNo, '') <> ''
            --    )
            --    OR
            --    (
            --        mc.wBirthDate = stcd.BirthDate
            --        AND ISNULL(stcd.BirthDate, '') <> ''
            --    )
            --)
            WHERE NOT EXISTS -- Filter 走同 Source 一樣既 Record
            (
                SELECT 1
                FROM #sTmpSourceData AS s
                WHERE s.RefTbl = 'mCustomer'
                      AND s.RefRid = mc.RowID
            )
                  AND NOT EXISTS -- 客人名exclude以下情況:    2字 - [*總], [*哥], [*姐]    3/4字 - [*先生], [*小姐], [*老闆]
            (
                SELECT 1
                FROM #sTmpSourceData AS s
                WHERE (
                          (
                              LEN(s.CName) <= 2
                              AND
                              (
                                  s.CName LIKE N'%總'
                                  OR s.CName LIKE N'%哥'
                                  OR s.CName LIKE N'%姐'
                              )
                          )
                          OR
                          (
                              LEN(s.CName) <= 4
                              AND
                              (
                                  s.CName LIKE N'%先生'
                                  OR s.CName LIKE N'%小姐'
                                  OR s.CName LIKE N'%老闆'
                              )
                          )
                      )
                      AND s.RefRid = stcd.RefRid
                      AND s.RefTbl = stcd.RefTbl
            )
            GROUP BY stcd.RefTbl,
					 stcd.SourceIdentity,
                     stcd.CName,
                     ma.wAgentCodeIn,
                     ma.wAgentCode,
                     ma.wAgentCode_Display,
                     mc.wCustCName,
                     mc.wIDNo,
                     mc.wBirthDate,
                     ma.wAgentType,
                     ma.wAuthIdentity,
					 stcd.RefRid;
        END;

		-- #3.2 OP#43880, 關聯欠M訊息優化 add customer related agent to search customer
		BEGIN
			--INSERT INTO #sResult
   --         (
			--	RecCategory,
   --             SourceIdentity,
   --             SourceCName,
   --             AgentCodeIn,
   --             AgentCode,
   --             AgentCode_Display,
   --             RelatedCName,
   --             IDNo,
   --             BirthDate,
   --             AgentType,
   --             RecIdentity,
   --             IsManual
   --         )
   --         SELECT 'CUST_RELATED_AGENT',
			--		'CUST_RELATED' AS SourceIdentity,
			--		c.CustName,
   --                 rlta.wAgentCodeIn,
   --                 rlta.wAgentCode,
   --                 rlta.wAgentCode_Display,
			--		rlta.wCName,
   --                 rlta.wIDNo,
   --                 rlta.wBirthDate,
   --                 rlta.wAgentType,
   --                ISNULL(rlta.wAuthIdentity, 'OWNER'),
   --                'Y'
   --         FROM dbo.CustomerRelate AS cr 
			--	INNER JOIN RollsMary.dbo.mAgent  AS rlta
			--		ON rlta.wAgentCodeIn = cr.AgentCodeIn
			--	LEFT JOIN dbo.Customer c ON c.RowID = cr.CustomerRID
			--	CROSS JOIN #sTmpAgent AS sta
			--WHERE cr.CustomerRID = @pCustomerRid
			--AND cr.RecStatus <> 'T'             --active relation
   --         AND rlta.wStatus <> 'T'             --active agent
			--AND cr.AgentCodeIn <> @pAgentCodeIn --not the existing agent
   --         AND rlta.wAgentLevel > 2
			--AND rlta.wLineGrp NOT IN ('V','Q','S',N'外OW'); --OP#44317 關聯對象在外團線(V, Q, OW, S)簽碼不要顯示

			--場面客 搵相關客人
			INSERT INTO #sResult
            (
				RecCategory,
                SourceIdentity,
                SourceCName,
                AgentCodeIn,
                AgentCode,
                AgentCode_Display,
                RelatedCName,
                IDNo,
                BirthDate,
                AgentType,
                RecIdentity,
                IsManual
            )
            SELECT 'CUST_RELATED_AGENT',
					'CUST_RELATED' AS SourceIdentity,
					c.CustName,
                    rlta.wAgentCodeIn,
                    rlta.wAgentCode,
                    rlta.wAgentCode_Display,
					rlta.wCName,
                    rlta.wIDNo,
                    rlta.wBirthDate,
                    rlta.wAgentType,
                   ISNULL(rlta.wAuthIdentity, 'OWNER'),
                   'N'
            FROM dbo.CustomerRelate AS cr 
				INNER JOIN #sTmpSourceData td
					ON cr.CustomerRID = td.RefRid 
					AND td.SourceIdentity = 'PIT_CUST'
				INNER JOIN RollsMary.dbo.mAgent  AS rlta
					ON rlta.wAgentCodeIn = cr.AgentCodeIn
				LEFT JOIN dbo.Customer c ON c.RowID = cr.CustomerRID
				LEFT JOIN #sResult r ON cr.AgentCodeIn = r.AgentCodeIn
			WHERE cr.RecStatus <> 'T'             --active relation
            AND rlta.wStatus <> 'T'             --active agent
			AND cr.AgentCodeIn <> @pAgentCodeIn --not the existing agent
            AND rlta.wAgentLevel > 2
			AND rlta.wLineGrp NOT IN ('V','Q','S',N'外OW') --OP#44317 關聯對象在外團線(V, Q, OW, S)簽碼不要顯示		
			AND r.AgentCodeIn IS NULL 

			--用ATA 出碼人搵實名客
			IF (@pCustomerRid = 0)
			BEGIN
				IF (SELECT COUNT(1) FROM Rollsmary.dbo.eRollingCentre erc WHERE erc.wRefNo = @pRefNo) > 0
				BEGIN
					DECLARE @sDepositor NVARCHAR(50),
						@sIDNo	VARCHAR(50),
						@sCustomerRid_ATA BIGINT

					SELECT @sDepositor = erc.wDepositor, @sIDNo = erc.wIDNo 
					FROM Rollsmary.dbo.eRollingCentre erc WHERE erc.wRefNo = @pRefNo

					SELECT @sCustomerRid_ATA = c.RowID 
					FROM sunerp.dbo.Customer c 
					INNER JOIN dbo.CustomerID ci
					ON c.RowID = ci.CustomerRID
					WHERE c.CustName = @sDepositor
					AND REPLACE(REPLACE(ci.IDNo, '(',''),')','') = REPLACE(REPLACE(@sIDNo, '(',''),')','')

					INSERT INTO #sResult
					(
						RecCategory,
						SourceIdentity,
						SourceCName,
						AgentCodeIn,
						AgentCode,
						AgentCode_Display,
						RelatedCName,
						IDNo,
						BirthDate,
						AgentType,
						RecIdentity,
						IsManual
					)
					SELECT 'CUST_RELATED_AGENT',
							'CUST_RELATED' AS SourceIdentity,
							c.CustName,
							rlta.wAgentCodeIn,
							rlta.wAgentCode,
							rlta.wAgentCode_Display,
							rlta.wCName,
							rlta.wIDNo,
							rlta.wBirthDate,
							rlta.wAgentType,
						   ISNULL(rlta.wAuthIdentity, 'OWNER'),
						   'N'
					FROM dbo.CustomerRelate AS cr 
						INNER JOIN RollsMary.dbo.mAgent  AS rlta
							ON rlta.wAgentCodeIn = cr.AgentCodeIn
						LEFT JOIN dbo.Customer c ON c.RowID = cr.CustomerRID
						CROSS JOIN #sTmpAgent AS sta
					WHERE cr.CustomerRID = @sCustomerRid_ATA
					AND cr.RecStatus <> 'T'             --active relation
					AND rlta.wStatus <> 'T'             --active agent
					AND cr.AgentCodeIn <> @pAgentCodeIn --not the existing agent
					AND rlta.wAgentLevel > 2
					AND rlta.wLineGrp NOT IN ('V','Q','S',N'外OW'); --OP#44317 關聯對象在外團線(V, Q, OW, S)簽碼不要顯示
				END
			END	
        END;

		-- #4.0 OP#44317 新增授權人條件, filter out same agent different role match case
		BEGIN
			;with cte(AgentCodeIn,rownum)as(
				SELECT 
				AgentCodeIn,
				ROW_NUMBER () OVER(partition by RecCategory, AgentCodeIn 
					ORDER BY  -- MD 幕老 > 幕老> 戶主> 授權人, 同一LV 中就TOP 1
						(CASE WHEN RecIdentity = 'MDBOSS' THEN 1 ELSE NULL END ) DESC,
						(CASE WHEN RecIdentity = 'BOSS' THEN 1 ELSE NULL END ) DESC,
						(CASE WHEN RecIdentity = 'OWNER' THEN 1 ELSE NULL END) DESC
						)
				FROM #sResult
				)
			DELETE from cte where rownum > 1 OR cte.AgentCodeIn = @pAgentCodeIn -- filter own ac
        END;

        -- #5 最後 Result
        ;WITH cteData AS
        (
            SELECT DISTINCT
                   sr.RecCategory,
				   sta.wAgentCodeIn		  AS SourceAgentCodeIn,
                   sta.wAgentCode         AS SourceAgentCode,
                   sta.wAgentCode_Display AS SourceAgentCode_Display,
                   sta.wCName             AS SourceAgentCName,
                   sr.SourceIdentity,
                   sr.SourceCName,
                   sr.AgentCodeIn,
                   sr.AgentCode,
                   sr.AgentCode_Display,
                   sr.RelatedCName,
                   sr.IDNo,
                   sr.BirthDate,
                   ma.wAgentType          AS AgentType, -- 因為有AUTH, 所以要使用戶口本身的身份
                   sr.RecIdentity,
                   sr.IsSameIDNo,
                   sr.IsSameDOB,
                   sr.IsManual,
                   sr.OutstandingHKD,
                   sr.DayPassed,
				   sr.RefRid
            FROM #sResult                   AS sr
            INNER JOIN RollsMary.dbo.mAgent AS ma
                ON ma.wAgentCodeIn = sr.AgentCodeIn
            INNER JOIN #sTmpAgent           AS sta
                ON 1 = 1
            WHERE sr.AgentCode NOT LIKE N'舊%'
        )
        SELECT sr.RecCategory             AS wRecCategory,
               sr.SourceAgentCodeIn       AS wSourceAgentCodeIn,
               sr.SourceAgentCode         AS wSourceAgentCode,
               sr.SourceAgentCode_Display AS wSourceAgentCode_Display,
               sr.SourceAgentCName        AS wSourceAgentCName,
               sr.SourceIdentity          AS wSourceIdentity,
               sr.SourceCName             AS wSourceCName,
               sr.AgentCodeIn             AS wAgentCodeIn,
               sr.AgentCode               AS wAgentCode,
               sr.AgentCode_Display       AS wAgentCode_Display,
               sr.RelatedCName            AS wRelatedCName,
               sr.IDNo                    AS wIDNo,
               sr.BirthDate               AS wBirthDate,
               sr.AgentType               AS wAgentType,
               sr.RecIdentity             AS wRecIdentity,
               sr.IsSameIDNo              AS wIsSameIDNo,
               sr.IsSameDOB               AS wIsSameDOB,
               sr.IsManual                AS wIsManual,
               sr.OutstandingHKD          AS wOutstandingHKD,
               sr.DayPassed               AS wDayPassed,
			   sr.RefRid				  AS wRefRid
        FROM cteData AS sr
        --LEFT JOIN Rollsmary.dbo.mAgentCredit AS mac
        --    ON mac.wAgentCodeIn = sr.AgentCodeIn
        --       AND mac.wType = 'LIVE'
        ORDER BY sr.RecCategory desc,
                 sr.OutstandingHKD DESC,
                 sr.AgentCodeIn,
                 sr.SourceIdentity;



    --SELECT *
    --FROM Rollsmary.dbo.mAgentIOU AS mai;

    --SELECT stcd.CentreRefNo, COUNT(1)
    --FROM #sTmpSourceData AS stcd
    --GROUP BY stcd.CentreRefNo
    --ORDER BY COUNT(1) DESC

    END TRY
    BEGIN CATCH
        IF (ISNULL(@pErrCode, 0) = 0)
        BEGIN
            SET @pErrCode = ERROR_NUMBER();
        END;

        IF (ISNULL(@pErrMsg, '') = '')
        BEGIN
            SET @pErrMsg = ERROR_MESSAGE();
        END;
    END CATCH;

    DROP TABLE IF EXISTS #sRollingCentreDtl;
    DROP TABLE IF EXISTS #sTmpSourceData;
    DROP TABLE IF EXISTS #sResult;
    DROP TABLE IF EXISTS #sTmpAgent;
END;

GO
