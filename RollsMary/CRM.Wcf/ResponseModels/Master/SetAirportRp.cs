using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetAirportRp : BaseRp {
        [DataMember]
        public List<SetAirportResult> wLst { get; set; }
    }
}