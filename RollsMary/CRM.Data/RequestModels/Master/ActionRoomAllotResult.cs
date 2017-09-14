using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionRoomAllotResult : BaseRt {
        
        [DataMember]
        public SetRoomAllotmentResult pRoomAllotmentResult { get; set; }  

        [DataMember]
        public List<SetServiceCounterAllotmentResult> pServiceCounterAllotmentResult { get; set; }
        
    }
}