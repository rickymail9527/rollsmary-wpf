SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetNumOfCustomers]
	--版面：會計報表>會計總表
    @pYearMth VARCHAR(6)
AS
    BEGIN
        SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

        DECLARE @sTable VARCHAR(50) ,
            @sDateTime VARCHAR(20) ,
            @sUseArchTeamMembers VARCHAR(1) ,
            @sUseArchRollTran VARCHAR(1);

        SET @sTable = 'eRollTran';
        SET @sDateTime = CONCAT(@pYearMth, '01');
        EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
            @pDateTime = @sDateTime, -- varchar(20)
            @pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
	
	;
        WITH    cteAllRollTranDtl
                  AS ( SELECT   RowID ,
                                wAgentCodeIn ,
                                wDate
                       FROM     arch.vwRollTranDtl WITH ( NOLOCK )
                       WHERE    @sUseArchRollTran = 'Y'
                       UNION ALL
                       SELECT   RowID ,
                                wAgentCodeIn ,
                                wDate
                       FROM     dbo.eRollTranDtl WITH ( NOLOCK )
                     )
            SELECT  rtd.wDate ,
                    COUNT(wAgentCodeIn) AS wTotalCust
            FROM    cteAllRollTranDtl rtd WITH ( NOLOCK )
            WHERE   LEFT(CONVERT(VARCHAR, rtd.wDate, 112), 6) = @pYearMth
            GROUP BY rtd.wDate
            ORDER BY rtd.wDate;
    END;
GO
