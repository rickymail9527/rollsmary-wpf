SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsDeptRespRoomSMS]
	@pDeptRespRoomRid   BIGINT,
    @pErrCode           INT = 0 OUTPUT ,
    @pErrMsg            NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
		
        DECLARE @vXML XML ,
                @vMainCompNo INT ,
                @vUserId BIGINT ,
                @vNow DATETIME2(7) ;

        SET @vNow = SYSDATETIME();
        SET @vMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01');
        SET @vUserId = ( SELECT TOP(1) RowID FROM dbo.mUsr WHERE wUsrId = 'SYSTEM');

        SET @vXML = (SELECT wCompNo = @vMainCompNo ,
                            wProcsType = CASE wDeptStatus WHEN 'CL2' THEN 'DEPTRESPROOM_CL2SMS' WHEN 'CL3' THEN 'DEPTRESPROOM_CL3SMS' WHEN 'CS_AH' THEN 'DEPTRESPROOM_CSAHCSMS' END,
                            wSpName = 'spq.GetSMSDeptRespRoomRemind',
                            wSpParam = CONCAT('@pDeptRespRoomRid=',CAST(@pDeptRespRoomRid AS VARCHAR(100)), ',@pSendDateTime=', '''', FORMAT(@vNow, 'yyyy-MM-dd HH:mm:ss'), ''''),
                            wUpdBy = @vUserId
                    FROM CRM.dbo.eDeptRespRoom
                    WHERE @pDeptRespRoomRid = RowID
                        AND (wDeptStatus = 'CL2' OR wDeptStatus = 'CL3' OR (wDeptStatus = 'CS_AH' AND wRepStatus = 'C'))
                    FOR XML RAW('Record') , ROOT('DataSet')
        );
	
       IF @vXML IS NOT NULL
       BEGIN
            EXEC [spa].[SetQueProcs] '', @vXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;

            IF NULLIF(@pErrMsg, '') IS NOT NULL OR ISNULL(@pErrCode, 0) > 0
                RAISERROR (@pErrMsg, 16, 1);
       END;
    END;
GO
