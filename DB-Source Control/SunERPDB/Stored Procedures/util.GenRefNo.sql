SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[GenRefNo]
(
	@pRecType VARCHAR(30),
	@pRefNo		VARCHAR(50) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

	/*

	Remarks
	=========================

	RecTypes:
	TRIP_CENTRE
	SUPREME_LIMO

	OP# 44889
	TripCentre:
	旅程的單號為: TRIP00000001

	8 digit seqNum

	OP# 45398 
	SunSupreme上訂Limo
	Limo Request No : 用 L + 8digits 流水號

	OP# 
	SuSupreme 訂房
	Room Request No : S + 8digits 流水號 

	testing exec:
	=========================

	DECLARE @pRefNo VARCHAR(50);
	EXEC [util].[GenRefNo] @pRecType = 'TRIP_CENTRE',          -- varchar(30)
		                    @pRefNo = @pRefNo OUTPUT -- varchar(50)
		
	SELECT @pRefNo AS RefNo

	-- drop seq to reset
	DROP SEQUENCE [dbo].[SeqTripCentre]


	*/

    DECLARE 
	@sRecType VARCHAR(30) = @pRecType,
	@sSeqName NVARCHAR(100),
            @sSeqExists INT,
			@sNow DATETIME2 = [dbo].[fnUTC8Now](),
            @sDynamicSql NVARCHAR(1000),
			@sDynamicTableName NVARCHAR(100),
			@sPrefix VARCHAR(4),
            @sSeqNum INT = 1;  -- 10000000

	IF @sRecType = 'TRIP_CENTRE'
	BEGIN
	SET @sPrefix = 'TRIP';
		SET @sSeqName = '[dbo].[SeqTripCentre]';
		SET @sDynamicTableName =  'TripCentre' 
	END
	ELSE IF @sRecType = 'SUPREME_LIMO'
	BEGIN
		SET @sPrefix = 'L';
		SET @sSeqName = '[dbo].[SeqSupremeLimo]';
		SET @sDynamicTableName =  'SupremeLimo' 


	END



    SELECT @sSeqExists = COUNT(*)
    FROM sys.objects
    WHERE object_id = OBJECT_ID(@sSeqName)
          AND type = 'SO';
    IF @sSeqExists = 0
    BEGIN
        -- CREATE if sequence not exist
        SET @sDynamicSql
            = CONCAT(
                        'CREATE SEQUENCE ',
                        @sSeqName,
                        ' START WITH ',
                        @sSeqNum,
                        ' INCREMENT BY 1 MINVALUE ',
                        @sSeqNum,
                        ' MAXVALUE 2147483647 NO CYCLE NO CACHE '
                    );
        EXEC sp_executesql @sDynamicSql;
    END;
    -- ELSE
    BEGIN
	--loop till the first empty slot through sequence dbo.Seqxxxx
		

        SET @sDynamicSql
            = CONCAT(
                        'SET @sSeqNum = NEXT VALUE FOR ',
                        @sSeqName,
						' WHILE EXISTS(SELECT 1 FROM [dbo].['+ @sDynamicTableName +'] WHERE RefNo = ''' + @sPrefix  + ''' + FORMAT(@sSeqNum, ''0000000#''))',
                        ' BEGIN SET @sSeqNum = NEXT VALUE FOR ',
                        @sSeqName,
                        ' END'
                    );
        EXEC sp_executesql @sDynamicSql, N'@sSeqNum INT OUTPUT', @sSeqNum = @sSeqNum OUTPUT;
		
		
		SET @pRefNo = @sPrefix + CONVERT(VARCHAR(18), FORMAT(@sSeqNum, '0000000#'))
		-- SELECT @sPrefix + CONVERT(VARCHAR(18),@sSeqNum) AS RefNo
    END;

END;
GO
