SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	跟單人報表
*/
CREATE PROCEDURE [spq].[GetRptFollower]
(
/*
	版面:	報表->轉碼系統->跟單人報表
	Remark:  		@ExportExcelReport   function
	Exec [spq].[GetRptFollower] 'macau','mac01',0,'2014/1/28 18:45:07','2017/9/30  17:37:08','','','','N',''
*/

    @pLocation VARCHAR(50) = 'macau' ,
    @pLocationGrp VARCHAR(15) = 'mac01' ,
    @pCompNo INT = 0 ,
    @pFromDate DATETIME = NULL ,
    @pToDate DATETIME = NULL,
	@pAgentCodeIn varchar(14),
	@pUsrID varchar(15),
	@pUsrCName nvarchar(30),
	@pReject varchar(1),
	@pLineGrp	NVARCHAR(10)		--20170516 R#30577 加上wLineGrp處理
)
AS
    BEGIN
        SET NOCOUNT ON;

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFromDate, '1900-01-01'))

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime =ISNULL(@pFromDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

        DECLARE @sOpNewDbFlow VARCHAR(1);
  --      SET @sOpNewDbFlow = [dbo].[fnGetIsOpNewDbFlow]();

		--IF(ISNULL(@sOpNewDbFlow,'')='Y')
		--	BEGIN
		--		SELECT  ( CASE WHEN cwlma.wAgentCodeIn IS NOT NULL
		--						THEN cwlma.wAgentCodeIn
		--						ELSE CAST(NULL AS VARCHAR(14)) 
		--					END ) AS wAgentCodeIn ,-- oma.wAgentCodeIn

		--				( CASE WHEN cwlma.wAgentCodeIn IS NOT NULL
		--						THEN cwlma.wAgentCode_Display
		--						ELSE  CAST(NULL AS NVARCHAR(60))
		--					END ) AS wAgentCode_Display , --  oma.wAgentCode_Display
		--				( CASE WHEN cwlma.wAgentCodeIn IS NOT NULL THEN cwlma.wCName
		--						ELSE  CAST(NULL AS NVARCHAR(60)) 
		--					END ) AS wAgentCName ,   --oma.wCName
		--				( CASE WHEN cwlmc.wCompNo IS NOT NULL THEN cwlmc.wCompNo
		--						ELSE CAST(NULL AS INT) 
		--					END ) AS wCompNo ,		--omc.wCompNo
		--				( CASE WHEN cwlmc.wCompNo IS NOT NULL THEN cwlmc.wCName
		--						ELSE CAST(NULL AS NVARCHAR(60))
		--					END ) AS wCompCName ,	--omc.wCName
		--				ert.wAgentStaffName ,
		--				ecwlt.wCustName ,
		--				ecwlt.wRealStartTime ,
		--				ecwlt.wRealEndTime ,
		--				ecwlt.wWinLoss ,
		--				CAST(NULL AS VARCHAR(50)) AS wGameSite ,			--mlu.wTitle
		--				CAST(NULL AS VARCHAR(14)) AS wIntroducer ,			--eot.wIntroducer
		--				CAST(NULL AS VARCHAR(20)) AS wOperateRefNo ,		--eot.wRefNo
		--				mu.wUsrId ,
		--				mu.wCName AS wUsrCName ,
		--				ecwls.wStatus ,
		--				ecwls.wStartDt ,
		--				ecwls.wEndDt ,
		--				ecwls.wRemark ,
		--				ecwls.wAuthBy ,
		--				ecwls.wUpdDt,
		--				ecwls.wOperateTranDtlRID,
		--				ecwlt.wCompNo AS wCustWinLossTranCompNo,

		--				CAST(NULL AS INT) AS wOperateTranCompNo,				--eot.wCompNo AS wOperateTranCompNo,
		--				cwlmc.wLocation AS wCustWinLossTranLocation,
		--				CAST(NULL AS VARCHAR(50))AS wOperateTranLocation,		--omc.wLocation AS wOperateTranLocation,
		--				cwlmc.wLocationGrp AS wCustWinLossTranLocationGrp,
		--				CAST(NULL AS VARCHAR(15)) AS wOperateTranLocationGrp,	--omc.wLocationGrp AS wOperateTranLocationGrp,
		--				ecwls.wCustWinLossTranRID,
		--				ecwls.RowID
		--		FROM    dbo.eCustWinLossStaff ecwls
		--				INNER JOIN dbo.mUsr mu ON mu.RowID = ecwls.wFollowBy
		--				LEFT JOIN dbo.eCustWinLossTran ecwlt ON ecwls.wCustWinLossTranRID = ecwlt.RowID
		--				LEFT JOIN dbo.eRollTran ert ON ecwlt.wRollTranNo = ert.wTranNo
		--				LEFT JOIN dbo.mAgent cwlma ON cwlma.wAgentCodeIn = ert.wAgentCodeIn
		--				LEFT JOIN dbo.mCompany cwlmc ON cwlmc.wCompNo = ecwlt.wCompNo
		--				LEFT JOIN dbo.eOperateTranDtl eotd ON ecwls.wOperateTranDtlRID = eotd.RowID
		--				LEFT JOIN dbo.eOperateTran eot ON eotd.wOperateTranRID = eot.RowID
		--				LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'OPERATESITE'
		--												AND mlu.wActive = 'Y'
		--												AND eotd.wGameSite = mlu.wCode
		--				LEFT JOIN dbo.mAgent oma ON eot.wAgentCodeIn = oma.wAgentCodeIn
		--				LEFT JOIN dbo.mCompany omc ON omc.wCompNo = eot.wCompNo
		--		WHERE   
		--				--( ecwlt.wCompNo = @pCompNo
		--	--              OR @pCompNo = 0
		--	--              OR eot.wCompNo = @pCompNo
		--	--            )
		--				--AND ( 
		--					( ecwls.wUpdDt BETWEEN @pFromDate AND @pToDate )
		--						OR ( ecwls.wStartDt BETWEEN @pFromDate AND @pToDate )
		--						OR ( ecwls.wEndDt BETWEEN @pFromDate AND @pToDate )
		--					--)
		--				--AND ( @pLocation = ''
		--				--      OR cwlmc.wLocation = @pLocation
		--				--      OR omc.wLocation = @pLocation
		--				--    )
		--				--AND ( @pLocationGrp = ''
		--				--      OR cwlmc.wLocationGrp = @pLocationGrp
		--				--      OR omc.wLocationGrp = @pLocationGrp
		--				--    )
		--		ORDER BY ecwls.wCustWinLossTranRID ,
		--				ecwls.wOperateTranDtlRID ,
		--				ecwls.RowID;
		--	END
		--ELSE
		--	BEGIN
				;With cteAllRollTran AS
				(
					Select RowID, wAgentCodeIn, wTranNo, wAgentStaffName, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
					UNION ALL
					Select RowID, wAgentCodeIn, wTranNo, wAgentStaffName, wRefNoBPlay from dbo.eRollTran WITH (nolock)
				),
				cteAllBPlayTran AS
				(
				    SELECT RowID, wRefNo, wAgentCodeIn FROM dbo.eBPlayTran AS ebpt
				    UNION ALL
				    SELECT RowID, wRefNo, wAgentCodeIn FROM arch.vwBPlayTran AS vbpt
				),
				cteAllBPlayTranAgent AS
				(
				    SELECT wRatio, wBPlayTranRID, wAgentCodeIn FROM dbo.eBPlayTranAgent AS ebpta
				    UNION ALL
				    SELECT wRatio, wBPlayTranRID, wAgentCodeIn FROM arch.vwBPlayTranAgent AS vbpta				    
				),
				cteAllCustWinLossStaff AS (
					SELECT ect.RowID, ect.wStatus, ect.wStartDt, ect.wEndDt, ect.wRemark, ect.wAuthBy, ect.wUpdDt, ect.wFollowBy, 
					ect.wCustWinLossTranRID, ect.wOperateTranDtlRID FROM dbo.eCustWinLossStaff AS ect WITH (nolock)
					UNION ALL
					SELECT vct.RowID, vct.wStatus, vct.wStartDt, vct.wEndDt, vct.wRemark, vct.wAuthBy, vct.wUpdDt, vct.wFollowBy, 
					vct.wCustWinLossTranRID, vct.wOperateTranDtlRID FROM arch.vwCustWinLossStaff AS vct WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
				),
				cteAllCustWinLossTran AS (
					SELECT ecwlt.RowID, ecwlt.wCustName, ecwlt.wCapitalRemark, ecwlt.wLeaveRemark, ecwlt.wRealStartTime, ecwlt.wRealEndTime, ecwlt.wWinLoss, ecwlt.wPlayType,
					ecwlt.wRollTranNo, ecwlt.wCompNo
					FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
					UNION ALL
					SELECT vcwlt.RowID, vcwlt.wCustName, vcwlt.wCapitalRemark, vcwlt.wLeaveRemark, vcwlt.wRealStartTime, vcwlt.wRealEndTime, vcwlt.wWinLoss, vcwlt.wPlayType,
					vcwlt.wRollTranNo, vcwlt.wCompNo 
					FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
				),
				cteAllOperateTran AS (
				    SELECT eot.wIntroducer, eot.wRefNo, eot.RowID, eot.wAgentCodeIn, eot.wCompNo FROM dbo.eOperateTran AS eot
				    -- UNION ALL
				    -- SELECT vot.wIntroducer, vot.wRefNo, vot.RowID, vot.wAgentCodeIn, vot.wCompNo FROM arch.vwOperateTran AS vot
				),
				cteAllOperateTranDtl AS (
				    SELECT eotd.RowID, eotd.wOperateTranRID, eotd.wGameSite FROM dbo.eOperateTranDtl AS eotd
				    -- UNION ALL
				    -- SELECT votd.RowID, votd.wOperateTranRID, votd.wGameSite FROM arch.vwOperateTranDtl AS votd
			     )
				SELECT (CASE WHEN cwlma.wAgentCodeIn IS NOT NULL THEN cwlma.wAgentCodeIn ELSE oma.wAgentCodeIn END) AS wAgentCodeIn,
					(CASE WHEN cwlma.wAgentCodeIn IS NOT NULL THEN cwlma.wAgentCode_Display ELSE oma.wAgentCode_Display END) AS wAgentCode_Display,
					(CASE WHEN cwlma.wAgentCodeIn IS NOT NULL THEN cwlma.wCName ELSE oma.wCName END) AS wAgentCName,
					(CASE WHEN cwlmc.wCompNo IS NOT NULL THEN cwlmc.wCompNo ELSE omc.wCompNo END) AS wCompNo,
					(CASE WHEN cwlmc.wCompNo IS NOT NULL THEN cwlmc.wCName ELSE omc.wCName END) AS wCompCName,
					ert.wAgentStaffName,
					ert.wRefNoBPlay,
					bpa.wRatio AS wBPlayRatio,
					ecwlt.wCustName,
					ecwlt.wCapitalRemark,
					ecwlt.wLeaveRemark,
					ecwlt.wRealStartTime,
					ecwlt.wRealEndTime,
					ecwlt.wWinLoss,
					ecwlt.wPlayType,
					(CASE WHEN eotd.RowID IS NOT NULL THEN mlu.wTitle ELSE '' END) AS wGameSite,
					eot.wIntroducer,
					ISNULL(eot.wRefNo,'') AS wOperateRefNo,
					mu.wUsrId,
					mu.wCName AS wUsrCName,
					ecwls.wStatus,
					ecwls.wStartDt,
					ecwls.wEndDt,
					ecwls.wRemark,
					Case When Isnull(ecwls.wAuthBy, '') = '' then mu.wCName Else mu2.wCName END AS wAuthBy ,
					Case When Isnull(ecwls.wAuthBy, '') = '' Then mu.wUsrId Else mu2.wUsrId End As wAuthUsrId,
					ecwls.wUpdDt,
					ISNULL(ecwlt.wRollTranNo,'') AS wRollTranNo,
					ISNULL(eot.RowID,0) AS wOperateRowID
				FROM cteAllCustWinLossStaff ecwls
				INNER JOIN dbo.mUsr mu ON mu.RowID = ecwls.wFollowBy
				LEFT JOIN dbo.mUsr mu2 ON mu2.RowID = ecwls.wAuthBy
				LEFT JOIN cteAllCustWinLossTran ecwlt ON ecwls.wCustWinLossTranRID = ecwlt.RowID
				LEFT JOIN cteAllRollTran ert WITH (nolock) ON ecwlt.wRollTranNo = ert.wTranNo
				LEFT JOIN dbo.mAgent cwlma ON cwlma.wAgentCodeIn = ert.wAgentCodeIn
				LEFT JOIN dbo.mCompany cwlmc ON cwlmc.wCompNo = ecwlt.wCompNo
				LEFT JOIN cteAllOperateTranDtl eotd ON ecwls.wOperateTranDtlRID = eotd.RowID
				LEFT JOIN cteAllOperateTran eot ON eotd.wOperateTranRID = eot.RowID
				LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'OPERATESITE' 
						AND mlu.wActive = 'Y'
						AND eotd.wGameSite = mlu.wCode
				LEFT JOIN dbo.mAgent oma ON eot.wAgentCodeIn = oma.wAgentCodeIn
				LEFT JOIN dbo.mCompany omc ON omc.wCompNo = eot.wCompNo
				LEFT OUTER JOIN cteAllBPlayTran AS bp ON bp.wRefNo = ert.wRefNoBPlay
				LEFT OUTER JOIN cteAllBPlayTranAgent AS bpa ON bpa.wBPlayTranRID = bp.RowID
					AND bpa.wAgentCodeIn = bp.wAgentCodeIn
				WHERE (ecwlt.wCompNo = @pCompNo OR @pCompNo = 0 OR eot.wCompNo = @pCompNo)
					AND ((ecwls.wUpdDt BETWEEN @pFromDate AND @pToDate) OR (ecwls.wStartDt BETWEEN @pFromDate AND @pToDate) OR (ecwls.wEndDt BETWEEN @pFromDate AND @pToDate))
					AND (@pLocation='' OR cwlmc.wLocation = @pLocation OR omc.wLocation = @pLocation)
					AND (@pLocationGrp='' OR cwlmc.wLocationGrp = @pLocationGrp OR omc.wLocationGrp = @pLocationGrp)
					AND (@pAgentCodeIn = '' OR @pAgentCodeIn = cwlma.wAgentCodeIn)
					AND (@pUsrID = '' OR @pUsrID = mu.wUsrId)
					AND (@pUsrCName = '' OR mu.wCName LIKE '%'+@pUsrCName+'%')
					AND (@pReject = 'Y' OR ecwls.wStatus <> 'R')
					AND (@pLineGrp = '' OR cwlma.wLineGrp = @pLineGrp OR cwlma.wViewGrp = @pLineGrp OR oma.wLineGrp = @pLineGrp OR oma.wViewGrp = @pLineGrp)		--20170516 R#30577 加上wLineGrp處理
				ORDER BY ecwlt.wRealStartTime, ecwls.wCustWinLossTranRID, ecwls.wOperateTranDtlRID, ecwls.RowID

			--END	

    END;




GO
