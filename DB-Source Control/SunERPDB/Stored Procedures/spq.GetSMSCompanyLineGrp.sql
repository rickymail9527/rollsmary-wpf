SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCompanyLineGrp]
(
    @pCompNo     INT,
    @pCageCodeIn VARCHAR(14),
    @pLineGrp AS NVARCHAR(20) = ''
)
AS
BEGIN
    SELECT mclg.wCompNo           AS CompNo,
           mclg.wCageCodeIn       AS CageCodeIn,
           mclg.wLineGrp          AS LineGrp,
           mclg.wLineGrpCompCName AS LineGrpCompCName,
           mclg.wLineGrpCompEName AS LineGrpCompEName,
           mclg.wCompCName_IOU    AS CompCName_IOU,
           mclg.wCompCName_Agent  AS CompCName_Agent,
           mclg.wExpireYearMth    AS ExpireYearMth
    FROM RollsMary.dbo.mCompanyLineGrp AS mclg
    WHERE mclg.wExpireYearMth = ''
          AND mclg.wCompNo = @pCompNo
          AND mclg.wCageCodeIn = @pCageCodeIn
          AND mclg.wLineGrp = @pLineGrp;
END;
GO
