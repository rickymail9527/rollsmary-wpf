SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetDeptRoomRequestChatMessageUsr]
    @pXMLUsr XML
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @vChatResult TABLE( wSender NVARCHAR(100) PRIMARY KEY);

        IF @pXMLUsr IS NOT NULL
        BEGIN
            INSERT INTO @vChatResult(wSender)
            SELECT DISTINCT tmp.wSender FROM (
                SELECT wSender = T.tmp.value('@wSender', 'NVARCHAR(100)')
                FROM @pXMLUsr.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wSender, '') IS NOT NULL;
        END;

        SELECT wSenderName = mu.wCName,
               wSenderEmpNo = mu.wUsrId,
               wSenderDept = CASE mu.wDept WHEN 'DEVELOP' THEN 'MD' WHEN 'HOUSEKEEPER' THEN 'VIP' WHEN 'ROOM' THEN 'CS' ELSE wCode END,
               wSenderDeptName = dept.wCName
        FROM @vChatResult cr
        INNER JOIN dbo.mUsr mu ON mu.wUsrId = cr.wSender
        INNER JOIN dbo.mDepartment dept ON dept.wCode = mu.wDept AND dept.wUserLineGrp = '' AND dept.wIsRealDept = 'Y';
    END;
GO
