SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetComplaintRequestOptionLst]
    @pLangCd VARCHAR(20)
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------------------
        --DECLARE @vResult TABLE (wValue XML);

        --SELECT * FROM @vResult;
        -------------------------------------------------------------
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        DECLARE @vXML       XML,
                @vResultXML XML;

        SET @vResultXML = N'<OptionLst />';

        SET @vXML = N'
        <TypeLst>
            <Type wCode="Complaint" wTitle="投訴"/>
            <Type wCode="Advice" wTitle="意見"/>
            <Type wCode="Request" wTitle="需求"/>
        </TypeLst>';

        SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        SET @vXML = N'
        <DayRangeTypeLst>
            <DayRangeType wCode="" wTitle=""/>
            <DayRangeType wCode="30" wTitle="0 ~ 30 天"/>
            <DayRangeType wCode="60" wTitle="30 ~ 60 天"/>
            <DayRangeType wCode="other" wTitle="60天以上"/>
        </DayRangeTypeLst>';

        SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        SELECT wValue = @vResultXML;
    END
GO
