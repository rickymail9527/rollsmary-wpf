SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAgentCardApplication]
AS
SELECT
    eaca.RowID,
    eaca.wCompNo,
    eaca.wFormNo,
    eaca.wAgentCodeIn,
    eaca.wAgentCode,
    eaca.wAgentCode_Old,
    eaca.wMainCardCodeIn,
    eaca.wCardCodeIn,
    eaca.wCardNo,
    eaca.wCName_First,
    eaca.wCName_Last,
    eaca.wEName_First,
    eaca.wEName_Last,
    eaca.wNameOnCard,
    eaca.wGender,
    eaca.wBirthDay,
    eaca.wTelCountryCode,
    eaca.wTelNo,
    eaca.wCreditAmt,
    eaca.wCardCollection,
    eaca.wIdNo,
    eaca.wRemark,
    eaca.wStatus,
    eaca.wApplicationType,
    eaca.wCurDateTime,
    eaca.wUpdBy,
    eaca.wUpdDt
FROM [RollsMary].[dbo].eAgentCardApplication AS eaca
WHERE 1 = 0;








GO
