SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE  [apiGet].[LIMO_GetServiceCounter]
(	
	@pLstUpdDt	DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON	
    
	SELECT 
       ms.wCode AS CounterCd,
       ms.wName AS CounterName,
       ms.wSeqNo AS SeqNo,
       ms.wCrtDt AS DateCreated,
       ms.wCrtBy AS CreatedBy,
       ms.wUpdDt AS DateUpdated,
       ms.wUpdBy AS UpdatedBy,
       (CASE WHEN ms.wStatus ='A' THEN 1
            ELSE 0 END) AS [State],
       ms.wRollexCompNo AS CompNo,
       ms.wSmsRoomID AS SmsRoomId
    FROM [CRM].[dbo].[mServiceCounter] ms
    WHERE (@pLstUpdDt IS NULL OR CONVERT(DATETIME,@pLstUpdDt) < CONVERT(DATETIME,ms.wUpdDt))		
END

GO
