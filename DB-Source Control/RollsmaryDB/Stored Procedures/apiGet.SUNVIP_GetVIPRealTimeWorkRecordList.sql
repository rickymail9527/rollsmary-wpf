SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNVIP_GetVIPRealTimeWorkRecordList]
(
    @pType     VARCHAR(50), --USER/ROWID
    @pUsrRowID BIGINT = 0,
    @pRowID    BIGINT = 0
/* 3.2 實時工作匯報 List View : (by User 只出現最近48小時的相關記錄 byRowId = 單一記錄)  */

/*
		EXEC [apiGet].[SUNVIP_GetVIPRealTimeWorkRecordList] 'USER',1000000261,0
		EXEC [apiGet].[SUNVIP_GetVIPRealTimeWorkRecordList] 'ROWID',0,99000000010111
		EXEC [apiGet].[SUNVIP_GetVIPRealTimeWorkRecordList] 'ROWID',0,99000000010000

		SELECT * FROM eVIPRealTimeWork WHERE RowID = 99000000010166
		SELECT * FROM eVIPRealTimeWorkDtl WHERE wVIPRealTimeWorkRid = 99000000010166
		SELECT * FROM eVIPServiceStaff WHERE wTableRid = 99000000010001 and wTableName = 'eVIPRealTimeWork'

		SELECT * FROM eVIPServiceAgent WHERE wTableName = 'eVIPRealTimeWorkDtl' and wUsrRID = 1000000261
	*/
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    DECLARE @sReturn AS TABLE
    (
		wRecordDatetime    DATETIME2(7),
		RowID              BIGINT,
		wType              VARCHAR(50),
		wTypeCName         NVARCHAR(50),
		wWorkType          VARCHAR(50),
		wWorkTypeCName     NVARCHAR(50),
		wRemark            NVARCHAR(200),
		wCompNo            INT,
		wCompCName         NVARCHAR(30),
		wLocationType      VARCHAR(50),
		wLocationCompNo    INT,
		wLocationName      NVARCHAR(50),
		wToLocationType    VARCHAR(50),
		wToLocationCompNo  INT,
		wToLocationName    NVARCHAR(50),
		wAgentCodeIn       VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName        NVARCHAR(30),
		wAgentNickName     NVARCHAR(40),
		wUpdDt             DATETIME2(7),
		wUpdUsrId          BIGINT,
		wUpdUsrEmpNo       VARCHAR(15),
		wUpdUsrCName       NVARCHAR(30),
		wUpdUsrEName       NVARCHAR(40)
    );
    --SELECT * FROM @sReturn; RETURN


    IF (@pType = 'USER')
    BEGIN
        IF (@pUsrRowID = 0)
            RAISERROR('@pUsrRowID cannot be 0', 16, 1);
    END;
    ELSE IF (@pType = 'ROWID')
    BEGIN
        IF (@pRowID = 0)
            RAISERROR('@@pRowID cannot be 0', 16, 1);
    END;


    --DECLARE @ServiceStatus AS TABLE (
    --	wStatusCode CHAR(1),
    --	wStatusEName varchar(50),
    --	wStatusCName nvarchar(50)
    --);
    --INSERT INTO @ServiceStatus values('P','PROCESS',N'處理中')
    --INSERT INTO @ServiceStatus values('C','COMPLETE',N'已完成')
    --INSERT INTO @ServiceStatus values('D','CANCEL',N'已取消')

    DECLARE @relatedRecordRowIDLst AS TABLE
    (
        wRowID BIGINT
    );

    IF @pType = 'USER'
    BEGIN
        --INSERT INTO @relatedRecordRowIDLst SELECT RowID FROM eVIPService WHERE wUpdBy = @pUsrRowID;
        INSERT INTO @relatedRecordRowIDLst
        SELECT wTableRid
        FROM dbo.eVIPServiceStaff
        WHERE wUsrRID = @pUsrRowID
              AND wTableName = 'eVIPRealTimeWork';
    END;
    ELSE IF @pType = 'ROWID'
    BEGIN
        INSERT INTO @relatedRecordRowIDLst
        VALUES
        (@pRowID);
    END;

    --SELECT * FROM @relatedRecordRowIDLst;

    WITH cteAgentLst AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY evsa.wTableRid ORDER BY evsa.RowID) AS RN,
               evsa.RowID,
               evsa.wTableRid,
               evsa.wTableName,
               evsa.wAgentCodeIn
        FROM dbo.eVIPServiceAgent AS evsa
        WHERE evsa.wTableName = 'eVIPRealTimeWorkDtl'
    )
    SELECT wDtl.wRecordDatetime,
           w.RowID,
           wDtl.wType,
           m.wTitle AS wTypeCName,
           wDtl.wWorkType,
		   ISNULL(mlu.wTitle, '') AS wWorkTypeCName,
           wDtl.wRemark,
           wDtl.wCompNo,
		   ISNULL(mc.wCName, '') AS wCompCName,
           wDtl.wLocationType,
           wDtl.wLocationCompNo,
           wDtl.wLocationName,
           wDtl.wToLocationType,
           wDtl.wToLocationCompNo,
           wDtl.wToLocationName,
           ISNULL(ma.wAgentCodeIn, '') AS wAgentCodeIn,
		   ISNULL(ma.wAgentCode_Display, '') AS wAgentCode_Display,
		   ISNULL(ma.wCName, '') AS wAgentCName,
		   ISNULL(ma.wNickName, '') AS wAgentNickName,
           w.wUpdDt,
           w.wUpdBy AS wUpdUsrId,
           u.wUsrId AS wUpdUsrEmpNo,
           u.wCName AS wUpdUsrCName,
           u.wName AS wUpdUsrEName
    FROM dbo.eVIPRealTimeWork AS w
    INNER JOIN dbo.eVIPRealTimeWorkDtl AS wDtl
        ON w.RowID = wDtl.wVIPRealTimeWorkRid
    LEFT JOIN cteAgentLst AS agentLst
        ON wDtl.RowID = agentLst.wTableRid AND RN = 1
	LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = agentLst.wAgentCodeIn
    INNER JOIN dbo.mUsr AS u
        ON w.wUpdBy = u.RowID
    INNER JOIN dbo.mLookUp AS m
        ON m.wCode = wDtl.wType
           AND m.wType = 'Work_Type'
	LEFT JOIN dbo.mLookUp AS mlu 
		ON mlu.wCode = wdtl.wWorkType 
			AND mlu.wType IN ('BREAK_TYPE', 'NON_JOB_TYPE')
	LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = wDtl.wCompNo
    WHERE w.RowID IN
          (
              SELECT DISTINCT wRowID FROM @relatedRecordRowIDLst
          )
          AND DATEDIFF(hour, wDtl.wRecordDatetime, GETDATE()) <= 48;



END;

GO
