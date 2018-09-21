if not exists (Select * from mSettleInstantSet wHERE wType = 'LocationGrpSet' )
begin 
   insert into mSettleInstantSet (wCompNo, wType, wItemCode, wDesc, wValue, wOption, wOptType, wLvlAgentCodeIn, wIsEditByUser, wOptValue, wSettleType, wUpdBy, wUpdDt  ,   wOtherValue)
    SELECT       wCompNo, 'LocationRollGrp' as wType, wItemCode, 
			wDesc+  N',¿Dªù', '' as wValue, '' as wOption, wOptType+', mac01', wLvlAgentCodeIn, wIsEditByUser, '' as wOptValue, wSettleType, wUpdBy, wUpdDt, wOtherValue
    FROM            mSettleInstantSet
    WHERE        (wType = 'LocationGrpSet')
end