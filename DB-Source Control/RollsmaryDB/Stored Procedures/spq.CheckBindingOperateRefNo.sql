SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckBindingOperateRefNo]
(
	/*
		exec spqCheckBindingOperateRefNo 'YTA000293', 'H'
		exec spqCheckBindingOperateRefNo 'YTA000083', 'H'
		exec spqCheckBindingOperateRefNo 'YTA000083', 'Y'
		exec [spq].[CheckBindingOperateRefNo] 'YTA000063', 'Y'
			Select wRefNo, wOperateRefNo, a.wAgentCode, wCurDateTime, wAmount from eCapitalTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn where t.wType ='H' And t.wOperateRefNo != '' order by t.wRefNo
			Select wRefNo, wOperateRefNo, a.wAgentCode, wCurDateTime, wAmount from eSpecialIOUTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  where t.wType ='Y' And t.wOperateRefNo != '' order by t.wRefNo

		版面:貸款-->營運貸款管理Dtl, 貸款-->貸款管理-->綜合借貸, 貸款-->營運貸款管理-->綜合借貸
		Remark: 這個sp會涉及到Operate 分db,修改的時候需要注意
	*/
	@pOperateRefNo VARCHAR(20),
	@pBindType VARCHAR(2)		-- H- 存款Hold, Y- 營運
)
AS
BEGIN
	SET NOCOUNT ON;	
	/*
	declare @sBindList table
    (
		wRowId int identity(1,1) primary key,
		wRefNo varchar(20),	
		wAgentCode nvarchar(20),	
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wAmount numeric(18,4) default 0,
		wAlreadyBind nvarchar(1),		-- Y or Empty	
		------
		wOpRefNo varchar(20),	
		wOpSeqNo int,
		wOpIntroducerCodeIn varchar(14),
		wOPGameSiteName nvarchar(50),
		wOpCapitalHKD numeric(18,4) default 0,
		wCurrCode VARCHAR(3)
    );
	Select * from @sBindList;return;
	--*/
	CREATE TABLE #sBindList (
		wRowId INT identity(1, 1) PRIMARY KEY,
		wRefNo VARCHAR(20),
		wAgentCode NVARCHAR(20),
		wAgentCodeIn VARCHAR(14),
		wCurDateTime DATETIME,
		wAmount NUMERIC(18, 4) DEFAULT 0,
		wAlreadyBind VARCHAR(1), -- Y or Empty	
		------
		wOpRefNo VARCHAR(20),
		wOpSeqNo INT,
		wOpIntroducerCodeIn VARCHAR(14),
		wOPGameSiteName NVARCHAR(50),
		wOpCapitalHKD NUMERIC(18, 4) DEFAULT 0,
		wCurrCode VARCHAR(3)
		);

	DECLARE @sHoldAmt NUMERIC(18, 4)

	---------------------------------------------------------------------------------------------
	-- Add Already Binding
	If (@pBindType = 'H') BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wRefNo, ect.wCurDateTime, ect.wAmount, ect.wType, ect.wAgentCodeIn, ect.wForeignTourNo FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wRefNo, vct.wCurDateTime, vct.wAmount, vct.wType, vct.wAgentCodeIn, vct.wForeignTourNo FROM arch.vwCapitalTran AS vct WITH (nolock)
		)
		Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind, wCurrCode)
			Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmount, 'Y', t.wCurrCode
			From dbo.eCapitalTran t 
				Left join dbo.mAgent a on a.wAgentCodeIn=t.wAgentCodeIn 
			where t.wType ='H' And t.wOperateRefNo = @pOperateRefNo order by t.wRefNo
	END
	ELSE IF (@pBindType = 'Y') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wRefNo, wCurDateTime, wAmountHKD, wCurrCode, wAgentCodeIn, wType, wOperateRefNo FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo, wCurDateTime, wAmountHKD, wCurrCode, wAgentCodeIn, wType, wOperateRefNo FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind, wCurrCode)
			Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmountHKD, 'Y', t.wCurrCode
				From cteAllSpecialIOUTran t 
				Left join dbo.mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  
			Where t.wType ='Y' And t.wOperateRefNo = @pOperateRefNo order by t.wRefNo

		;WITH cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wOperateRefNo, ect.wAgentCodeIn, ect.wAmount FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wOperateRefNo, vct.wAgentCodeIn, vct.wAmount FROM arch.vwCapitalTran AS vct WITH (nolock)
		)
		SELECT @sHoldAmt = SUM(ect.wAmount)
		FROM cteAllCapitalTran ect
		WHERE ect.wOperateRefNo = @pOperateRefNo
		GROUP BY ect.wAgentCodeIn
	END

	---------------------------------------------------------------------------------------------	
	-- Add Operate Info
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  dbo.fnGetIsOpNewDbFlow();
	IF(ISNULL(@sOpNewDbFlow,'') <> 'Y') BEGIN	
		Declare @sBase int;
		SET @sBase = 10000;

		WITH cteAllOperateTran AS (
			 SELECT eot.RowID, eot.wRefNo FROM dbo.eOperateTran AS eot
			--  UNION ALL
			--  SELECT vot.RowID, vot.wRefNo FROM arch.vwOperateTran AS vot
		),
		cteAllOperateTranDtl AS (
			 SELECT eotd.wSeqNo, eotd.wIntroducer, eotd.wCapital, eotd.wMutiplyPercentage, eotd.wOperateTranRID, eotd.wGameSite FROM dbo.eOperateTranDtl AS eotd
			--  UNION ALL
			--  SELECT votd.wSeqNo, votd.wIntroducer, votd.wCapital, votd.wMutiplyPercentage, votd.wOperateTranRID, votd.wGameSite FROM arch.vwOperateTranDtl AS votd
		)
		Insert into #sBindList (wAlreadyBind, wOpRefNo, wOpSeqNo, wOpIntroducerCodeIn, wOPGameSiteName, wOpCapitalHKD)
			select '', ot.wRefNo, otd.wSeqNo, otd.wIntroducer, lu.wTitle as wOPGameSiteName, 
				wOpCapitalHKD = (otd.wCapital - ISNULL(@sHoldAmt, 0)) * otd.wMutiplyPercentage / 100
				--wOpCapitalHKD = otd.wCapital * (CASE WHEN isnull(otd.wCapitalFxRate,0) = 0 THEN 1 ELSE isnull(wCapitalFxRate,0) END)
				--								* (CASE WHEN isnull(otd.wCustFxRate,0) = 0 THEN 1 ELSE isnull(wCustFxRate,0) END)
				--								/ (CASE WHEN isnull(wCapitalFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCapitalFxRateDiv,0) END)
				--								/ (CASE WHEN isnull(wCustFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCustFxRateDiv,0) END)
				--								* otd.wMutiplyPercentage / 100
				--								/ @sBase
			From 
				cteAllOperateTran ot
			Inner Join
				cteAllOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
			LEFT JOIN
    			dbo.mLookUp lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
			Where ot.wRefNo = @pOperateRefNo
	END
	---------------------------------------------------------------------------------------------
	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END

GO
