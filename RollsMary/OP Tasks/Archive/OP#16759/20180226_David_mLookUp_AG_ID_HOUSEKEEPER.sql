IF NOT EXISTS (SELECT 1 FROM dbo.mLookUp AS mlu WHERE mlu.wType = 'AG_ID_HOUSEKEEP')
BEGIN
    INSERT INTO dbo.mLookUp (	  wType,
						  wCode,
						  wSeqNo,
						  wTitle,
						  wDescr,
						  wActive,
						  wUpdBy,
						  wUpdDt,
						  wUserLineGrp,
						  wParentCode,
						  wCanEdit,
						  wCanSelect
					   )
    VALUES (
			'AG_ID_HOUSEKEEP', 'DENY_CONTACT', 1, N'拒絕接觸', N'用來區分戶口的性質/用途', 'Y', 0, GETDATE(), N'', '', 'Y', 'Y'
		 );
END;