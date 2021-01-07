SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetHierarchyOptionLst]
    @pLangCd    VARCHAR(10) = 'zh-TW'
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ----------------------------------------------------------
        --DECLARE @vResult TABLE ([Value] XML);

        --SELECT * FROM @vResult;
        ----------------------------------------------------------
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        DECLARE @vXML       XML,
                @vResultXML XML;

        SET @vResultXML = N'<OptionLst />'

        -- 部門
        -------------------------------------------------------------
        SET @vXML = (
            SELECT wCode,
                   wCode_CRM = wDeptCode_CRM,
                   wName = IIF(@pLangCd = 'en-GB', wEName, wCName),
                   wSeqNo = ROW_NUMBER() OVER (ORDER BY wSeqNo)
            FROM RollsMary.dbo.mDepartment 
            WHERE wActive = 'A' AND wUserLineGrp = ''
            FOR XML RAW('Department'), ROOT('DepartmentLst')
        );


        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]')
        -------------------------------------------------------------

        -- 地區
        -------------------------------------------------------------
        SET @vXML = (
            SELECT wCode,
                   wTitle,
                   wSeqNo = ROW_NUMBER() OVER (ORDER BY wSeqNo),
                   wIsEnable = wCanSelect
            FROM CRM.dbo.mLookUp 
            WHERE wStatus = 'A'
                AND wType = 'REGION'
                AND wLangCd = @pLangCd
            ORDER BY wSeqNo
            FOR XML RAW('Region'), ROOT('RegionLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]')
        -------------------------------------------------------------

        -- 組別類型
        -------------------------------------------------------------
        SET @vXML = (
            SELECT * FROM (
                SELECT  wCode = 'MANAGEMENT',
                        wTitle = 'Management',
                        wSeqNo = 1,
                        wIsEnable = 'Y'
                UNION
                SELECT  wCode = 'MEMBER',
                        wTitle = 'Member',
                        wSeqNo = 2,
                        wIsEnable = 'Y'
            ) tmp
            FOR XML RAW('TeamType'), ROOT('TeamTypeLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]')
        -------------------------------------------------------------

        -- 公司場館
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  wCompNo,
                    wCName,
                    wEName,
                    wRegion = wLocation,
                    wSeqNo = ROW_NUMBER() OVER (ORDER BY wSortSeq),
                    wIsEnable = IIF(wStatus = 'A', 'Y', 'N')
            FROM RollsMary.dbo.mCompany
            ORDER BY wSortSeq
            FOR XML RAW('Company'), ROOT('CompanyLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]')
        -------------------------------------------------------------

        SELECT [Value] = @vResultXML;
    END
GO
