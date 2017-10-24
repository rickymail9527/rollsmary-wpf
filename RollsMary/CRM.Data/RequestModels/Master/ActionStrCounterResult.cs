using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionStrCounterResult : BaseRt {
        [DataMember]
        public SetServiceCounterResult pServiceCounterResult { get; set; }

        [DataMember]
        public List<SetServiceCounterContactResult> pServiceCounterContacts { get; set; }
    }
}