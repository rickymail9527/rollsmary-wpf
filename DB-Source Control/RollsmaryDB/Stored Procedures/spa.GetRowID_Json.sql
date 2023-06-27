SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GetRowID_Json]
(
    /*
   2019-07-03 超過一定Record 直接Next 將會很慢, 改爲超過1000的用SESTART ***s***
*/
    @pCompNo        INT,
    @pTableName     VARCHAR(50),
    @pRecNum        BIGINT,
    @pReturnJsonRID VARCHAR(MAX) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn        VARCHAR(14),
            @sSeqName    VARCHAR(100),
            @sSeqExists  INT,
            @sDynamicSql NVARCHAR(1000),
            @sNextValue  BIGINT,
            @sCompNo     INT,
			@sReturnRID  BIGINT;

    IF LEN(@pCompNo) = 2
        SET @sCompNo = @pCompNo * 100;
    ELSE
        SET @sCompNo = @pCompNo;

    SET @sSeqName = CONCAT('[dbo].[seq', @pTableName, @sCompNo, ']');

    SELECT @sSeqExists = COUNT(*)
    FROM sys.objects
    WHERE object_id = OBJECT_ID(@sSeqName)
          AND type = 'SO';

    IF @sSeqExists = 0
    BEGIN
        -- CREATE
        SET @sDynamicSql = CONCAT('CREATE SEQUENCE ', @sSeqName, ' START WITH 10000 INCREMENT BY 1 MINVALUE 10000 MAXVALUE 99999999999999 NO CACHE');
        EXEC sys.sp_executesql @sDynamicSql;
        -- Need to run NextValue one time first, otherwise, can't add 1 at next call
        SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
        EXEC sys.sp_executesql @sDynamicSql,
                               N'@sNextValue bigint output',
                               @sNextValue OUTPUT;
    END;
    IF @pRecNum = 1
    BEGIN
        SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
        EXEC sys.sp_executesql @sDynamicSql,
                               N'@sNextValue bigint output',
                               @sNextValue OUTPUT;
    END;
    ELSE IF @pRecNum < 1000
    BEGIN
        DECLARE @sJoinTable NVARCHAR(1000)
            = N';with n as (
		  select 1 as n
		  union all
		  select n + 1
		  from n
		  where n <= ' + CAST(@pRecNum - 1 AS VARCHAR(20))
              + N'
		 ),
		 dt as (
		  SELECT 1 AS wT
		 ),Final as (
			select  dt.wT       
			from n cross join dt
			where n.n <= ' + CAST(@pRecNum - 1 AS VARCHAR(20))
              + N' - (select count(*) from dt)
			union all
			select *
			
			from dt) SELECT * INTO #tmp FROM Final option (maxrecursion 0);' + N'Select @sNextValue = NEXT  value for ' + @sSeqName
              + N' FROM #tmp DROP TABLE  #tmp';

        EXEC sys.sp_executesql @sJoinTable,
                               N'@sNextValue bigint output',
                               @sNextValue OUTPUT;

        SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
        EXEC sys.sp_executesql @sDynamicSql,
                               N'@sNextValue bigint output',
                               @sNextValue OUTPUT;
    END;
    ELSE
    BEGIN --超過一定Record 直接Next 將會很慢, 所以用SESTART
        SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
        EXEC sys.sp_executesql @sDynamicSql,
                               N'@sNextValue bigint output',
                               @sNextValue OUTPUT;

        SET @sDynamicSql = CONCAT('ALTER SEQUENCE ', @sSeqName, 'RESTART WITH ', CAST((@sNextValue + @pRecNum - 1) AS VARCHAR(20)));
        EXEC sys.sp_executesql @sDynamicSql,
                               N'@sNextValue bigint output',
                               @sNextValue OUTPUT;

        SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
        EXEC sys.sp_executesql @sDynamicSql,
                               N'@sNextValue bigint output',
                               @sNextValue OUTPUT;
    END;

    SET @sReturnRID = CONCAT(@sCompNo, FORMAT(@sNextValue, '0000000000'));

	WITH temp AS
	(
		SELECT 1 AS RN
		UNION ALL
		SELECT t.RN + 1
		FROM temp AS t
		WHERE t.RN < @pRecNum
	)
	SELECT @pReturnJsonRID =
		(
			SELECT t.RN, @sReturnRID - @pRecNum + t.RN AS RID 
			FROM temp AS t FOR JSON PATH
		)
	OPTION (MAXRECURSION 0);

END;
GO
