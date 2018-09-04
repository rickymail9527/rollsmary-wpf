USE RollsMary

IF NOT EXISTS (SELECT * FROM dbo.mLookUp WHERE wType = 'CCCONTACTLABEL' AND wCode = 'SOLUTION')
BEGIN
--SELECT * FROM dbo.mLookUp WHERE wType = 'CCCONTACTLABEL' AND wCode = 'SOLUTION'
INSERT INTO dbo.mLookUp
        ( wType ,
          wCode ,
          wSeqNo ,
          wTitle ,
          wDescr ,
          wActive ,
          wUpdBy ,
          wUpdDt ,
          wUserLineGrp ,
          wParentCode ,
          wCanEdit ,
          wCanSelect
        )
VALUES  ( 'CCCONTACTLABEL' , -- wType - varchar(15)
          'SOLUTION' , -- wCode - varchar(30)
          0 , -- wSeqNo - smallint
          N'方案達標' , -- wTitle - nvarchar(50)
          N'信貸監控, 聯絡標籤' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          GETDATE() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
END

IF NOT EXISTS (SELECT * FROM dbo.mFunctionFilter WHERE wFunctionCd = 'CREDITCONTROLLSTV2')
BEGIN
DECLARE @sRecCount AS INT, @sRID AS BIGINT , @sStartRID AS BIGINT
	SELECT @sRecCount = count(*)+1 FROM dbo.mFunctionFilter WHERE wFunctionCd = 'CREDITCONTROLLST';
	EXEC spaGetRowID 10, 'mFunctionFilter', @sRecCount, @rtn = @sRID output;
 
	SET @sStartRID = @sRID - (@sRecCount-1)
	INSERT INTO dbo.mFunctionFilter
        ( RowID ,wFunctionCd ,wCurDateTime ,wLineGrp ,wDept ,wFilterGrp ,wSeq ,wName ,wFilter ,wStatus ,wUpdBy ,wUpdDt
        )
SELECT 
@sStartRID + (ROW_NUMBER() over (order by RowID)) as RowID,'CREDITCONTROLLSTV2',
dbo.fnUTC8Now(),wLineGrp ,wDept ,wFilterGrp ,wSeq ,wName ,wFilter ,wStatus ,wUpdBy ,dbo.fnUTC8Now()
FROM dbo.mFunctionFilter WHERE wFunctionCd = 'CREDITCONTROLLST'
END