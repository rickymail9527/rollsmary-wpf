


CREATE PROCEDURE [spq].[GetRptVehicleUnqualified] 						
			 @pFromDt DATETIME2(7),
			 @pToDt DATETIME2(7)			
AS
    BEGIN
        SET NOCOUNT ON;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

		SET @pFromDt = FORMAT(@pFromDt, 'yyyy-MM-dd 00:00:00');
		SET @pToDt = FORMAT(@pToDt, 'yyyy-MM-dd 23:59:59');
		WITH tmpMACAUCOMPLETED AS ( 
				select Count(1) AS MACAUCOMPLETED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MACAU' and wStatus='COMPLETED' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt)) 
			 ),
			 tmpMACAUFAILED AS (
				select Count(1) AS MACAUFAILED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MACAU' and wStatus='FAILED ' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			 tmpMACOMPLETED AS(
				select Count(1)AS MACOMPLETED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MANILA' and wStatus='COMPLETED' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			  tmpMAFAILED AS (
				select count(1) AS MAFAILED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MANILA' and wStatus='FAILED ' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			 tResult AS(
				SELECT TP1.MACAUCOMPLETED,TP2.MACAUFAILED,TP3.MACOMPLETED,TP4.MAFAILED
				FROM tmpMACAUCOMPLETED TP1,tmpMACAUFAILED TP2,tmpMACOMPLETED TP3,tmpMAFAILED TP4
			 )
SELECT tResult.*         
FROM  tResult 
    END;