SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[SC_GetDepartment]
    (
      /*
	SC API 
	2.2 Get RollsMary Department	
	*/
	-- exec [spq].[SC_GetDepartment] '' , 'zh-TW'	
      @pDeptCode NVARCHAR(20) ,
      @pLangCd VARCHAR(30) = 'zh-TW' ,
      @pCode INT = 0 OUTPUT ,
      @pMsg NVARCHAR(200) = '' OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
        SELECT  wCode ,
                CASE WHEN @pLangCd = 'en-gb' THEN wEName
                     ELSE wCName
                END AS wName ,
                wSeqNo
        FROM    RollsMary.dbo.mDepartment
        WHERE   ( ISNULL(@pDeptCode, '') = ''
                  OR wCode = @pDeptCode
                )
                AND wActive = 'A'
                AND wUserLineGrp = ''
                AND wIsRealDept = 'Y'
        ORDER BY wCode;
    END;




GO
