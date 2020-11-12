SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIVRReferrer]
(
    /*
		Remark:IVR popup 推薦人 list
		EXEC [spq].[GetIVRReferrer] '10000000000'
	*/
    @pReferrerRid BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DISTINCT
           rp.RowID AS wReferrerProfileRid,
           rp.ReferrerName AS wCName,
           rp.ReferrerName AS wEName,
           'REFERRER' AS wType,
           rp.IVRPwd AS wIVRPwd
    FROM dbo.eUsrSMSTel AS eust WITH (NOLOCK)
        INNER JOIN SUNERP.dbo.ReferrerProfile rp
            ON eust.wReferrerRid = rp.RowID
    WHERE eust.RowID = @pReferrerRid
          AND eust.wSMSGrp IN ( 'TEL_GRP_TEL', 'TEL_GRP_OTHERS' )
          AND eust.wStatus <> 'T'
          AND eust.wType = 'REFERRER'
          AND rp.RecStatus = 'A';
END;

GO
