SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetRptAgentAccTypeGUpDownLevel] (
    /*
    版面: 報表: MD報表->尊悅會升降級報表  OP#31166  
	      提供[尊悅－星級]之即將降級名單給分析組.按的報表的logic 是按照他們當月月尾將會升降的名單.
		  如果用家是在7月中生成這份報表, 報表內的戶口,是當月7月尾(月結時) 即將會被降級的戶口.用的是級別時間來判斷.
	2019-10-10 CREATE SP
	2019-11-28 OP#34846,OP#32175,表dbo.eAgentAccountTypeTranV2加了wRecStatus字段,加上过滤wRecStatus = 'A'
	*/
	@pYearMth VARCHAR(6) --null = ALL
	--exec [spq].[GetRptAgentAccTypeGUpDownLevel]  '201903'
)
AS
BEGIN
    SET NOCOUNT ON;
    IF @@trancount = 0
	   SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

     DECLARE @sCurYearMth VARCHAR(6),
	        @sCurDateTime DATETIME2(7),
	        @sCurStartDate DATE,
			@sCurEndDate DATE;
			 
    -- YearMth 不能只 select Month
    IF LEN(@pYearMth) < 4
	   SET @pYearMth = '999999';
--獲取當前月份	
	--本月的開始時間和結束時間		  
    SELECT   @sCurYearMth = wCurYearMth ,
             @sCurDateTime = wCurDateTime ,
			 @sCurStartDate = wCurMonthStartDate,
			 @sCurEndDate = wCurMonthEndDate
         FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);	
    WITH cteGetAgentAccTypeG AS (
	   SELECT eatt.wAgentCodeIn ,MAX(eatt.wUpdDt) AS EndDate  FROM  eAgentAccountTypeTranV2  eatt
	                        WHERE  (eatt.wAccountTypeFm = 'G05' OR  eatt.wAccountTypeTo = 'G05')
	                          AND  eatt.wDate >= @sCurStartDate AND eatt.wDate <= @sCurEndDate 
							  AND eatt.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
		GROUP BY eatt.wAgentCodeIn
	),
     cteAgentAccTypeGUpDownLevel AS(
	SELECT 
	   m.wAgentCodeIn AS wAgentID,          --戶口ID					
	   m.wAgentCode_Old AS wAgentCodeOld,   --戶口編號
	   m.wCName AS wAgentName,              --戶口名稱
	   t.wName AS wFollowedByTeamName,		--跟進組別
	   u.wCName AS wFollowedByUsrCName      --跟進助理 
	FROM cteGetAgentAccTypeG eatt 
	INNER JOIN dbo.mAgent m ON eatt.wAgentCodeIn = m.wAgentCodeIn 
	                             AND m.wStatus = 'A'
	LEFT JOIN dbo.mAgentFollow mAF  ON mAF.wAgentCodeIn = m.wAgentCodeIn  
	                             AND mAF.wYearMth LIKE '%' + @pYearMth + '%' AND @pYearMth <> ''
    LEFT JOIN dbo.mAgentFollowDtl mAFDTL ON mAF.wOrgRID = mAFDTL.wAgentFollowRid
								 AND mAF.wYearMth = mAFDTL.wYearMth 
    LEFT JOIN dbo.mTeam t ON mAF.wTeamRid = t.RowId /*AND t.wStatus = 'A'*/
    LEFT JOIN dbo.mUsr u ON mAFDTL.wUsrRid = u.RowID
					             AND u.wStatus = 'ACTIVE'
	),
	 cteAllRollTran AS
    (
		SELECT wTranNo,ert.wAgentCodeIn FROM dbo.eRollTran AS ert WITH (NOLOCK)
		INNER JOIN cteAgentAccTypeGUpDownLevel ceat ON ceat.wAgentID=ert.wAgentCodeIn
		UNION ALL
		SELECT wTranNo,vrt.wAgentCodeIn FROM arch.vwRollTran AS vrt WITH (NOLOCK)
				INNER JOIN cteAgentAccTypeGUpDownLevel ceat ON ceat.wAgentID=vrt.wAgentCodeIn
    ),
	cteAllCustWinLossTran AS
    (
	   SELECT MAX(ecwlt.wRealStartTime) AS LastWorkingDay,r.wAgentCodeIn
	    FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
	    INNER JOIN cteAllRollTran AS r ON r.wTranNo = ecwlt.wRollTranNo
	   GROUP BY r.wAgentCodeIn
	   UNION ALL
	   SELECT  MAX(vcwlt.wRealStartTime) AS LastWorkingDay,r.wAgentCodeIn
	    FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
	   INNER JOIN cteAllRollTran AS r ON r.wTranNo = vcwlt.wRollTranNo
	     GROUP BY r.wAgentCodeIn
    )
   SELECT 	 ctagent.wAgentID,                 --戶口ID					
	         ctagent.wAgentCodeOld,            --戶口編號
	         ctagent.wAgentName,               --戶口名稱
	         cteall.LastWorkingDay,            --最後開工日
	         ctagent.wFollowedByTeamName,	   --跟進組別
	         ctagent.wFollowedByUsrCName       --跟進助理
			 FROM cteAgentAccTypeGUpDownLevel ctagent
                LEFT JOIN cteAllCustWinLossTran  cteall ON cteall.wAgentCodeIn =ctagent.wAgentID
END;
GO
