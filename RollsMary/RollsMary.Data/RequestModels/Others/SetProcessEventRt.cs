using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.OthersContext;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class SetProcessEventRt : BaseRt {
		
		[DataMember]
		public List<GetEvent_ByRowIDResult> pEventData { get; set; }

        [DataMember]
        public List<GetEventDtl_ByEventRidResult> pEventDtlData { get; set; }

        [DataMember]
        public List<GetEventGift_ByEventRidResult> pEventGiftData { get; set; }
    }
}