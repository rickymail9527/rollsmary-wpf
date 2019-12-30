  INSERT INTO dbo.LookUpItem
  (
      RecType,
      RecCode,
      SeqNo,
      Title,
      RecDesc,
      RecStatus,
      UpdBy,
      UpdDT,
      UserLineGrp,
      ParentCode,
      CanEdit,
      CanSelect
  )
  VALUES
    (   'NSLN_REC_STATUS',            -- RecType - varchar(30)
      'P',            -- RecCode - varchar(30)
      1,             -- SeqNo - smallint
      N'已保存',           -- Title - nvarchar(50)
      N'',           -- RecDesc - nvarchar(500)
      'A',            -- RecStatus - char(1)
      1000000000,             -- UpdBy - bigint
      GETDATE(), -- UpdDT - datetime2(7)
      N'',           -- UserLineGrp - nvarchar(10)
      '',            -- ParentCode - varchar(15)
      'N',            -- CanEdit - char(1)
      'Y'             -- CanSelect - char(1)
      ),
 (   'NSLN_REC_STATUS',            -- RecType - varchar(30)
      'A',            -- RecCode - varchar(30)
      2,             -- SeqNo - smallint
      N'已提交',           -- Title - nvarchar(50)
      N'',           -- RecDesc - nvarchar(500)
      'A',            -- RecStatus - char(1)
      1000000000,             -- UpdBy - bigint
      GETDATE(), -- UpdDT - datetime2(7)
      N'',           -- UserLineGrp - nvarchar(10)
      '',            -- ParentCode - varchar(15)
      'N',            -- CanEdit - char(1)
      'Y'             -- CanSelect - char(1)
      ),
 (   'NSLN_REC_STATUS',            -- RecType - varchar(30)
      'T',            -- RecCode - varchar(30)
      3,             -- SeqNo - smallint
      N'已刪除',           -- Title - nvarchar(50)
      N'',           -- RecDesc - nvarchar(500)
      'A',            -- RecStatus - char(1)
      1000000000,             -- UpdBy - bigint
      GETDATE(), -- UpdDT - datetime2(7)
      N'',           -- UserLineGrp - nvarchar(10)
      '',            -- ParentCode - varchar(15)
      'N',            -- CanEdit - char(1)
      'N'             -- CanSelect - char(1)
      ),
  (   'NSLN_REC_TYPE',            -- RecType - varchar(30)
      'UNWILLING_TO_REFER',            -- RecCode - varchar(30)
      1,             -- SeqNo - smallint
      N'不願意轉介',           -- Title - nvarchar(50)
      N'',           -- RecDesc - nvarchar(500)
      'A',            -- RecStatus - char(1)
      1000000000,             -- UpdBy - bigint
      GETDATE(), -- UpdDT - datetime2(7)
      N'',           -- UserLineGrp - nvarchar(10)
      '',            -- ParentCode - varchar(15)
      'N',            -- CanEdit - char(1)
      'Y'             -- CanSelect - char(1)
      ),
 (   'NSLN_REC_TYPE',            -- RecType - varchar(30)
      'DISSATISFIED',            -- RecCode - varchar(30)
      2,             -- SeqNo - smallint
      N'不滿意',           -- Title - nvarchar(50)
      N'',           -- RecDesc - nvarchar(500)
      'A',            -- RecStatus - char(1)
      1000000000,             -- UpdBy - bigint
      GETDATE(), -- UpdDT - datetime2(7)
      N'',           -- UserLineGrp - nvarchar(10)
      '',            -- ParentCode - varchar(15)
      'N',            -- CanEdit - char(1)
      'Y'             -- CanSelect - char(1)
      ),
 (   'NSLN_REC_TYPE',            -- RecType - varchar(30)
      'COMPLAINT',            -- RecCode - varchar(30)
      3,             -- SeqNo - smallint
      N'投訴',           -- Title - nvarchar(50)
      N'',           -- RecDesc - nvarchar(500)
      'A',            -- RecStatus - char(1)
      1000000000,             -- UpdBy - bigint
      GETDATE(), -- UpdDT - datetime2(7)
      N'',           -- UserLineGrp - nvarchar(10)
      '',            -- ParentCode - varchar(15)
      'N',            -- CanEdit - char(1)
      'Y'             -- CanSelect - char(1)
      ),
 (   'NSLN_REC_TYPE',            -- RecType - varchar(30)
      'CUSTOMER_DISPUTE',            -- RecCode - varchar(30)
      4,             -- SeqNo - smallint
      N'客戶糾紛',           -- Title - nvarchar(50)
      N'',           -- RecDesc - nvarchar(500)
      'A',            -- RecStatus - char(1)
      1000000000,             -- UpdBy - bigint
      GETDATE(), -- UpdDT - datetime2(7)
      N'',           -- UserLineGrp - nvarchar(10)
      '',            -- ParentCode - varchar(15)
      'N',            -- CanEdit - char(1)
      'Y'             -- CanSelect - char(1)
      ),
 (   'NSLN_REC_TYPE',            -- RecType - varchar(30)
      'OTHER',            -- RecCode - varchar(30)
      5,             -- SeqNo - smallint
      N'其他',           -- Title - nvarchar(50)
      N'',           -- RecDesc - nvarchar(500)
      'A',            -- RecStatus - char(1)
      1000000000,             -- UpdBy - bigint
      GETDATE(), -- UpdDT - datetime2(7)
      N'',           -- UserLineGrp - nvarchar(10)
      '',            -- ParentCode - varchar(15)
      'N',            -- CanEdit - char(1)
      'Y'             -- CanSelect - char(1)
      )