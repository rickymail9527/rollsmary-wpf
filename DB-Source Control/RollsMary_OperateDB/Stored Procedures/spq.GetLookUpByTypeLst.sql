SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetLookUpByTypeLst]
/*
版面:	運營管理Dtl
Remark:  用於Preload		@Preload   function
exec  [spq].[GetLookUpByTypeLst] 'COMMTYPERATE|COMMTYPE|COMMTYPERATE_D'

--2019-11-28 R#66140,OP#34857,營運"還款天數"增加
--2020-01-13 R#67922,OP#36187,營運代理佣金率及SMS修改

*/
(
	@pType		VARCHAR(1000) --是一個以 | 隔開的類型列表
)
AS

BEGIN
    SET NOCOUNT ON;
	DECLARE @sRtn AS TABLE(
		RowID BIGINT,
		wType VARCHAR(15),
		wCode VARCHAR(30),
		wSeqNo SMALLINT,
	    wTitle NVARCHAR(50)
	);
	DECLARE @sNow DATETIME2;
	SET @sNow = dbo.fnUTC8Now();
   -- SET @sNow = '2018-08-31 23:00'----demo  will delete
   IF @pType LIKE 'COMMTYPERATE|%'
		BEGIN
			SET @pType = REPLACE(@pType,'COMMTYPERATE|','COMMTYPERATENEW|')
			INSERT INTO @sRtn(RowID,wType,wCode,wSeqNo,wTitle)
				SELECT RowID, wType, wCode, wSeqNo, wTitle
				FROM mLookUp 
				WHERE wType IN (SELECT item FROM dbo.fnSplit(@pType,'|') WHERE ISNULL(item, '') <> '') AND
					  wActive = 'Y'
				ORDER BY wType,wSeqNo;
			
	        INSERT INTO @sRtn(RowID,wType,wCode,wSeqNo,wTitle)
			    SELECT lu.RowID, lu.wType, lu.wCode, lu.wSeqNo, lu.wTitle
				FROM mLookUp  AS lu LEFT JOIN
                @sRtn  AS r  ON lu.wCode = r.wCode AND r.wType = 'COMMTYPERATENEW'
			 WHERE lu.wType = 'COMMTYPERATE'  AND r.RowID IS NULL ;			 
			 UPDATE @sRtn SET wType = REPLACE(wType,'COMMTYPERATENEW','COMMTYPERATE') WHERE wType = 'COMMTYPERATENEW';			  		
			 SELECT *  FROM @sRtn ORDER BY wType,wSeqNo;	
		END
		ELSE
		BEGIN
			INSERT INTO @sRtn(RowID,wType,wCode,wSeqNo,wTitle)
			SELECT RowID, wType, wCode, wSeqNo, wTitle
			FROM mLookUp 
			WHERE wType IN (SELECT item FROM dbo.fnSplit(@pType,'|') WHERE ISNULL(item, '') <> '') AND
					wActive = 'Y'
			ORDER BY wType,wSeqNo;
		END
	--IF(@sNow >= CONVERT(VARCHAR(12),'2018-08-01',20))
	--BEGIN
	--	--PRINT('>= 2018-08-01')
		
	--END
	--ELSE
	--BEGIN
	--	--PRINT('< 2018-08-01')
	--	SELECT RowID, wType, wCode, wSeqNo, wTitle
	--	FROM mLookUp 
	--	WHERE wType IN (SELECT item FROM dbo.fnSplit(@pType,'|') WHERE ISNULL(item, '') <> '') AND
	--		  wActive = 'Y'
	--	ORDER BY wType,wSeqNo;	
	--END   		
END



GO
