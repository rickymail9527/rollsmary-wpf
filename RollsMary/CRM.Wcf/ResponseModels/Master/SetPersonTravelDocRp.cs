using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetPersonTravelDocRp : BaseRp {
        [DataMember]
        public List<SetPersonTravelDocResult> wLst { get; set; }
    }
}